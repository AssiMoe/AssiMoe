local ffi = require("ffi")
ffi.cdef([[
int sqlite3_open(const char *, void **);
int sqlite3_exec(void *, const char *, int (*)(void *, int, char **, char **), void *, char **);
const char *sqlite3_errmsg(void *);
]])
local sqlite = ffi.load("libsqlite3.so.0")

local G = { now = 0 }

local function encode(value)
    local kind = type(value)
    if kind == "number" then return string.format("%.14g", value) end
    if kind == "boolean" then return tostring(value) end
    if kind == "string" then
        return '"' .. value:gsub('[%c"\\]', function(c) return string.format("\\u%04x", c:byte()) end) .. '"'
    end
    local parts = {}
    if #value > 0 or next(value) == nil then
        for i, v in ipairs(value) do parts[i] = encode(v) end
        return "[" .. table.concat(parts, ",") .. "]"
    end
    for k, v in pairs(value) do
        if type(v) ~= "function" then parts[#parts + 1] = encode(tostring(k)) .. ":" .. encode(v) end
    end
    return "{" .. table.concat(parts, ",") .. "}"
end

local function decode(text)
    local pos = 1
    local value
    local function skip() pos = text:find("%S", pos) or #text + 1 end
    local function str()
        local out = {}
        pos = pos + 1
        while true do
            local c = text:sub(pos, pos)
            if c == "" then error("json") end
            if c == '"' then pos = pos + 1 return table.concat(out) end
            if c == "\\" then
                local n = text:sub(pos + 1, pos + 1)
                if n == "u" then
                    out[#out + 1] = string.char(tonumber(text:sub(pos + 2, pos + 5), 16) % 256)
                    pos = pos + 6
                else
                    out[#out + 1] = ({ n = "\n", t = "\t", r = "\r" })[n] or n
                    pos = pos + 2
                end
            else
                out[#out + 1] = c
                pos = pos + 1
            end
        end
    end
    function value()
        skip()
        local c = text:sub(pos, pos)
        if c == '"' then return str() end
        if c == "{" or c == "[" then
            local close, out = c == "{" and "}" or "]", {}
            pos = pos + 1
            skip()
            while text:sub(pos, pos) ~= close do
                local key = #out + 1
                if c == "{" then
                    key = str()
                    key = tonumber(key) or key
                    skip()
                    pos = pos + 1
                end
                out[key] = value()
                skip()
                if text:sub(pos, pos) == "," then pos = pos + 1 skip() elseif text:sub(pos, pos) ~= close then error("json") end
            end
            pos = pos + 1
            return out
        end
        for word, result in pairs({ ["true"] = true, ["false"] = false }) do
            if text:sub(pos, pos + #word - 1) == word then pos = pos + #word return result end
        end
        if text:sub(pos, pos + 3) == "null" then pos = pos + 4 return nil end
        local number = text:match("^-?[%d.eE+-]+", pos)
        pos = pos + #assert(number, "json")
        return tonumber(number)
    end
    local ok, result = pcall(value)
    if ok and type(result) == "table" then return result end
end
G.encode, G.decode = encode, decode

local V = {}
V.__index = V
local function vec(x, y, z) return setmetatable({ x = x or 0, y = y or 0, z = z or 0 }, V) end
V.__add = function(a, b) return vec(a.x + b.x, a.y + b.y, a.z + b.z) end
V.__sub = function(a, b) return vec(a.x - b.x, a.y - b.y, a.z - b.z) end
V.__mul = function(a, b) return vec(a.x * b, a.y * b, a.z * b) end
function V:Dot(o) return self.x * o.x + self.y * o.y + self.z * o.z end
function V:GetNormalized() return self * (1 / self:Length()) end
function V:LengthSqr() return self.x ^ 2 + self.y ^ 2 + self.z ^ 2 end
function V:Length() return math.sqrt(self:LengthSqr()) end
function V:DistToSqr(o) return (self - o):LengthSqr() end
function V:Forward() return vec(1, 0, 0) end
function V:Right() return vec(0, 1, 0) end
G.vec = vec

local E = {}
E.__index = E
G.Entity = E
G.entities = {}
G.byIndex = {}
G.classes, G.lists = {}, {}
function E:IsValid() return not self.removed end
function E:IsPlayer() return self.player == true end
function E:EntIndex() return self.index end
function E:GetClass() return self.class end
function E:GetModel() return self.model end
function E:GetPos() return self.pos end
function E:EyePos() return self.pos end
function E:GetVelocity() return self.velocity or vec() end
function E:NearestPoint() return self.pos end
function E:GetColor() return self.color end
function E:SetColor(c) self.color = c end
function E:GetSkin() return self.skin or 0 end
function E:SetSkin(n) self.skin = n end
function E:SkinCount() return self.skins or 1 end
function E:GetBodyGroups() return self.groups or {} end
function E:GetBodygroup(id) return self.bg and self.bg[id] or 0 end
function E:SetBodygroup(id, n) self.bg = self.bg or {} self.bg[id] = n end
function E:GetBodygroupCount(id)
    for _, g in ipairs(self.groups or {}) do if g.id == id then return g.num end end
    return 0
end
function E:SetNWInt(k, n) self.nw = self.nw or {} self.nw[k] = n end
function E:GetNWInt(k, d) return self.nw and self.nw[k] or d end
function E:GetCreator() return self.creator end
function E:IsVehicle() return self.class:find("^prop_vehicle") ~= nil end
function E:GetVehicleClass() return self.vclass or "" end
function E:EmitSound() end
function E:OBBMins() return vec(-100, -40, 0) end
function E:OBBMaxs() return vec(100, 40, 60) end
function E:OBBCenter() return vec(0, 0, 30) end
function E:LocalToWorld(v) return self.pos + v end
function E:GetAngles() return { y = 0 } end
function E:IsDormant() return false end
function E:GetVehicleParams() return G.copy(self.params) end
function E:GetOperatingParams() return { wheelsInContact = self.wheels or 4 } end
function E:GetThrottle() return self.throttle or 0 end
function E:GetDriver() return self.driver end
function E:KeyDown(key) return self.keys ~= nil and self.keys[key] == true end
function E:GetPhysicsObject() return self end
function E:GetMass() return 1500 end
function E:ApplyForceCenter(impulse) self.velocity = self:GetVelocity() + impulse * (1 / self:GetMass()) end
function E:Nick() return self.nick end
function E:SteamID64() return self.sid end
function E:UserID() return self.index end
function E:Alive() return true end
function E:InVehicle() return self.seated == true end
function E:Team() return self.team end
function E:IsSuperAdmin() return self.super == true end
function E:GetUserGroup() return self.group or "user" end
function E:GetVehicle() return self.seat end
function E:GetParent() return self.parent end
function E:EyeAngles() return { y = self.yaw or 0 } end
function E:GetNWString(k, d) return self.nw and self.nw[k] or d end
function E:SetNWString(k, v) self.nw = self.nw or {} self.nw[k] = v end
function E:GetNWBool(k, d) return self.nw and self.nw[k] or d end
function E:SetNWBool(k, v) self.nw = self.nw or {} self.nw[k] = v end
function E:SetModel(m) self.model = m end
function E:SetKeyValue(k, v) self.kv = self.kv or {} self.kv[k] = v end
function E:SetPos(p) self.pos = p end
function E:SetAngles(a) self.ang = a end
function E:Spawn() self.spawned = true end
function E:Activate() end
function E:SetVehicleClass(c) self.vclass = c end
function E:SetCreator(p) self.creator = p end
function E:CPPISetOwner(p) self.cppi = p end
function E:GetMoveType() return self.player and 2 or 6 end
function E:BoundingRadius() return 90 end
function E:Remove()
    if self.removed then return end
    for _, fn in pairs(G.server.hooks.EntityRemoved or {}) do fn(self) end
    self.removed = true
end
function E:keysLock() self.native = true G.server.hook.Run("onKeysLocked", self) end
function E:keysUnLock() self.native = false G.server.hook.Run("onKeysUnlocked", self) end
function E:isKeysOwnable() return self:IsVehicle() end
function E:setKeysNonOwnable(v) self.nonOwnable = v end
function E:canAfford(n) return self.money >= n end
function E:addMoney(n) self.money = self.money + n end
function E:getDarkRPVar() return self.money end

function G.copy(t)
    if type(t) ~= "table" then return t end
    local o = setmetatable({}, getmetatable(t))
    for k, v in pairs(t) do o[k] = type(v) == "table" and getmetatable(v) == nil and G.copy(v) or v end
    return o
end

function G.spawn(data)
    data.index = #G.entities + 1
    data.pos = data.pos or vec()
    data.color = data.color or { r = 255, g = 255, b = 255, a = 255 }
    G.entities[data.index] = setmetatable(data, E)
    G.byIndex[data.index] = data
    return data
end

function G.openDatabase()
    local handle = ffi.new("void *[1]")
    assert(sqlite.sqlite3_open(":memory:", handle) == 0)
    return handle[0]
end

function G.boot(realm, root, options)
    local env = setmetatable({}, { __index = _G })
    local hooks, timers, files = {}, {}, options.files or {}
    env._G, env.SERVER, env.CLIENT = env, realm == "sv", realm == "cl"
    env.hooks, env.timers, env.files = hooks, timers, files
    env.NULL = setmetatable({ removed = true }, E)
    env.Vector = vec
    env.Angle = vec
    env.Color = function(r, g, b, a) return { r = r, g = g, b = b, a = a or 255 } end
    env.isentity = function(v) return getmetatable(v) == E end
    env.istable = function(v) return type(v) == "table" and getmetatable(v) ~= E end
    env.isfunction = function(v) return type(v) == "function" end
    env.isstring = function(v) return type(v) == "string" end
    env.isnumber = function(v) return type(v) == "number" end
    env.IsValid = function(v) return v ~= nil and v.IsValid ~= nil and v:IsValid() end
    env.CurTime = function() return G.now end
    env.printed = {}
    env.MsgN = function(text) env.printed[#env.printed + 1] = text end
    env.ProtectedCall = function(fn, ...) return (pcall(fn, ...)) end
    env.ErrorNoHalt = function(text) error(text) end
    env.AddCSLuaFile = function(path) assert(io.open(root .. "/lua/" .. path)):close() end
    env.include = function(path) return setfenv(assert(loadfile(root .. "/lua/" .. path)), env)() end
    env.Entity = function(i) return G.byIndex[i] or env.NULL end
    env.DarkRP = options.darkrp and {} or nil
    env.GAMEMODE = { Config = { currency = "$", currencyLeft = true, currencyThousandSeparator = "," } }
    env.table = setmetatable({
        Copy = G.copy,
        Merge = function(a, b) for k, v in pairs(b) do a[k] = v end return a end,
        HasValue = function(t, v) for _, x in pairs(t) do if x == v then return true end end return false end,
        Count = function(t) local n = 0 for _ in pairs(t) do n = n + 1 end return n end,
        GetKeys = function(t) local o = {} for k in pairs(t) do o[#o + 1] = k end return o end
    }, { __index = table })
    env.string = setmetatable({
        Trim = function(s) return (s:gsub("^%s+", ""):gsub("%s+$", "")) end,
        StripExtension = function(s) return (s:gsub("%.%w+$", "")) end,
        GetFileFromFilename = function(s) return s:match("[^/]+$") end,
        Comma = function(n) return tostring(n) end
    }, { __index = string })
    env.math = setmetatable({
        Clamp = function(n, a, b) return math.max(a, math.min(b, n)) end,
        Round = function(n) return math.floor(n + 0.5) end
    }, { __index = math })
    env.hook = {
        Add = function(event, id, fn) hooks[event] = hooks[event] or {} hooks[event][id] = fn end,
        Run = function(event, ...)
            for _, fn in pairs(hooks[event] or {}) do
                local result = fn(...)
                if result ~= nil then return result end
            end
        end
    }
    env.timer = {
        Simple = function(delay, fn) timers[{}] = { at = G.now + delay, fn = fn } end,
        Create = function(id, delay, _, fn) timers[id] = { at = G.now + delay, every = delay, fn = fn } end,
        Remove = function(id) timers[id] = nil end
    }
    env.file = {
        Find = function(pattern)
            local list = {}
            local pipe = io.popen("ls " .. root .. "/lua/" .. pattern)
            for line in pipe:lines() do list[#list + 1] = line:match("[^/]+$") end
            pipe:close()
            return list
        end,
        CreateDir = function() end,
        Exists = function(name) return files[name] ~= nil end,
        Read = function(name) return files[name] end,
        Write = function(name, text) files[name] = text end
    }
    env.util = {
        TableToJSON = encode, JSONToTable = decode,
        Compress = function(s) return s end, Decompress = function(s) return s end,
        AddNetworkString = function() end, IsBinaryModuleInstalled = function() return false end,
        TraceLine = function(t) return { HitPos = t.endpos, HitNormal = vec() } end, Effect = function() end
    }
    env.HTTP = function(request) env.request = request end
    env.sql = {
        SQLStr = function(s) return "'" .. tostring(s):gsub("'", "''") .. "'" end,
        Begin = function() end, Commit = function() end,
        LastError = function() return ffi.string(sqlite.sqlite3_errmsg(options.db)) end,
        Query = function(text)
            local rows = {}
            local callback = ffi.cast("int (*)(void *, int, char **, char **)", function(_, n, values, names)
                local row = {}
                for i = 0, n - 1 do row[ffi.string(names[i])] = values[i] ~= nil and ffi.string(values[i]) or "NULL" end
                rows[#rows + 1] = row
                return 0
            end)
            local code = sqlite.sqlite3_exec(options.db, text, callback, nil, nil)
            callback:free()
            if code ~= 0 then return false end
            if #rows > 0 then return rows end
        end
    }
    env.team = {
        GetName = function(id) return ({ "Bürger", "Tuner" })[id] end,
        GetAllTeams = function() return { { Name = "Bürger" }, { Name = "Tuner" } } end
    }
    env.SortedPairs = function(t)
        local keys, i = env.table.GetKeys(t), 0
        table.sort(keys)
        return function() i = i + 1 if keys[i] ~= nil then return keys[i], t[keys[i]] end end
    end
    env.utf8 = { len = function(s) return select(2, s:gsub("[^\128-\191]", "")) end }
    env.isvector = function(v) return getmetatable(v) == V end
    env.MOVETYPE_VPHYSICS = 6
    env.Angle = function(p, y, r) return { p = p, y = y, r = r } end
    env.constraint = { HasConstraints = function() return false end }
    env.engine = { TickInterval = function() return 0.015 end }
    env.game = { GetMap = function() return "rp_test" end, GetWorld = function() return env.NULL end }
    env.player = {
        GetAll = function()
            local list = {}
            for _, e in ipairs(G.entities) do if e.player and not e.removed then list[#list + 1] = e end end
            return list
        end,
        GetBySteamID64 = function(sid)
            for _, e in ipairs(G.entities) do if e.player and not e.removed and e.sid == sid then return e end end
            return false
        end
    }
    env.ents = {
        GetAll = function() return G.entities end,
        Create = function(class)
            local data = G.copy(G.classes[class] or {})
            data.class = class
            return G.spawn(data)
        end,
        FindByClass = function(class)
            local list = {}
            for _, e in ipairs(G.entities) do if e.class == class and not e.removed then list[#list + 1] = e end end
            return list
        end,
        FindInSphere = function(pos, r)
            local list = {}
            for _, e in ipairs(G.entities) do if not e.removed and pos:DistToSqr(e.pos) <= r * r then list[#list + 1] = e end end
            return list
        end
    }
    env.lists = G.lists
    env.list = { GetForEdit = function(name) return env.lists[name] or {} end }
    env.resource = { AddSingleFile = function(path) assert(io.open(root .. "/" .. path)):close() end }
    env.FindMetaTable = function() return E end
    local sents = {}
    for name, data in pairs(G.classes) do if data.sent then sents[name] = { t = data } end end
    env.scripted_ents = {
        GetStored = function(name) return sents[name] end,
        GetList = function() return sents end,
        IsBasedOn = function(name, base) return sents[name] ~= nil and sents[name].t.Base == base end,
        GetMember = function(name, member) return sents[name] and sents[name].t[member] end
    }

    local message
    local receivers = {}
    local function write(value) message[#message + 1] = value end
    local reading
    local function read() return table.remove(reading, 1) end
    env.net = {
        Start = function(name) message = { name = name } end,
        WriteString = write, WriteBool = write, WriteUInt = write, WriteData = write, WriteEntity = write, WriteVector = write,
        ReadString = read, ReadBool = read, ReadUInt = read, ReadData = read, ReadEntity = read, ReadVector = read,
        Send = function(ply) options.deliver(message, ply) end,
        SendToServer = function() options.deliver(message) end,
        Receive = function(name, fn) receivers[name] = fn end
    }
    function env.receive(msg, ply)
        reading = { unpack(msg) }
        local bits = 0
        for _, v in ipairs(msg) do bits = bits + #tostring(v) * 8 end
        receivers[msg.name](bits, ply)
    end

    if realm == "cl" then
        local panel = {}
        panel.__index = function(_, k) return panel[k] or function() end end
        function panel:IsValid() return not self.gone end
        function panel:GetPos() return 0, 0 end
        function panel:GetSize() return 1500, 900 end
        function panel:Remove() self.gone = true end
        function panel:AddFunction(_, _, fn) env.bridge = fn end
        function panel:QueueJavascript(js) env.js[#env.js + 1] = js end
        env.js = {}
        env.vgui = { Create = function(class)
            local new = setmetatable({ gone = false }, panel)
            if class == "EditablePanel" then env.root = new end
            return new
        end }
        env.fonts, env.texts = {}, {}
        env.surface = setmetatable({ GetTextSize = function(text) return #text * 40, 90 end, CreateFont = function(name, font) env.fonts[name] = font.size end }, { __index = function() return function() end end })
        env.draw = { SimpleText = function(text) env.texts[text] = true end }
        env.GetConVar = function() return { GetString = function() return "de" end } end
        env.ScrW, env.ScrH = function() return 1920 end, function() return 1080 end
        env.EyePos = function() return vec() end
        env.DynamicLight = function() env.light = {} return env.light end
        env.EffectData = function() return { SetOrigin = function() end } end
        env.notification = { AddLegacy = function(text) env.notice = text end }
        env.concommand = { Add = function() end }
        env.Material = function() end
        env.CreateClientConVar = function() return { GetString = function() return "l" end } end
        env.vector_origin = vec()
        env.gui = { MouseX = function() return 0 end }
        env.FrameTime = function() return 0.01 end
        env.system = { IsWindows = function() return true end }
        env.language = { GetPhrase = function(s) return s end }
    end

    function env.tick()
        local due = {}
        for id, t in pairs(timers) do if t.at <= G.now then due[#due + 1] = { id, t } end end
        for _, entry in ipairs(due) do
            local id, t = entry[1], entry[2]
            if timers[id] == t then
                if t.every then t.at = G.now + t.every else timers[id] = nil end
                t.fn()
            end
        end
    end

    if realm == "sv" then G.server = env end
    env.include("autorun/assigarage.lua")
    return env
end

return G
