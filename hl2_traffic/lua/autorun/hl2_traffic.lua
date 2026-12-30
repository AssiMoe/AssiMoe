AddCSLuaFile()

local MAX_NODES = 2000
local MAX_LINKS = 7
local HIT_SPEED = 165
local FALLBACK_MODEL = "models/player/Group01/male_01.mdl"

HL2Traffic = HL2Traffic or {}
local T = HL2Traffic
T.Nodes = T.Nodes or {}
T.Crossings = T.Crossings or {}
T.Crossroads = T.Crossroads or {}
T.KMH = 10.94

T.GeneralFields = {
    { key = "max", label = "Anzahl Autos", min = 1, max = 40, default = 10 },
    { key = "speed", label = "Tempo (km/h)", min = 10, max = 100, default = 50 },
    { key = "spawnMin", label = "Spawn-Abstand mindestens", min = 300, max = 3000, default = 1000 },
    { key = "spawnMax", label = "Spawn-Abstand höchstens", min = 3500, max = 15000, default = 6000 },
    { key = "stuck", label = "Festhängende löschen (Sek.)", min = 5, max = 60, default = 10 },
    { key = "siren", label = "Blaulicht-Reichweite (0 = aus)", min = 0, max = 5000, default = 2500 },
    { key = "lock", label = "Autos abschließen", default = true }
}

T.PeopleFields = {
    { key = "walkers", label = "Anzahl Fußgänger", min = 0, max = 40, default = 10 },
    { key = "walkSpeed", label = "Geh-Tempo (km/h)", min = 3, max = 12, default = 7 },
    { key = "drivers", label = "Fahrer in den Autos", default = true },
    { key = "stripes", label = "Zebrastreifen aufmalen", default = true }
}

T.CarFields = {
    { key = "weight", label = "Häufigkeit", min = 1, max = 10, default = 5 },
    { key = "speed", label = "Tempo (0 = allgemein)", min = 0, max = 100, default = 0 },
    { key = "accel", label = "Beschleunigung (%)", min = 20, max = 100, default = 100 },
    { key = "steer", label = "Lenkung (%)", min = 25, max = 200, default = 100 },
    { key = "gap", label = "Halteabstand (Units)", min = 100, max = 500, default = 150 },
    { key = "seatUp", label = "Fahrer tiefer / höher", min = -40, max = 40, default = 0 },
    { key = "seatForward", label = "Fahrer zurück / vor", min = -40, max = 40, default = 0 },
    { key = "skin", label = "Skin (-1 = zufällig)", min = -1, max = 31, default = 0 },
    { key = "color", label = "Zufällige Farbe", default = false }
}

T.CarDefaults = {}
for _, field in ipairs(T.CarFields) do
    T.CarDefaults[field.key] = field.default
end

function T.Jeeps()
    local jeeps = {}
    for name, data in pairs(list.Get("Vehicles")) do
        if data.Class == "prop_vehicle_jeep" or data.Class == "prop_vehicle_jeep_old" then jeeps[name] = data end
    end
    return jeeps
end

local function Ground(pos)
    local start = pos + Vector(0, 0, 40)
    return util.TraceLine({ start = start, endpos = start - Vector(0, 0, 100), mask = MASK_SOLID_BRUSHONLY })
end

local function Curb(pos, dir)
    local last

    for dist = 0, 320, 16 do
        local tr = Ground(pos + dir * dist)
        if not tr.Hit or tr.StartSolid or (last and tr.HitPos.z - last > 4) then return math.max(dist, 60) end
        last = tr.HitPos.z
    end

    return 110
end

local function FindGroup(groups, pos, dir)
    for _, group in ipairs(groups) do
        local d = pos - group.pos
        local along = d:Dot(group.dir)
        if math.abs(dir:Dot(group.dir)) > 0.7 and math.abs(d.z) < 100 and math.abs(d.x * group.dir.y - d.y * group.dir.x) < 100
            and along > group.first - 350 and along < group.last + 350 then
            return group, along
        end
    end

    local group = { pos = pos, dir = dir, first = 0, last = 0, lo = 0, hi = 0, busy = 0 }
    table.insert(groups, group)
    return group, 0
end

