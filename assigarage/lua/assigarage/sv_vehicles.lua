local AG = AssiGarage

AG.Active = AG.Active or {}

local LOCK_RANGE = 400 * 400
local SAVE_EVERY = 60
local READY_AFTER = 3

local HEALTH = {
    { "GetChassisHealth", "MaxChassisHealth", "SetChassisHealth" },
    { "GetHP", "GetMaxHP", "SetHP" },
    { "GetCurHealth", "GetMaxHealth", "SetCurHealth" },
    { "SV_GetHealth", "SV_GetMaxHealth", "SV_SetHealth" },
    { "VC_getHealth", "VC_getHealthMax", "VC_setHealth" }
}
local FUEL = {
    { "GetFuel", "GetMaxFuel", "SetFuel" },
    { "SV_GetFuel", "SV_GetMaxFuel", "SV_SetFuel" },
    { "VC_fuelGet", "VC_fuelGetMax", "VC_fuelSet" }
}

local serviceId = 0

function AG.Free()
    return DarkRP == nil
end

function AG.CanPay(ply, amount)
    return AG.Free() or amount <= 0 or (not ply.DarkRPUnInitialized and ply:canAfford(amount) == true)
end

function AG.Pay(ply, amount)
    if amount ~= 0 and not AG.Free() then ply:addMoney(amount) end
end

function AG.HasJob(ply, jobs)
    return #jobs == 0 or table.HasValue(jobs, team.GetName(ply:Team()))
end

function AG.Allowed(ply, entry)
    if not AG.HasJob(ply, entry.jobs) then return false end
    if #entry.ranks == 0 then return true end
    local group = ply:GetUserGroup()
    for _, rank in ipairs(entry.ranks) do
        if rank == group or (CAMI and CAMI.UsergroupInherits(group, rank)) then return true end
    end
    return false
end

function AG.Serves(place, entry)
    return not entry or #place.cats == 0 or table.HasValue(place.cats, entry.cat)
end

function AG.RepairCost(row)
    return math.ceil(row.paid * AG.Config.general.repair / 100 * (100 - row.health) / 100)
end

function AG.SellValue(row)
    return math.max(0, math.floor(row.paid * AG.Config.general.sell / 100) - AG.RepairCost(row))
end

function AG.Live(id)
    for ent, info in pairs(AG.Active) do
        if info.id == id and IsValid(ent) then return ent, info end
    end
end

function AG.CountLive(sid)
    local count = 0
    for ent, info in pairs(AG.Active) do
        if info.sid == sid and IsValid(ent) then count = count + 1 end
    end
    return count
end

function AG.Root(ent)
    for _ = 1, 5 do
        if not IsValid(ent) then return end
        if AG.Active[ent] then return ent, AG.Active[ent] end
        local base = (isfunction(ent.GetBaseEnt) and ent:GetBaseEnt()) or (isfunction(ent.GetBase) and ent:GetBase())
        ent = isentity(base) and IsValid(base) and base or ent:GetParent()
    end
end

function AG.GetOwner(ent)
    local _, info = AG.Root(ent)
    local owner = info and player.GetBySteamID64(info.sid)
    if owner and IsValid(owner) then return owner end
end

