local root = arg[0]:match("^(.*)tools/test%.lua$") or "./"
local now, timers, commands, wire, entities, players = 0, {}, {}, {}, {}, {}
local world, files, undone, channel = nil, {}, nil, nil
local panels, admin, kills = {}, nil, {}

local V = {}
V.__index = V
local function Vec(x, y, z) return setmetatable({ x = x, y = y, z = z }, V) end
V.__add = function(a, b) return Vec(a.x + b.x, a.y + b.y, a.z + b.z) end
V.__sub = function(a, b) return Vec(a.x - b.x, a.y - b.y, a.z - b.z) end
V.__mul = function(a, n) return Vec(a.x * n, a.y * n, a.z * n) end
V.__div = function(a, n) return a * (1 / n) end
function V:Cross(b) return Vec(self.y * b.z - self.z * b.y, self.z * b.x - self.x * b.z, self.x * b.y - self.y * b.x) end
function V:WithinAABox(a, b) return self.x >= a.x and self.x <= b.x and self.y >= a.y and self.y <= b.y and self.z >= a.z and self.z <= b.z end
function V:Dot(b) return self.x * b.x + self.y * b.y + self.z * b.z end
function V:Length() return math.sqrt(self:Dot(self)) end
function V:DistToSqr(b) local d = self - b return d:Dot(d) end
function V:Distance(b) return (self - b):Length() end
function V:GetNormalized() local l = self:Length() return l == 0 and Vec(0, 0, 0) or self * (1 / l) end
function V:Angle() return { y = math.deg(math.atan2(self.y, self.x)) } end

local E, W = {}, {}
E.__index = E
W.__index = function(_, k) return world.sv.ENT[k] or E[k] end
local function Entity(kind, pos)
    local e = setmetatable({ kind = kind, pos = pos, yaw = 0, v = 0, thr = 0, steer = 0, nw = {}, chat = {}, valid = true }, E)
    entities[e] = true
    return e
end
local function Walker()
    local w = Entity("walker", Vec(0, 0, 0))
    w.health, w.gaits = 0, {}
    w.loco = {
        SetDesiredSpeed = function(_, v) w.v = v end, ClearStuck = function() end, FaceTowards = function() end,
        Approach = function(_, goal) w.goal = goal end
    }
    w.Spawn = function() w:Initialize() w.thread = coroutine.create(function() w:RunBehaviour() end) end
    return setmetatable(w, W)
