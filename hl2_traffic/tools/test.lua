local root = arg[0]:match("^(.*)tools/test%.lua$") or "./"
local now, timers, commands, wire, entities, players = 0, {}, {}, {}, {}, {}
local world, files, undone = nil, {}, nil

local V = {}
V.__index = V
local function Vec(x, y, z) return setmetatable({ x = x, y = y, z = z }, V) end
V.__add = function(a, b) return Vec(a.x + b.x, a.y + b.y, a.z + b.z) end
V.__sub = function(a, b) return Vec(a.x - b.x, a.y - b.y, a.z - b.z) end
V.__mul = function(a, n) return Vec(a.x * n, a.y * n, a.z * n) end
function V:Dot(b) return self.x * b.x + self.y * b.y + self.z * b.z end
function V:Length() return math.sqrt(self:Dot(self)) end
function V:DistToSqr(b) local d = self - b return d:Dot(d) end
function V:Distance(b) return (self - b):Length() end
function V:GetNormalized() local l = self:Length() return l == 0 and Vec(0, 0, 0) or self * (1 / l) end
function V:Angle() return { y = math.deg(math.atan2(self.y, self.x)) } end

local E = {}
E.__index = E
local function Entity(kind, pos)
    local e = setmetatable({ kind = kind, pos = pos, yaw = 0, v = 0, thr = 0, steer = 0, nw = {}, chat = {}, valid = true }, E)
    entities[e] = true
    return e
end
function E:IsVehicle() return self.kind == "car" end
function E:IsPlayer() return self.kind == "player" end
function E:IsNPC() return false end
function E:IsAdmin() return self.admin ~= false end
function E:GetMoveType() return self.kind == "prop" and 6 or 0 end
function E:GetPos() return self.pos end
function E:WorldSpaceCenter() return self.pos + Vec(0, 0, 35) end
function E:Heading() local a = math.rad(self.yaw + 90) return Vec(math.cos(a), math.sin(a), 0) end
function E:GetVelocity() return self:Heading() * self.v end
function E:WorldToLocal(p)
    local d, f = p - self.pos, self:Heading()
    return Vec(d.x * f.y - d.y * f.x, d:Dot(f), d.z)
