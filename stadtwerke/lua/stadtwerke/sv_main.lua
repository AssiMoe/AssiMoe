local config = Stadtwerke.Config
local WEAPON = "weapon_stadtwerke"
local convertible = { prop_physics = true, prop_physics_multiplayer = true, prop_dynamic = true, prop_dynamic_override = true }

util.AddNetworkString("stadtwerke_trunk")
util.AddNetworkString("stadtwerke_action")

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

local function spawnObject(id, kind, model, pos, ang)
    local ent = ents.Create("stadtwerke_objekt")
    ent:SetModel(model)
    ent:SetPos(pos)
    ent:SetAngles(ang)
    ent:SetKind(kind)
    ent.RowID = id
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

net.Receive("stadtwerke_action", function(length, ply)
    if length > 512 or (ply.StadtwerkeNext or 0) > CurTime() then return end
    if not Stadtwerke.IsWorker(ply) or not ply:Alive() then return end
    ply.StadtwerkeNext = CurTime() + 0.1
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

local function command(name, callback)
    concommand.Add("stadtwerke_" .. name, function(ply, _, args)
        if not IsValid(ply) or not ply:IsSuperAdmin() then return end
        ply:ChatPrint("[Stadtwerke] " .. callback(ply:GetEyeTrace().Entity, args[1]))
    end)
end

local function isObject(ent)
    return IsValid(ent) and ent:GetClass() == "stadtwerke_objekt"
end

command("add", function(ent, kind)
    if not config.Types[kind or ""] then
        return "So geht es: stadtwerke_add " .. table.concat(table.GetKeys(config.Types), " | ")
    end
    if not IsValid(ent) or not convertible[ent:GetClass()] then return "Schau dabei ein Prop an." end

    local model, pos, ang = ent:GetModel(), ent:GetPos(), ent:GetAngles()
    local saved = query("INSERT INTO stadtwerke_objekte (map, kind, model, pos, ang, mapid) VALUES (%s, %s, %s, %s, %s, %d)",
        str(game.GetMap()), str(kind), str(model), str(tostring(pos)), str(tostring(ang)), ent:MapCreationID())
    if saved == false then return "Speichern fehlgeschlagen, siehe Serverkonsole." end

    ent:Remove()
    spawnObject(tonumber(query("SELECT last_insert_rowid() AS id")[1].id), kind, model, pos, ang)
    return config.Types[kind].name .. " gespeichert."
end)

command("remove", function(ent)
    if not isObject(ent) then return "Schau dabei ein Stadtwerke-Objekt an." end
    if query("DELETE FROM stadtwerke_objekte WHERE id = %d", ent.RowID) == false then
        return "Löschen fehlgeschlagen, siehe Serverkonsole."
    end
    ent:Remove()
    return "Objekt gelöscht."
end)

command("break", function(ent)
    if not isObject(ent) then return "Schau dabei ein Stadtwerke-Objekt an." end
    Stadtwerke.Break(ent)
    return "Störung ausgelöst."
end)
