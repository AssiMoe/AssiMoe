local AG = AssiGarage

local DEFAULTS = {
    sellPercent = 60, repairPercent = 20, towFee = 250, limit = 10, rankLimits = "", maxOut = 1,
    parkRadius = 600, spawnRadius = 1500, keepHealth = 1, keepFuel = 1, lockOnSpawn = 0, removeOnJobChange = 1,
    vehicles = {}
}
AG.Defaults = DEFAULTS
AG.Out = {}

local function readJson(name)
    return util.JSONToTable(file.Read("assigarage/" .. name, "DATA") or "") or {}
end

local function writeJson(name, data)
    file.CreateDir("assigarage")
    file.Write("assigarage/" .. name, util.TableToJSON(data, true))
end

function AG.SaveConfig()
    writeJson("config.json", AG.Config)
end

AG.Config = table.Merge(table.Copy(DEFAULTS), readJson("config.json"))

local function query(text, ...)
    local args, i = { ... }, 0
    local result = sql.Query((string.gsub(text, "%?", function()
        i = i + 1
        local value = args[i]
        if type(value) == "number" then return string.format("%.0f", value) end
        return sql.SQLStr(tostring(value))
    end)))
    if result == false then ErrorNoHalt("[AssiGarage] " .. tostring(sql.LastError()) .. "\n") end
    return result
end
AG.Query = query

query("CREATE TABLE IF NOT EXISTS assigarage_cars (id INTEGER PRIMARY KEY AUTOINCREMENT, owner TEXT, veh TEXT, name TEXT, fav INTEGER DEFAULT 0, destroyed INTEGER DEFAULT 0, paid INTEGER DEFAULT 0, state TEXT DEFAULT '{}', keys TEXT DEFAULT '{}')")

function AG.Notify(ply, key, bad)
    AG.Send(ply, "msg", { key = key, bad = bad and true or false })
end

local function canPay(ply, amount)
    return not DarkRP or amount <= 0 or ply:canAfford(amount)
end

local function pay(ply, amount)
    if DarkRP and amount ~= 0 then ply:addMoney(amount) end
end

local function words(value)
    local set, any = {}, false
    for word in string.gmatch(tostring(value or ""), "[^,]+") do
        word = string.lower(string.Trim(word))
        if word ~= "" then set[word], any = true, true end
    end
    return any and set
end

function AG.Allowed(ply, v)
    local jobs, ranks = words(v.jobs), words(v.ranks)
    if jobs and not jobs[string.lower(team.GetName(ply:Team()))] then return false end
    if ranks and not ranks[string.lower(ply:GetUserGroup())] then return false end
    return true
end

function AG.Limit(ply)
    local group = string.lower(ply:GetUserGroup())
    for rank, amount in string.gmatch(AG.Config.rankLimits, "([^,=]+)=(%d+)") do
        if string.lower(string.Trim(rank)) == group then return tonumber(amount) end
    end
    return AG.Config.limit
end

function AG.Car(ply, id)
    local v = isstring(id) and string.match(id, "^d:(.+)$")
    if v then
        local entry = AG.Config.vehicles[v]
        if entry and entry.duty and AG.Allowed(ply, entry) then
            return { id = id, veh = v, name = entry.name, duty = true, destroyed = "0", state = "{}", keys = "{}" }
        end
        return
    end
    if not isnumber(id) then return end
    local rows = query("SELECT * FROM assigarage_cars WHERE id = ? AND owner = ?", id, ply:SteamID64())
    if not rows then return end
    rows[1].id = tonumber(rows[1].id)
    return rows[1]
end

function AG.Buy(ply, key)
    local v = AG.Config.vehicles[key]
    if not v or v.duty or not AG.Allowed(ply, v) then return AG.Notify(ply, "err_access", true) end
    local count = query("SELECT COUNT(*) AS n FROM assigarage_cars WHERE owner = ?", ply:SteamID64())
    if not count or tonumber(count[1].n) >= AG.Limit(ply) then return AG.Notify(ply, "err_limit", true) end
    if not canPay(ply, v.price) then return AG.Notify(ply, "err_money", true) end
    if query("INSERT INTO assigarage_cars (owner, veh, name, paid) VALUES (?, ?, ?, ?)", ply:SteamID64(), key, v.name, DarkRP and v.price or 0) == false then return end
    pay(ply, -v.price)
    AG.Notify(ply, "msg_bought")
    hook.Run("AssiGarage_Bought", ply, key, v.price)
