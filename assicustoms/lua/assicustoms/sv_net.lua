local AC = AssiCustoms

util.AddNetworkString("AssiCustoms")
util.AddNetworkString("AssiCustoms_Anim")

local MAX_JSON = 8192
local BURST, REFILL = 12, 4
local watching = {}
local buckets = {}

function AC.Send(target, kind, data)
    local list = {}
    for _, ply in pairs(istable(target) and target or { target }) do
        if IsValid(ply) then list[#list + 1] = ply end
    end
    if #list == 0 then return end

    local packed = util.Compress(util.TableToJSON(data))
    net.Start("AssiCustoms")
    net.WriteString(kind)
    net.WriteUInt(#packed, 16)
    net.WriteData(packed, #packed)
    net.Send(list)
end

function AC.Notify(ply, key, kind, ...)
    AC.Send(ply, "msg", { key = key, kind = kind, args = { ... } })
end

function AC.PlayInstall(tuner, ent)
    local pos = ent:NearestPoint(tuner:EyePos())
    net.Start("AssiCustoms_Anim")
    net.WriteEntity(tuner)
    net.WriteVector(pos)
    net.SendPVS(pos)
    ent:EmitSound("ambient/energy/zap1.wav", 65, 130, 0.4)
end

function AC.SendCatalog(customer)
    local catalog = AC.Catalogs[customer]
    AC.Send(customer, "catalog", {
        ent = catalog.ent:EntIndex(),
        name = AC.Base(catalog.ent).Name(catalog.ent),
        tuner = catalog.tuner,
        options = AC.Options(catalog.ent)
    })
end

local function packOrder(order, viewer)
    local mine = order.tuner == viewer
    local taken, items = {}, {}
    for i, item in ipairs(order.items) do
        taken[item.key] = true
        items[i] = { key = item.key, name = item.name, value = item.value, price = item.price, state = item.state }
    end

    local extras
    if mine then
        extras = {}
        for _, option in ipairs(AC.Options(order.ent)) do
            if not taken[option.key] then extras[#extras + 1] = option end
        end
    end

    return {
        id = order.id,
        who = order.customerName,
        name = order.name,
        ent = order.ent:EntIndex(),
        tuner = order.tunerName,
        mine = mine,
        busy = order.busy,
        items = items,
        extras = extras
    }
end

local function customersAt(zone)
    local list = {}
    for _, ent in ipairs(ents.FindInSphere(Vector(zone.x, zone.y, zone.z), zone.r)) do
        local base = AC.Base(ent)
        local owner = base and AC.ZoneAt(ent:GetPos()) == zone and AC.Owner(ent)
        if owner then
            list[#list + 1] = {
                ent = ent:EntIndex(),
                who = owner:Nick(),
                name = base.Name(ent),
                busy = (AC.OrderOf("customer", owner) or AC.OrderOf("ent", ent)) ~= nil
            }
        end
    end
    table.sort(list, function(a, b) return a.ent < b.ent end)
    return list
end

local function buildState(ply)
    local state = { tuner = AC.IsTuner(ply), admin = ply:IsSuperAdmin(), jobless = #AC.Config.jobs == 0 and not AC.Free() }

    local own = AC.OrderOf("customer", ply)
    if own then state.own = packOrder(own, NULL) end

    if state.tuner then
        local zone = AC.ZoneAt(ply:GetPos())
        state.zone = zone and zone.name
        state.customers = zone and customersAt(zone) or {}
        state.orders = {}
        for _, order in pairs(AC.Orders) do
            if not order.tuner or order.tuner == ply then
                state.orders[#state.orders + 1] = packOrder(order, ply)
            end
        end
        table.sort(state.orders, function(a, b) return a.id < b.id end)
    end

    if state.admin then
        local teams = {}
        for _, info in pairs(team.GetAllTeams()) do teams[#teams + 1] = info.Name end
        table.sort(teams)
        state.cfg = { prices = AC.Config.prices, commission = AC.Config.commission, seconds = AC.Config.seconds, jobs = AC.Config.jobs, teams = teams }
        state.zones = AC.Config.zones[game.GetMap()] or {}
    end

    return state
end

function AC.Push(ply, tab)
    local state = buildState(ply)
    local json = util.TableToJSON(state)
    if not tab and watching[ply] == json then return end
    watching[ply] = json
    state.tab = tab
    AC.Send(ply, "state", state)
end

function AC.PushAll()
    for ply in pairs(watching) do
        if IsValid(ply) then AC.Push(ply) else watching[ply] = nil end
    end
end

timer.Create("AssiCustoms_Refresh", 3, 0, function()
    for _, order in pairs(AC.Orders) do
        if order.tuner and not AC.IsTuner(order.tuner) then AC.ReleaseOrder(order) end
    end
    AC.PushAll()
end)

local function wholeNumber(value, low, high)
    if type(value) ~= "number" or value ~= math.floor(value) or value < low or value > high then return end
    return value
end

local handlers = {}

function handlers.open(ply)
    AC.Push(ply, "auto")
end

function handlers.close(ply)
    watching[ply] = nil
    AC.Catalogs[ply] = nil
end

function handlers.offer(ply, data)
    local index = wholeNumber(data.ent, 1, 8191)
    if index then AC.OpenCatalog(ply, Entity(index)) end
end

function handlers.order(ply, data)
    AC.CreateOrder(ply, data.items, data.total)
end

local function onOrder(action)
    return function(ply, data)
        local order = AC.Orders[data.id]
        if order then action(ply, order, data) end
    end
end

handlers.accept = onOrder(AC.AcceptOrder)
handlers.finish = onOrder(AC.FinishOrder)

handlers.install = onOrder(function(ply, order, data)
    AC.StartInstall(ply, order, data.key)
end)

handlers.propose = onOrder(function(ply, order, data)
    AC.ProposePart(ply, order, data.key, data.value)
end)

handlers.answer = onOrder(function(ply, order, data)
    AC.AnswerPart(ply, order, data.key, data.yes == true)
end)

handlers.cancel = onOrder(function(ply, order)
    if order.customer == ply or order.tuner == ply then AC.CancelOrder(order) end
end)

local function onAdmin(action)
    return function(ply, data)
        if not ply:IsSuperAdmin() then return end
        if action(ply, data) == false then return AC.Notify(ply, "err_input", 1) end
        AC.SaveConfig()
        AC.Notify(ply, "msg_saved", 0)
        AC.PushAll()
    end
end

handlers.config = onAdmin(function(_, data)
    if not istable(data.prices) or not istable(data.jobs) then return false end

    local prices = {}
    for key in pairs(AC.Config.prices) do
        prices[key] = wholeNumber(data.prices[key], 0, 1000000000)
        if not prices[key] then return false end
    end

    local commission = wholeNumber(data.commission, 0, 100)
    local seconds = wholeNumber(data.seconds, 1, 120)
    if not commission or not seconds then return false end

    local wanted, jobs = {}, {}
    for _, name in pairs(data.jobs) do wanted[name] = true end
    for _, info in pairs(team.GetAllTeams()) do
        if wanted[info.Name] then jobs[#jobs + 1] = info.Name end
    end

    AC.Config.prices, AC.Config.commission, AC.Config.seconds, AC.Config.jobs = prices, commission, seconds, jobs
end)

handlers.zoneadd = onAdmin(function(ply, data)
    local radius = wholeNumber(data.radius, 100, 5000)
    local name = isstring(data.name) and string.Trim(data.name) or ""
    if not radius or name == "" or #name > 40 then return false end

    local map, pos = game.GetMap(), ply:GetPos()
    AC.Config.zones[map] = AC.Config.zones[map] or {}
    table.insert(AC.Config.zones[map], { name = name, x = math.Round(pos.x), y = math.Round(pos.y), z = math.Round(pos.z), r = radius })
end)

handlers.zonedel = onAdmin(function(_, data)
    local zones = AC.Config.zones[game.GetMap()] or {}
    local index = wholeNumber(data.index, 1, #zones)
    if not index then return false end
    table.remove(zones, index)
end)

local function allowed(ply)
    local bucket = buckets[ply] or { tokens = BURST, time = CurTime() }
    bucket.tokens = math.min(BURST, bucket.tokens + (CurTime() - bucket.time) * REFILL)
    bucket.time = CurTime()
    buckets[ply] = bucket
    if bucket.tokens < 1 then return false end
    bucket.tokens = bucket.tokens - 1
    return true
end

net.Receive("AssiCustoms", function(bits, ply)
    if not allowed(ply) or bits > (MAX_JSON + 64) * 8 then return end

    local handler = handlers[net.ReadString()]
    local data = util.JSONToTable(net.ReadString())
    if handler and istable(data) then handler(ply, data) end
end)

hook.Add("PlayerDisconnected", "AssiCustoms_Net", function(ply)
    watching[ply] = nil
    buckets[ply] = nil
end)

hook.Add("PlayerSay", "AssiCustoms_Open", function(ply, text)
    text = string.lower(string.Trim(text))
    if text == "!tuning" or text == "/tuning" then
        AC.Push(ply, "auto")
        return ""
    end
end)
