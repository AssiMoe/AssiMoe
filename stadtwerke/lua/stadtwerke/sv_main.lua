local config = Stadtwerke.Config
local WEAPON = "weapon_stadtwerke"

for _, id in ipairs(config.Workshop) do
    resource.AddWorkshop(id)
end

util.AddNetworkString("stadtwerke_trunk")
util.AddNetworkString("stadtwerke_action")
util.AddNetworkString("stadtwerke_admin")
util.AddNetworkString("stadtwerke_config")

local function query(text, ...)
    local result = sql.Query(string.format(text, ...))
    if result == false then
        ErrorNoHalt("[Stadtwerke] SQL: " .. tostring(sql.LastError()) .. "\n")
    end
    return result
end

local str = sql.SQLStr

query([[CREATE TABLE IF NOT EXISTS stadtwerke_objekte (
    id INTEGER PRIMARY KEY,
    map TEXT NOT NULL,
    kind TEXT NOT NULL,
    model TEXT NOT NULL,
    pos TEXT NOT NULL,
    ang TEXT NOT NULL,
    mapid INTEGER NOT NULL
)]])
query("CREATE TABLE IF NOT EXISTS stadtwerke_config (id TEXT PRIMARY KEY, value INTEGER NOT NULL)")

for _, row in ipairs(query("SELECT * FROM stadtwerke_config") or {}) do
    Stadtwerke.Apply({ [row.id] = row.value })
end

query("CREATE TABLE IF NOT EXISTS stadtwerke_listen (id TEXT PRIMARY KEY, value TEXT NOT NULL)")

for _, row in ipairs(query("SELECT * FROM stadtwerke_listen") or {}) do
    Stadtwerke.Lists[row.id] = util.JSONToTable(row.value) or Stadtwerke.Lists[row.id]
end

local function sendConfig(target)
    local values = {}
    for _, entry in ipairs(Stadtwerke.Settings) do
        values[entry.id] = entry.target[entry.field]
    end
    net.Start("stadtwerke_config")
    net.WriteString(util.TableToJSON({ values = values, lists = Stadtwerke.Lists }))
    net.Send(target)
end

local function saveList(id, list)
    if query("REPLACE INTO stadtwerke_listen (id, value) VALUES (%s, %s)", str(id), str(util.TableToJSON(list))) == false then return false end
    Stadtwerke.Lists[id] = list
    sendConfig(player.GetAll())
    return true
end

net.Receive("stadtwerke_config", function(_, ply)
    if ply.StadtwerkeSynced then return end
    ply.StadtwerkeSynced = true
    sendConfig(ply)
end)

local function spawnObject(id, kind, model, pos, ang)
    local ent = ents.Create("stadtwerke_objekt")
    ent:SetModel(model)
    ent:SetPos(pos)
    ent:SetAngles(ang)
    ent:SetKind(kind)
    ent:SetNumber(id)
    ent:Spawn()
end

local function loadObjects()
    for _, row in ipairs(query("SELECT * FROM stadtwerke_objekte WHERE map = %s", str(game.GetMap())) or {}) do
        if config.Types[row.kind] then
            local mapid = tonumber(row.mapid)
            local original = mapid >= 0 and ents.GetMapCreatedEntity(mapid)
            if IsValid(original) then original:Remove() end
            spawnObject(tonumber(row.id), row.kind, row.model, Vector(row.pos), Angle(row.ang))
        end
    end
end
hook.Add("InitPostEntity", "Stadtwerke", loadObjects)
hook.Add("PostCleanupMap", "Stadtwerke", loadObjects)