end

local function ratio(ent, get, max)
    local top = isfunction(ent[max]) and ent[max](ent) or ent[max]
    if isfunction(ent[get]) and isnumber(top) and top > 0 then return math.Clamp(ent[get](ent) / top, 0, 1) end
end

local health = {
    { "GetHP", "SetHP", "GetMaxHP" },
    { "GetChassisHealth", "SetChassisHealth", "MaxChassisHealth" },
    { "GetCurHealth", "SetCurHealth", "GetMaxHealth" },
    { "VC_getHealth", "VC_setHealth", "VC_getHealthMax" },
    { "SV_GetHealth", "SV_SetHealth", "SV_GetMaxHealth" }
}

local function healthApi(ent)
    for _, api in ipairs(health) do
        if isfunction(ent[api[1]]) and isfunction(ent[api[2]]) and ent[api[3]] then return api end
    end
end

local function fuelTarget(ent)
    local tank = isfunction(ent.GetFuelTank) and ent:GetFuelTank()
    if tank and IsValid(tank) then return tank, "GetFuel", "SetFuel" end
    for _, api in ipairs({ { "GetFuel", "SetFuel" }, { "VC_fuelGet", "VC_fuelSet" }, { "SV_GetFuel", "SV_SetFuel" } }) do
        if isfunction(ent[api[1]]) and isfunction(ent[api[2]]) then return ent, api[1], api[2] end
    end
end

