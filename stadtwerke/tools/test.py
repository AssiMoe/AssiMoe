import json
import pathlib
import sqlite3

from lupa.luajit21 import LuaRuntime

LUA = pathlib.Path(__file__).resolve().parent.parent / "lua"
db = sqlite3.connect(":memory:", isolation_level=None)
db.row_factory = sqlite3.Row


def plain(value):
    if type(value).__name__ != "_LuaTable":
        return value
    keys = list(value.keys())
    if keys == list(range(1, len(keys) + 1)):
        return [plain(value[k]) for k in keys]
    return {k: plain(value[k]) for k in keys}


def boot():
    lua = LuaRuntime(unpack_returned_tuples=True)

    def query(text):
        rows = db.execute(text).fetchall()
        return lua.table_from([lua.table_from({k: str(r[k]) for k in r.keys()}) for r in rows]) if rows else None

    lua.globals().py = lua.table_from({
        "query": query,
        "json": lambda value: json.dumps(plain(value)),
        "parse": lambda text: lua.table_from(json.loads(text)) if text.startswith("{") else None,
        "read": lambda path: (LUA / path).read_text(encoding="utf-8"),
    })
    lua.execute(r"""
SERVER, CLIENT = true, false
NULL = { IsValid = function() return false end }
now, hooks, commands, timers, receivers, notes, world, players, mapEnts = 1000, {}, {}, {}, {}, {}, {}, {}, {}
SOLID_VPHYSICS, SOLID_BBOX, MOVETYPE_NONE, SIMPLE_USE, TRANSMIT_ALWAYS, IN_ATTACK, RENDERGROUP_BOTH, PLAYER_ATTACK1 = 1, 2, 3, 4, 5, 6, 7, 8
function CurTime() return now end
function IsValid(v) return type(v) == "table" and v.IsValid ~= nil and v:IsValid() end
function isentity(v) return type(v) == "table" and v.IsValid ~= nil end
function Color(r, g, b) return { r = r, g = g, b = b } end
function AddCSLuaFile() end
function ErrorNoHalt(text) error(text) end
function include(path) return assert(loadstring(py.read(path), "@" .. path))() end
function string.Trim(t) return (t:match("^%s*(.-)%s*$")) end
function SortedPairs(t) local k, i = table.GetKeys(t), 0 return function() i = i + 1 return k[i], t[k[i]] end end
function table.GetKeys(t) local k = {} for key in pairs(t) do k[#k + 1] = key end table.sort(k) return k end

local vector = {}
vector.__index = vector
vector.__add = function(a, b) return Vector(a.x + b.x, a.y + b.y, a.z + b.z) end
vector.__sub = function(a, b) return Vector(a.x - b.x, a.y - b.y, a.z - b.z) end
vector.__mul = function(a, b) return Vector(a.x * b, a.y * b, a.z * b) end
vector.__tostring = function(a) return string.format("%f %f %f", a.x, a.y, a.z) end
function vector:DistToSqr(o) local d = self - o return d.x ^ 2 + d.y ^ 2 + d.z ^ 2 end
function Vector(x, y, z)
    if type(x) == "string" then
        local a, b, c = x:match("^(%S+) (%S+) (%S+)$")
        x, y, z = tonumber(a), tonumber(b), tonumber(c)
    end
    return setmetatable({ x = x or 0, y = y or 0, z = z or 0 }, vector)
end
Angle = Vector

local entity = {}
function entity:IsValid() return not self.removed end
function entity:Remove() self.removed = true end
function entity:GetClass() return self.class end
function entity:SetModel(m) self.model = m end
function entity:GetModel() return self.model end
function entity:SetPos(p) self.pos = p end
function entity:GetPos() return self.pos end
function entity:SetAngles(a) self.ang = a end
function entity:GetAngles() return self.ang end
function entity:GetParent() return self.parent or NULL end
function entity:IsVehicle() return self.vehicle or false end
function entity:IsPlayer() return self.player or false end
function entity:MapCreationID() return self.mapid or -1 end
function entity:WorldToLocal(p) return p - self.pos end
function entity:OBBMins() return Vector(-40, -100, 0) end
function entity:OBBMaxs() return Vector(40, 100, 60) end
function entity:GetModelBounds() return Vector(-30, -5, -10), Vector(30, 5, 10) end
function entity:WorldSpaceAABB() return self.pos, self.pos end
function entity:getDoorOwner() return self.owner end
function entity:EntIndex() return self.index end
function entity:NetworkVar(_, _, name) self["Set" .. name] = function(s, v) s["nw" .. name] = v end self["Get" .. name] = function(s) return s["nw" .. name] end end
for _, name in ipairs({ "EmitSound", "PhysicsInit", "SetMoveType", "SetSolid", "SetUseType", "NextThink", "SetHoldType", "SetNextPrimaryFire", "SetNextSecondaryFire", "SendWeaponAnim" }) do entity[name] = function() end end
function entity:GetPhysicsObject() return NULL end
function entity:Spawn() if self.Initialize then self:Initialize() end end

local classes = {}
local function load(kind, name, path)
    _G[kind] = { Primary = {}, Secondary = {} }
    include(path)
    classes[name], _G[kind] = _G[kind], nil
end
function make(class, fields)
    local ent = setmetatable(fields or {}, { __index = function(_, key)
        local own = classes[class] and classes[class][key]
        if own ~= nil then return own end
        return entity[key]
    end })
    ent.class, ent.index = class, #world + 1
    world[#world + 1] = ent
    ent.pos = ent.pos or Vector()
    ent.ang = ent.ang or Angle()
    if ent.SetupDataTables then
        ent:SetupDataTables()
        ent.nwBroken, ent.nwWorker, ent.nwItem, ent.nwCount, ent.nwDone, ent.nwNumber = false, NULL, "", 0, 0, 0
    end
    return ent
end
ents = {
    Create = function(class) return make(class) end,
    FindByClass = function(class) local l = {} for _, e in ipairs(world) do if e.class == class and e:IsValid() then l[#l + 1] = e end end return l end,
    FindInBox = function() return blocked or {} end,
    GetMapCreatedEntity = function(id) return mapEnts[id] or NULL end
}
function Entity(index) return world[index] or NULL end
player = { GetAll = function() return players end }
game = { GetMap = function() return "rp_o'test" end }
hook = { Add = function(name, _, f) hooks[name] = f end }
timer = { Create = function(name, delay, _, f) timers[name], interval = f, delay end, Adjust = function(_, delay) interval = delay end }
concommand = { Add = function(name, f) commands[name] = f end }
sql = { Query = function(t) return py.query(t) end, LastError = function() return "" end, SQLStr = function(t) return "'" .. tostring(t):gsub("'", "''") .. "'" end }
util = { AddNetworkString = function() end, TableToJSON = function(v) return py.json(v) end, JSONToTable = function(t) return py.parse(t) end, TraceLine = function() return ground end }
local inbox, message
out = {}
net = {
    Start = function(name) message = name end, WriteEntity = function() end, Send = function(target) out[message].to = target end,
    WriteString = function(t) out[message] = { text = t } if message == "stadtwerke_trunk" then trunk = t end end,
    Receive = function(name, f) receivers[name] = f end,
    ReadString = function() return table.remove(inbox, 1) end,
    ReadUInt = function() return table.remove(inbox, 1) end
}
DarkRP = {
    createJob = function(_, job) assert(job.command and job.model and job.weapons) return 7 end,
    createVehicle = function(v) assert(v.allowed[1] == 7) end,
    notify = function(_, _, _, text) notes[#notes + 1] = text end,
    formatMoney = function(n) return "$" .. n end,
    findEmptyPos = function(pos) return pos end
}
function worker(super)
    local ply = make("player", { player = true, team = 7, money = 0, keys = false, pos = Vector(0, -120, 0), aim = NULL, chat = {} })
    function ply:Team() return self.team end
    function ply:InVehicle() return false end
    function ply:Alive() return true end
    function ply:Nick() return "Kollege" end
    function ply:IsSuperAdmin() return super or false end
    function ply:addMoney(n) self.money = self.money + n end
    function ply:GetWeapon() return self.weapon or NULL end
    function ply:Give(class) self.weapon = make(class) self.weapon.GetOwner = function() return ply end return self.weapon end
    function ply:SelectWeapon() end
    function ply:SetAnimation() end
    function ply:ConCommand(text) self.command = text end
    function ply:ChatPrint(text) self.chat[#self.chat + 1] = text end
    function ply:KeyDown() return self.keys end
    function ply:GetShootPos() return self.pos end
    function ply:GetAimVector() return Vector(1, 0, 0) end
    function ply:EyeAngles() return Angle(0, 0, 0) end
    function ply:GetEyeTrace() return { Entity = self.aim, HitPos = self.aim ~= NULL and self.aim.pos or Vector(9999) } end
    players[#players + 1] = ply
    return ply
end
function act(ply, action, value, wait)
    now, inbox = now + (wait or 1), { action, value or "" }
    receivers.stadtwerke_action(64, ply)
end
function manage(ply, action, ent, value)
    now, inbox, out.stadtwerke_admin = now + 1, { action, ent and ent:EntIndex() or 0, value or "" }, nil
    receivers.stadtwerke_admin(64, ply)
    return out.stadtwerke_admin and out.stadtwerke_admin.text
end
function hold(ply, seconds)
    ply.keys = true
    for _ = 1, seconds * 10 do now = now + 0.1 ply.weapon:Think() end
    ply.keys = false
    ply.weapon:Think()
end
include("autorun/stadtwerke.lua")
load("ENT", "stadtwerke_objekt", "entities/stadtwerke_objekt.lua")
load("ENT", "stadtwerke_absperrung", "entities/stadtwerke_absperrung.lua")
load("SWEP", "weapon_stadtwerke", "weapons/weapon_stadtwerke.lua")
hooks.loadCustomDarkRPItems()
ground = { HitWorld = true, HitNormal = Vector(0, 0, 1), HitPos = Vector(50, 0, 0) }
""")
    return lua


