local root = arg[1] or "."
local money, rows, nextId = 1000, {}, 0

local function noop() end
hook = { Add = noop, Run = noop }
timer = { Simple = function(_, f) f() end }
file = { Read = noop, Write = noop, CreateDir = noop }
game = { GetMap = function() return "test" end }
team = { GetName = function() return "Citizen" end }
util = { JSONToTable = function() return nil end, TableToJSON = function() return "{}" end }
string.Trim = function(s) return (s:gsub("^%s+", ""):gsub("%s+$", "")) end
math.Clamp = function(v, a, b) return math.min(math.max(v, a), b) end
table.Copy = function(t) local c = {} for k, v in pairs(t) do c[k] = type(v) == "table" and table.Copy(v) or v end return c end
table.Merge = function(a, b) for k, v in pairs(b) do a[k] = v end return a end
table.Count = function(t) local n = 0 for _ in pairs(t) do n = n + 1 end return n end
function isstring(v) return type(v) == "string" end
function isnumber(v) return type(v) == "number" end
function isfunction(v) return type(v) == "function" end
function IsValid(v) return v ~= nil and not v.removed end
function ErrorNoHalt(m) error(m) end
DarkRP = {}

sql = { SQLStr = function(s) return "'" .. s:gsub("'", "''") .. "'" end }
function sql.Query(q)
    if q:match("^SELECT COUNT") then return { { n = tostring(table.Count(rows)) } } end
    if q:match("^INSERT") then
        nextId = nextId + 1
        local owner, veh, paid = q:match("VALUES %('(.-)', '(.-)', '.-', (%d+)")
        rows[nextId] = { id = tostring(nextId), owner = owner, veh = veh, name = "x", paid = paid, destroyed = "0", state = "{}", keys = "{}" }
    elseif q:match("^SELECT %*") then
        local id, owner = q:match("id = (%d+) AND owner = '(.-)'")
        local r = rows[tonumber(id)]
        if r and r.owner == owner then return { table.Copy(r) } end
    elseif q:match("^DELETE") then
        rows[tonumber(q:match("id = (%d+)"))] = nil
    end
end

AssiGarage = { Send = noop }
dofile(root .. "/lua/assigarage/sv_main.lua")
local AG = AssiGarage
local messages = {}
AG.Send = function(_, _, data) messages[#messages + 1] = data.key end

local ply = {
    SteamID64 = function() return "1" end, Team = function() return 1 end, GetUserGroup = function() return "vip" end,
    canAfford = function(_, n) return money >= n end, addMoney = function(_, n) money = money + n end
}

AG.Config.vehicles["veh:a"] = { price = 400, name = "A", jobs = "", ranks = "" }
AG.Config.vehicles["veh:cop"] = { price = 1, name = "Cop", jobs = "Police", ranks = "" }

AG.Buy(ply, "veh:cop")
assert(money == 1000 and messages[#messages] == "err_access")
AG.Buy(ply, "veh:a")
AG.Buy(ply, "veh:a")
AG.Buy(ply, "veh:a")
assert(money == 200 and table.Count(rows) == 2 and messages[#messages] == "err_money")
AG.Config.vehicles["veh:a"].price = 9999
AG.Sell(ply, 1)
assert(money == 440 and rows[1] == nil)
AG.Sell(ply, 1)
assert(money == 440)
AG.Config.vehicles["veh:a"].price = 400
AG.Config.rankLimits = "VIP=1"
assert(AG.Limit(ply) == 1)
AG.Buy(ply, "veh:a")
assert(messages[#messages] == "err_limit" and money == 440)
assert(AG.Car(ply, "d:veh:a") == nil)
print("OK")