local function workers()
    local list = {}
    for _, ply in ipairs(player.GetAll()) do
        if Stadtwerke.IsWorker(ply) then list[#list + 1] = ply end
    end
    return list
end

function Stadtwerke.Break(ent)
    ent:SetBroken(true)
    DarkRP.notify(workers(), 0, 6, "Neue Störung: " .. config.Types[ent:GetKind()].name)
end

function Stadtwerke.Claim(ent, ply)
    if not ent:GetBroken() or not ent:FreeFor(ply) then return false end
    for _, other in ipairs(ents.FindByClass("stadtwerke_objekt")) do
        if other ~= ent and other:GetWorker() == ply then other:SetWorker(NULL) end
    end
    ent:SetWorker(ply)
    ent.ClaimEnd = CurTime() + config.ClaimTime
    return true
end

function Stadtwerke.Repair(ent, ply)
    local kind = config.Types[ent:GetKind()]
    ent:SetBroken(false)
    ent:SetWorker(NULL)
    ent:EmitSound("buttons/button9.wav")
    ply:addMoney(kind.pay)
    DarkRP.notify(ply, 0, 5, kind.name .. " repariert: " .. DarkRP.formatMoney(kind.pay))
end

timer.Create("stadtwerke_break", config.BreakInterval, 0, function()
    local intact, broken = {}, 0
    for _, ent in ipairs(ents.FindByClass("stadtwerke_objekt")) do
        if ent:GetBroken() then broken = broken + 1 else intact[#intact + 1] = ent end
    end
    if #intact == 0 or broken >= config.MaxBroken or #workers() == 0 then return end
    Stadtwerke.Break(intact[math.random(#intact)])
end)

local function available(ply, item)
    local count = item.stock
    for _, ent in ipairs(ents.FindByClass("stadtwerke_absperrung")) do
        if ent.Worker == ply and ent:GetItem() == item.id then count = count - 1 end
    end
    local weapon = ply:GetWeapon(WEAPON)
    if IsValid(weapon) and weapon:GetItem() == item.id then count = count - weapon:GetCount() end
    return count
end

local function sendTrunk(ply)
    local weapon = ply:GetWeapon(WEAPON)
    local data = { stock = {}, item = "", count = 0 }
    for id, item in pairs(Stadtwerke.Items) do
        data.stock[id] = available(ply, item)
    end
    if IsValid(weapon) then data.item, data.count = weapon:GetItem(), weapon:GetCount() end

    net.Start("stadtwerke_trunk")
    net.WriteEntity(ply.StadtwerkeCar)
    net.WriteString(util.TableToJSON(data))
    net.Send(ply)
end

hook.Add("PlayerUse", "Stadtwerke", function(ply, ent)
    local car = Stadtwerke.Trunk(ply, ent)
    if not car then return end
    if (ply.StadtwerkeUse or 0) < CurTime() then
        ply.StadtwerkeCar = car
        car:EmitSound("items/ammocrate_open.wav")
        sendTrunk(ply)
    end
    ply.StadtwerkeUse = CurTime() + 0.3
    return false
end)

local actions = {}

function actions.take(ply, id)
    local item = Stadtwerke.Items[id]
    if not item or not Stadtwerke.Trunk(ply, ply.StadtwerkeCar) or available(ply, item) < 1 then return end

    local weapon = ply:GetWeapon(WEAPON)
    if not IsValid(weapon) then weapon = ply:Give(WEAPON) end
    if not IsValid(weapon) then return end

    local count = weapon:GetItem() == id and weapon:GetCount() or 0
    if count >= (item.carry or 1) then return end
    weapon:SetItem(id)
    weapon:SetCount(count + 1)
    ply:SelectWeapon(WEAPON)
    sendTrunk(ply)
end

function actions.back(ply)
    local weapon = ply:GetWeapon(WEAPON)
    if not IsValid(weapon) or not Stadtwerke.Trunk(ply, ply.StadtwerkeCar) then return end
    weapon:SetItem("")
    weapon:SetCount(0)
    sendTrunk(ply)
end

function actions.claim(ply, index)
    local ent = Entity(tonumber(index) or -1)
    if IsValid(ent) and ent:GetClass() == "stadtwerke_objekt" then Stadtwerke.Claim(ent, ply) end
end

local function tooFast(ply)
    if (ply.StadtwerkeNext or 0) > CurTime() then return true end
    ply.StadtwerkeNext = CurTime() + 0.1
end

net.Receive("stadtwerke_action", function(length, ply)
    if length > 512 or tooFast(ply) or not Stadtwerke.IsWorker(ply) or not ply:Alive() then return end
    local action = actions[net.ReadString()]
    if action then action(ply, net.ReadString()) end
end)

local function clearBarriers(ply)
    for _, ent in ipairs(ents.FindByClass("stadtwerke_absperrung")) do
        if ent.Worker == ply then ent:Remove() end
    end
end
hook.Add("PlayerDisconnected", "Stadtwerke", clearBarriers)
hook.Add("OnPlayerChangedTeam", "Stadtwerke", clearBarriers)

-- Zugewiesene Jobs haben das Werkzeug nicht in ihrer eigenen Waffenliste
hook.Add("PlayerLoadout", "Stadtwerke", function(ply)
    if Stadtwerke.IsWorker(ply) and not ply:isArrested() then ply:Give(WEAPON) end
end)

local function isObject(ent)
    return IsValid(ent) and ent:GetClass() == "stadtwerke_objekt"
end

local FAILED = "Speichern fehlgeschlagen, siehe Serverkonsole."
local admin = {}

function admin.add(ent, kind)
    if not config.Types[kind or ""] then
        return "So geht es: stadtwerke_add " .. table.concat(table.GetKeys(config.Types), " | ")
    end
    if not IsValid(ent) or not Stadtwerke.Convertible[ent:GetClass()] then return "Schau dabei ein Prop an." end

    local model, pos, ang = ent:GetModel(), ent:GetPos(), ent:GetAngles()
    local saved = query("INSERT INTO stadtwerke_objekte (map, kind, model, pos, ang, mapid) VALUES (%s, %s, %s, %s, %s, %d)",
        str(game.GetMap()), str(kind), str(model), str(tostring(pos)), str(tostring(ang)), ent:MapCreationID())
    if saved == false then return FAILED end

    ent:Remove()
    spawnObject(tonumber(query("SELECT last_insert_rowid() AS id")[1].id), kind, model, pos, ang)
    return config.Types[kind].name .. " gespeichert."
end

function admin.remove(ent)
    if not isObject(ent) then return "Schau dabei eine Anlage an." end
    if query("DELETE FROM stadtwerke_objekte WHERE id = %d", ent:GetNumber()) == false then
        return "Löschen fehlgeschlagen, siehe Serverkonsole."
    end
    ent:Remove()
    return "Anlage " .. ent:GetNumber() .. " gelöscht."
end

admin["break"] = function(ent)
    if not isObject(ent) then return "Schau dabei eine Anlage an." end
    if ent:GetBroken() then return "Die Anlage ist schon gestört." end
    Stadtwerke.Break(ent)
    return "Störung an Anlage " .. ent:GetNumber() .. " ausgelöst."
end

function admin.fix(ent)
    if not isObject(ent) then return "Schau dabei eine Anlage an." end
    ent:SetBroken(false)
    ent:SetWorker(NULL)
    return "Störung an Anlage " .. ent:GetNumber() .. " behoben, ohne Lohn."
end

for name, callback in pairs(admin) do
    concommand.Add("stadtwerke_" .. name, function(ply, _, args)
        if not IsValid(ply) or not ply:IsSuperAdmin() then return end
        ply:ChatPrint("[Stadtwerke] " .. callback(ply:GetEyeTrace().Entity, args[1]))
    end)
end

function admin.visit(ent, _, ply)
    if not isObject(ent) then return "Die Anlage gibt es nicht mehr." end
    if ply:InVehicle() then ply:ExitVehicle() end
    ply:SetPos(DarkRP.findEmptyPos(ent:GetPos(), { ply }, 600, 30, Vector(16, 16, 64)))
    return "Du stehst an Anlage " .. ent:GetNumber() .. "."
end

function admin.set(_, json)
    local applied = Stadtwerke.Apply(util.JSONToTable(json) or {})
    if #applied == 0 then return "Nichts gespeichert, Werte prüfen." end
    for _, entry in ipairs(applied) do
        local value = entry.target[entry.field]
        local saved
        if value == entry.default then
            saved = query("DELETE FROM stadtwerke_config WHERE id = %s", str(entry.id))
        else
            saved = query("REPLACE INTO stadtwerke_config (id, value) VALUES (%s, %d)", str(entry.id), value)
        end
        if saved == false then return FAILED end
    end
    timer.Adjust("stadtwerke_break", config.BreakInterval)
    sendConfig(player.GetAll())
    return #applied == 1 and "1 Wert gespeichert." or #applied .. " Werte gespeichert."
end

function admin.spawn(_, model, ply)
    model = string.Trim(model)
    if not util.IsValidModel(model) then return "Das Modell gibt es auf dem Server nicht." end
    -- Modelle ohne Physik gehen nur als feste Deko, die Physgun greift sie nicht
    local prop = DoPlayerEntitySpawn(ply, util.IsValidProp(model) and "prop_physics" or "prop_dynamic", model, 0)
    if not IsValid(prop) then return "Das Prop ließ sich nicht aufstellen." end

    local phys = prop:GetPhysicsObject()
    if IsValid(phys) then phys:EnableMotion(false) end
    if prop.CPPISetOwner then prop:CPPISetOwner(ply) end
    undo.Create("Prop")
    undo.AddEntity(prop)
    undo.SetPlayer(ply)
    undo.Finish()
    ply:SetNWEntity("StadtwerkeProp", prop)
    return "Prop steht. Ausrichten oder gleich als Anlage anlegen."
end

local function carName(car)
    local key = car.VehicleName or car.GetSpawn_List and car:GetSpawn_List()
    local data = key and (list.Get("Vehicles")[key] or list.Get("simfphys_vehicles")[key])
    local name = data and data.Name or car.PrintName
    -- Namen mit # sind Übersetzungsschlüssel
    if isstring(name) and name ~= "" and string.sub(name, 1, 1) ~= "#" then return name end
    return key or string.StripExtension(string.GetFileFromFilename(car:GetModel()))
end

function admin.car(ent)
    local car = Stadtwerke.Vehicle(ent)
    if not car then return "Schau dabei ein Fahrzeug an." end
    local cars, name = table.Copy(Stadtwerke.Lists.cars), carName(car)
    cars[string.lower(car:GetModel())] = name
    return saveList("cars", cars) and name .. " hinterlegt." or FAILED
end

function admin.nocar(_, model)
    local cars = table.Copy(Stadtwerke.Lists.cars)
    local name = cars[model]
    if not name then return "Das Fahrzeug ist nicht hinterlegt." end
    cars[model] = nil
    return saveList("cars", cars) and name .. " entfernt." or FAILED
end

function admin.job(_, command)
    local job
    for _, entry in pairs(RPExtraTeams) do
        if entry.command == command then job = entry end
    end
    if not job then return "Den Job gibt es nicht." end

    local jobs = table.Copy(Stadtwerke.Lists.jobs)
    jobs[command] = not jobs[command] or nil
    if not next(jobs) then return "Mindestens ein Job muss bleiben." end
    if not saveList("jobs", jobs) then return FAILED end

    for _, ply in ipairs(player.GetAll()) do
        if not Stadtwerke.IsWorker(ply) then
            clearBarriers(ply)
            ply:StripWeapon(WEAPON)
        elseif ply:Alive() and not ply:isArrested() then
            ply:Give(WEAPON)
        end
    end
    return job.name .. (jobs[command] and " gehört jetzt zu den Stadtwerken." or " gehört nicht mehr zu den Stadtwerken.")
end

net.Receive("stadtwerke_admin", function(length, ply)
    if length > 16384 or tooFast(ply) or not ply:IsSuperAdmin() then return end
    local callback = admin[net.ReadString()]
    if not callback then return end
    local text = callback(Entity(net.ReadUInt(13)), net.ReadString(), ply)
    net.Start("stadtwerke_admin")
    net.WriteString(text)
    net.Send(ply)
end)

hook.Add("PlayerSay", "Stadtwerke", function(ply, text)
    if string.lower(string.Trim(text)) == config.ChatCommand and ply:IsSuperAdmin() then
        ply:ConCommand("stadtwerke_admin")
        return ""
    end
end)
