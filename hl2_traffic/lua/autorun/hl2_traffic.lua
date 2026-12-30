AddCSLuaFile()

local MAX_NODES = 2000
local MAX_LINKS = 7
local SPAWN_MIN = 1000
local SPAWN_MAX = 6000
local DESPAWN = 8000
local RECORD_STEP = 250
local STUCK_TIME = 10
local KMH = 10.94

HL2Traffic = HL2Traffic or {}
local T = HL2Traffic
T.Nodes = T.Nodes or {}

if CLIENT then
    local nodes = T.Nodes
    local lineColor = Color(0, 200, 90)
    local nodeColor = Color(255, 255, 255)
    local lastColor = Color(255, 140, 0)
    local lift = Vector(0, 0, 10)

    net.Receive("hl2_traffic", function()
        for _ = 1, net.ReadUInt(12) do
            local id = net.ReadUInt(12)
            local node

            if net.ReadBool() then
                node = { pos = net.ReadVector(), next = {} }
                for i = 1, net.ReadUInt(3) do
                    node.next[i] = net.ReadUInt(12)
                end
            end

            nodes[id] = node
        end
    end)

    hook.Add("InitPostEntity", "hl2_traffic", function()
        net.Start("hl2_traffic")
        net.SendToServer()
    end)

    hook.Add("PostDrawTranslucentRenderables", "hl2_traffic", function(depth, skybox)
        if depth or skybox then return end

        local ply = LocalPlayer()
        local wep = ply:GetActiveWeapon()
        local holding = IsValid(wep) and wep:GetClass() == "gmod_tool" and wep:GetMode() == "hl2_traffic"
        if not holding and not ply:GetNWBool("hl2_traffic_rec") then return end

        local eye = EyePos()
        local last = ply:GetNWInt("hl2_traffic_last")
        render.SetColorMaterial()

        for id, node in pairs(nodes) do
            if eye:DistToSqr(node.pos) < 16000000 then
                local a = node.pos + lift
                render.DrawSphere(a, id == last and 14 or 8, 8, 8, id == last and lastColor or nodeColor)

                for _, target in ipairs(node.next) do
                    if nodes[target] then
                        local b = nodes[target].pos + lift
                        local dir = (b - a):GetNormalized()
                        local side = dir:Cross(vector_up) * 18
                        local tip = (a + b) / 2 + dir * 18
                        render.DrawBeam(a, b, 5, 0, 1, lineColor)
                        render.DrawBeam(tip, tip - dir * 36 + side, 5, 0, 1, lineColor)
                        render.DrawBeam(tip, tip - dir * 36 - side, 5, 0, 1, lineColor)
                    end
                end
            end
        end
    end)

    return
end

util.AddNetworkString("hl2_traffic")
file.CreateDir("hl2_traffic")

local path = "hl2_traffic/" .. game.GetMap() .. ".json"
local cfg = util.JSONToTable(file.Read(path, "DATA") or "{}") or {}
cfg.nodes = cfg.nodes or {}
cfg.cars = cfg.cars or {}
cfg.max = cfg.max or 10
cfg.speed = cfg.speed or 50
T.Nodes = cfg.nodes
T.Cars = T.Cars or {}

local nodes = T.Nodes
local cars = T.Cars
local recording = {}
local pool

local function Save()
    timer.Create("hl2_traffic_save", 1, 1, function()
        file.Write(path, util.TableToJSON(cfg))
    end)
end