function AG.Capture(ent)
    local color = ent:GetColor()
    local state = { color = { color.r, color.g, color.b }, skin = ent:GetSkin(), groups = {} }
    for _, group in ipairs(ent:GetBodyGroups() or {}) do
        state.groups[#state.groups + 1] = { group.id, ent:GetBodygroup(group.id) }
    end
    local api = healthApi(ent)
    if api then state.health = ratio(ent, api[1], api[3]) end
    local target, get = fuelTarget(ent)
    if target then state.fuel = target[get](target) end
    return state
end

function AG.Restore(ent, state)
    if state.color then ent:SetColor(Color(state.color[1], state.color[2], state.color[3])) end
    if state.skin then ent:SetSkin(state.skin) end
    for _, group in ipairs(state.groups or {}) do ent:SetBodygroup(group[1], group[2]) end
    local api = healthApi(ent)
    if api and state.health and AG.Config.keepHealth == 1 then
        local max = isfunction(ent[api[3]]) and ent[api[3]](ent) or ent[api[3]]
        ent[api[2]](ent, math.max(1, max * state.health))
    end
    local target, _, set = fuelTarget(ent)
    if target and state.fuel and AG.Config.keepFuel == 1 then target[set](target, state.fuel) end
end

function AG.Create(ply, key, pos, ang)
    local kind, name = string.match(key, "^(%a+):(.+)$")
    local ent

    if kind == "veh" then
        local data = list.Get("Vehicles")[name]
        if not data then return end
        ent = ents.Create(data.Class)
        if not IsValid(ent) then return end
        ent:SetModel(data.Model)
        for k, value in pairs(data.KeyValues or {}) do ent:SetKeyValue(k, value) end
        ent.VehicleName, ent.VehicleTable = name, data
        ent:SetPos(pos)
        ent:SetAngles(ang)
        ent:Spawn()
        ent:Activate()
        if data.Members then table.Merge(ent, data.Members) end
    elseif kind == "sim" then
        if not simfphys or not list.Get("simfphys_vehicles")[name] then return end
        ent = simfphys.SpawnVehicleSimple(name, pos + Vector(0, 0, 20), ang)
    elseif kind == "ent" then
        local stored = scripted_ents.Get(name)
        ent = ents.Create(name)
        if not IsValid(ent) then return end
        local offset = stored and (stored.SpawnPositionOffset or Vector(0, 0, stored.SpawnNormalOffset or 20)) or Vector(0, 0, 20)
        ent:SetPos(pos + offset)
        ent:SetAngles(ang)
        ent:SetCreator(ply)
        ent:Spawn()
        ent:Activate()
    end

    if not IsValid(ent) then return end
    ent:SetCreator(ply)
    ent.AssiOwner = ply
    if ent.CPPISetOwner then ent:CPPISetOwner(ply) end
    if ent.keysOwn then ent:keysOwn(ply) end
    if kind == "veh" then gamemode.Call("PlayerSpawnedVehicle", ply, ent) end
    return ent
end

function AG.FreeSpot(origin)
    local spots, radius = {}, AG.Config.spawnRadius
    for _, spot in ipairs(AG.Map.spots) do
        local pos = Vector(spot.x, spot.y, spot.z)
        local distance = pos:DistToSqr(origin)
        if distance <= radius * radius then spots[#spots + 1] = { pos = pos, yaw = spot.yaw, distance = distance } end
    end
    table.sort(spots, function(a, b) return a.distance < b.distance end)
    for _, spot in ipairs(spots) do
        local trace = util.TraceHull({
            start = spot.pos + Vector(0, 0, 40), endpos = spot.pos + Vector(0, 0, 41),
            mins = Vector(-70, -70, -20), maxs = Vector(70, 70, 40), mask = MASK_SOLID
        })
        if not trace.Hit then return spot.pos, Angle(0, spot.yaw, 0) end
    end
end

function AG.OutOf(ply)
    AG.Out[ply] = AG.Out[ply] or {}
    for id, ent in pairs(AG.Out[ply]) do
        if not IsValid(ent) then AG.Out[ply][id] = nil end
    end
    return AG.Out[ply]
end

function AG.SetLocked(ent, locked)
    ent.AG_Locked = locked
    if ent.LVS or isfunction(ent.Lock) and isfunction(ent.UnLock) then
        if locked then ent:Lock() else ent:UnLock() end
    elseif ent.IsGlideVehicle and isfunction(ent.SetLocked) then
        ent:SetLocked(locked)
    elseif ent:IsVehicle() then
        ent:Fire(locked and "lock" or "unlock")
    end
end

function AG.Spawn(ply, id, origin)
    local car = AG.Car(ply, id)
    if not car then return AG.Notify(ply, "err_access", true) end
    local v = AG.Config.vehicles[car.veh]
    if v and not AG.Allowed(ply, v) then return AG.Notify(ply, "err_access", true) end
    if car.destroyed == "1" then return AG.Notify(ply, "err_destroyed", true) end
    local out = AG.OutOf(ply)
    if out[car.id] or table.Count(out) >= AG.Config.maxOut then return AG.Notify(ply, "err_out", true) end
    local pos, ang = AG.FreeSpot(origin)
    if not pos then return AG.Notify(ply, "err_space", true) end

    local ent = AG.Create(ply, car.veh, pos, ang)
    if not ent then return AG.Notify(ply, "err_spawn", true) end
    ent.AG_Id, ent.AG_Key, ent.AG_Friends = car.id, car.veh, util.JSONToTable(car.keys) or {}
    ent:SetNWString("AssiGarageName", car.name)
    out[car.id] = ent

    ent:CallOnRemove("AssiGarage", function()
        if IsValid(ply) and AG.Out[ply] then AG.Out[ply][car.id] = nil end
        if ent.AG_Stored or car.duty then return end
        local state = AG.Capture(ent)
        if state.health and state.health <= 0 and AG.Config.keepHealth == 1 then
            query("UPDATE assigarage_cars SET destroyed = 1 WHERE id = ?", car.id)
            hook.Run("AssiGarage_VehicleDestroyed", ply, ent, car.id, ent:GetPos())
        end
    end)

    timer.Simple(0.3, function()
        if not IsValid(ent) then return end
        AG.Restore(ent, util.JSONToTable(car.state) or {})
        if AG.Config.lockOnSpawn == 1 then AG.SetLocked(ent, true) end
        if AssiCustoms and IsValid(ply) then AssiCustoms.VehicleSpawned(ply, ent, "garage:" .. car.id) end
        if IsValid(ply) then hook.Run("AssiGarage_Spawned", ply, ent, car.id) end
    end)
    AG.Notify(ply, "msg_spawned")
    return ent
end

function AG.Store(ply, id)
    local ent = AG.OutOf(ply)[id]
    if not ent then return false end
    local car = AG.Car(ply, id)
    if car and not car.duty then
        local state = AG.Capture(ent)
        local dead = state.health and state.health <= 0 and AG.Config.keepHealth == 1
        query("UPDATE assigarage_cars SET state = ?, destroyed = ? WHERE id = ?", util.TableToJSON(state), dead and 1 or 0, id)
    end
    ent.AG_Stored = true
    AG.Out[ply][id] = nil
    hook.Run("AssiGarage_Stored", ply, ent, id)
    ent:Remove()
    return true
end

function AG.Tow(ply, id)
    if not AG.OutOf(ply)[id] then return end
    if not canPay(ply, AG.Config.towFee) then return AG.Notify(ply, "err_money", true) end
    pay(ply, -AG.Config.towFee)
    AG.Store(ply, id)
    AG.Notify(ply, "msg_parked")
end

local function price(car)
    local v = AG.Config.vehicles[car.veh]
    return v and v.price or 0
end

function AG.Repair(ply, id)
    local car = AG.Car(ply, id)
    if not car or car.duty or car.destroyed ~= "1" then return end
    local fee = math.floor(price(car) * AG.Config.repairPercent / 100)
    if not canPay(ply, fee) then return AG.Notify(ply, "err_money", true) end
    local state = util.JSONToTable(car.state) or {}
    state.health = 1
    if query("UPDATE assigarage_cars SET destroyed = 0, state = ? WHERE id = ?", util.TableToJSON(state), id) == false then return end
    pay(ply, -fee)
    AG.Notify(ply, "msg_done")
end

function AG.Sell(ply, id)
    local car = AG.Car(ply, id)
    if not car or car.duty then return end
    if AG.OutOf(ply)[id] then AG.Store(ply, id) car = AG.Car(ply, id) end
    local value = math.floor((tonumber(car.paid) or 0) * AG.Config.sellPercent / 100)
    if car.destroyed == "1" then value = math.floor(value * (100 - AG.Config.repairPercent) / 100) end
    if query("DELETE FROM assigarage_cars WHERE id = ?", id) == false then return end
    pay(ply, value)
    AG.Notify(ply, "msg_sold")
    hook.Run("AssiGarage_Sold", ply, car.veh, value)
end

function AG.Transfer(ply, id, target)
    local car = AG.Car(ply, id)
    if not car or car.duty or not IsValid(target) or target == ply or AG.OutOf(ply)[id] then return AG.Notify(ply, "err_input", true) end
    local count = query("SELECT COUNT(*) AS n FROM assigarage_cars WHERE owner = ?", target:SteamID64())
    if not count or tonumber(count[1].n) >= AG.Limit(target) then return AG.Notify(ply, "err_limit", true) end
    local v = AG.Config.vehicles[car.veh]
    if v and not AG.Allowed(target, v) then return AG.Notify(ply, "err_access", true) end
    query("UPDATE assigarage_cars SET owner = ?, keys = '{}', fav = 0 WHERE id = ?", target:SteamID64(), id)
    AG.Notify(ply, "msg_done")
    AG.Notify(target, "msg_done")
end

function AG.Share(ply, id, target, give)
    local car = AG.Car(ply, id)
    if not car or car.duty or not IsValid(target) then return end
    local friends = util.JSONToTable(car.keys) or {}
    friends["s" .. target:SteamID64()] = give and true or nil
    query("UPDATE assigarage_cars SET keys = ? WHERE id = ?", util.TableToJSON(friends), id)
    local ent = AG.OutOf(ply)[id]
    if ent then ent.AG_Friends = friends end
    AG.Notify(ply, "msg_done")
end

function AG.Root(ent)
    while IsValid(ent) and not ent.AG_Key and IsValid(ent:GetParent()) do
        ent = ent:GetParent()
    end
    if IsValid(ent) and ent.AG_Key then return ent end
end

function AG.HasKey(ply, ent)
    return ent.AssiOwner == ply or (ent.AG_Friends or {})["s" .. ply:SteamID64()] == true
end

function AG.ToggleLock(ply)
    local ent = AG.Root(ply:InVehicle() and ply:GetVehicle() or ply:GetEyeTrace().Entity)
    if not ent or not AG.HasKey(ply, ent) or ply:GetPos():DistToSqr(ent:GetPos()) > 90000 then return end
    AG.SetLocked(ent, not ent.AG_Locked)
    ent:EmitSound("doors/door_latch3.wav")
    AG.Notify(ply, ent.AG_Locked and "msg_locked" or "msg_unlocked")
end

function AG.GetVehicles(ply)
    local found = {}
    for id, ent in pairs(AG.OutOf(ply)) do
        found[#found + 1] = { id = id, ent = ent, pos = ent:GetPos(), name = ent:GetNWString("AssiGarageName") }
    end
    return found
end

local function storeAll(ply, filter)
    for id, ent in pairs(AG.OutOf(ply)) do
        if not filter or filter(ent) then AG.Store(ply, id) end
    end
end

hook.Add("CanPlayerEnterVehicle", "AssiGarage", function(ply, seat)
    local ent = AG.Root(seat)
    if ent and ent.AG_Locked and not AG.HasKey(ply, ent) then return false end
end)

hook.Add("PlayerDisconnected", "AssiGarage", function(ply)
    storeAll(ply)
    AG.Out[ply] = nil
end)

hook.Add("ShutDown", "AssiGarage", function()
    for ply in pairs(AG.Out) do
        if IsValid(ply) then storeAll(ply) end
    end
end)

hook.Add("OnPlayerChangedTeam", "AssiGarage", function(ply)
    timer.Simple(0, function()
        if not IsValid(ply) or AG.Config.removeOnJobChange ~= 1 then return end
        storeAll(ply, function(ent)
            local v = AG.Config.vehicles[ent.AG_Key]
            return v and not AG.Allowed(ply, v)
        end)
    end)
end)

hook.Add("AssiCustoms_GetOwner", "AssiGarage", function(ent)
    if ent.AG_Id and IsValid(ent.AssiOwner) then return ent.AssiOwner end
end)

hook.Add("AssiCustoms_GetVehicleId", "AssiGarage", function(ent)
    if ent.AG_Id then return "garage:" .. ent.AG_Id end
end)

local function mapFile()
    return "map_" .. game.GetMap() .. ".json"
end

AG.Map = table.Merge({ npcs = {}, spots = {} }, readJson(mapFile()))

function AG.SpawnNpcs()
    for _, ent in ipairs(ents.FindByClass("assigarage_npc")) do ent:Remove() end
    for _, data in ipairs(AG.Map.npcs) do
        local npc = ents.Create("assigarage_npc")
        npc:SetPos(Vector(data.x, data.y, data.z))
        npc:SetAngles(Angle(0, data.yaw, 0))
        npc.AG_Model = data.model
        npc:Spawn()
        npc:SetKind(data.kind)
        npc:SetCategory(data.cat or "")
    end
end

function AG.AddPoint(list, pos, yaw, extra)
    local data = extra or {}
    data.x, data.y, data.z, data.yaw = math.Round(pos.x), math.Round(pos.y), math.Round(pos.z), math.Round(yaw)
    table.insert(AG.Map[list], data)
    writeJson(mapFile(), AG.Map)
    if list == "npcs" then AG.SpawnNpcs() end
end

function AG.RemovePoint(pos)
    local best, from, index = 100 * 100
    for _, name in ipairs({ "npcs", "spots" }) do
        for i, data in ipairs(AG.Map[name]) do
            local distance = Vector(data.x, data.y, data.z):DistToSqr(pos)
            if distance < best then best, from, index = distance, name, i end
        end
    end
    if not from then return false end
    table.remove(AG.Map[from], index)
    writeJson(mapFile(), AG.Map)
    if from == "npcs" then AG.SpawnNpcs() end
    return true
end

hook.Add("InitPostEntity", "AssiGarage", AG.SpawnNpcs)
hook.Add("PostCleanupMap", "AssiGarage", AG.SpawnNpcs)
