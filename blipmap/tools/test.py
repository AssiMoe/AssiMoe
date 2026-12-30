import pathlib
import sqlite3

from lupa.luajit21 import LuaRuntime

ROOT = pathlib.Path(__file__).resolve().parent.parent
lua = LuaRuntime(unpack_returned_tuples=True)
db = sqlite3.connect(":memory:", isolation_level=None)
db.row_factory = sqlite3.Row


def query(text):
    rows = db.execute(text).fetchall()
    return lua.table_from([lua.table_from({k: str(r[k]) for k in r.keys()}) for r in rows]) if rows else None


g = lua.globals()
g.dbquery = query
g.source = (ROOT / "lua/autorun/blipmap.lua").read_text(encoding="utf-8")
lua.execute(r"""
KEY_M, MOUSE_LEFT, MOUSE_RIGHT = 23, 107, 108
receivers, hooks, drawn, poly, view, options, created = { sv = {}, cl = {} }, {}, {}, nil, nil, {}, {}
local realm, message, queue = "sv", nil, {}
local function noop() end
local function stub(extra) return setmetatable(extra or {}, { __index = function() return noop end }) end

function IsValid(value) return value ~= nil and not rawget(value, "removed") end
function Color() end
function Vector(x, y, z) return { x = x, y = y, z = z } end
function Angle(p, y, r) return { p = p, y = y, r = r } end
function string.Trim(text) return (text:match("^%s*(.-)%s*$")) end
function math.Clamp(v, a, b) return math.min(math.max(v, a), b) end
function math.Round(v) return math.floor(v + 0.5) end
function math.Distance(a, b, c, d) return math.sqrt((a - c) ^ 2 + (b - d) ^ 2) end
function ErrorNoHalt(text) error(text) end
function ScrW() return 1920 end
function ScrH() return 1080 end
function Material(path) return { path = path, Width = function() return 16 end, Height = function() return 16 end } end
util = { AddNetworkString = noop }
game = {
    GetMap = function() return "gm_o'test" end,
    GetWorld = function() return { GetModelBounds = function() return Vector(-6000, -3000, -800), Vector(10000, 5000, 1200) end } end
}
sql = {
    Query = function(text) return dbquery(text) end,
    QueryValue = function(text) for _, v in pairs(dbquery(text)[1]) do return v end end,
    LastError = noop,
    SQLStr = function(text) return "'" .. text:gsub("'", "''") .. "'" end
}
collectors = {}
hook = {
    Add = function(name, id, callback) if name == "BlipMapCollect" then collectors[id] = callback else hooks[name] = callback end end,
    Run = function(name, ...) for _, callback in pairs(collectors) do assert(callback(...) == nil) end end
}
timer = { Create = function(_, _, _, callback) tick = callback end }
traffic = 0
render = stub({ RenderView = function(data) view, shots = data, shots + 1 hidden = hooks.PrePlayerDraw() end })
shots, convars, badges, uv = 0, {}, {}, nil
bit = require("bit")
function GetRenderTargetEx() return { GetName = noop } end
function CreateMaterial() end
function CreateClientConVar(name, default)
    convars[name] = convars[name] or tonumber(default)
    return { GetFloat = function() return convars[name] end, SetFloat = function(_, value) convars[name] = value end }
end
surface = stub({ DrawPoly = function(points) poly = points end, DrawTexturedRectUV = function(...) uv = { ... } end })
draw = stub({ RoundedBox = function(radius, x, y) badges[radius] = { x = x + 14, y = y + 14 } end, SimpleTextOutlined = function(text, _, x, y) drawn[text] = { x = x, y = y - 17 } end })
mouseDown = false
input = { GetKeyName = function() return "m" end, IsMouseDown = function() return mouseDown end }
vgui = { Create = function(class)
    local panel = { Remove = function(self) self.removed = true end, SetPos = function(self, x, y) self.px, self.py = x, y end,
        GetPos = function(self) return self.px, self.py end, SetSize = function(self, w, h) self.w, self.h = w, h end,
        GetWide = function(self) return self.w end, GetTall = function(self) return self.h end, CursorPos = function() return cursorX, cursorY end,
        GetValue = function() return typed end, GetSelectedIcon = function() return "icon16/flag_red.png" end }
    created[class] = stub(panel)
    return created[class]
end }
function DermaMenu()
    options = {}
    return stub({ AddOption = function(_, text, callback) options[text] = callback return stub() end })
end

me = {
    super = true,
    IsSuperAdmin = function(self) return self.super end,
    GetPos = function() return Vector(1000, -500, 0) end,
    GetAimVector = function() return { Angle = function() return { y = aimYaw } end } end
}
function LocalPlayer() return me end
player = { GetHumans = function() return { me } end }

local function write(value) message[#message + 1] = value end
local function deliver(to)
    return function()
        local from, sent = realm, message
        realm, queue = to, sent
        receivers[to][table.remove(sent, 1)](0, me)
        realm = from
    end
end
local function writeInt(value, bits)
    assert(value == math.floor(value) and value >= -2 ^ (bits - 1) and value < 2 ^ (bits - 1), value)
    write(value)
end
local function read() return table.remove(queue, 1) end
net = {
    Start = function(name) message = { name } traffic = traffic + 1 end,
    Receive = function(name, callback) receivers[realm][name] = callback end,
    WriteString = write, WriteUInt = write, WriteInt = writeInt, WriteBool = write,
    ReadString = read, ReadUInt = read, ReadInt = read, ReadBool = read,
    Send = deliver("cl"), SendToServer = deliver("sv")
}
function load_realm(name)
    realm, SERVER = name, name == "sv"
    assert(loadstring(source, "@blipmap.lua"))()
end
function paint() drawn = {} created.EditablePanel.Paint() end
function rightclick(x, y) cursorX, cursorY = x, y created.EditablePanel.OnMousePressed(nil, MOUSE_RIGHT) end
function place(name, x, y)
    typed = name
    rightclick(x, y)
    options["Blip hier setzen"]()
    created.DButton.DoClick()
end
aimYaw = 90
load_realm("sv")
load_realm("cl")
hooks.PlayerButtonDown(me, KEY_M)
""")