local function Send(ids, ply)
    net.Start("hl2_traffic")
    net.WriteUInt(#ids, 12)

    for _, id in ipairs(ids) do
        local node = nodes[id]
        net.WriteUInt(id, 12)
        net.WriteBool(node ~= nil)

        if node then
            net.WriteVector(node.pos)
            net.WriteUInt(#node.next, 3)
            for _, target in ipairs(node.next) do
                net.WriteUInt(target, 12)
            end
        end
    end

    if ply then net.Send(ply) else net.Broadcast() end
end

local function Changed(ids)
    Send(ids)
    Save()
end

net.Receive("hl2_traffic", function(_, ply)
    if ply.HL2TrafficSynced then return end
    ply.HL2TrafficSynced = true
    Send(table.GetKeys(nodes), ply)
end)

function T.Nearest(pos, radius)
    local best, bestDist = nil, radius * radius

    for id, node in pairs(nodes) do
        local dist = node.pos:DistToSqr(pos)
        if dist < bestDist then best, bestDist = id, dist end
    end

    return best
end

function T.Place(last, pos, radius)
    local id = T.Nearest(pos, radius)
    local created = not id

    if created then
        id = #nodes + 1
        if id > MAX_NODES then return end
        nodes[id] = { pos = pos, next = {} }
    end

    local from = nodes[last]
    if from and last ~= id and #from.next < MAX_LINKS and not table.HasValue(from.next, id) then
        table.insert(from.next, id)
    end

    Changed(from and { last, id } or { id })
    return id, created
end

function T.Remove(ids)
    local changed = {}

    for _, id in ipairs(ids) do
        if nodes[id] then
            nodes[id] = nil
            changed[id] = true
        end
    end

    for id, node in pairs(nodes) do
        for i = #node.next, 1, -1 do
            if changed[node.next[i]] and not nodes[node.next[i]] then
                table.remove(node.next, i)
                changed[id] = true
            end
        end
    end

    Changed(table.GetKeys(changed))
end

function T.Undo(ply, ids, last)
    undo.Create("HL2 Traffic")
    undo.AddFunction(function()
        T.Remove(ids)
        if IsValid(ply) then ply:SetNWInt("hl2_traffic_last", last or 0) end
    end)
    undo.SetPlayer(ply)
    undo.Finish("HL2 Traffic")
end

local function StopRecording(ply, text)
    local rec = recording[ply]
    recording[ply] = nil
    if not IsValid(ply) then return end

    ply:SetNWBool("hl2_traffic_rec", false)
    ply:ChatPrint(text)
    if #rec.own > 0 then T.Undo(ply, rec.own) end
end

function T.ToggleRecording(ply)
    if recording[ply] then
        StopRecording(ply, "[Traffic] Aufnahme beendet.")
        return
    end

    recording[ply] = { own = {} }
    ply:SetNWBool("hl2_traffic_rec", true)
    ply:SetNWInt("hl2_traffic_last", 0)
    ply:ChatPrint("[Traffic] Aufnahme bereit: Einsteigen und Strecke abfahren. Zurück am Start schließt die Runde, Aussteigen beendet.")
end

local function Record(ply, rec)
    if not IsValid(ply) then
        recording[ply] = nil
        return
    end

    local veh = ply:GetVehicle()
    if not IsValid(veh) then
        if rec.last then StopRecording(ply, "[Traffic] Aufnahme beendet, die Strecke ist offen.") end
        return
    end

    local start = veh:GetPos() + Vector(0, 0, 30)
    local tr = util.TraceLine({ start = start, endpos = start - Vector(0, 0, 200), mask = MASK_SOLID_BRUSHONLY })
    if not tr.Hit then return end

    local pos = tr.HitPos
    local first = nodes[rec.first]

    if first and #rec.own > 4 and first.pos:DistToSqr(pos) < 40000 then
        T.Place(rec.last, first.pos, 1)
        StopRecording(ply, "[Traffic] Runde geschlossen, Aufnahme beendet.")
        return
    end

    local last = nodes[rec.last]
    if last and last.pos:DistToSqr(pos) < RECORD_STEP * RECORD_STEP then return end

    local id, created = T.Place(rec.last, pos, rec.last and 0 or 100)
    if not id then
        StopRecording(ply, "[Traffic] Maximale Anzahl an Punkten erreicht.")
        return
    end

    if created then table.insert(rec.own, id) end
    rec.first = rec.first or id
    rec.last = id
end

local function PickNext(from, at)
    local all, smooth = {}, {}
    local pos = nodes[at].pos
    local dir = from and nodes[from] and (pos - nodes[from].pos):GetNormalized()

    for _, id in ipairs(nodes[at].next) do
        if nodes[id] then
            table.insert(all, id)
            if not dir or dir:Dot((nodes[id].pos - pos):GetNormalized()) > -0.3 then
                table.insert(smooth, id)
            end
        end
    end

    if #smooth > 0 then return smooth[math.random(#smooth)] end
    if #all > 0 then return all[math.random(#all)] end
end

local function PlayerDist(pos, players)
    local best = math.huge
    for _, ply in ipairs(players) do
        best = math.min(best, ply:GetPos():DistToSqr(pos))
    end
    return best
end

local function Occupied(pos)
    for _, ent in ipairs(ents.FindInSphere(pos, 250)) do
        if ent:IsVehicle() or ent:IsPlayer() or ent:IsNPC() then return true end
    end
    return false
end

local function IsJeep(data)
    return data and (data.Class == "prop_vehicle_jeep" or data.Class == "prop_vehicle_jeep_old")
end

local function LoadPool()
    pool = {}
    for name, data in pairs(list.Get("Vehicles")) do
        if IsJeep(data) and (#cfg.cars == 0 or table.HasValue(cfg.cars, name)) and file.Exists(data.Model, "GAME") then
            table.insert(pool, { name = name, data = data })
        end
    end
end

local function SpawnCar()
    if not cfg.on or table.Count(cars) >= cfg.max then return end
    if not pool then LoadPool() end
    if #pool == 0 then return end

    local players = player.GetAll()
    local free = {}

    for id, node in pairs(nodes) do
        local dist = PlayerDist(node.pos, players)
        if #node.next > 0 and dist > SPAWN_MIN * SPAWN_MIN and dist < SPAWN_MAX * SPAWN_MAX then
            table.insert(free, id)
        end
    end

    if #free == 0 then return end

    local id = free[math.random(#free)]
    local pos = nodes[id].pos
    local target = PickNext(nil, id)
    if not target or Occupied(pos) then return end

    local pick = pool[math.random(#pool)]
    local car = ents.Create(pick.data.Class)
    if not IsValid(car) then return end

    car:SetModel(pick.data.Model)
    for key, value in pairs(pick.data.KeyValues or {}) do
        car:SetKeyValue(key, value)
    end
    car:SetPos(pos + Vector(0, 0, 25))
    car:SetAngles(Angle(0, (nodes[target].pos - pos):Angle().y - 90, 0))
    car:Spawn()
    car:Activate()
    car:SetVehicleClass(pick.name)
    car.VehicleName = pick.name
    car.VehicleTable = pick.data
    car:Fire("Lock")
    car:StartEngine(true)

    cars[car] = { node = target, after = PickNext(id, target), moved = CurTime() }
end

local function CornerSpeed(cos)
    cos = math.Clamp(cos, -0.99, 0.9999)
    return math.sqrt(62500 / math.sqrt((1 - cos) / (1 + cos)))
end

local function BrakeSpeed(speed, dist)
    return math.sqrt(speed * speed + 700 * math.max(dist, 0))
end

local function IsObstacle(ent)
    return IsValid(ent) and (ent:IsPlayer() or ent:IsNPC() or ent:IsVehicle() or ent:GetMoveType() == MOVETYPE_VPHYSICS)
end

local function Drive(car, state)
    local pos = car:GetPos()
    local speed = car:GetVelocity():Length()
    local reach = 120 + speed * 0.3
    local aim = nodes[state.node].pos
    local rel = car:WorldToLocal(aim)
    local dist = pos:Distance(aim)

    if dist < reach or (rel.y < 0 and dist < 500) then
        local old = state.node
        state.node = state.after
        if not nodes[state.node] then return false end

        state.after = PickNext(old, state.node)
        aim = nodes[state.node].pos
        rel = car:WorldToLocal(aim)
        dist = pos:Distance(aim)
    end

    local target = math.min(cfg.speed * KMH, CornerSpeed(rel.y / math.max(math.sqrt(rel.x * rel.x + rel.y * rel.y), 1)))

    local after = nodes[state.after]
    if after then
        local cos = (aim - pos):GetNormalized():Dot((after.pos - aim):GetNormalized())
        target = math.min(target, BrakeSpeed(CornerSpeed(cos), dist - reach))
    end

    local center = car:WorldSpaceCenter()
    local length = 260 + speed * speed / 700
    local tr = util.TraceHull({
        start = center,
        endpos = center + (aim + Vector(0, 0, 35) - center):GetNormalized() * length,
        mins = Vector(-25, -25, -12),
        maxs = Vector(25, 25, 12),
        filter = car
    })

    if IsObstacle(tr.Entity) then
        target = math.min(target, BrakeSpeed(0, tr.Fraction * length - 150))
    end

    if speed > 30 then state.moved = CurTime() end
    if CurTime() - state.moved > STUCK_TIME then return false end

    local stop = target < 40
    local throttle = 0
    if not stop then
        if target > speed then
            throttle = math.min((target - speed) / 100, 1)
        elseif speed - target > 80 and speed > 150 then
            throttle = -1
        end
    end

    if not car:IsEngineStarted() then car:StartEngine(true) end
    car:SetHandbrake(stop)
    car:SetThrottle(throttle)
    car:SetSteering(math.Clamp(math.deg(math.atan2(rel.x, rel.y)) / 35, -1, 1), 0)

    local phys = car:GetPhysicsObject()
    if throttle ~= 0 and IsValid(phys) then phys:Wake() end
    return true
end

local function RemoveCars()
    for car in pairs(cars) do
        if IsValid(car) then car:Remove() end
        cars[car] = nil
    end
end

local function CarName(car)
    if not IsValid(car) or not car:IsVehicle() then return end

    local all = list.Get("Vehicles")
    if IsJeep(all[car.VehicleName]) then return car.VehicleName end

    for name, data in pairs(all) do
        if IsJeep(data) and string.lower(data.Model) == string.lower(car:GetModel()) then return name end
    end
end

timer.Create("hl2_traffic_spawn", 1, 0, SpawnCar)

timer.Create("hl2_traffic_drive", 0.1, 0, function()
    for ply, rec in pairs(recording) do
        Record(ply, rec)
    end

    local players = player.GetAll()
    for car, state in pairs(cars) do
        if not IsValid(car) then
            cars[car] = nil
        elseif not nodes[state.node] or PlayerDist(car:GetPos(), players) > DESPAWN * DESPAWN or not Drive(car, state) then
            car:Remove()
            cars[car] = nil
        end
    end
end)

local function Command(name, func)
    concommand.Add("hl2_traffic_" .. name, function(ply)
        if IsValid(ply) and not ply:IsAdmin() then return end
        local text, keep = func(ply)
        if not keep then RemoveCars() end
        if IsValid(ply) then ply:ChatPrint("[Traffic] " .. text) end
        Save()
    end)
end

Command("start", function(ply)
    if table.IsEmpty(nodes) then return "Lege zuerst eine Route an." end

    if IsValid(ply) then
        cfg.max = math.Clamp(math.floor(ply:GetInfoNum("hl2_traffic_max", 10)), 1, 40)
        cfg.speed = math.Clamp(ply:GetInfoNum("hl2_traffic_speed", 50), 10, 100)
    end

    cfg.on = true
    return "Gestartet: " .. cfg.max .. " Autos, " .. math.Round(cfg.speed) .. " km/h."
end)

Command("stop", function()
    cfg.on = false
    return "Gestoppt."
end)

Command("clear", function()
    cfg.on = false
    T.Remove(table.GetKeys(nodes))
    return "Alle Routen auf dieser Map gelöscht."
end)

local function SetCars(names)
    cfg.cars = names
    pool = nil
    return "Autos: " .. (#names > 0 and table.concat(names, ", ") or "alle auf Jeep-Basis") .. "."
end

Command("car", function(ply)
    if not IsValid(ply) then return nil, true end

    local car = ply:GetVehicle()
    local name = CarName(IsValid(car) and car or ply:GetEyeTrace().Entity)
    if not name then return "Kein Auto auf Jeep-Basis. Setz dich rein oder sieh es direkt an.", true end

    if not table.RemoveByValue(cfg.cars, name) then table.insert(cfg.cars, name) end
    return SetCars(cfg.cars)
end)

Command("allcars", function()
    return SetCars({})
end)
