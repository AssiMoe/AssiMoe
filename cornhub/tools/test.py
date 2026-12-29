import json
import pathlib
import sqlite3

from lupa.luajit21 import LuaRuntime

ROOT = pathlib.Path(__file__).resolve().parent.parent
LUA = ROOT / "lua"
lua = LuaRuntime(encoding="latin-1", unpack_returned_tuples=True)
db = sqlite3.connect(":memory:", isolation_level=None)
db.row_factory = sqlite3.Row
errors = []


def wide(text):
    return text.encode("latin-1").decode("utf-8")


def narrow(text):
    return str(text).encode("utf-8").decode("latin-1")


def query(text):
    try:
        rows = db.execute(wide(text)).fetchall()
    except sqlite3.Error as error:
        errors.append(f"{error}: {text}")
        return False
    return lua.table_from([lua.table_from({k: narrow(r[k]) for k in r.keys()}) for r in rows]) if rows else None


def plain(value):
    if type(value).__name__ != "_LuaTable":
        return wide(value) if isinstance(value, str) else value
    keys = list(value.keys())
    if keys == list(range(1, len(keys) + 1)):
        return [plain(value[k]) for k in keys]
    return {k: plain(value[k]) for k in keys}


def length(text):
    try:
        return len(wide(text))
    except UnicodeDecodeError:
        return False


g = lua.globals()
g.py = lua.table_from({
    "query": query,
    "json": lambda value: json.dumps(plain(value)),
    "len": length,
    "find": lambda pattern: lua.table_from(sorted(p.name for p in LUA.glob(pattern))),
    "read": lambda path: (LUA / path).read_text(encoding="utf-8").encode("utf-8").decode("latin-1"),
})
lua.execute(r"""
now, sent, receivers, hooks = 1000, {}, {}, {}
function SysTime() return now end
function IsValid(value) return value ~= nil end
function ErrorNoHalt(text) print(text) end
function AddCSLuaFile() end
function include(path) return assert(loadstring(py.read(path), "@" .. path))() end
file = { Find = function(pattern) return py.find(pattern) end }
resource = { AddSingleFile = function() end }
hook = { Add = function(name, _, callback) hooks[name] = callback end }
utf8 = { len = function(text) return py.len(text) end }
util = { AddNetworkString = function() end, TableToJSON = function(value) return py.json(value) end }
sql = {
    Query = function(text) return py.query(text) end,
    Begin = function() py.query("BEGIN") end,
    Commit = function() py.query("COMMIT") end,
    LastError = function() return "" end,
    SQLStr = function(text) return "'" .. tostring(text):gsub("'", "''"):gsub("%z.*", "") .. "'" end
}
function string.Trim(text) return (text:match("^%s*(.-)%s*$")) end
function string.StripExtension(text) return (text:gsub("%.%w+$", "")) end
local message, inbox
local function write(value) message[#message + 1] = value end
local function read() return table.remove(inbox, 1) end
net = {
    Start = function(name) message = { name } end,
    Send = function() sent[#sent + 1] = message end,
    Receive = function(name, callback) receivers[name] = callback end,
    WriteBool = write, WriteString = write,
    ReadUInt = read, ReadInt = read, ReadString = read
}
function player(id, super)
    return { SteamID64 = function() return id end, IsSuperAdmin = function() return super end }
end
function fromClient(name, ply, bits, ...)
    inbox = { ... }
    receivers[name](bits, ply)
end
""")

languages = {p.stem: plain(lua.execute(p.read_text(encoding="utf-8").encode("utf-8").decode("latin-1"))) for p in (LUA / "cornhub/lang").glob("*.lua")}
assert len(languages) == 29
for code, texts in languages.items():
    assert texts.keys() == languages["en"].keys(), code
    assert len(texts["jokes"]) == 4, code

g.SERVER = True
lua.execute('include("autorun/cornhub.lua")')
config = plain(g.CornHub.Config)
ids = [video["id"] for video in config["Videos"]]
assert len(ids) == len(set(ids))
for video in config["Videos"]:
    assert len(video["id"]) == 11 and video["cat"] in config["Categories"] and video["duration"] > 0, video

user, boss = g.player("76561198000000001", False), g.player("76561198000000002", True)