count = lambda: db.execute("SELECT COUNT(*) FROM blipmap").fetchone()[0]
panel = g.created.EditablePanel


def near(point, x, y):
    return abs(point.x - x) <= 1 and abs(point.y - y) <= 1


g.place("Bank's 100% ✓", 1200, 300)
g.paint()
assert near(g.drawn["Bank's 100% ✓"], 1200, 300)
row = db.execute("SELECT * FROM blipmap").fetchone()
assert (row["map"], row["x"], row["y"]) == ("gm_o'test", 1000 + 240 * 8, -500 + 240 * 8)

assert g.shots == 0
g.hooks.PostRender()
g.hooks.PostRender()
assert g.shots == 1 and g.hidden is True and g.hooks.PrePlayerDraw() is None
view, ortho = g.view, g.view.ortho
assert (view.origin.x, view.origin.y) == (2000, 1000) and ortho.right - ortho.left == 16000 * 1.05


def on_image(world_x, world_y):
    left, top, w, h, u0, v0, u1, v1 = (g.uv[i] for i in range(1, 9))
    u = (world_x - view.origin.x - ortho.left) / (ortho.right - ortho.left)
    v = (ortho.bottom - (world_y - view.origin.y)) / (ortho.bottom - ortho.top)
    return left + (u - u0) / (u1 - u0) * w, top + (v - v0) / (v1 - v0) * h


g.paint()
assert near(g.drawn["Bank's 100% ✓"], *on_image(row["x"], row["y"]))

for yaw, (dx, dy) in {0: (1, 0), 90: (0, -1), 180: (-1, 0), 270: (0, 1)}.items():
    g.aimYaw = yaw
    g.paint()
    p = [g.poly[i] for i in (1, 2, 3)]
    assert near(p[0], 960 + dx * 11, 540 + dy * 11), yaw
    assert (p[1].x - p[0].x) * (p[2].y - p[0].y) - (p[1].y - p[0].y) * (p[2].x - p[0].x) > 0, yaw

panel.OnCursorMoved(None, 500, 500)
g.mouseDown = True
panel.OnCursorMoved(None, 600, 450)
g.mouseDown = False
g.paint()
assert near(g.drawn["Bank's 100% ✓"], 1300, 250)
panel.OnMouseWheeled(None, 3)
g.place("Zoom", 100, 900)
g.paint()
assert near(g.drawn["Zoom"], 100, 900)

g.paint()
assert near(g.drawn["Bank's 100% ✓"], *on_image(row["x"], row["y"]))

g.place("  ", 10, 10)
g.place("x" * 101, 10, 10)
assert count() == 2
for name, icon in [("\n", "icon16/a.png"), ("x" * 101, "icon16/a.png"), ("x", "../a.png"), ("x", "icon16/a.vmt")]:
    lua.execute("net.Start('blipmap_add') net.WriteString(...) net.WriteString((select(2, ...))) net.WriteInt(0, 16) net.WriteInt(0, 16) net.SendToServer()", name, icon)
assert count() == 2

g.me.super = False
lua.execute("net.Start('blipmap_add') net.WriteString('x') net.WriteString('icon16/a.png') net.WriteInt(0, 16) net.WriteInt(0, 16) net.SendToServer()")
lua.execute("net.Start('blipmap_remove') net.WriteUInt(1, 32) net.SendToServer()")
g.options = None
g.rightclick(100, 900)
assert count() == 2 and g.options is None