end
function E:Alive() return true end
function E:GetParent() return self.parent end
function E:GetClass() return self.kind end
function E:GetForward() local h = self:Heading() return Vec(h.y, -h.x, 0) end
function E:GetRight() return self:Heading() * -1 end
function E:IsNextBot() return self.kind == "walker" end
function E:StartActivity(act) self.gaits[#self.gaits + 1] = act end
function E:SetHealth(n) self.health = n end
function E:Health() return self.health end
function E:TakeDamageInfo(d) self.health = self.health - d.Damage if self.health <= 0 then self:OnKilled(d) else self:OnInjured(d) end end
function E:BecomeRagdoll(d) self.ragdoll = d self:Remove() end
function E:OBBMins() return Vec(-45, -110, -10) end
function E:OBBMaxs() return Vec(45, 110, 70) end
function E:LookupAttachment(name) return self.model ~= "models/vehicle.mdl" and name == "vehicle_driver_eyes" and 3 or 0 end
function E:GetAttachment(i) return i > 0 and { Pos = self.pos + Vec(0, 0, 60), Ang = { y = self.yaw, Forward = function() return self:Heading() end, Up = function() return Vec(0, 0, 1) end } } or nil end
function E:SetNotSolid(b) self.ghost = b end
function E:SetNoDraw(b) self.hidden = b end
function E:SetParent(p) self.offset = self.pos - p.pos end
function E:LookupSequence(name) return name end
function E:ResetSequence(name) self.sequence = name end
function E:DeleteOnRemove(e) self.child = e end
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
function E:SetPos(p) self.pos = Vec(p.x, p.y, self.kind == "prop_dynamic" and p.z or 0) end
function E:SetAngles(a) self.yaw = a.y end
function E:GetAngles() return { y = self.yaw } end
function E:SetThrottle(t) self.thr = t end
function E:SetSteering(s) self.steer = s end
function E:SetHandbrake(b) self.brake = b end
function E:StartEngine(b) self.engine = b end
function E:IsEngineStarted() return self.engine end
function E:GetPhysicsObject() return { valid = true, Wake = function() end } end
function E:Remove()
    self.valid = false
    entities[self] = nil
    if self.child then self.child:Remove() end
end
function E:GetVehicle() return self.veh end
function E:GetEyeTrace() return { Entity = self.looksAt } end
function E:SetModel(m) self.model = m end
function E:GetModel() return self.model end
function E:SetNWInt(k, v) self.nw[k] = v end
function E:GetNWInt(k) return self.nw[k] or 0 end
E.SetNWBool = E.SetNWInt
function E:GetNWBool(k) return self.nw[k] == true end
function E:InVehicle() return self.veh ~= nil end
function E:GetActiveWeapon() return self.weapon end
function E:ChatPrint(t) self.chat[#self.chat + 1] = t end
function E:GetDriver() return self.driver end
function E:SetSkin(n) self.skin = n end
function E:SkinCount() return 3 end
function E:SetColor(c) self.color = c end
function E:Fire(input) self.input = input end
for _, name in ipairs({ "SetKeyValue", "Spawn", "Activate", "SetVehicleClass" }) do E[name] = function() end end

local function Copy(t)
    if type(t) ~= "table" or getmetatable(t) == V then return t end
    local c = {}
    for k, v in pairs(t) do c[k] = Copy(v) end
    return c
end

local P = {}
P.__index = function(_, k) return P[k] or (k:find("^%u") and function() end or nil) end
function P:SetText(t) self.text = t end
function P:GetText() return self.text end
function P:SetVisible(v) self.visible = v end
function P:IsVisible() return self.visible end
function P:SetMinMax(a, b) self.min, self.max = a, b end
function P:SetMax(b) self.max = b end
function P:SetValue(v) self.value = self.min and math.max(self.min, math.min(self.max, v)) or v end
function P:GetValue() return self.value or "" end
function P:GetChecked() return self.value end
function P:Clear() self.lines, self.selected = {}, {} end
function P:GetLines() return self.lines end
function P:GetSelected() return self.selected end
function P:AddLine(...) local l = setmetatable({ cells = { ... }, Columns = {} }, P) table.insert(self.lines, l) return l end
function P:GetColumnText(i) return self.cells[i] end
function P:SetColumnText(i, t) self.cells[i] = t end
function P:Select(car)
    for _, l in ipairs(self.lines) do if l.key == car then self.selected = { l } self:OnRowSelected(1, l) return l end end
    error("no line for " .. car)
end
function P:SelectFirstItem() if self.lines[1] then self:Select(self.lines[1].key) end end
local function Find(text, nth)
    for _, p in ipairs(panels) do
        if p.text == text or p.class == text then nth = (nth or 1) - 1 if nth == 0 then return p end end
    end
    error("no panel " .. text)
end
local function Click(text, nth) Find(text, nth):DoClick() end
local function Each(name, ...)
    for _, p in ipairs(panels) do if rawget(p, name) then p[name](p, ...) end end
end

local function Realm(client)
    local cursor = 0
    local env = setmetatable({ CLIENT = client, SERVER = not client }, { __index = _G })
    local function Write(v) wire[#wire + 1] = v end
    local function Bits(v, bits) assert(v >= 0 and v < 2 ^ bits, "overflow") Write(v) end
    local function Read() cursor = cursor + 1 return wire[cursor] end
    env.receivers, env.hooks, env.shot, env.lines, env.marks, env.texts = {}, {}, nil, {}, {}, {}
    env.RealTime = function() return now end
    env.LocalPlayer = function() return admin end
    env.EyeAngles = function() return { y = 0 } end
    env.MOUSE_LEFT, env.MOUSE_RIGHT = 107, 108
    env.GetRenderTarget = function(name, w, h) return { GetName = function() return name end, Width = function() return w end, Height = function() return h end } end
    env.CreateMaterial = function() end
    env.render = { PushRenderTarget = function() end, PopRenderTarget = function() end, Clear = function() end, RenderView = function(v) env.shot = v end,
        ComputeLighting = function() return Vec(1, 0.2, 0) end, DrawQuad = function(a, b, c) env.quads = env.quads + 1 assert((b - a):Cross(c - b).z < 0, "stripes must face up") end,
        SetColorMaterial = function() end, DrawBeam = function() end, DrawSphere = function() env.spheres = env.spheres + 1 end }
    env.EyePos = function() return admin.pos end
    env.draw = { NoTexture = function() end, SimpleTextOutlined = function() end, SimpleText = function(t) env.texts[t] = true end, WordBox = function() end, RoundedBox = function() end }
    env.derma = { DefineSkin = function() end }
    env.surface = {
        CreateFont = function() end, DrawRect = function() end, DrawOutlinedRect = function() end,
        SetDrawColor = function() end, SetMaterial = function() end, DrawTexturedRect = function() end,
        DrawTexturedRectRotated = function(x, y, w, h, r) table.insert(env.lines, { x = x, y = y, w = w, r = r }) end,
        DrawPoly = function(p) table.insert(env.marks, p) end
    }
    env.isbool = function(v) return type(v) == "boolean" end
    env.HSVToColor = function(h) return h end
    env.SortedPairs = pairs
    env.NumModelSkins = function() return 3 end
    env.ScrW, env.ScrH = function() return 1920 end, function() return 1080 end
    env.RunConsoleCommand = function(name) commands[name](admin) end
    env.vgui = { Create = function(class)
        local part = setmetatable({}, P)
        local p = setmetatable({ class = class, valid = true, lines = {}, selected = {}, Label = part, TextArea = part, AddColumn = function() return setmetatable({ Header = part }, P) end }, P)
        panels[#panels + 1] = p
        return p
    end }
    env.AddCSLuaFile = function() end
    env.vector_up, env.DMG_VEHICLE = Vec(0, 0, 1), 16
    env.ACT_HL2MP_IDLE, env.ACT_HL2MP_WALK, env.ACT_HL2MP_RUN = "idle", "walk", "run"
    env.player_manager = { AllValidModels = function() return { male01 = "models/player/a/male_01.mdl", female01 = "models/player/a/female_01.mdl", gast = "models/gast.mdl" } end }
    env.DamageInfo = function()
        return setmetatable({}, { __index = function(_, k)
            local field = k:sub(4)
            return k:find("^Set") and function(d, v) rawset(d, field, v) end or k:find("^Get") and function(d) return rawget(d, field) end or nil
        end })
    end
    env.Vector, env.Color, env.Angle = Vec, function(r, g, b) return { r = r, g = g, b = b } end, function(p, y, r) return { p = p, y = y, r = r } end
    env.IsValid = function(e) return type(e) == "table" and e.valid == true end
    env.CurTime = function() return now end
    env.MOVETYPE_VPHYSICS = 6
    env.math = setmetatable({
        Clamp = function(v, a, b) return math.max(a, math.min(b, v)) end,
        Round = function(v) return math.floor(v + 0.5) end,
        Approach = function(v, to, by) return v < to and math.min(v + by, to) or math.max(v - by, to) end,
        Rand = function(a, b) return a + (b - a) * math.random() end
    }, { __index = math })
    env.table = setmetatable({
        Empty = function(t) for k in pairs(t) do t[k] = nil end end,
        HasValue = function(t, x) for _, v in pairs(t) do if v == x then return true end end return false end,
        Copy = Copy,
        GetKeys = function(t) local k = {} for key in pairs(t) do k[#k + 1] = key end return k end,
        Count = function(t) local n = 0 for _ in pairs(t) do n = n + 1 end return n end,
        RemoveByValue = function(t, x) for k, v in ipairs(t) do if v == x then table.remove(t, k) return k end end return false end,
        IsEmpty = function(t) return next(t) == nil end
    }, { __index = table })
    env.net = {
        Start = function(name) wire, channel = {}, name end,
        Broadcast = function() world.cl.receivers[channel]() end, Send = function() world.cl.receivers[channel]() end,
        SendToServer = function() world.sv.receivers[channel](0, admin) end,
        WriteUInt = Bits, WriteBool = function(v) assert(type(v) == "boolean") Write(v) end, WriteVector = Write, WriteString = Write,
        WriteTable = function(t) Write(Copy(t)) end,
        ReadUInt = Read, ReadBool = Read, ReadVector = Read, ReadString = Read, ReadTable = Read,
        Receive = function(name, f) env.receivers[name] = function(...) cursor = 0 f(...) end end
    }
    env.util = {
        AddNetworkString = function() end, TableToJSON = Copy, JSONToTable = function(t) return type(t) == "table" and Copy(t) or nil end,
        TraceLine = function(d) return { Hit = true, HitPos = Vec(d.start.x, d.start.y, world.height and world.height(d.start) or 0), HitNormal = Vec(0, 0, 1) } end,
        TraceHull = function(d)
            local dir, best, hit = d.endpos - d.start, 1, nil
            local len = dir:Length()
            dir = dir:GetNormalized()
            for e in pairs(entities) do
                local rel = e:WorldSpaceCenter() - d.start
                local along = rel:Dot(dir)
                if e ~= d.filter and not (d.filter.valid == nil and (e == d.filter[1] or e == d.filter[2])) and not e.ghost and along > 0 and (rel - dir * along):Length() < 65 and (along - 40) / len < best then
                    best, hit = math.max((along - 40) / len, 0), e
                end
            end
            return { Fraction = best, Entity = hit, Hit = hit ~= nil }
        end
    }
    env.file = { CreateDir = function() end, Exists = function(p) return p ~= "models/fehlt.mdl" end, Read = function(p) return files[p] end, Write = function(p, d) files[p] = d end }
    env.game = { GetMap = function() return "test" end }
    env.hook = { Add = function(event, id, f) env.hooks[event] = f end, Run = function(event, ...) kills[#kills + 1] = { event, ... } end }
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
        Create = function(class)
            if class == "hl2_traffic_walker" then return Walker() end
            if class == "prop_dynamic" then return Entity(class, Vec(0, 0, 0)) end
            assert(class:find("^prop_vehicle_jeep"))
            return Entity("car", Vec(0, 0, 0))
        end,
        Iterator = function() return ipairs(env.table.GetKeys(entities)) end,
        FindInSphere = function(p, r) local t = {} for e in pairs(entities) do if e.pos:Distance(p) < r then t[#t + 1] = e end end return t end
    }
    env.undo = { Create = function() end, AddFunction = function(f) undone = f end, SetPlayer = function() end, Finish = function() end }
    env.language = { Add = function() end, GetPhrase = function(t) return t end }
    return env
end

local function Load(env, file)
    setfenv(assert(loadfile(root .. file)), env)()
end

local function Boot()
    timers, commands, entities = {}, {}, {}
    panels = {}
    world = { sv = Realm(false), cl = Realm(true) }
    Load(world.cl, "lua/autorun/hl2_traffic.lua")
    Load(world.cl, "lua/autorun/client/hl2_traffic_menu.lua")
    Load(world.sv, "lua/autorun/hl2_traffic.lua")
    world.sv.TOOL = { GetClientNumber = function(self) return self.walk or 0 end }
    Load(world.sv, "lua/weapons/gmod_tool/stools/hl2_traffic.lua")
    world.sv.ENT = {}
    Load(world.sv, "lua/entities/hl2_traffic_walker.lua")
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
            elseif e.kind == "walker" and e.thread then
                e.goal = nil
                assert(coroutine.resume(e.thread))
                if e.goal and e.v > 0 then
                    local to = e.pos + (e.goal - e.pos):GetNormalized() * (e.v * 0.02)
                    local free = true
                    for o in pairs(entities) do
                        if o.kind == "prop" and o.pos:Distance(to) < 40 and o.pos:Distance(to) < o.pos:Distance(e.pos) then free = false end
                    end
                    if free then e.pos = to end
                end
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
local function Start(max, kmh)
    commands.hl2_traffic_menu()
    Find("Anzahl Autos"):SetValue(max)
    Find("Tempo (km/h)"):SetValue(kmh)
    Click("TRAFFIC STARTEN")
end
local function OffRoute(T, pos, walk)
    local best = math.huge
    for _, node in pairs(T.Nodes) do
        for _, id in ipairs(node.walk == walk and node.next or {}) do
            local d = T.Nodes[id].pos - node.pos
            local f = math.max(0, math.min(1, (pos - node.pos):Dot(d) / d:Dot(d)))
            best = math.min(best, pos:Distance(node.pos + d * f))
        end
    end
    return best
end

math.randomseed(1)
local ply = Entity("player", Vec(1500, 1500, 0))
players, admin = { ply }, ply
local T, tool = Boot()
entities[ply] = true
tool.GetOwner = function() return ply end

local corners = { Vec(0, 0, 0), Vec(3000, 0, 0), Vec(3000, 3000, 0), Vec(0, 3000, 0) }
for _, p in ipairs(corners) do assert(tool:LeftClick({ HitPos = p })) end
assert(tool:LeftClick({ HitPos = Vec(20, 0, 0) }))
assert(Count(T.Nodes) == 4 and T.Nodes[4].next[1] == 1 and ply:GetNWInt("hl2_traffic_last") == 0)
Synced(T)

local function Visible(weapon, recorded, veh)
    ply.weapon = weapon and { valid = true, GetClass = function() return weapon end, GetMode = function() return "hl2_traffic" end }
    ply.nw.hl2_traffic_rec, ply.veh, world.cl.spheres = recorded, veh, 0
    world.cl.hooks.PostDrawTranslucentRenderables()
    ply.weapon, ply.nw.hl2_traffic_rec, ply.veh = nil, nil, nil
    return world.cl.spheres > 0
end
assert(Visible("gmod_tool") and Visible("gmod_tool", true) and Visible("gmod_tool", true, {}), "routes must show with the tool and while recording in a car")
assert(not Visible() and not Visible("weapon_physgun", true) and not Visible("gmod_tool", false, {}), "routes must stay hidden without the tool")

ply.admin = false
assert(not tool:LeftClick({ HitPos = Vec(9, 900, 0) }) and not tool:Reload({ HitPos = corners[1] }))
commands.hl2_traffic_clear(ply)
commands.hl2_traffic_menu()
assert(Count(T.Nodes) == 4 and #panels == 0 and ply.chat[#ply.chat]:find("Nur für Admins"))
ply.admin = nil

for _, kmh in ipairs({ 30, 50, 80 }) do
    Start(1, kmh)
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

assert(ply.chat[#ply.chat]:find("fehlt noch ein Gehweg") and Count(T.Walkers) == 0)
local car = next(T.Cars)
local wall = Entity("prop", Vec(1500, 0, 0))
Step(40)
assert(car.valid, "cars must drive around a single obstacle")
local barrier = {}
for _, y in ipairs({ -240, -120, 120, 240 }) do barrier[#barrier + 1] = Entity("prop", Vec(1500, y, 0)) end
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
for _, b in ipairs(barrier) do b:Remove() end

Start(8, 50)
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

local map
for _, p in ipairs(panels) do if rawget(p, "OnMouseWheeled") then map = p end end
local cl = world.cl
local function Frame()
    now = now + 1
    Each("Think")
    cl.lines, cl.marks, cl.texts, cl.shot = {}, {}, {}, nil
    map:Paint(800, 600)
    cl.hooks.RenderScene()
end
local function InPicture(p)
    local o = cl.shot.ortho
    return (p.x - cl.shot.origin.x - o.left) / (o.right - o.left) * 800, 600 - (p.y - cl.shot.origin.y - o.top) / (o.bottom - o.top) * 600
end
local function HasLine(a, b)
    local x1, y1 = InPicture(a)
    local x2, y2 = InPicture(b)
    for _, l in ipairs(cl.lines) do
        if math.abs(l.x - (x1 + x2) / 2) < 0.01 and math.abs(l.y - (y1 + y2) / 2) < 0.01 and math.abs(l.w - math.sqrt((x2 - x1) ^ 2 + (y2 - y1) ^ 2)) < 0.01 then return true end
    end
end
Frame()
assert(cl.shot and #cl.marks == Count(T.Cars) + 1 and #cl.lines == 12)
for i, p in ipairs(corners) do
    local x, y = InPicture(p)
    assert(x > 0 and x < 800 and y > 0 and y < 600 and HasLine(p, corners[i % 4 + 1]), "route and picture must line up")
end
for c in pairs(T.Cars) do
    local x, y, hit = InPicture(c.pos)
    for _, m in ipairs(cl.marks) do hit = hit or math.abs((m[1].x * 7 + (m[2].x + m[3].x) / 2 * 11) / 18 - x) < 0.01 and math.abs((m[1].y * 7 + (m[2].y + m[3].y) / 2 * 11) / 18 - y) < 0.01 end
    assert(hit, "car marker is off")
end
Frame()
assert(not cl.shot, "the picture must only render on change")
map:OnMouseWheeled(1)
map.CursorPos = function() return 100, 100 end
map:OnMousePressed(107)
map:OnCursorMoved(180, 60)
map:OnMouseReleased()
map:OnCursorMoved(500, 500)
Frame()
assert(HasLine(corners[1], corners[2]) and HasLine(corners[2], corners[3]), "zoom and drag must keep both in line")
map:OnMousePressed(108)
Frame()
assert(InPicture(corners[3]) < 800)
print("Karte: Routen und " .. #cl.marks - 1 .. " Autos deckungsgleich mit dem Bild")
cl.texts = {}
Each("Paint", 100, 100)
assert(cl.texts["LÄUFT"] and cl.texts[Count(T.Cars) .. " / 8"] and cl.texts["50 KM/H"], "the overview must show live values")

local view = Find("DListView", 2)
Click("NUR DIESE", 2)
view:Select("Jalopy")
Click("NUR DIESE", 2)
Find("Tempo (0 = allgemein)"):SetValue(20)
Find("Häufigkeit"):SetValue(9)
Find("Skin (-1 = zufällig)"):SetValue(99)
Find("Zufällige Farbe"):SetValue(true)
Click("FÜR MARKIERTE ÜBERNEHMEN")
Step(40)
assert(Names().Jalopy and not Names().Jeep)
for c in pairs(T.Cars) do assert(c.v < 20 * 10.94 * 1.1 and c.color and c.skin == 2 and c.input == "Lock") end
assert(view:Select("Jalopy").cells[3] == "An" and view:Select("Jeep").cells[3] == "Aus")
assert(Find("Tempo (0 = allgemein)"):GetValue() == 0 and view:Select("Jalopy") and Find("Tempo (0 = allgemein)"):GetValue() == 20)
Click("AUS", 2)
assert(ply.chat[#ply.chat]:find("Mindestens ein Auto") and view:Select("Jalopy").cells[3] == "An")
view:Select("Jeep")
Click("AN", 2)
assert(view:Select("Jeep").cells[3] == "An" and view:Select("Fehlt").cells[3] == "Aus")

Find("Autos abschließen"):SetValue(false)
Click("EINSTELLUNGEN ÜBERNEHMEN")
Step(20)
local taken = next(T.Cars)
assert(taken.input ~= "Lock")
taken.driver, taken.brake, taken.thr = ply, false, 0
Step(15)
assert(T.Cars[taken] and taken.thr == 0, "a player must keep control of an entered car")

local function Raw(op, data)
    world.cl.net.Start("hl2_traffic_admin")
    world.cl.net.WriteString(op)
    world.cl.net.WriteTable(data)
    world.cl.net.SendToServer()
end
Raw("general", { max = 9999, speed = "x", stuck = 0 / 0, lock = "ja", nodes = {} })
Raw("tune", { names = { "Jeep", "Airboat", "Quatsch" }, values = { steer = -5, skin = 1e9 } })
Step(2)
local saved = files["hl2_traffic/test.json"]
assert(saved.max == 40 and saved.speed == 50 and saved.stuck == 10 and saved.lock == false and Count(saved.nodes) == 4)
assert(saved.tune.Jeep.steer == 25 and saved.tune.Jeep.skin == 31 and saved.tune.Jeep.gap == 150)
assert(not saved.tune.Airboat and not saved.tune.Quatsch and saved.tune.Jalopy.weight == 9)
print("Admin-Panel: allgemein, je Auto, an/aus, Einsteigen, Eingaben geprüft")
print("Autoauswahl: ansehen, drinsitzen, abwählen, alle")

ply.pos = Vec(90000, 0, 0)
Step(2)
assert(Count(T.Cars) == 0, "cars must vanish without players nearby")
ply.pos = Vec(1500, 1500, 0)
assert(files["hl2_traffic/test.json"].on and Count(files["hl2_traffic/test.json"].nodes) == 4)
saved = files["hl2_traffic/test.json"]
saved.walkers, saved.walkSpeed, saved.drivers, saved.people, saved.tune.Jeep.seatUp, saved.tune.Jeep.seatForward = nil, nil, nil, nil, nil, nil
T, tool = Boot()
tool.GetOwner = function() return ply end
assert(Count(T.Nodes) == 4 and T.Config.walkers == 10 and #T.Config.people == 15 and T.Config.tune.Jeep.seatUp == 0, "old saves must keep working")
world.sv.receivers.hl2_traffic(0, ply)
Synced(T)
Step(3)
assert(Count(T.Cars) > 0, "traffic must resume after a map change")

local function Walkers()
    local list = {}
    for w in pairs(T.Walkers) do list[#list + 1] = w end
    return list
end
T.Config.tune, T.Config.max = {}, 8
commands.hl2_traffic_start(ply)
tool.walk = 1
assert(tool:LeftClick({ HitPos = Vec(0, -40, 0) }) and Count(T.Nodes) == 5, "a footpath must not grab a road point")
undone()
local path = { Vec(0, -400, 0), Vec(1500, -600, 0), Vec(3000, -600, 0) }
for _, p in ipairs(path) do assert(tool:LeftClick({ HitPos = p })) end
assert(Count(T.Nodes) == 7 and #T.Nodes[1].next == 1 and #T.Nodes[5].next == 1 and #T.Nodes[6].next == 2 and #T.Nodes[7].next == 1, "footpaths are separate and lead both ways")
tool.walk = 0
assert(tool:LeftClick({ HitPos = Vec(1500, -1500, 0) }) and #T.Nodes[8].next == 0 and #T.Nodes[7].next == 1, "a road must not join a footpath")
undone()
Synced(T)
assert(world.cl.HL2Traffic.Nodes[6].walk and not world.cl.HL2Traffic.Nodes[1].walk)

Step(14)
assert(#Walkers() == 10, "pedestrians must fill up")
local spread, trip = 0, {}
for _, w in ipairs(Walkers()) do trip[w] = { last = w.pos, dist = 0 } end
Step(150, function()
    for w, t in pairs(trip) do
        if w.valid then
            spread = math.max(spread, OffRoute(T, w.pos, true))
            t.dist, t.last = t.dist + w.pos:Distance(t.last), w.pos
        end
    end
end)
local alive = 0
for w, t in pairs(trip) do
    if w.valid then
        alive = alive + 1
        assert(t.dist > 3000, "a pedestrian got stuck")
    end
end
assert(alive == 10 and spread < 60, "pedestrians left the footpath")
print(("Fußgänger: %d laufen hin und zurück, max. %d Units neben dem Weg"):format(alive, spread))

local pole = Entity("prop", T.Nodes[6].pos + Vec(700, -20, 0))
Step(120)
for w in pairs(trip) do assert(w.valid, "pedestrians must get around an obstacle") end
pole:Remove()

local shooter = Entity("player", Vec(1500, -600, 0))
local before = {}
for _, w in ipairs(Walkers()) do before[w] = w.pos:Distance(shooter.pos) end
world.sv.hooks.EntityFireBullets(shooter)
Step(4)
for w, dist in pairs(before) do
    if dist < 1400 then
        assert(w.pos:Distance(shooter.pos) > dist and (w.v == 220 and w.gaits[#w.gaits] == "run" or w.pos:Distance(shooter.pos) > 1400), "pedestrians must flee from shots")
    end
end
Step(20)
for _, w in ipairs(Walkers()) do assert(w.v < 120, "pedestrians must calm down") end
shooter:Remove()

local victim, witness = Walkers()[1], Walkers()[2]
local racer = Entity("car", victim.pos)
racer.manual, racer.driver = true, ply
Step(0.3)
assert(victim.valid, "a parked car must not kill")
racer.pos, racer.v = victim.pos + Vec(0, -80, 0), 600
Step(0.22)
assert(victim.ragdoll and not T.Walkers[victim] and #kills == 0 and victim.ragdoll.Damage == 50, "a fast car must run a pedestrian over without a paid NPC kill")
racer:Remove()
print("Fußgänger: weichen aus, fliehen vor Schüssen, werden überfahren")

T.Config.walkers = 0
for w in pairs(T.Walkers) do w:Remove() end
Step(1)
local driven, seated = nil, 0
for c, state in pairs(T.Cars) do
    if c.model == "models/buggy.mdl" then
        driven, seated = c, seated + 1
        assert(state.driver.valid and state.driver.ghost and state.driver.sequence == "drive_jeep" and state.driver.offset.z == 28)
    else
        assert(not state.driver, "no seat, no driver")
    end
end
assert(seated > 0)
local figure = T.Cars[driven].driver
driven.driver = ply
Step(0.2)
assert(figure.valid and figure.hidden, "the figure must hide while a player drives")
driven.driver = nil
Step(0.2)
assert(not figure.hidden)

local near = Entity("walker", driven.pos + driven:Heading() * 420)
near.OBBMins = nil
local closest = math.huge
Step(6, function() if driven.valid then closest = math.min(closest, driven.pos:Distance(near.pos)) end end)
assert(closest > 100, "cars must brake for pedestrians")
near:Remove()

panels = {}
commands.hl2_traffic_menu()
Find("Fahrer tiefer / höher"):SetValue(10)
Find("DListView", 2):Select("Jeep")
Find("Fahrer tiefer / höher"):SetValue(10)
Click("FÜR MARKIERTE ÜBERNEHMEN")
Step(0.3)
for c, state in pairs(T.Cars) do if state.driver then assert(state.driver.offset.z == 38 and state.driver ~= figure) end end
assert(not figure.valid)
local people = Find("DListView", 1)
assert(people:Select("gast").cells[3] == "Aus" and people:Select("male01").cells[3] == "An")
people:Select("gast")
Click("NUR DIESE", 1)
assert(#T.Config.people == 1 and T.Config.people[1] == "gast" and people:Select("male01").cells[3] == "Aus")
people:Select("gast")
Click("AUS", 1)
assert(ply.chat[#ply.chat]:find("Mindestens eine Figur") and #T.Config.people == 1)
Find("Anzahl Fußgänger"):SetValue(5)
Find("Geh-Tempo (km/h)"):SetValue(5)
Find("Fahrer in den Autos"):SetValue(false)
Click("FUSSGÄNGER ÜBERNEHMEN")
Step(10)
assert(#Walkers() == 5 and Walkers()[1].model == "models/gast.mdl")
for _, state in pairs(T.Cars) do assert(not (state.driver and state.driver.valid)) end
Raw("people", { walkers = 1e9, walkSpeed = "x", drivers = 3 })
Raw("only", { people = true, names = { "models/boese.mdl", "male01" } })
assert(T.Config.walkers == 40 and T.Config.walkSpeed == 5 and T.Config.drivers == false and #T.Config.people == 1 and T.Config.people[1] == "male01")
Step(1)
now = now + 1
Each("Think")
world.cl.texts = {}
Each("Paint", 800, 600)
assert(world.cl.texts[#Walkers() .. " / 40"] and world.cl.texts["FUSSGÄNGER"], "the panel must show the pedestrians")

tool.walk = 1
tool:RightClick()
local start = Count(T.Nodes)
for i = 0, 400 do
    local a = i / 380 * math.pi * 2
    ply.pos = Vec(1500 + math.cos(a) * 500, 1500 + math.sin(a) * 500, 0)
    Step(0.1)
end
assert(ply.chat[#ply.chat]:find("Runde geschlossen") and Count(T.Nodes) > start + 15, "walking must record a footpath")
for id = start + 1, Count(T.Nodes) do assert(T.Nodes[id].walk and #T.Nodes[id].next == 2) end
undone()
ply.pos = Vec(1500, 1500, 0)
commands.hl2_traffic_stop(ply)
assert(#Walkers() == 0 and Count(T.Cars) == 0)
T.Remove({ 5, 6, 7 })
tool.walk = 0
Synced(T)
print("Fahrer sitzen, Sitz, Figuren und Gehweg-Aufnahme geprüft")

tool:Reload({ HitPos = corners[2] })
assert(Count(T.Nodes) == 3 and #T.Nodes[1].next == 0)
Synced(T)
Click("ALLE ROUTEN LÖSCHEN")
assert(Count(T.Nodes) == 3, "one click must not delete anything")
now = now + 5
Each("Think")
Click("ALLE ROUTEN LÖSCHEN")
assert(Count(T.Nodes) == 3, "the confirmation must expire")
Each("Think")
Click("WIRKLICH ALLE LÖSCHEN?")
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
Start(1, 60)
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

local function Road(...)
    tool.walk = 0
    for _, p in ipairs({ ... }) do assert(tool:LeftClick({ HitPos = p })) end
    ply:SetNWInt("hl2_traffic_last", 0)
end
local function Path(...)
    tool.walk = 1
    for _, p in ipairs({ ... }) do assert(tool:LeftClick({ HitPos = p })) end
    ply:SetNWInt("hl2_traffic_last", 0)
end
local function Fresh(max)
    commands.hl2_traffic_stop(ply)
    for w in pairs(entities) do if w ~= ply then w:Remove() end end
    T.Config.max, T.Config.speed, T.Config.tune, T.Config.cars = max, 50, {}, {}
    commands.hl2_traffic_start(ply)
end
local function Overlap(a, b)
    for x = -40, 40, 40 do for y = -100, 100, 25 do
        local rel = b:WorldToLocal(a.pos + a:GetForward() * x + a:Heading() * y)
        if math.abs(rel.x) < 40 and math.abs(rel.y) < 100 then return true end
    end end
end

world.height = function(p) return math.abs(p.y) > 130 and math.abs(p.y) < 700 and 8 or 0 end
Road(corners[1], corners[2], corners[3], corners[4], corners[1])
Path(Vec(1500, -500, 8), Vec(1500, -200, 8), Vec(1500, 60, 0), Vec(1500, 500, 8))
Path(Vec(200, -300, 8), Vec(2800, -290, 8))
Step(1)
local zebra = T.Crossings[1]
assert(#T.Crossings == 1 and zebra.hi - zebra.lo == 288 and math.abs(zebra.mid.y) < 1 and #world.cl.HL2Traffic.Crossings == 1, "a footpath across a road must become a crosswalk from curb to curb")
world.cl.quads = 0
world.cl.hooks.PostDrawOpaqueRenderables()
assert(world.cl.quads == 6)
T.Config.walkers, T.Config.walkSpeed = 8, 7
Fresh(5)
local crossed, held, waited, lost, seen = 0, 0, 0, 0, {}
Step(400, function()
    for w in pairs(T.Walkers) do
        local on = w.valid and math.abs(w.pos.y) < 100
        if on and not seen[w] then crossed = crossed + 1 end
        if w.valid and w.Hold > now then held = held + 0.02 end
        seen[w] = on
        assert(not w.ragdoll, "a pedestrian was hit on the crosswalk")
    end
    for c, state in pairs(T.Cars) do
        local dist = 1500 - c.pos.x
        if c.valid and math.abs(c.pos.y) < 150 and dist > 100 and dist < 350 and c.v < 5 then waited = waited + 0.02 end
        if not c.valid and not c.counted then c.counted, lost = true, lost + 1 end
    end
end)
assert(crossed > 15 and held > 3 and waited > 10 and lost == 0, ("crosswalk: %d crossed, %d held, %d waited, %d lost"):format(crossed, held, waited, lost))
print(("Zebrastreifen: %d Übergänge, keiner angefahren, Autos warten %d s, Fußgänger %d s"):format(crossed, waited, held))

T.Config.walkers = 0
Fresh(1)
Step(4)
local function Ahead(x)
    car = next(T.Cars)
    car.pos, car.yaw, car.v = Vec(x, 0, 0), -90, 400
    local state = T.Cars[car]
    state.prev, state.from, state.node, state.after, state.shift, state.wait, state.moved = 4, 1, 2, 3, 0, 0, now
    state.pulled, state.around = nil, nil
    return state
end
Ahead(700)
ply.pos = Vec(1500, 0, 0)
Step(25)
assert(car.valid and car.v < 1 and car.pos.x > 1150 and car.pos.x < 1400, "cars must stop for a player on the crosswalk and stay")
ply.pos = Vec(1500, 1500, 0)
Step(3)
assert(car.v > 100, "cars must go on once the crosswalk is free")

local function Emergency(pos, yaw)
    local e = Entity("car", pos)
    e.manual, e.yaw, e.on = true, yaw, true
    e.GetEMSEnabled = function() return e.on end
    return e
end
for _, on in ipairs({ true, false }) do
    Ahead(300)
    local rescue, side, slowest, touched = Emergency(Vec(-1500, 0, 0), -90), 0, 1e9, false
    rescue.on, rescue.v = on, 700
    Step(6, function()
        rescue.pos = rescue.pos + Vec(rescue.v * 0.02, 0, 0)
        if car.pos.x < 2500 then side, slowest = math.max(side, -car.pos.y), math.min(slowest, car.v) end
        touched = touched or Overlap(rescue, car)
    end)
    if on then
        assert(side > 80 and slowest < 5 and not touched, "cars must pull over for a siren")
        rescue:Remove()
        Step(4)
        assert(car.valid and car.v > 100 and car.pos.y > -40, "cars must return to the lane")
    else
        assert(side < 40 and slowest > 100, "no siren, no reaction")
        rescue:Remove()
    end
end

Ahead(300)
local police = Emergency(Vec(-600, 0, 0), -90)
police.v = 600
Step(30, function()
    if police.pos.x > car.pos.x - 330 then police.v = 0 end
    police.pos = police.pos + Vec(police.v * 0.02, 0, 0)
end)
assert(car.valid and car.v < 1 and police.v == 0, "a stopped car must stay while the siren is behind it")
police.on = false
Step(5)
assert(car.v > 100, "the car may go when the siren is off")
police:Remove()

for _, yaw in ipairs({ -90, 0 }) do
    Ahead(300)
    local scene, touched = Emergency(Vec(1100, 0, 0), yaw), false
    Step(14, function() touched = touched or Overlap(scene, car) end)
    assert(car.valid and not touched and (car.pos.x > 1500 or car.pos.y > 500), "cars must drive around an emergency scene")
    Ahead(300)
    local walls = {}
    for _, y in ipairs({ -240, -120, 120, 240 }) do walls[#walls + 1] = Entity("prop", Vec(1100, y, 0)) end
    Step(25)
    assert(car.valid and car.v < 1 and car.pos.x < 1000, "cars must queue at a blocked emergency scene")
    for _, w in ipairs(walls) do w:Remove() end
    scene:Remove()
end

Ahead(300)
local crossing, nearest = Emergency(Vec(1400, -2200, 0), 0), 1e9
crossing.v = 700
Step(5, function()
    crossing.pos = crossing.pos + Vec(0, 14, 0)
    nearest = math.min(nearest, crossing.pos:Distance(car.pos))
end)
assert(nearest > 230, "cars must let a crossing siren pass")
crossing:Remove()
Step(3)
assert(car.valid and car.v > 100)

local function Photon(mode) return function() return { valid = true, GetChannelMode = function(_, channel) return channel == "Emergency.Warning" and mode or "OFF" end } end end
local function Is(value) return function() return value end end
local function Broken() error("attempt to call field 'is_ELSLightsOn' (a nil value)") end
for _, case in ipairs({
    { { GetEMSEnabled = Is(true) }, { GetEMSEnabled = Is(false) } },
    { { GetSirenMode = Is(0) }, { GetSirenMode = Is(-1) } },
    { { GetSirenState = Is(1) }, { GetSirenState = Is(0) } },
    { { SirenIsOn = true }, { SirenIsOn = false } },
    { { VC_getELSLightsOn = Is(true) }, { VC_getELSLightsOn = Is(false) } },
    { { VC_getELSSoundOn = Is(true) }, { VC_getELSSoundOn = Is(false) } },
    { { VC_getELSLightsOn = Is(false), GetPhotonController = Photon("MODE3") }, { GetPhotonController = Photon("OFF") } },
    { { VC_getELSLightsOn = Broken, VC_getELSSoundOn = Broken, GetPhotonController = Photon("MODE1") }, { VC_getELSLightsOn = Broken, VC_getELSSoundOn = Broken, GetPhotonController = Photon("OFF") } },
    { { IsEMV = Is(true), ELS_Siren = Is(false), ELS_Lights = Is(true) }, { IsEMV = Is(false), ELS_Siren = Is(true) } }
}) do assert(T.Siren(case[1]) and not T.Siren(case[2])) end
local seat = Entity("car", Vec(1500, 1500, 0))
seat.parent = Emergency(Vec(1500, 1500, 0), 0)
seat.manual, ply.veh = true, seat
commands.hl2_traffic_siren(ply)
assert(ply.chat[#ply.chat]:find("Blaulicht erkannt") and car.valid)
ply.veh = nil
seat.parent:Remove()
seat:Remove()
print("Einsatzfahrzeuge: Platz machen, Kontrolle, Einsatzstelle, Kreuzung und alle Blaulicht-Systeme geprüft")

Raw("people", { stripes = false })
assert(world.cl.HL2Traffic.Stripes == false)
Raw("general", { siren = 0 })
Ahead(300)
local ignored = Emergency(Vec(-900, 0, 0), -90)
ignored.v = 700
Step(2, function() ignored.pos = ignored.pos + Vec(14, 0, 0) end)
assert(not T.Cars[car].pulled, "range 0 must switch the detection off")
print("Alles ok")
