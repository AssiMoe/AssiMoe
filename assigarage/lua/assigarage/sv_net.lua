local AG = AssiGarage

util.AddNetworkString("AssiGarage")

local sessions, last = {}, {}

function AG.Send(ply, kind, data)
    local packed = util.Compress(util.TableToJSON(data))
    if #packed > 65000 then return ErrorNoHalt("[AssiGarage] Nachricht zu groß: " .. kind .. "\n") end
    net.Start("AssiGarage")
    net.WriteString(kind)
    net.WriteUInt(#packed, 16)
    net.WriteData(packed, #packed)
    net.Send(ply)
end

local function npcOf(ply)
    local npc = sessions[ply]
    if IsValid(npc) and ply:Alive() and ply:GetPos():DistToSqr(npc:GetPos()) <= 40000 then return npc end
end

local function offers(ply, category)
    local scan, found = AG.Scan(), {}
    for key, v in pairs(AG.Config.vehicles) do
        if not v.duty and AG.Allowed(ply, v) and (category == "" or v.cat == category) then
            found[#found + 1] = { key = key, name = v.name, cat = v.cat, price = v.price, model = scan[key] and scan[key].model or v.model }
        end
    end
    table.sort(found, function(a, b) return a.price < b.price end)
    return found
end

local function cars(ply)
    local out, scan, found = AG.OutOf(ply), AG.Scan(), {}
    local function add(car, duty)
        local v = AG.Config.vehicles[car.veh] or {}
        found[#found + 1] = {
            id = car.id, name = car.name, cat = v.cat or "?", duty = duty, out = out[car.id] ~= nil,
            fav = tonumber(car.fav) == 1, destroyed = car.destroyed == "1", model = scan[car.veh] and scan[car.veh].model
        }
    end
    for _, row in ipairs(AG.Query("SELECT * FROM assigarage_cars WHERE owner = ? ORDER BY fav DESC, name", ply:SteamID64()) or {}) do
        row.id = tonumber(row.id)
        add(row, false)
    end
    for key, v in pairs(AG.Config.vehicles) do
        if v.duty and AG.Allowed(ply, v) then add({ id = "d:" .. key, veh = key, name = v.name }, true) end
    end
    return found
end

function AG.Push(ply, tab)
    local npc = npcOf(ply)
    local players = {}
    for _, other in ipairs(player.GetAll()) do
        if other ~= ply and not other:IsBot() then players[#players + 1] = { id = other:EntIndex(), name = other:Nick() } end
    end
    AG.Send(ply, "state", {
        tab = tab, admin = ply:IsSuperAdmin(), dealer = npc and npc:GetKind() == "dealer" or false,
        garage = npc and npc:GetKind() == "garage" or false,
        offers = npc and npc:GetKind() == "dealer" and offers(ply, npc:GetCategory()) or {},
        cars = cars(ply), players = players,
        money = DarkRP and { sign = GAMEMODE.Config.currency or "$", have = ply:getDarkRPVar("money") or 0 } or false
    })
end

function AG.Open(ply, npc)
    sessions[ply] = npc
    AG.Push(ply, npc and npc:GetKind() or (ply:IsSuperAdmin() and "admin" or "garage"))
end

local function pushAdmin(ply)
    local scan, rows = AG.Scan(), {}
    for key, v in pairs(AG.Config.vehicles) do
        local s = scan[key]
        rows[#rows + 1] = { key = key, name = v.name, cat = v.cat, price = v.price, jobs = v.jobs, ranks = v.ranks, duty = v.duty, on = true, source = s and s.source or "?" }
    end
    for key, s in pairs(scan) do
        if not AG.Config.vehicles[key] then rows[#rows + 1] = { key = key, name = s.name, cat = s.cat, source = s.source } end
    end
    local settings = {}
    for name in pairs(AG.Defaults) do
        if name ~= "vehicles" then settings[name] = AG.Config[name] end
    end
    AG.Send(ply, "admin", { rows = rows, settings = settings })
end

local function text(value, max)
    if type(value) ~= "string" then return "" end
    return string.sub(string.Trim((string.gsub(value, "%c", ""))), 1, max)
end

local function number(value)
    value = tonumber(value)
    if value and value >= 0 and value <= 1000000000 then return math.floor(value) end
end

local handlers, admin = {}, {}

function handlers.refresh(ply)
    AG.Push(ply)
end

function handlers.buy(ply, data)
    local npc = npcOf(ply)
    local v = AG.Config.vehicles[data.key]
    if not npc or npc:GetKind() ~= "dealer" or not v or npc:GetCategory() ~= "" and v.cat ~= npc:GetCategory() then
        return AG.Notify(ply, "err_far", true)
    end
    AG.Buy(ply, data.key)
end

local function atGarage(action)
    return function(ply, data)
        local npc = npcOf(ply)
        if not npc or npc:GetKind() ~= "garage" then return AG.Notify(ply, "err_far", true) end
        action(ply, data, npc)
    end
end

handlers.spawn = atGarage(function(ply, data, npc) AG.Spawn(ply, data.id, npc:GetPos()) end)
handlers.tow = atGarage(function(ply, data) AG.Tow(ply, data.id) end)
handlers.repair = atGarage(function(ply, data) AG.Repair(ply, data.id) end)
handlers.sell = atGarage(function(ply, data) AG.Sell(ply, data.id) end)
handlers.give = atGarage(function(ply, data) AG.Transfer(ply, data.id, Entity(number(data.player) or 0)) end)

handlers.park = atGarage(function(ply, data, npc)
    local ent = AG.OutOf(ply)[data.id]
    local radius = AG.Config.parkRadius
    if not ent or ent:GetPos():DistToSqr(npc:GetPos()) > radius * radius then return AG.Notify(ply, "err_far", true) end
    AG.Store(ply, data.id)
    AG.Notify(ply, "msg_parked")
end)

function handlers.share(ply, data)
    AG.Share(ply, data.id, Entity(number(data.player) or 0), data.give == true)
end

function handlers.fav(ply, data)
    if not number(data.id) then return end
    AG.Query("UPDATE assigarage_cars SET fav = 1 - fav WHERE id = ? AND owner = ?", data.id, ply:SteamID64())
end

function handlers.rename(ply, data)
    local name = text(data.name, 40)
    if not number(data.id) or name == "" then return end
    AG.Query("UPDATE assigarage_cars SET name = ? WHERE id = ? AND owner = ?", name, data.id, ply:SteamID64())
end

function admin.admin() end

function admin.vset(_, data)
    local key, price = text(data.key, 120), number(data.price)
    if not string.match(key, "^%a+:.+$") or not price then return false end
    local s = AG.Scan()[key] or {}
    local name, cat = text(data.name, 60), text(data.cat, 40)
    AG.Config.vehicles[key] = {
        price = price, name = name ~= "" and name or s.name or key, cat = cat ~= "" and cat or s.cat or "?",
        jobs = text(data.jobs, 300), ranks = text(data.ranks, 200), duty = data.duty == true, model = s.model
    }
end

function admin.vdel(_, data)
    if type(data.key) ~= "string" then return false end
    AG.Config.vehicles[data.key] = nil
end

function admin.vall(_, data)
    local price = number(data.price)
    if not price or type(data.keys) ~= "table" then return false end
    local scan = AG.Scan()
    for _, key in pairs(data.keys) do
        local s = scan[key]
        if s and not AG.Config.vehicles[key] then
            AG.Config.vehicles[key] = { price = price, name = s.name, cat = s.cat, jobs = "", ranks = "", duty = false, model = s.model }
        end
    end
end

function admin.settings(_, data)
    for name, default in pairs(AG.Defaults) do
        if name == "rankLimits" then
            AG.Config[name] = text(data[name], 300)
        elseif name ~= "vehicles" then
            AG.Config[name] = number(data[name]) or AG.Config[name] or default
        end
    end
end

local buckets = {}

local function allowed(ply)
    local bucket = buckets[ply] or { tokens = 10, time = CurTime() }
    bucket.tokens = math.min(10, bucket.tokens + (CurTime() - bucket.time) * 3)
    bucket.time = CurTime()
    buckets[ply] = bucket
    if bucket.tokens < 1 then return false end
    bucket.tokens = bucket.tokens - 1
    return true
end

net.Receive("AssiGarage", function(bits, ply)
    if not allowed(ply) or bits > 60000 * 8 then return end
    local action = net.ReadString()
    local data = util.JSONToTable(net.ReadString())
    if not istable(data) then return end

    if admin[action] then
        if not ply:IsSuperAdmin() or admin[action](ply, data) == false then return AG.Notify(ply, "err_input", true) end
        if action ~= "admin" then
            AG.SaveConfig()
            AG.Notify(ply, "msg_saved")
        end
        pushAdmin(ply)
    elseif handlers[action] then
        handlers[action](ply, data)
        if action ~= "refresh" then AG.Push(ply) end
    end
end)

hook.Add("PlayerSay", "AssiGarage", function(ply, message)
    message = string.lower(string.Trim(message))
    if message == "!garage" then
        AG.Open(ply)
        return ""
    elseif message == "!lock" then
        AG.ToggleLock(ply)
        return ""
    end
end)

concommand.Add("assigarage_lock", function(ply)
    if IsValid(ply) and (last[ply] or 0) < CurTime() then
        last[ply] = CurTime() + 0.5
        AG.ToggleLock(ply)
    end
end)

concommand.Add("assigarage", function(ply)
    if IsValid(ply) and (last[ply] or 0) < CurTime() then
        last[ply] = CurTime() + 0.5
        AG.Open(ply)
    end
end)

hook.Add("PlayerDisconnected", "AssiGarage_Net", function(ply)
    sessions[ply], last[ply], buckets[ply] = nil, nil, nil
end)