def call(name, ply, *args, bits=8, wait=60):
    lua.execute(f"now = now + {wait}; sent = {{}}")
    g.fromClient(name, ply, bits, *(narrow(a) if isinstance(a, str) else a for a in args))
    return [plain(m) for m in g.sent.values()]


def state(ply):
    return [row for message in call("cornhub_state", ply) for row in json.loads(message[4])]


def admin(ply, *args):
    return call("cornhub_admin", ply, *args)[0][1]


first = ids[0]
row = lambda *args, **kw: json.loads(call("cornhub_action", *args, **kw)[0][1])
assert {r["id"] for r in state(user)} == set(ids)
assert row(user, 1, first, 0)["views"] == "1"
assert call("cornhub_action", user, 1, first, 0) == []
assert row(user, 1, first, 0, wait=700)["views"] == "2"
assert row(user, 2, first, 1)["likes"] == "1"
assert row(boss, 2, first, -1)["dislikes"] == "1"
voted = row(user, 2, first, -1)
assert (voted["likes"], voted["dislikes"], voted["vote"]) == ("0", "2", "-1")
assert row(user, 2, first, 0)["dislikes"] == "1"
assert row(user, 3, first, 1)["fav"] == "1"
assert next(r for r in state(boss) if r["id"] == first)["fav"] == "0"
assert row(user, 3, first, 0)["fav"] == "0"

for bad in [(0, first, 1), (2, first, 3), (3, first, -1), (2, "x' OR '1'='1", 1), (2, "AAAAAAAAAAA", 1)]:
    assert call("cornhub_action", user, *bad) == [], bad
assert call("cornhub_action", user, 2, first, 1, bits=100000) == []

new = "Zz_9-aB3cD4"
link = f"https://www.youtube.com/watch?list=x&v={new}&t=5"
good = (1, link, "Mais'; DROP TABLE cornhub_videos;-- ✓", "xxl", 90)
assert admin(user, *good) == "denied"
assert admin(user, 3, first, "", "", 0) == "denied"
assert len(state(user)) == len(ids)
assert admin(boss, *good) == "saved"
assert next(r for r in state(user) if r["id"] == new)["title"] == good[2]
assert admin(boss, *good) == "exists"
for bad in [(1, "https://example.com", "x", "xxl", 9), (1, "AAAAAAAAAAA", " ", "xxl", 9), (1, "AAAAAAAAAAA", "x" * 101, "xxl", 9),
            (1, "AAAAAAAAAAA", "x", "nope", 9), (1, "AAAAAAAAAAA", "x", "xxl", 0), (2, "AAAAAAAAAAA", "x", "xxl", 9), (0, new, "x", "xxl", 9)]:
    assert admin(boss, *bad) == "invalid", bad
assert admin(boss, 2, new, "Neu", "butter", 5) == "saved"
assert next(r for r in state(user) if r["id"] == new)["cat"] == "butter"
assert admin(boss, 3, first, "", "", 0) == "deleted"
g.CornHub.Lang = lua.table()
lua.execute('include("cornhub/sv_main.lua")')
assert first not in {r["id"] for r in state(user)}
for form in (f"https://youtu.be/{first}?si=abc", f"https://www.youtube.com/shorts/{first}", f"https://www.youtube.com/embed/{first}", first):
    assert admin(boss, 1, form, "Zurück", "xxl", 5) == "saved", form
    assert admin(boss, 3, first, "", "", 0) == "deleted"

for i in range(120):
    assert admin(boss, 1, f"bulk{i:07d}", "ü" * 100, "xxl", 60) == "saved"
batches = call("cornhub_state", user)
assert [m[1:3] for m in batches][0] == [True, False] and batches[-1][2] is True
assert all(len(m[4]) < 64000 for m in batches)
assert len(state(user)) == len(ids) - 1 + 1 + 120

spam = [call("cornhub_action", user, 3, new, 1, wait=0) for _ in range(40)]
assert sum(bool(s) and s[0][0] == "cornhub_update" for s in spam) <= 12
assert sum(bool(s) and s[0] == ["cornhub_notice", "slow"] for s in spam) == 1

assert g.hooks.PlayerSay(user, " !CornHub ") == ""
assert g.hooks.PlayerSay(user, "hallo") is None
assert not errors, errors
print("OK")