function T.FindCrossings()
    local groups, roads, streets = {}, {}, {}

    for id, node in pairs(T.Nodes) do
        for _, target in ipairs(node.walk and {} or node.next) do
            local to = T.Nodes[target]
            if to then
                table.insert(streets, { key = id * 4096 + target, x = node.pos.x, y = node.pos.y, z = node.pos.z,
                    dx = to.pos.x - node.pos.x, dy = to.pos.y - node.pos.y, dz = to.pos.z - node.pos.z })
            end
        end
    end

    for id, node in pairs(T.Nodes) do
        for _, target in ipairs(node.walk and node.next or {}) do
            local to = T.Nodes[target]
            if to and id < target then
                local x, y, z = node.pos.x, node.pos.y, node.pos.z
                local dx, dy, dz = to.pos.x - x, to.pos.y - y, to.pos.z - z

                for _, s in ipairs(streets) do
                    local det = dx * s.dy - dy * s.dx
                    if math.abs(det) > 0.5 * math.sqrt((dx * dx + dy * dy) * (s.dx * s.dx + s.dy * s.dy)) then
                        local ox, oy = s.x - x, s.y - y
                        local t, u = (ox * s.dy - oy * s.dx) / det, (ox * dy - oy * dx) / det
                        if t >= 0 and t <= 1 and u >= 0 and u <= 1 and math.abs(z + dz * t - s.z - s.dz * u) < 100 then
                            local pos = Vector(s.x + s.dx * u, s.y + s.dy * u, s.z + s.dz * u)
                            local group, along = FindGroup(groups, pos, Vector(dx, dy, 0):GetNormalized())
                            group.first, group.last = math.min(group.first, along), math.max(group.last, along)
                            group.lo = math.min(group.lo, along - Curb(pos, group.dir * -1))
                            group.hi = math.max(group.hi, along + Curb(pos, group.dir))
                            roads[s.key] = roads[s.key] or {}
                            table.insert(roads[s.key], { pos = pos, group = group })
                        end
                    end
                end
            end
        end
    end

    for _, group in ipairs(groups) do
        group.mid = group.pos + group.dir * ((group.lo + group.hi) / 2)
    end

    T.Crossings, T.Crossroads = groups, roads
end