lua = boot()
lua.execute(r"""
local config = Stadtwerke.Config
for _, kind in pairs(config.Types) do assert(Stadtwerke.Items[kind.tool] and not Stadtwerke.Items[kind.tool].carry) end

-- Griff: die längste Achse bestimmt die Drehung
local function grip(x, y, z) local length, ang = Stadtwerke.Grip(Vector(x, y, z)) return length .. " " .. ang.x .. " " .. ang.z end
assert(grip(9, 2, 3) == "9 90 0" and grip(2, 9, 3) == "9 180 90" and grip(2, 3, 9) == "9 180 0" and grip(5, 5, 5) == "5 90 0")

local boss, a, b = worker(true), worker(), worker()
local objects = function() return ents.FindByClass("stadtwerke_objekt") end
local function place(ply, class, fields, kind)
    ply.aim = make(class, fields)
    commands.stadtwerke_add(ply, nil, { kind })
    return ply.aim
end

-- Platzieren: nur Superadmin, nur Props, nur bekannte Typen
place(a, "prop_physics", {}, "strom")
place(boss, "prop_vehicle_jeep", {}, "strom")
place(boss, "prop_physics", {}, "quatsch")
place(boss, "prop_physics", {}, nil)
assert(#objects() == 0)
local prop = place(boss, "prop_physics", { model = "models/o'neil.mdl", pos = Vector(1.5, 2, 3) }, "strom")
place(boss, "prop_dynamic", { model = "models/b.mdl", mapid = 1234 }, "wasser")
place(boss, "prop_physics", { model = "models/c.mdl" }, "laterne")
assert(#objects() == 3 and prop.removed)
boss.aim = objects()[3]
commands.stadtwerke_remove(a, nil, {})
assert(#objects() == 3)
commands.stadtwerke_remove(boss, nil, {})
assert(#objects() == 2)

-- Kofferraum: nur am Heck eines Stadtwerke-Fahrzeugs
local car = make("prop_vehicle_jeep", { vehicle = true, owner = b })
assert(hooks.PlayerUse(a, car) == false and trunk:find('"pylone": 8'))
a.pos = Vector(0, 120, 0) assert(hooks.PlayerUse(a, car) == nil)
a.pos = Vector(80, 0, 0) assert(hooks.PlayerUse(a, car) == nil)
a.pos = Vector(0, -120, 0)
car.owner.team = 1 assert(hooks.PlayerUse(a, car) == nil)
car.owner.team = 7
a.team = 1 assert(hooks.PlayerUse(a, car) == nil)
a.team = 7
assert(hooks.PlayerUse(a, make("prop_vehicle_prisoner_pod", { vehicle = true, owner = b })) == nil)
assert(hooks.PlayerUse(a, make("prop_vehicle_prisoner_pod", { vehicle = true, parent = car })) == false)
local glide = make("glide_auto", { IsGlideVehicle = true, owner = b, OBBMins = function() return Vector(-100, -40, 0) end, OBBMaxs = function() return Vector(100, 40, 60) end })
a.pos = Vector(-120, 0, 0) assert(hooks.PlayerUse(a, glide) == false)
a.pos = Vector(120, 0, 0) assert(hooks.PlayerUse(a, glide) == nil)
a.pos = Vector(0, -120, 0)
hooks.PlayerUse(a, car)

-- Entnehmen: Traglast, Bestand, Abstand
for _ = 1, 6 do act(a, "take", "pylone") end
assert(a.weapon:GetItem() == "pylone" and a.weapon:GetCount() == 4 and trunk:find('"pylone": 4'))
act(a, "take", "quatsch") act(a, "quatsch", "pylone")
a.pos = Vector(500, 500, 0) act(a, "take", "zange") act(a, "back")
assert(a.weapon:GetItem() == "pylone")
a.pos = Vector(0, -120, 0)

-- Aufstellen: Bestand sinkt, Spieler im Weg blockt, Wand geht nicht
blocked = { b } a.weapon:PrimaryAttack() assert(a.weapon:GetCount() == 4)
blocked = nil
ground.HitNormal = Vector(1, 0, 0) a.weapon:PrimaryAttack() assert(a.weapon:GetCount() == 4)
ground.HitNormal = Vector(0, 0, 1)
local function barriers() return ents.FindByClass("stadtwerke_absperrung") end
for round = 1, 3 do
    for _ = 1, 4 do act(a, "take", "pylone") end
    for _ = 1, 5 do if a.weapon:GetItem() ~= "" then a.weapon:PrimaryAttack() end end
end
assert(#barriers() == 8 and a.weapon:GetItem() == "")
assert(barriers()[1].pos.z == 10)
act(a, "take", "pylone") assert(a.weapon:GetItem() == "")
boss.team = 1 barriers()[1]:Use(boss) assert(#barriers() == 8)
boss.team = 7 barriers()[1]:Use(b) assert(#barriers() == 7)
act(a, "take", "pylone") assert(a.weapon:GetCount() == 1)
act(a, "back") assert(a.weapon:GetItem() == "")
hooks.OnPlayerChangedTeam(b, 7, 1) assert(#barriers() == 7)
hooks.OnPlayerChangedTeam(a, 7, 1) assert(#barriers() == 0)

-- Störungen: Limit und nur mit Stadtwerkern
config.MaxBroken = 1
for _, ply in ipairs(players) do ply.team = 1 end
timers.stadtwerke_break()
local strom, wasser = objects()[1], objects()[2]
assert(not strom:GetBroken() and not wasser:GetBroken())
for _, ply in ipairs(players) do ply.team = 7 end
timers.stadtwerke_break() timers.stadtwerke_break()
assert(strom:GetBroken() ~= wasser:GetBroken())
strom:SetBroken(true) wasser:SetBroken(true)

-- Aufträge: einer pro Spieler, fremde sind gesperrt, Ablauf gibt frei
act(a, "claim", tostring(strom:EntIndex())) assert(strom:GetWorker() == a)
act(b, "claim", tostring(strom:EntIndex())) assert(strom:GetWorker() == a)
act(a, "claim", tostring(wasser:EntIndex())) assert(strom:GetWorker() == NULL and wasser:GetWorker() == a)
act(a, "claim", tostring(car:EntIndex())) act(a, "claim", "x")
now = now + config.ClaimTime + 1 wasser:Think() assert(wasser:GetWorker() == NULL)
act(a, "claim", tostring(wasser:EntIndex())) a.team = 1 wasser:Think() assert(wasser:GetWorker() == NULL)
a.team = 7

-- Reparatur: passendes Werkzeug, volle Dauer, eine Auszahlung
a.aim, b.aim, strom.pos, wasser.pos = strom, strom, a.pos, a.pos
act(a, "take", "rohrzange") hold(a, 20)
assert(strom:GetBroken() and a.money == 0)
a.weapon:PrimaryAttack() assert(notes[#notes] == "Dafür brauchst du: Isolierzange")
act(a, "take", "zange") hold(a, 7) hold(a, 7)
assert(strom:GetBroken() and strom:GetWorker() == a)
hooks.PlayerUse(b, car) act(b, "take", "zange") hold(b, 20) assert(b.money == 0)
b.weapon:PrimaryAttack() assert(notes[#notes] == "Den Auftrag hat schon Kollege.")
strom.pos = Vector(900, 0, 0) hold(a, 20) assert(a.money == 0)
strom.pos = a.pos hold(a, 9)
assert(not strom:GetBroken() and a.money == 250 and strom:GetWorker() == NULL)
hold(a, 30) assert(a.money == 250)
a.aim = wasser a.team = 1 act(a, "take", "rohrzange") a.weapon:SetItem("rohrzange") hold(a, 30)
assert(wasser:GetBroken() and a.money == 250)
a.team = 7

-- Verwaltung: nur Superadmin
for _, action in ipairs({ "add", "remove", "break", "fix", "visit" }) do assert(manage(a, action, strom, "strom") == nil) end
assert(manage(a, "set", nil, '{"strom.pay": 9999}') == nil and config.Types.strom.pay == 250)
assert(not strom:GetBroken() and wasser:GetBroken() and #objects() == 2)
assert(hooks.PlayerSay(a, "!stadtwerke") == nil and hooks.PlayerSay(boss, "hallo") == nil)
assert(hooks.PlayerSay(boss, " !Stadtwerke ") == "" and boss.command == "stadtwerke_admin")

manage(boss, "break", strom) assert(strom:GetBroken())
act(a, "claim", tostring(strom:EntIndex()))
assert(manage(boss, "break", strom) == "Die Anlage ist schon gestört." and strom:GetWorker() == a)
manage(boss, "fix", strom) assert(not strom:GetBroken() and strom:GetWorker() == NULL and a.money == 250)
strom.pos = Vector(700, 0, 0) manage(boss, "visit", strom) assert(boss.pos.x == 700)
for _, action in ipairs({ "remove", "break", "fix", "visit" }) do manage(boss, action, a) manage(boss, action) end
assert(a:IsValid() and #objects() == 2 and manage(boss, "quatsch", strom) == nil)
manage(boss, "add", make("prop_physics", { model = "models/d.mdl" }), "laterne") assert(#objects() == 3)
assert(manage(boss, "remove", objects()[3]):find("gelöscht") and #objects() == 2)

-- Einstellungen: Grenzen, Verteilung, Rückkehr zum Startwert
assert(manage(boss, "set", nil, "kaputt"):find("Nichts"))
assert(manage(boss, "set", nil, '{"strom.pay": -1, "strom.time": 0, "interval": 5, "pylone.stock": 2.5, "claim": "x", "Job": 1}'):find("Nichts"))
assert(manage(boss, "set", nil, '{"strom.pay": "400", "interval": 60, "pylone.stock": 2, "wasser.pay": 1}') == "4 Werte gespeichert.")
assert(config.Types.strom.pay == 400 and interval == 60 and out.stadtwerke_config.to == players)
assert(manage(boss, "set", nil, '{"wasser.pay": 300}') == "1 Wert gespeichert.")
out.stadtwerke_config = nil
receivers.stadtwerke_config(0, b) assert(out.stadtwerke_config.text:find('"strom.pay": 400'))
out.stadtwerke_config = nil
receivers.stadtwerke_config(0, b) assert(out.stadtwerke_config == nil)
hooks.PlayerUse(a, car)
for _ = 1, 4 do act(a, "take", "pylone") end
assert(a.weapon:GetCount() == 2)
""")
assert [r["id"] for r in db.execute("SELECT id FROM stadtwerke_config ORDER BY id")] == ["interval", "pylone.stock", "strom.pay"]

again = boot()
again.execute(r"""
local original = make("prop_dynamic", { mapid = 1234 })
mapEnts[1234] = original
hooks.InitPostEntity()
local list = ents.FindByClass("stadtwerke_objekt")
assert(#list == 2 and original.removed)
assert(Stadtwerke.Config.Types.strom.pay == 400 and Stadtwerke.Config.Types.wasser.pay == 300 and interval == 60)
assert(list[1]:GetNumber() == 1 and list[1]:GetKind() == "strom" and list[1].model == "models/o'neil.mdl" and list[1].pos.x == 1.5)
""")
print("OK")