function AG.GetVehicles(ply)
    local found, sid = {}, ply:SteamID64()
    for ent, info in pairs(AG.Active) do
        if info.sid == sid and IsValid(ent) then found[#found + 1] = ent end
    end
    return found
end

function AG.HasKey(ply, info)
    local sid = ply:SteamID64()
    if info.sid == sid or info.keys[sid] then return true end
    local entry = info.service and AG.Config.vehicles[info.key]
    return entry ~= nil and entry ~= false and AG.Allowed(ply, entry)
end

function AG.Occupied(ent)
    for _, ply in ipairs(player.GetAll()) do
        if ply:InVehicle() and AG.Root(ply:GetVehicle()) == ent then return true end
    end
    return false
end

local function gauge(ent, apis, full)
    for _, api in ipairs(apis) do
        local get, max, set = ent[api[1]], ent[api[2]], ent[api[3]]
        if isfunction(get) and isfunction(set) then
            local fine, now, limit = pcall(function()
                return get(ent), isfunction(max) and max(ent) or max
            end)
            if limit == nil then limit = full end
            if fine and isnumber(now) and isnumber(limit) and limit > 0 then
                return now / limit, function(share) ProtectedCall(function() set(ent, share * limit) end) end
            end
        end
    end
end

local function fuelGauge(ent)
    local tank = isfunction(ent.GetFuelTank) and ent:GetFuelTank()
    if isentity(tank) and IsValid(tank) then return gauge(tank, FUEL, 1) end
    return gauge(ent, FUEL)
end

local function percent(share, old)
    if not share then return old end
    if share <= 0 then return 0 end
    return math.Clamp(math.ceil(share * 100), 1, 100)
end

local function exploded(ent)
    return ent.hasExploded == true or ent.ExplodedAlready == true or ent.destroyed == true or ent.Destroyed == true
end

function AG.Read(ent, info)
    if exploded(ent) then info.health = 0 end
    if not info.ready or info.destroyed then return end
    if info.health > 0 then info.health = percent((gauge(ent, HEALTH)), info.health) end
    info.fuel = percent((fuelGauge(ent)), info.fuel)
    info.color = AG.ToInt(ent:GetColor())
    info.skin = ent:GetSkin()
end

function AG.Save(info)
    if info.id < 0 then return end
    local keep = AG.Config.general.state
    local data = {
        health = (keep or info.health == 0) and info.health or 100,
        fuel = keep and info.fuel or 100,
        color = info.color,
        skin = info.skin
    }
    local stamp = table.concat({ data.health, data.fuel, data.color, data.skin }, ";")
    if stamp ~= info.stamp and AG.Update(info.id, data) then info.stamp = stamp end
end

local function owner(info)
    local ply = player.GetBySteamID64(info.sid)
    if ply and IsValid(ply) then return ply end
end

local function destroyed(ent, info)
    info.destroyed = true
    local ply = owner(info)
    if ply then AG.Notify(ply, "msg_destroyed", 1, info.name) end
    hook.Run("AssiGarage_VehicleDestroyed", ent, ply, info.id)
end

local function retire(ent, info)
    AG.Active[ent] = nil
    AG.Read(ent, info)
    if info.health == 0 and not info.destroyed then destroyed(ent, info) end
    AG.Save(info)
end

function AG.Despawn(ent)
    local info = AG.Active[ent]
    if not info then return end
    retire(ent, info)
    hook.Run("AssiGarage_VehicleStored", ent, owner(info), info.id)
    ent:Remove()
end

hook.Add("EntityRemoved", "AssiGarage", function(ent)
    local info = AG.Active[ent]
    if info then retire(ent, info) end
end)

hook.Add("ShutDown", "AssiGarage", function()
    for ent, info in pairs(AG.Active) do
        if IsValid(ent) then AG.Read(ent, info) end
        AG.Save(info)
    end
end)

local function restore(ent, info)
    if info.color >= 0 then ent:SetColor(AG.ToColor(info.color, ent:GetColor().a)) end
    if info.skin >= 0 and info.skin < ent:SkinCount() then ent:SetSkin(info.skin) end
    if not AG.Config.general.state then return end
    local _, setHealth = gauge(ent, HEALTH)
    local _, setFuel = fuelGauge(ent)
    if setHealth and info.health < 100 then setHealth(info.health / 100) end
    if setFuel and info.fuel < 100 then setFuel(info.fuel / 100) end
end

local function reload(ent)
    local info = AG.Active[ent]
    if info and not info.ready then restore(ent, info) end
end
hook.Add("SV_VehicleLoaded", "AssiGarage", reload)
hook.Add("VC_postVehicleInit", "AssiGarage", reload)

local function waiting(ent)
    if isfunction(ent.GetlvsReady) then return not ent:GetlvsReady() end
    return isfunction(ent.IsInitialized) and not ent:IsInitialized()
end

local function prepare(ent, info, ply, tries)
    if not IsValid(ent) or AG.Active[ent] ~= info then return end
    if waiting(ent) and tries > 0 then
        return timer.Simple(0.1, function() prepare(ent, info, ply, tries - 1) end)
    end
    restore(ent, info)
    if AssiCustoms and AssiCustoms.VehicleSpawned and IsValid(ply) then
        AssiCustoms.VehicleSpawned(ply, ent, AG.TuningId(info))
    end
    timer.Simple(READY_AFTER, function() info.ready = true end)
    hook.Run("AssiGarage_VehicleSpawned", ent, ply, info.id)
end

function AG.TuningId(info)
    return info.service and "garage:dienst:" .. info.key or "garage:" .. info.id
end

hook.Add("AssiCustoms_GetOwner", "AssiGarage", function(ent)
    return AG.Active[ent] and AG.GetOwner(ent) or nil
end)

hook.Add("AssiCustoms_GetVehicleId", "AssiGarage", function(ent)
    local info = AG.Active[ent]
    if info then return AG.TuningId(info) end
end)

local builders = {}

function builders.source(src, pos, yaw)
    local entry = list.GetForEdit("Vehicles")[src.class]
    local ent = ents.Create(entry.Class)
    if not IsValid(ent) then return end

    ent:SetModel(entry.Model)
    for key, value in pairs(entry.KeyValues or {}) do ent:SetKeyValue(key, value) end
    ent:SetPos(pos + Vector(0, 0, 8 + (tonumber(entry.Offset) or 0)))
    ent:SetAngles(Angle(0, yaw - 90, 0))
    ent.VehicleName = src.class
    ent.VehicleTable = entry
    ent:Spawn()
    ent:Activate()
    if ent.SetVehicleClass then ent:SetVehicleClass(src.class) end
    ent.ClassOverride = entry.Class
    if entry.Health then
        ent:SetHealth(entry.Health)
        ent:SetMaxHealth(entry.Health)
    end
    if entry.Members then table.Merge(ent, entry.Members) end
    return ent
end

function builders.simfphys(src, pos, yaw, ply)
    local entry = list.GetForEdit("simfphys_vehicles")[src.class]
    if not simfphys or not file.Exists(entry.Model, "GAME") then return end
    local turn = tonumber(entry.SpawnAngleOffset) or 0
    local ent = simfphys.SpawnVehicleSimple(src.class, pos + Vector(0, 0, 25) + (entry.SpawnOffset or Vector(0, 0, 0)), Angle(0, yaw - 90 + turn, 0))
    if IsValid(ent) then ent.EntityOwner = ply end
    return ent
end

function builders.ent(src, pos, yaw, ply)
    local spawn = scripted_ents.GetMember(src.class, "SpawnFunction")
    if src.family ~= "glide" and src.family ~= "lvs" and isfunction(spawn) then
        local up = Vector(0, 0, 1)
        local trace = { Hit = true, HitWorld = true, HitPos = pos, HitNormal = up, StartPos = pos + up * 100, Entity = game.GetWorld(), Fraction = 1 }
        local before = ClassName
        ClassName = src.class
        local fine, ent = pcall(spawn, scripted_ents.GetStored(src.class).t, ply, trace, src.class)
        ClassName = before
        if not fine then return ErrorNoHalt("[AssiGarage] " .. src.class .. ": " .. tostring(ent) .. "\n") end
        if IsValid(ent) and not constraint.HasConstraints(ent) then ent:SetAngles(Angle(0, yaw, 0)) end
        return ent
    end

    local ent = ents.Create(src.class)
    if not IsValid(ent) then return end
    if ent.StoreCPPI then ent:StoreCPPI(ply) end
    ent:SetCreator(ply)
    local lift = isvector(ent.SpawnPositionOffset) and ent.SpawnPositionOffset.z or tonumber(ent.SpawnNormalOffset) or 10
    ent:SetPos(pos + Vector(0, 0, lift))
    ent:SetAngles(Angle(0, yaw + (tonumber(ent.SpawnAngleOffset) or 0), 0))
    ent:Spawn()
    ent:Activate()
    return ent
end

local function blocked(slot)
    for _, ent in ipairs(ents.FindInSphere(Vector(slot.x, slot.y, slot.z + 40), 90)) do
        if ent:IsPlayer() then
            if ent:Alive() then return true end
        elseif ent:GetMoveType() == MOVETYPE_VPHYSICS and ent:BoundingRadius() > 30 then
            return true
        end
    end
    return false
end

function AG.FreeSlot(place)
    for _, slot in ipairs(place.slots) do
        if not blocked(slot) then return slot end
    end
end

function AG.Spawn(ply, place, key, row)
    local general = AG.Config.general
    local src = AG.Resolve(key)
    if not src then return nil, "err_missing" end
    if AG.CountLive(ply:SteamID64()) >= general.out then return nil, "err_out" end
    if #place.slots == 0 then return nil, "err_noslots" end
    local slot = AG.FreeSlot(place)
    if not slot then return nil, "err_blocked" end

    if hook.Run("AssiGarage_CanSpawn", ply, key, row and row.id) == false then return nil, "err_denied" end

    local ent = builders[src.kind](src, Vector(slot.x, slot.y, slot.z), slot.yaw, ply)
    if not IsValid(ent) then return nil, "err_spawn" end

    local entry = AG.Config.vehicles[key]
    if not row then serviceId = serviceId - 1 end
    local info = {
        id = row and row.id or serviceId,
        sid = ply:SteamID64(),
        key = key,
        name = row and row.name ~= "" and row.name or entry and entry.name or src.name,
        service = row == nil,
        jobs = table.Copy(place.jobs),
        health = row and row.health or 100,
        fuel = row and row.fuel or 100,
        color = row and row.color or -1,
        skin = row and row.skin or -1,
        keys = {}
    }
    for _, holder in ipairs(row and AG.Keys(row.id) or {}) do info.keys[holder.sid] = true end
    AG.Active[ent] = info

    ent.DoNotDuplicate = true
    ent:SetCreator(ply)
    if ent.CPPISetOwner then ent:CPPISetOwner(ply) end
    if ent.setKeysNonOwnable and ent:IsVehicle() then ent:setKeysNonOwnable(true) end
    ent:SetNWString("AssiGarageSid", info.sid)
    ent:SetNWString("AssiGarageOwner", ply:Nick())
    AG.SetLocked(ent, general.lock)

    if entry and entry.model == "" then
        entry.model = ent:GetModel() or ""
        AG.SaveConfig()
    end

    prepare(ent, info, ply, 50)
    return ent
end

function AG.SetLocked(ent, locked)
    local info = AG.Active[ent]
    if not info or info.locked == locked then return end
    info.locked = locked
    ent:SetNWBool("AssiGarageLocked", locked)
    if ent.keysLock and ent:isKeysOwnable() then
        if locked then ent:keysLock() else ent:keysUnLock() end
    end
end

function AG.ToggleLock(ply, id)
    local pos, best, nearest = ply:GetPos(), LOCK_RANGE, nil
    for ent, info in pairs(AG.Active) do
        if IsValid(ent) and (not id or info.id == id) and AG.HasKey(ply, info) then
            local distance = pos:DistToSqr(ent:NearestPoint(pos))
            if distance <= best then best, nearest = distance, ent end
        end
    end
    if not nearest then return false end
    local locked = not AG.Active[nearest].locked
    AG.SetLocked(nearest, locked)
    nearest:EmitSound(locked and "doors/latchlocked2.wav" or "doors/latchunlocked1.wav")
    AG.Notify(ply, locked and "msg_locked" or "msg_unlocked", 0, AG.Active[nearest].name)
    return true
end

local function shut(ply, ent)
    local root, info = AG.Root(ent)
    if not root or not info.locked then return false end
    local left = ply.AssiGarageLeft
    return not (left and left.ent == root and CurTime() - left.time < 1)
end

hook.Add("PlayerLeaveVehicle", "AssiGarage", function(ply, seat)
    local root = AG.Root(seat)
    if root then ply.AssiGarageLeft = { ent = root, time = CurTime() } end
end)

hook.Add("CanPlayerEnterVehicle", "AssiGarage", function(ply, seat)
    if shut(ply, seat) then return false end
end)

hook.Add("PlayerUse", "AssiGarage", function(ply, ent)
    if ply:InVehicle() or not shut(ply, ent) then return end
    if (ply.AssiGarageKnock or 0) < CurTime() then
        ply.AssiGarageKnock = CurTime() + 1
        ent:EmitSound("doors/default_locked.wav")
    end
    return false
end)

local function keyRule(ply, ent)
    local info = AG.Active[ent]
    if info then return AG.HasKey(ply, info) end
end
hook.Add("canKeysLock", "AssiGarage", keyRule)
hook.Add("canKeysUnlock", "AssiGarage", keyRule)

local function keyResult(locked)
    return function(ent)
        local info = AG.Active[ent]
        if not info then return end
        info.locked = locked
        ent:SetNWBool("AssiGarageLocked", locked)
    end
end
hook.Add("onKeysLocked", "AssiGarage", keyResult(true))
hook.Add("onKeysUnlocked", "AssiGarage", keyResult(false))

hook.Add("onLockpickCompleted", "AssiGarage", function(_, success, ent)
    local root = success and AG.Root(ent)
    if root then AG.SetLocked(root, false) end
end)

local function noTrade(_, ent)
    if AG.Active[ent] then return false end
end
hook.Add("playerBuyVehicle", "AssiGarage", noTrade)
hook.Add("playerSellVehicle", "AssiGarage", noTrade)

local nextSave = 0

local function watch(ent, info, now)
    AG.Read(ent, info)
    if info.health == 0 and not info.destroyed then
        destroyed(ent, info)
        AG.Save(info)
    end

    local ply = owner(info)
    if ply and info.gone then
        info.gone = nil
        if ent.CPPISetOwner then ent:CPPISetOwner(ply) end
    elseif not ply then
        info.gone = info.gone or now
    end

    local entry = AG.Config.vehicles[info.key]
    local fired = info.service and ply and not (entry and entry.service and AG.Allowed(ply, entry) and AG.HasJob(ply, info.jobs))
    if fired then AG.Notify(ply, "msg_service_gone", 1, info.name) end
    if fired or (info.gone and now - info.gone >= AG.Config.general.leave * 60) then AG.Despawn(ent) end
end

timer.Create("AssiGarage_Watch", 1, 0, function()
    local now = CurTime()
    for _, ent in ipairs(table.GetKeys(AG.Active)) do
        local info = AG.Active[ent]
        if not IsValid(ent) then
            AG.Active[ent] = nil
        elseif info then
            watch(ent, info, now)
        end
    end

    if now < nextSave then return end
    nextSave = now + SAVE_EVERY
    sql.Begin()
    for _, info in pairs(AG.Active) do AG.Save(info) end
    sql.Commit()
end)

function AG.SpawnNPCs()
    for _, npc in ipairs(ents.FindByClass("assigarage_npc")) do npc:Remove() end
    for _, place in ipairs(AG.Places()) do
        local npc = ents.Create("assigarage_npc")
        if IsValid(npc) then
            npc:SetModel(place.model)
            npc:SetPos(Vector(place.x, place.y, place.z))
            npc:SetAngles(Angle(0, place.yaw, 0))
            npc:Spawn()
            npc.PlaceId = place.id
            npc:SetNWString("AssiGarageName", place.name)
            npc:SetNWString("AssiGarageKind", place.kind)
        end
    end
end

hook.Add("InitPostEntity", "AssiGarage", AG.SpawnNPCs)
hook.Add("PostCleanupMap", "AssiGarage", AG.SpawnNPCs)