end
function E:SetPos(p) self.pos = Vec(p.x, p.y, 0) end
function E:SetAngles(a) self.yaw = a.y end
function E:SetThrottle(t) self.thr = t end
function E:SetSteering(s) self.steer = s end
function E:SetHandbrake(b) self.brake = b end
function E:StartEngine(b) self.engine = b end
function E:IsEngineStarted() return self.engine end
function E:GetPhysicsObject() return { valid = true, Wake = function() end } end
function E:Remove() self.valid = false entities[self] = nil end
function E:GetVehicle() return self.veh end
function E:GetEyeTrace() return { Entity = self.looksAt } end
function E:SetModel(m) self.model = m end
function E:GetModel() return self.model end
function E:SetNWInt(k, v) self.nw[k] = v end
function E:GetNWInt(k) return self.nw[k] or 0 end
E.SetNWBool = E.SetNWInt
function E:ChatPrint(t) self.chat[#self.chat + 1] = t end
function E:GetInfoNum(k, d) return self.info and self.info[k] or d end
for _, name in ipairs({ "SetKeyValue", "Spawn", "Activate", "SetVehicleClass", "Fire" }) do E[name] = function() end end

local function Copy(t)
    if type(t) ~= "table" or getmetatable(t) == V then return t end
    local c = {}
    for k, v in pairs(t) do c[k] = Copy(v) end
    return c
end

local function Realm(client)
    local cursor = 0
    local env = setmetatable({ CLIENT = client, SERVER = not client }, { __index = _G })
    local function Write(v) wire[#wire + 1] = v end
    local function Bits(v, bits) assert(v >= 0 and v < 2 ^ bits, "overflow") Write(v) end
    local function Read() cursor = cursor + 1 return wire[cursor] end
    env.AddCSLuaFile = function() end
    env.Vector, env.Color, env.Angle = Vec, function() end, function(p, y, r) return { p = p, y = y, r = r } end
    env.IsValid = function(e) return type(e) == "table" and e.valid == true end
    env.CurTime = function() return now end
    env.MOVETYPE_VPHYSICS = 6
    env.math = setmetatable({
        Clamp = function(v, a, b) return math.max(a, math.min(b, v)) end,
        Round = function(v) return math.floor(v + 0.5) end
    }, { __index = math })
    env.table = setmetatable({
        HasValue = function(t, x) for _, v in pairs(t) do if v == x then return true end end return false end,
        GetKeys = function(t) local k = {} for key in pairs(t) do k[#k + 1] = key end return k end,
        Count = function(t) local n = 0 for _ in pairs(t) do n = n + 1 end return n end,
        RemoveByValue = function(t, x) for k, v in ipairs(t) do if v == x then table.remove(t, k) return k end end return false end,
        IsEmpty = function(t) return next(t) == nil end
    }, { __index = table })
    env.net = {
        Start = function() wire = {} end, Broadcast = function() world.cl.receive() end, Send = function() world.cl.receive() end,
        SendToServer = function() end, WriteUInt = Bits, WriteBool = Write, WriteVector = Write,
        ReadUInt = Read, ReadBool = Read, ReadVector = Read,
        Receive = function(_, f) env.receive = function(...) cursor = 0 f(...) end end
    }
    env.util = {
        AddNetworkString = function() end, TableToJSON = Copy, JSONToTable = function(t) return type(t) == "table" and Copy(t) or nil end,
        TraceLine = function(d) return { Hit = true, HitPos = Vec(d.start.x, d.start.y, 0) } end,
        TraceHull = function(d)
            local dir, best, hit = d.endpos - d.start, 1, nil
            local len = dir:Length()
            dir = dir:GetNormalized()
            for e in pairs(entities) do
                local rel = e:WorldSpaceCenter() - d.start
                local along = rel:Dot(dir)
                if e ~= d.filter and along > 0 and (rel - dir * along):Length() < 65 and (along - 40) / len < best then
                    best, hit = math.max((along - 40) / len, 0), e
                end
            end
            return { Fraction = best, Entity = hit }
        end
    }
    env.file = { CreateDir = function() end, Exists = function(p) return p ~= "models/fehlt.mdl" end, Read = function(p) return files[p] end, Write = function(p, d) files[p] = d end }
    env.game = { GetMap = function() return "test" end }
    env.hook = { Add = function() end }
    env.timer = { Create = function(name, delay, reps, f) timers[name] = { at = now + delay, delay = delay, reps = reps, f = f } end }
    env.concommand = { Add = function(name, f) commands[name] = f end, Run = function(p, name) commands[name](p) end }
    env.player = { GetAll = function() return players end }
    env.list = { Get = function() return {
        Jeep = { Class = "prop_vehicle_jeep_old", Model = "models/buggy.mdl", KeyValues = { vehiclescript = "x" } },
        Jalopy = { Class = "prop_vehicle_jeep", Model = "models/vehicle.mdl" },
        Fehlt = { Class = "prop_vehicle_jeep", Model = "models/fehlt.mdl" },
        Airboat = { Class = "prop_vehicle_airboat", Model = "models/airboat.mdl" }
    } end }
    env.ents = {
        Create = function(class) assert(class:find("^prop_vehicle_jeep")) return Entity("car", Vec(0, 0, 0)) end,
        FindInSphere = function(p, r) local t = {} for e in pairs(entities) do if e.pos:Distance(p) < r then t[#t + 1] = e end end return t end
    }
    env.undo = { Create = function() end, AddFunction = function(f) undone = f end, SetPlayer = function() end, Finish = function() end }
    env.language = { Add = function() end }
    return env
end

local function Load(env, file)
    setfenv(assert(loadfile(root .. file)), env)()
end

local function Boot()
    timers, commands, entities = {}, {}, {}
    world = { sv = Realm(false), cl = Realm(true) }
    Load(world.cl, "lua/autorun/hl2_traffic.lua")
    Load(world.sv, "lua/autorun/hl2_traffic.lua")
    world.sv.TOOL = { ClientConVar = {} }
    Load(world.sv, "lua/weapons/gmod_tool/stools/hl2_traffic.lua")
    return world.sv.HL2Traffic, world.sv.TOOL
end

local function Step(seconds, each)
    for _ = 1, seconds / 0.02 do
        now = now + 0.02
        for e in pairs(entities) do
            if e.kind == "car" and not e.manual then
                local acc = e.brake and -550 or (e.thr < 0 and -500 or e.thr * 350 - e.v * 0.15)
                e.v = math.max(e.v + acc * 0.02, 0)
                local lock = 50 - math.min(e.v / 1000, 1) * 32
                local rate = e.v / 118 * math.tan(math.rad(lock * e.steer))
                local grip = 550 / math.max(e.v, 1)
                e.yaw = e.yaw - math.deg(math.max(-grip, math.min(grip, rate))) * 0.02
                e.pos = e.pos + e:Heading() * e.v * 0.02
            end
        end
        for name, t in pairs(timers) do
            if now >= t.at then
                if t.reps == 1 then timers[name] = nil else t.at = t.at + t.delay end
                t.f()
            end
        end
        if each then each() end
    end
end

local function Count(t) local n = 0 for _ in pairs(t) do n = n + 1 end return n end
local function Synced(T)
    local other = world.cl.HL2Traffic.Nodes
    assert(Count(other) == Count(T.Nodes))
    for id, node in pairs(T.Nodes) do assert(table.concat(node.next, ",") == table.concat(other[id].next, ",")) end
end
local function OffRoute(T, pos)
    local best = math.huge
    for _, node in pairs(T.Nodes) do
        for _, id in ipairs(node.next) do
            local d = T.Nodes[id].pos - node.pos
            local f = math.max(0, math.min(1, (pos - node.pos):Dot(d) / d:Dot(d)))
            best = math.min(best, pos:Distance(node.pos + d * f))
        end
    end
    return best
end

math.randomseed(1)
local ply = Entity("player", Vec(1500, 1500, 0))
players = { ply }
local T, tool = Boot()
entities[ply] = true
tool.GetOwner = function() return ply end

local corners = { Vec(0, 0, 0), Vec(3000, 0, 0), Vec(3000, 3000, 0), Vec(0, 3000, 0) }
for _, p in ipairs(corners) do assert(tool:LeftClick({ HitPos = p })) end
assert(tool:LeftClick({ HitPos = Vec(20, 0, 0) }))
assert(Count(T.Nodes) == 4 and T.Nodes[4].next[1] == 1 and ply:GetNWInt("hl2_traffic_last") == 0)
Synced(T)

ply.admin = false
assert(not tool:LeftClick({ HitPos = Vec(9, 900, 0) }) and not tool:Reload({ HitPos = corners[1] }))
commands.hl2_traffic_clear(ply)
assert(Count(T.Nodes) == 4)
ply.admin = nil

for _, kmh in ipairs({ 30, 50, 80 }) do
    ply.info = { hl2_traffic_max = 1, hl2_traffic_speed = kmh }
    commands.hl2_traffic_start(ply)
    Step(3)
    local car = next(T.Cars)
    assert(car, "no car spawned")
    local off, dist, top = 0, 0, 0
    Step(180, function()
        off, dist, top = math.max(off, OffRoute(T, car.pos)), dist + car.v * 0.02, math.max(top, car.v)
    end)
    assert(car.valid and T.Cars[car], "car was removed at " .. kmh)
    assert(dist > 12000 and off < 250 and top < kmh * 10.94 * 1.1, "bad driving at " .. kmh)
    print(("%d km/h: %.1f Runden, max. %d Units neben der Linie"):format(kmh, dist / 12000, off))
end

local car = next(T.Cars)
local wall = Entity("prop", Vec(1500, 0, 0))
local gap, stopped = math.huge, false
Step(60, function()
    if not car.valid then return end
    gap = math.min(gap, car.pos:Distance(wall.pos))
    stopped = stopped or (car.v < 1 and gap < 500)
end)
assert(stopped and gap > 120, "did not stop for the obstacle")
assert(not car.valid, "stuck car must be replaced")
print(("Hindernis bei 80 km/h: hält mit %d Units Abstand"):format(gap))
wall:Remove()

ply.info = { hl2_traffic_max = 8, hl2_traffic_speed = 50 }
commands.hl2_traffic_start(ply)
Step(120)
assert(Count(T.Cars) >= 6 and Count(T.Cars) <= 8)
print("Dauerlauf mit 8 Autos: " .. Count(T.Cars) .. " aktiv")

local function Names()
    local names = {}
    for c in pairs(T.Cars) do names[c.VehicleName] = true end
    return names
end
local jalopy = Entity("car", Vec(1500, 1500, 0))
jalopy.manual, jalopy.model = true, "models/Vehicle.mdl"
ply.looksAt = wall
commands.hl2_traffic_car(ply)
assert(Count(T.Cars) >= 6 and ply.chat[#ply.chat]:find("Kein Auto"), "a miss must not touch the traffic")
ply.admin = false
ply.looksAt = jalopy
commands.hl2_traffic_car(ply)
assert(Count(T.Cars) >= 6)
ply.admin = nil
assert(tool:LeftClick({ HitPos = jalopy.pos, Entity = jalopy }) and Count(T.Nodes) == 4)
Step(30)
assert(Names().Jalopy and not Names().Jeep, "only the selected car may spawn")
assert(files["hl2_traffic/test.json"].cars[1] == "Jalopy")
local jeep = Entity("car", Vec(1500, 1700, 0))
jeep.manual, jeep.VehicleName = true, "Jeep"
ply.veh = jeep
commands.hl2_traffic_car(ply)
assert(ply.chat[#ply.chat]:find("Jalopy, Jeep"), "sitting in a car wins over looking at one")
ply.veh = nil
commands.hl2_traffic_car(ply)
Step(30)
assert(Names().Jeep and not Names().Jalopy, "second click must deselect")
commands.hl2_traffic_allcars(ply)
Step(60)
assert(Names().Jeep and Names().Jalopy)
jalopy:Remove()
jeep:Remove()
print("Autoauswahl: ansehen, drinsitzen, abwählen, alle")

ply.pos = Vec(90000, 0, 0)
Step(2)
assert(Count(T.Cars) == 0, "cars must vanish without players nearby")
ply.pos = Vec(1500, 1500, 0)
assert(files["hl2_traffic/test.json"].on and Count(files["hl2_traffic/test.json"].nodes) == 4)
T, tool = Boot()
tool.GetOwner = function() return ply end
assert(Count(T.Nodes) == 4)
world.sv.receive(0, ply)
Synced(T)
Step(3)
assert(Count(T.Cars) > 0, "traffic must resume after a map change")

tool:Reload({ HitPos = corners[2] })
assert(Count(T.Nodes) == 3 and #T.Nodes[1].next == 0)
Synced(T)
commands.hl2_traffic_clear(ply)
Step(2)
assert(Count(T.Nodes) == 0 and Count(T.Cars) == 0 and Count(files["hl2_traffic/test.json"].nodes) == 0)

tool:RightClick()
local ride = Entity("car", Vec(2000, 0, 0))
ride.manual = true
Step(2)
assert(Count(T.Nodes) == 0)
ply.veh = ride
local angle = 0
Step(30, function()
    angle = angle + 0.005
    ride.pos = Vec(math.cos(angle) * 2000, math.sin(angle) * 2000, 0)
end)
assert(ply.chat[#ply.chat]:find("Runde geschlossen"), "loop was not closed")
Synced(T)
for _, node in pairs(T.Nodes) do assert(#node.next == 1) end
print("Aufnahme: " .. Count(T.Nodes) .. " Punkte, Runde geschlossen")
ply.veh = nil
ride:Remove()

ply.pos = Vec(0, 0, 0)
ply.info = { hl2_traffic_max = 1, hl2_traffic_speed = 60 }
commands.hl2_traffic_start(ply)
Step(3)
car = next(T.Cars)
local off = 0
Step(120, function() off = math.max(off, OffRoute(T, car.pos)) end)
assert(car.valid and off < 150, "recorded route not followed")
print(("Aufgenommene Route: max. %d Units neben der Linie"):format(off))

undone()
assert(Count(T.Nodes) == 0)
Synced(T)
Step(1)
assert(Count(T.Cars) == 0)
print("Alles ok")