g.me.super = True
g.rightclick(100, 900)
g.options["Löschen: Zoom"]()
g.paint()
assert count() == 1 and g.drawn["Zoom"] is None

db.execute("INSERT INTO blipmap (map, name, icon, x, y) VALUES ('andere', 'Fremd', 'icon16/a.png', 0, 0)")
g.load_realm("sv")
g.load_realm("cl")
g.hooks.InitPostEntity()
g.hooks.PlayerButtonDown(g.me, 23)
g.paint()
assert g.drawn["Bank's 100% ✓"] and g.drawn["Fremd"] is None

panel = g.created.EditablePanel
removed = lambda p: lua.eval("function(p) return rawget(p, 'removed') == true end")(p)
assert g.hooks.OnPauseMenuShow() is False and removed(panel)
assert g.hooks.OnPauseMenuShow() is None

g.hooks.PlayerButtonDown(g.me, 23)
panel = g.created.EditablePanel
g.rightclick(100, 900)
g.options["Blip hier setzen"]()
panel.OnKeyCodePressed(None, 23)
assert not removed(panel)
g.typed = "Zu"
g.created.DButton.DoClick()
panel.OnKeyCodePressed(None, 23)
assert removed(panel)
g.hooks.PlayerButtonDown(g.me, 23)
panel = g.created.EditablePanel
g.hooks.PlayerButtonDown(g.me, 23)
assert removed(panel)

size = 238
lua.execute("net.Start('blipmap_remove') net.WriteUInt(..., 32) net.SendToServer()", db.execute("SELECT id FROM blipmap WHERE name = 'Zu'").fetchone()[0])
g.hooks.PostRender()
g.hooks.HUDPaint()
assert near(g.badges[14], 17 + size / 2, 17 + size / 2) and near(g.badges[14], *on_image(1000, -500))
assert near(g.badges[6], 17 + size - 14, 17 + 14)
g.hooks.PlayerButtonDown(g.me, 23)
g.created.DFrame.SetPos(g.created.DFrame, 1682, 421)
g.hooks.PlayerButtonDown(g.me, 23)
g.load_realm("cl")
g.me.BlipMapKnown = None
g.hooks.InitPostEntity()
g.hooks.HUDPaint()
assert near(g.badges[14], 1682 + size / 2, 421 + size / 2)

lua.execute((ROOT / "lua/autorun/server/blipmap_addons.lua").read_text(encoding="utf-8"))
g.tick()
lua.execute(r"""
worker, broken, job = true, true, true
Stadtwerke = { IsWorker = function() return worker end, Config = { Types = { strom = { name = "Stromkasten" } } } }
local ent = { GetBroken = function() return broken end, FreeFor = function() return true end, GetKind = function() return "strom" end,
    EntIndex = function() return 7 end, GetPos = function() return Vector(1000.4, -499.6, 3) end }
ents = { FindByClass = function() return { ent } end }
AssiGarage = { HasJob = function() return job end, Places = function() return { { id = 1, name = "Autohaus", jobs = {}, x = 2000, y = 0, z = 0 } } end }
AssiCustoms = { Config = { zones = { ["gm_o'test"] = { { name = "Werkstatt", x = 0, y = 0, z = 0, r = 300 } } } } }
""")
g.hooks.PlayerButtonDown(g.me, 23)


def shown():
    g.tick()
    g.paint()
    return set(g.drawn.keys()) & {"Störung: Stromkasten", "Autohaus", "Werkstatt"}


assert shown() == {"Störung: Stromkasten", "Autohaus", "Werkstatt"}
assert near(g.drawn["Störung: Stromkasten"], 960, 540)
before = g.traffic
g.tick()
assert g.traffic == before
g.rightclick(960, 540)
assert set(g.options.keys()) == {"Blip hier setzen"}
g.broken = False
assert shown() == {"Autohaus", "Werkstatt"}
g.broken, g.worker, g.job = True, False, False
assert shown() == {"Werkstatt"}
g.worker = True
assert shown() == {"Störung: Stromkasten", "Werkstatt"}
assert g.drawn["Bank's 100% ✓"]
g.hooks.PlayerButtonDown(g.me, 23)
lua.execute("net.Start('blipmap_remove') net.WriteUInt(1, 32) net.SendToServer()")
for pin in (True, False):
    lua.execute("local pin = ... collectors = { fern = function(_, add) add('fern', 'Fern', 'icon16/a.png', Vector(9000, -500), pin) end } tick() collectors = {} badges = {} hooks.HUDPaint()", pin)
    assert (g.badges[6] is not None) == pin
    g.tick()
print("OK")