if CLIENT then
    local nodes = T.Nodes
    local lineColor = Color(0, 200, 90)
    local walkColor = Color(0, 200, 220)
    local nodeColor = Color(255, 255, 255)
    local lastColor = Color(255, 140, 0)
    local lift = Vector(0, 0, 10)

    local function PaintStripes()
        T.FindCrossings()

        for _, group in ipairs(T.Crossings) do
            group.bars = {}
            for along = group.lo + 25, group.hi - 25, 40 do
                local tr = Ground(group.pos + group.dir * along)
                if tr.Hit then
                    local long = tr.HitNormal:Cross(group.dir):GetNormalized() * 55
                    local wide = long:Cross(tr.HitNormal):GetNormalized() * 10
                    local pos = tr.HitPos + tr.HitNormal
                    table.insert(group.bars, { pos + long + wide, pos - long + wide, pos - long - wide, pos + long - wide })
                end
            end
        end
    end

    net.Receive("hl2_traffic", function()
        T.Stripes = net.ReadBool()
        timer.Create("hl2_traffic_stripes", 0.5, 1, PaintStripes)

        for _ = 1, net.ReadUInt(12) do
            local id = net.ReadUInt(12)
            local node

            if net.ReadBool() then
                node = { pos = net.ReadVector(), walk = net.ReadBool() or nil, next = {} }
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

    hook.Add("PostDrawOpaqueRenderables", "hl2_traffic", function(depth, skybox)
        if depth or skybox or not T.Stripes then return end

        local eye = EyePos()
        render.SetColorMaterial()

        for _, group in ipairs(T.Crossings) do
            if eye:DistToSqr(group.mid) < 9000000 then
                local light = render.ComputeLighting(group.mid + lift, vector_up)
                local color = Color(math.Clamp(light.x ^ 0.45, 0.1, 1) * 215, math.Clamp(light.y ^ 0.45, 0.1, 1) * 215, math.Clamp(light.z ^ 0.45, 0.1, 1) * 215)
                for _, bar in ipairs(group.bars or {}) do
                    render.DrawQuad(bar[1], bar[2], bar[3], bar[4], color)
                end
            end
        end
    end)

    hook.Add("PostDrawTranslucentRenderables", "hl2_traffic", function(depth, skybox)
        if depth or skybox then return end

        local ply = LocalPlayer()
        if ply:InVehicle() then
            if not ply:GetNWBool("hl2_traffic_rec") then return end
        else
            local wep = ply:GetActiveWeapon()
            if not IsValid(wep) or wep:GetClass() ~= "gmod_tool" or wep:GetMode() ~= "hl2_traffic" then return end
        end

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
                        render.DrawBeam(a, b, 5, 0, 1, node.walk and walkColor or lineColor)
                        if not node.walk then
                            render.DrawBeam(tip, tip - dir * 36 + side, 5, 0, 1, lineColor)
                            render.DrawBeam(tip, tip - dir * 36 - side, 5, 0, 1, lineColor)
                        end
                    end
                end
            end
        end
    end)

    return
end

util.AddNetworkString("hl2_traffic")
util.AddNetworkString("hl2_traffic_admin")
util.AddNetworkString("hl2_traffic_cars")
file.CreateDir("hl2_traffic")

local path = "hl2_traffic/" .. game.GetMap() .. ".json"
local cfg = util.JSONToTable(file.Read(path, "DATA") or "{}") or {}
cfg.nodes = cfg.nodes or {}
cfg.cars = cfg.cars or {}
cfg.tune = cfg.tune or {}
for _, fields in ipairs({ T.GeneralFields, T.PeopleFields }) do
    for _, field in ipairs(fields) do
        if cfg[field.key] == nil then cfg[field.key] = field.default end
    end
end
for _, tune in pairs(cfg.tune) do
    for key, value in pairs(T.CarDefaults) do
        if tune[key] == nil then tune[key] = value end
    end
end
if not cfg.people then
    cfg.people = {}
    for i = 1, 9 do table.insert(cfg.people, "male0" .. i) end
    for i = 1, 6 do table.insert(cfg.people, "female0" .. i) end
end
T.Config = cfg
T.Nodes = cfg.nodes
T.Cars = T.Cars or {}
T.Walkers = T.Walkers or {}

local nodes = T.Nodes
local cars = T.Cars
local walkers = T.Walkers
local recording = {}
local vehicles = {}
local pool

local function Save()
    timer.Create("hl2_traffic_save", 1, 1, function()
        file.Write(path, util.TableToJSON(cfg))
    end)
end

local function Send(ids, ply)
    net.Start("hl2_traffic")
    net.WriteBool(cfg.stripes)
    net.WriteUInt(#ids, 12)

    for _, id in ipairs(ids) do
        local node = nodes[id]
        net.WriteUInt(id, 12)
        net.WriteBool(node ~= nil)

        if node then
            net.WriteVector(node.pos)
            net.WriteBool(node.walk == true)
            net.WriteUInt(#node.next, 3)
            for _, target in ipairs(node.next) do
                net.WriteUInt(target, 12)
            end
        end
    end

    if ply then net.Send(ply) else net.Broadcast() end
end

timer.Create("hl2_traffic_cross", 1, 1, T.FindCrossings)

local function Changed(ids)
    Send(ids)
    Save()
    timer.Create("hl2_traffic_cross", 0.5, 1, T.FindCrossings)
end

local function IsCar(ent)
    return IsValid(ent) and (ent:IsVehicle() or ent.LVS == true) and not IsValid(ent:GetParent())
end

local function VCModSays(car, name)
    if not car[name] then return false end
    local ok, on = pcall(car[name], car)
    return ok and on
end

function T.Siren(car)
    if car.GetEMSEnabled then return car:GetEMSEnabled() end
    if car.GetSirenMode then return car:GetSirenMode() >= 0 end
    if car.GetSirenState then return car:GetSirenState() > 0 end
    if car.SirenIsOn then return true end
    if VCModSays(car, "VC_getELSLightsOn") or VCModSays(car, "VC_getELSSoundOn") then return true end
    if car.IsEMV and car:IsEMV() and (car:ELS_Siren() or car:ELS_Lights()) then return true end

    local photon = car.GetPhotonController and car:GetPhotonController()
    return IsValid(photon) and (photon:GetChannelMode("Emergency.Warning") ~= "OFF" or photon:GetChannelMode("Emergency.Siren") ~= "OFF")
end

net.Receive("hl2_traffic", function(_, ply)
    if ply.HL2TrafficSynced then return end
    ply.HL2TrafficSynced = true
    Send(table.GetKeys(nodes), ply)
end)

function T.Nearest(pos, radius, walk)
    local best, bestDist = nil, radius * radius

    for id, node in pairs(nodes) do
        local dist = node.pos:DistToSqr(pos)
        if dist < bestDist and (walk == nil or walk == (node.walk == true)) then best, bestDist = id, dist end
    end

    return best
end

local function Link(from, to)
    local links = nodes[from].next
    if #links < MAX_LINKS and not table.HasValue(links, to) then table.insert(links, to) end
end

function T.Place(last, pos, radius, walk)
    local id = T.Nearest(pos, radius, walk == true)
    local created = not id

    if created then
        id = #nodes + 1
        if id > MAX_NODES then return end
        nodes[id] = { pos = pos, walk = walk or nil, next = {} }
    end

    local from = nodes[last]
    if from and last ~= id and from.walk == nodes[id].walk then
        Link(last, id)
        if walk then Link(id, last) end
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

function T.ToggleRecording(ply, walk)
    if recording[ply] then
        StopRecording(ply, "[Traffic] Aufnahme beendet.")
        return
    end

    recording[ply] = { own = {}, walk = walk or false, step = walk and 150 or 250 }
    ply:SetNWBool("hl2_traffic_rec", true)
    ply:SetNWInt("hl2_traffic_last", 0)
    ply:ChatPrint(walk and "[Traffic] Gehweg-Aufnahme läuft: Weg ablaufen. Zurück am Start schließt die Runde, Rechtsklick beendet."
        or "[Traffic] Aufnahme bereit: Einsteigen und Strecke abfahren. Zurück am Start schließt die Runde, Aussteigen beendet.")
end

local function Record(ply, rec)
    if not IsValid(ply) then
        recording[ply] = nil
        return
    end

    local body = rec.walk and ply or ply:GetVehicle()
    if not IsValid(body) then
        if rec.last then StopRecording(ply, "[Traffic] Aufnahme beendet, die Strecke ist offen.") end
        return
    end

    local start = body:GetPos() + Vector(0, 0, 30)
    local tr = util.TraceLine({ start = start, endpos = start - Vector(0, 0, 200), mask = MASK_SOLID_BRUSHONLY })
    if not tr.Hit then return end

    local pos = tr.HitPos
    local first = nodes[rec.first]

    if first and #rec.own > 4 and first.pos:DistToSqr(pos) < (rec.step * 0.8) ^ 2 then
        T.Place(rec.last, first.pos, 1, rec.walk)
        StopRecording(ply, "[Traffic] Runde geschlossen, Aufnahme beendet.")
        return
    end

    local last = nodes[rec.last]
    if last and last.pos:DistToSqr(pos) < rec.step * rec.step then return end

    local id, created = T.Place(rec.last, pos, rec.last and 0 or 100, rec.walk)
    if not id then
        StopRecording(ply, "[Traffic] Maximale Anzahl an Punkten erreicht.")
        return
    end

    if created then table.insert(rec.own, id) end
    rec.first = rec.first or id
    rec.last = id
end

function T.PickNext(from, at)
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

local function Occupied(pos, radius)
    for _, ent in ipairs(ents.FindInSphere(pos, radius)) do
        if ent:IsVehicle() or ent:IsPlayer() or ent:IsNPC() or ent:IsNextBot() then return true end
    end
    return false
end

local function FreeNode(walk, radius)
    local players = player.GetAll()
    local free = {}

    for id, node in pairs(nodes) do
        local dist = PlayerDist(node.pos, players)
        if (node.walk == true) == walk and #node.next > 0 and dist > cfg.spawnMin * cfg.spawnMin and dist < cfg.spawnMax * cfg.spawnMax then
            table.insert(free, id)
        end
    end

    local id = free[math.random(math.max(#free, 1))]
    if id and not Occupied(nodes[id].pos, radius) then return id end
end

local function RandomModel()
    local models, choice = player_manager.AllValidModels(), {}
    for _, name in ipairs(cfg.people) do
        if models[name] then table.insert(choice, models[name]) end
    end
    return choice[math.random(math.max(#choice, 1))] or FALLBACK_MODEL
end

local function SpawnWalker()
    if not cfg.on or table.Count(walkers) >= cfg.walkers then return end

    local id = FreeNode(true, 80)
    local target = id and T.PickNext(nil, id)
    if not target then return end

    local walker = ents.Create("hl2_traffic_walker")
    if not IsValid(walker) then return end

    walker.Look = RandomModel()
    walker.From, walker.Node = id, target
    walker:SetPos(nodes[id].pos + Vector(0, 0, 5))
    walker:SetAngles(Angle(0, (nodes[target].pos - nodes[id].pos):Angle().y, 0))
    walker:Spawn()
    walkers[walker] = true
end

local function LoadPool()
    pool = {}
    for name, data in pairs(T.Jeeps()) do
        if (#cfg.cars == 0 or table.HasValue(cfg.cars, name)) and file.Exists(data.Model, "GAME") then
            for _ = 1, (cfg.tune[name] or T.CarDefaults).weight do
                table.insert(pool, { name = name, data = data })
            end
        end
    end
end

local function SpawnCar()
    if not cfg.on or table.Count(cars) >= cfg.max then return end
    if not pool then LoadPool() end
    if #pool == 0 then return end

    local id = FreeNode(false, 250)
    local target = id and T.PickNext(nil, id)
    if not target then return end

    local pos = nodes[id].pos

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
    if cfg.lock then car:Fire("Lock") end
    car:StartEngine(true)

    local tune = cfg.tune[pick.name] or T.CarDefaults
    car:SetSkin(tune.skin < 0 and math.random(0, car:SkinCount() - 1) or tune.skin)
    if tune.color then car:SetColor(HSVToColor(math.random(0, 359), 0.6, 0.9)) end

    cars[car] = { from = id, node = target, after = T.PickNext(id, target), moved = CurTime(), wait = 0, shift = 0 }
end

local function CornerSpeed(cos)
    cos = math.Clamp(cos, -0.99, 0.9999)
    return math.sqrt(62500 / math.sqrt((1 - cos) / (1 + cos)))
end

local function BrakeSpeed(speed, dist)
    return math.sqrt(speed * speed + 700 * math.max(dist, 0))
end

local function IsObstacle(ent)
    return IsValid(ent) and (ent:IsPlayer() or ent:IsNPC() or ent:IsNextBot() or ent:IsVehicle() or ent:GetMoveType() == MOVETYPE_VPHYSICS)
end

local function SeatDriver(car, tune)
    local seat = car:GetAttachment(car:LookupAttachment("vehicle_driver_eyes"))
    if not seat then return end

    local driver = ents.Create("prop_dynamic")
    if not IsValid(driver) then return end

    driver:SetModel(RandomModel())
    driver:SetPos(seat.Pos + seat.Ang:Forward() * (tune.seatForward - 8) + seat.Ang:Up() * (tune.seatUp - 32))
    driver:SetAngles(seat.Ang)
    driver:SetParent(car)
    driver:Spawn()
    driver:SetNotSolid(true)
    driver:ResetSequence(driver:LookupSequence("drive_jeep"))
    car:DeleteOnRemove(driver)
    return driver
end

local function CrossLimit(car, state)
    local limit = math.huge
    local links = { state.prev or 0, state.from, state.node, state.after or 0 }

    for i = 1, 3 do
        for _, crossing in ipairs(T.Crossroads[links[i] * 4096 + links[i + 1]] or {}) do
            local rel = car:WorldToLocal(crossing.pos)
            local dist = math.sqrt(rel.x * rel.x + rel.y * rel.y)
            if crossing.group.busy > CurTime() and rel.y > 0 and dist > 150 then
                limit = math.min(limit, BrakeSpeed(0, dist - 230))
                if dist < 400 then state.wait = CurTime() + 0.5 end
            end
        end
    end

    return limit
end

local function GiveWay(car, state, pos, dir, right, offset)
    local now, limit, slow = CurTime(), math.huge, false

    for other, siren in pairs(vehicles) do
        if siren and other ~= car and IsValid(other) then
            local to, velocity = other:GetPos() - pos, other:GetVelocity()
            local along, pace = to:Dot(dir), velocity:Length()

            if math.abs(to.z) < 300 and to:Length() < cfg.siren then
                local same = pace > 100 and velocity:Dot(dir) / pace or 0
                local near = math.abs(to:Dot(right)) < 350 + math.abs(along) * 0.3

                if near and (same > 0.5 and along < 150 or state.pulled and pace <= 100 and along < 0 and along > -450) then
                    state.pulled = state.pulled or now
                    state.release = now + 1.5
                elseif near and same < -0.5 and along > 0 then
                    slow = true
                elseif pace > 100 and math.abs(same) <= 0.5 then
                    local det = dir.x * velocity.y - dir.y * velocity.x
                    local ahead = (to.x * velocity.y - to.y * velocity.x) / det
                    local seconds = (to.x * dir.y - to.y * dir.x) / det
                    if ahead > 250 and seconds > -0.3 and seconds < 4 then
                        limit = math.min(limit, BrakeSpeed(0, ahead - 350))
                        if ahead < 800 then state.wait = now + 0.5 end
                    end
                end
            end
        end
    end

    if state.pulled and now > state.release then state.pulled = nil end
    if not state.pulled and not slow then return limit, 0 end

    local center = car:WorldSpaceCenter()
    local tr = util.TraceHull({
        start = center,
        endpos = center + right * 130,
        mins = Vector(-20, -20, -12),
        maxs = Vector(20, 20, 12),
        filter = car
    })
    local shift = math.Clamp(offset + tr.Fraction * 130 - 30, 0, state.pulled and 110 or 60)
    if not state.pulled then return math.min(limit, 20 * T.KMH), shift end

    state.wait = now + 0.5
    local parked = offset > shift - 20 or now - state.pulled > 4
    return parked and 0 or math.min(limit, 230), shift
end

local function FindDetour(car, ent, pos, dir, right, offset)
    local size = (ent:OBBMaxs() - ent:OBBMins()) / 2
    local half = math.abs(ent:GetForward():Dot(right)) * size.x + math.abs(ent:GetRight():Dot(right)) * size.y + 75
    local to = ent:WorldSpaceCenter() - pos
    local side = offset + to:Dot(right)
    local center = car:WorldSpaceCenter()
    local shifts = side < 0 and { side + half, side - half } or { side - half, side + half }

    for _, shift in ipairs(shifts) do
        local start = center + right * (shift - offset)
        if math.abs(shift) < 230 and not util.TraceHull({
            start = start,
            endpos = start + dir * (to:Dot(dir) + 300),
            mins = Vector(-45, -45, -12),
            maxs = Vector(45, 45, 12),
            filter = { car, ent }
        }).Hit then return shift end
    end
end

local function Detour(car, state, pos, dir)
    local ent = state.around
    if IsValid(ent) and ent:GetVelocity():Length() < 40 and (ent:GetPos() - pos):Dot(dir) > -260 then return state.detour end
    state.around = nil
end

local function Drive(car, state)
    local tune = cfg.tune[car.VehicleName] or T.CarDefaults
    local taken = IsValid(car:GetDriver())

    if IsValid(state.driver) then
        state.driver:SetNoDraw(taken)
    elseif cfg.drivers and not taken then
        state.driver = SeatDriver(car, tune)
    end

    if taken then
        state.moved = CurTime()
        return true
    end

    local pos = car:GetPos()
    local speed = car:GetVelocity():Length()
    local reach = 120 + speed * 0.3
    local aim = nodes[state.node].pos
    local rel = car:WorldToLocal(aim)
    local dist = pos:Distance(aim)

    if dist < reach or (rel.y < 0 and dist < 500) then
        local old = state.node
        state.prev, state.from, state.node = state.from, old, state.after
        if not nodes[state.node] then return false end

        state.after = T.PickNext(old, state.node)
        aim = nodes[state.node].pos
        rel = car:WorldToLocal(aim)
        dist = pos:Distance(aim)
    end

    local from = nodes[state.from] and nodes[state.from].pos or pos
    local dir = (aim - from):GetNormalized()
    local right = dir:Cross(vector_up):GetNormalized()
    local offset = (pos - from):Dot(right)
    local limit, shift = GiveWay(car, state, pos, dir, right, offset)
    local detour = not state.pulled and Detour(car, state, pos, dir)
    if detour then limit, shift = math.min(limit, 150), detour end

    local goal = aim
    state.shift = math.Approach(state.shift, shift, 20)
    if state.shift ~= 0 then
        local ahead = math.min(dist, 200)
        goal = from + dir * ((pos - from):Dot(dir) + ahead) + right * state.shift
        rel = car:WorldToLocal(goal)
    end

    local target = math.min((tune.speed > 0 and tune.speed or cfg.speed) * T.KMH, CornerSpeed(rel.y / math.max(math.sqrt(rel.x * rel.x + rel.y * rel.y), 1)))

    local after = nodes[state.after]
    if after then
        local cos = (aim - pos):GetNormalized():Dot((after.pos - aim):GetNormalized())
        target = math.min(target, BrakeSpeed(CornerSpeed(cos), dist - reach))
    end

    target = math.min(target, limit, CrossLimit(car, state))

    local center = car:WorldSpaceCenter()
    local length = tune.gap + 110 + speed * speed / 700
    local tr = util.TraceHull({
        start = center,
        endpos = center + (goal + Vector(0, 0, 35) - center):GetNormalized() * length,
        mins = Vector(-25, -25, -12),
        maxs = Vector(25, 25, 12),
        filter = car
    })

    local ent = tr.Entity
    if IsObstacle(ent) then
        target = math.min(target, BrakeSpeed(0, tr.Fraction * length - tune.gap))

        local used = ent:IsVehicle() and IsValid(ent:GetDriver())
        if cars[ent] and not used then
            state.wait = math.max(state.wait, cars[ent].wait)
        elseif not ent:IsPlayer() and not ent:IsNPC() and not ent:IsNextBot() and ent:GetVelocity():Length() < 40
            and (vehicles[ent] or not used or CurTime() - state.moved > 3) then
            state.detour = FindDetour(car, ent, pos, dir, right, offset)
            state.around = state.detour and ent
            if vehicles[ent] then state.wait = CurTime() + 0.5 end
        end
    end

    if speed > 30 or state.wait > CurTime() then state.moved = CurTime() end
    if CurTime() - state.moved > cfg.stuck then return false end

    local stop = target < 40
    local throttle = 0
    if not stop then
        if target > speed then
            throttle = math.min((target - speed) / 100, tune.accel / 100)
        elseif speed - target > 80 and speed > 150 then
            throttle = -1
        end
    end

    if not car:IsEngineStarted() then car:StartEngine(true) end
    car:SetHandbrake(stop)
    car:SetThrottle(throttle)
    car:SetSteering(math.Clamp(math.deg(math.atan2(rel.x, rel.y)) / 35 * tune.steer / 100, -1, 1), 0)

    local phys = car:GetPhysicsObject()
    if throttle ~= 0 and IsValid(phys) then phys:Wake() end
    return true
end

local function RunOver(walker)
    local center = walker:WorldSpaceCenter()

    for _, car in ipairs(ents.FindInSphere(center, 200)) do
        local velocity = car:GetVelocity()
        if car:IsVehicle() and velocity:Length() > HIT_SPEED
            and car:WorldToLocal(center):WithinAABox(car:OBBMins() - Vector(16, 16, 30), car:OBBMaxs() + Vector(16, 16, 30)) then
            local driver = car:GetDriver()
            local dmg = DamageInfo()
            dmg:SetDamage(walker:Health())
            dmg:SetDamageType(DMG_VEHICLE)
            dmg:SetAttacker(IsValid(driver) and driver or car)
            dmg:SetInflictor(car)
            dmg:SetDamagePosition(center)
            dmg:SetDamageForce(velocity * 80)
            walker:TakeDamageInfo(dmg)
            return
        end
    end
end

local function Zone(group, pos)
    local d = pos - group.pos
    if math.abs(d.z) > 100 or math.abs(d.x * group.dir.y - d.y * group.dir.x) > 100 then return end

    local along = d:Dot(group.dir)
    if along > group.lo and along < group.hi then return 0 end
    if along >= group.hi and along < group.hi + 45 then return 1 end
    if along <= group.lo and along > group.lo - 45 then return -1 end
end

local function Threat(group)
    for car, siren in pairs(vehicles) do
        if IsValid(car) then
            local velocity, to = car:GetVelocity(), group.mid - car:GetPos()
            local speed, dist = velocity:Length(), to:Length()
            if speed > 60 and math.abs(to.z) < 200 and dist < speed * (siren and 5 or 2.5) + 200
                and velocity:Dot(to) > 0.7 * speed * dist then return true end
        end
    end
    return false
end

local function Crosswalks(players)
    local now = CurTime()

    for _, group in ipairs(T.Crossings) do
        local threat

        for walker in pairs(walkers) do
            local zone = IsValid(walker) and Zone(group, walker:GetPos())
            local from, to = nodes[walker.From], nodes[walker.Node]

            if zone == 0 then
                group.busy = now + 0.3
                walker.Crossing = now + 0.3
            elseif zone and from and to and now > walker.PauseUntil
                and (to.pos - from.pos):GetNormalized():Dot(group.dir) * zone < -0.7 then
                group.busy = now + 0.3
                if now > walker.PanicUntil then
                    if threat == nil then threat = Threat(group) end
                    if threat then walker.Hold = now + 0.25 end
                end
            end
        end

        for _, ply in ipairs(players) do
            if ply:Alive() and not ply:InVehicle() and ply:GetMoveType() ~= MOVETYPE_NOCLIP then
                local zone = Zone(group, ply:GetPos())
                if zone == 0 or zone and ply:GetVelocity():Dot(group.dir) * zone < -20 then group.busy = now + 0.3 end
            end
        end
    end
end

local function RemoveAll(list)
    for ent in pairs(list) do
        if IsValid(ent) then ent:Remove() end
        list[ent] = nil
    end
end

local function RemoveDrivers()
    for _, state in pairs(cars) do
        if IsValid(state.driver) then state.driver:Remove() end
    end
end

local function CarName(car)
    if not IsValid(car) or not car:IsVehicle() then return end

    local jeeps = T.Jeeps()
    if jeeps[car.VehicleName] then return car.VehicleName end

    for name, data in pairs(jeeps) do
        if string.lower(data.Model) == string.lower(car:GetModel()) then return name end
    end
end

timer.Create("hl2_traffic_spawn", 1, 0, function()
    SpawnCar()
    SpawnWalker()
end)

timer.Create("hl2_traffic_scan", 0.5, 0, function()
    table.Empty(vehicles)
    if not cfg.on then return end

    for _, ent in ents.Iterator() do
        if IsCar(ent) then vehicles[ent] = cfg.siren > 0 and T.Siren(ent) or false end
    end
end)

timer.Create("hl2_traffic_drive", 0.1, 0, function()
    local despawn = cfg.spawnMax + 2000
    for ply, rec in pairs(recording) do
        Record(ply, rec)
    end

    local players = player.GetAll()
    Crosswalks(players)

    for car, state in pairs(cars) do
        if not IsValid(car) then
            cars[car] = nil
        elseif not nodes[state.node] or PlayerDist(car:GetPos(), players) > despawn * despawn or not Drive(car, state) then
            car:Remove()
            cars[car] = nil
        end
    end

    for walker in pairs(walkers) do
        if not IsValid(walker) then
            walkers[walker] = nil
        elseif not nodes[walker.Node] or CurTime() > walker.Deadline or PlayerDist(walker:GetPos(), players) > despawn * despawn then
            walker:Remove()
            walkers[walker] = nil
        else
            RunOver(walker)
        end
    end
end)

hook.Add("EntityFireBullets", "hl2_traffic", function(ent)
    local pos = ent:GetPos()
    for walker in pairs(walkers) do
        if IsValid(walker) and walker:GetPos():DistToSqr(pos) < 2250000 then walker:Panic(pos) end
    end
end)

local function SendConfig(ply, open)
    local data = { on = cfg.on, cars = cfg.cars, tune = cfg.tune, people = cfg.people }
    for _, fields in ipairs({ T.GeneralFields, T.PeopleFields }) do
        for _, field in ipairs(fields) do
            data[field.key] = cfg[field.key]
        end
    end

    net.Start("hl2_traffic_admin")
    net.WriteBool(open)
    net.WriteTable(data)
    net.Send(ply)
end

local function Command(name, func)
    concommand.Add("hl2_traffic_" .. name, function(ply)
        if IsValid(ply) and not ply:IsAdmin() then return end
        local text, keep = func(ply)
        if not keep then RemoveAll(cars) end
        Save()

        if IsValid(ply) then
            ply:ChatPrint("[Traffic] " .. text)
            SendConfig(ply, false)
        end
    end)
end

Command("start", function()
    if table.IsEmpty(nodes) then return "Lege zuerst eine Route an." end

    cfg.on = true
    RemoveAll(walkers)

    local text = "Gestartet: bis zu " .. cfg.max .. " Autos mit " .. cfg.speed .. " km/h"
    for _, node in pairs(nodes) do
        if node.walk then return text .. " und " .. cfg.walkers .. " Fußgänger." end
    end
    return text .. ". Für Fußgänger fehlt noch ein Gehweg."
end)

Command("stop", function()
    cfg.on = false
    RemoveAll(walkers)
    return "Gestoppt."
end)

Command("clear", function()
    cfg.on = false
    RemoveAll(walkers)
    T.Remove(table.GetKeys(nodes))
    return "Alle Routen auf dieser Map gelöscht."
end)

local function SetCars(names)
    cfg.cars = names
    pool = nil
    if #names == 0 then return "Autos: alle auf Jeep-Basis." end
    return "Autos: " .. (#names > 8 and #names .. " Modelle" or table.concat(names, ", ")) .. "."
end

Command("car", function(ply)
    if not IsValid(ply) then return nil, true end

    local car = ply:GetVehicle()
    local name = CarName(IsValid(car) and car or ply:GetEyeTrace().Entity)
    if not name then return "Kein Auto auf Jeep-Basis. Setz dich rein oder sieh es direkt an.", true end

    if not table.RemoveByValue(cfg.cars, name) then table.insert(cfg.cars, name) end
    return SetCars(cfg.cars)
end)

Command("siren", function(ply)
    if not IsValid(ply) then return nil, true end

    local seat = ply:GetVehicle()
    local car = IsValid(seat) and (IsValid(seat:GetParent()) and seat:GetParent() or seat) or ply:GetEyeTrace().Entity
    if not IsCar(car) then return "Kein Fahrzeug. Setz dich rein oder sieh es direkt an.", true end
    return (T.Siren(car) and "Blaulicht erkannt: " or "Kein Blaulicht an: ") .. car:GetClass(), true
end)

Command("allcars", function()
    return SetCars({})
end)

local function Sanitize(fields, values, target)
    for _, field in ipairs(fields) do
        local value = values[field.key]
        if field.min then
            value = tonumber(value)
            if value and value == value then
                target[field.key] = math.Clamp(math.Round(value), field.min, field.max)
            end
        elseif isbool(value) then
            target[field.key] = value
        end
    end
end

local function Choose(op, selected, all, current)
    local active = {}

    for name in pairs(all) do
        local on = #current == 0 or table.HasValue(current, name)
        if selected[name] then on = op ~= "off" elseif op == "only" then on = false end
        if on then table.insert(active, name) end
    end

    return active
end

local function SendActive(ply)
    local active, walking = {}, {}
    for walker in pairs(walkers) do
        if IsValid(walker) then table.insert(walking, walker:GetPos()) end
    end
    for car in pairs(cars) do
        if IsValid(car) then
            table.insert(active, {
                name = car.VehicleName,
                pos = car:GetPos(),
                yaw = car:GetAngles().y + 90,
                speed = car:GetVelocity():Length()
            })
        end
    end

    net.Start("hl2_traffic_cars")
    net.WriteTable(active)
    net.WriteTable(walking)
    net.Send(ply)
end

net.Receive("hl2_traffic_admin", function(_, ply)
    if not ply:IsAdmin() then
        ply:ChatPrint("[Traffic] Nur für Admins.")
        return
    end

    local op, data = net.ReadString(), net.ReadTable()
    if op == "map" then
        SendActive(ply)
        return
    end

    if op == "general" or op == "start" then
        Sanitize(T.GeneralFields, data, cfg)
        if table.Count(cars) > cfg.max then RemoveAll(cars) end
        for car in pairs(cars) do
            if IsValid(car) then car:Fire(cfg.lock and "Lock" or "Unlock") end
        end

        if op == "start" then
            concommand.Run(ply, "hl2_traffic_start", {}, "")
            return
        end
    elseif op == "people" then
        Sanitize(T.PeopleFields, data, cfg)
        if table.Count(walkers) > cfg.walkers then RemoveAll(walkers) end
        RemoveDrivers()
        Send({})
    elseif op ~= "open" then
        local all, selected = data.people and player_manager.AllValidModels() or T.Jeeps(), {}
        for _, name in ipairs(data.names) do
            if all[name] then selected[name] = true end
        end

        if op == "tune" then
            for name in pairs(selected) do
                cfg.tune[name] = table.Copy(T.CarDefaults)
                Sanitize(T.CarFields, data.values, cfg.tune[name])
            end
            pool = nil
            RemoveDrivers()
        else
            local active = Choose(op, selected, all, data.people and cfg.people or cfg.cars)
            if #active == 0 then
                ply:ChatPrint("[Traffic] Mindestens " .. (data.people and "eine Figur" or "ein Auto") .. " muss an bleiben.")
            elseif data.people then
                cfg.people = active
                RemoveAll(walkers)
                RemoveDrivers()
            else
                SetCars(#active == table.Count(all) and {} or active)
                RemoveAll(cars)
            end
        end
    end

    if op ~= "open" then Save() end
    SendConfig(ply, op == "open")
end)
