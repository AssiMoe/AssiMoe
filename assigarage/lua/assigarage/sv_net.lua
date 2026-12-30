local AG = AssiGarage

util.AddNetworkString("AssiGarage")

local MAX_JSON = 32768
local CHUNK = 60000
local BURST, REFILL = 12, 4
local PLACE_RANGE = 300 * 300
local NEAR = 600 * 600
local OFFER_TIME = 300
local KINDS = {
    both = { dealer = true, garage = true, service = true },
    dealer = { dealer = true },
    garage = { garage = true, service = true },
    job = { service = true }
}

local sessions = {}
local buckets = {}
local offers = {}
local catalogVersion = 1

local function send(ply, kind, data)
    if not IsValid(ply) then return end
    local packed = util.Compress(util.TableToJSON(data))
    local parts = math.ceil(#packed / CHUNK)
    for i = 1, parts do
        local piece = string.sub(packed, (i - 1) * CHUNK + 1, i * CHUNK)
        net.Start("AssiGarage")
        net.WriteString(kind)
        net.WriteBool(i == parts)
        net.WriteUInt(#piece, 16)
        net.WriteData(piece, #piece)
        net.Send(ply)
    end
end

function AG.Notify(ply, key, kind, ...)
    send(ply, "msg", { key = key, kind = kind, args = { ... } })
end

local function fail(ply, key, ...)
    AG.Notify(ply, key, 1, ...)
    return false
end

local function distance(ply, place)
    return ply:GetPos():DistToSqr(Vector(place.x, place.y, place.z))
end

local function currentPlace(ply)
    local session = sessions[ply]
    local place = session and session.place and AG.Place(session.place)
    if place and distance(ply, place) <= PLACE_RANGE and AG.HasJob(ply, place.jobs) then return place end
end

local function provides(place, use)
    if use == "service" and AG.Config.general.jobonly and place.kind ~= "job" then return false end
    return KINDS[place.kind][use] == true
end

local function placeFor(ply, use)
    local place = currentPlace(ply)
    if place and provides(place, use) then return place end
    fail(ply, not place and "err_place" or use == "service" and "err_jobonly" or place.kind == "job" and "err_private" or "err_place")
end

local function near(ply, place, ent)
    local range = AG.Config.general.radius ^ 2
    local pos = ent:GetPos()
    if pos:DistToSqr(Vector(place.x, place.y, place.z)) <= range then return true end
    for _, slot in ipairs(place.slots) do
        if pos:DistToSqr(Vector(slot.x, slot.y, slot.z)) <= range then return true end
    end
    return false
end

local function packRow(row)
    local entry, src = AG.Config.vehicles[row.veh], AG.Resolve(row.veh)
    local ent, info = AG.Live(row.id)
    local general = AG.Config.general
    return {
        id = row.id,
        key = row.veh,
        name = row.name,
        orig = entry and entry.name or src and src.name or row.veh,
        model = entry and entry.model ~= "" and entry.model or src and src.model or "",
        missing = src == nil,
        fav = row.fav == 1,
        health = (general.state or row.health == 0) and (info and info.health or row.health) or 100,
        fuel = general.state and (info and info.fuel or row.fuel) or 100,
        color = info and info.color or row.color,
        skin = info and info.skin or row.skin,
        out = ent ~= nil,
        locked = info and info.locked,
        sell = AG.SellValue(row),
        repair = AG.RepairCost(row),
        keys = AG.Keys(row.id)
    }
end

local function packRows(sid)
    local list = {}
    for i, row in ipairs(AG.Rows(sid)) do list[i] = packRow(row) end
    return list
end

local function buildState(ply)
    local sid, place = ply:SteamID64(), currentPlace(ply)
    local general = AG.Config.general
    local state = {
        admin = ply:IsSuperAdmin(),
        owned = packRows(sid),
        max = general.owned,
        tow = general.tow,
        transfer = general.transfer,
        state = general.state,
        service = {},
        denied = {},
        offers = {},
        near = {}
    }
    if place then
        state.place = {
            id = place.id, name = place.name, cats = place.cats,
            dealer = provides(place, "dealer"), garage = provides(place, "garage"), service = provides(place, "service"), job = place.kind == "job"
        }
    end
    if not AG.Free() then state.wallet = ply:getDarkRPVar("money") end

    for key, entry in SortedPairs(AG.Config.vehicles) do
        if not AG.Allowed(ply, entry) then
            state.denied[#state.denied + 1] = key
        elseif entry.service then
            state.service[#state.service + 1] = { key = key }
        end
    end
    for i = #state.service, 1, -1 do
        local item = state.service[i]
        for ent, info in pairs(AG.Active) do
            if info.service and info.sid == sid and info.key == item.key and IsValid(ent) then
                item.id, item.locked, item.health, item.fuel = info.id, info.locked, info.health, info.fuel
            end
        end
        if place and not item.id and not (provides(place, "service") and AG.Serves(place, AG.Config.vehicles[item.key])) then table.remove(state.service, i) end
    end

    for id, offer in pairs(offers) do
        if offer.to == sid then
            state.offers[#state.offers + 1] = { id = id, who = offer.who, name = offer.name, price = offer.price }
        end
    end
    table.sort(state.offers, function(a, b) return a.id < b.id end)

    for _, other in ipairs(player.GetAll()) do
        if other ~= ply and other:GetPos():DistToSqr(ply:GetPos()) <= NEAR then
            state.near[#state.near + 1] = { sid = other:SteamID64(), name = other:Nick() }
        end
    end

    if state.admin then
        local teams, people = {}, {}
        for _, info in pairs(team.GetAllTeams()) do teams[#teams + 1] = info.Name end
        table.sort(teams)
        for i, other in ipairs(player.GetAll()) do people[i] = { sid = other:SteamID64(), name = other:Nick() } end
        state.cfg = general
        state.teams = teams
        state.people = people
        state.places = AG.Places()
        local look = sessions[ply] and sessions[ply].look
        if look then state.look = { sid = look, vehicles = packRows(look) } end
    end
    return state
end

local function sendCatalog(ply)
    local list = {}
    for key, entry in pairs(AG.Config.vehicles) do
        local item = table.Copy(entry)
        item.key = key
        list[#list + 1] = item
    end
    table.sort(list, function(a, b)
        if a.cat ~= b.cat then return a.cat < b.cat end
        if a.name ~= b.name then return a.name < b.name end
        return a.key < b.key
    end)
    send(ply, "catalog", list)
end

local function push(ply, tab)
    local session = sessions[ply]
    if not session then return end
    if session.version ~= catalogVersion then
        session.version = catalogVersion
        sendCatalog(ply)
    end
    local state = buildState(ply)
    local json = util.TableToJSON(state)
    if not tab and session.json == json then return end
    session.json = json
    state.tab = tab
    send(ply, "state", state)
end

local function pushAll()
    for ply in pairs(sessions) do
        if IsValid(ply) then push(ply) else sessions[ply] = nil end
    end
end

local function open(ply, placeId)
    local place = placeId and AG.Place(placeId)
    if place and not AG.HasJob(ply, place.jobs) then return fail(ply, "err_job", table.concat(place.jobs, ", ")) end
    sessions[ply] = { place = placeId }
    push(ply, "auto")
end

function AG.OpenPlace(ply, placeId)
    open(ply, placeId)
end

timer.Create("AssiGarage_Refresh", 3, 0, function()
    for id, offer in pairs(offers) do
        if offer.till < CurTime() then offers[id] = nil end
    end
    pushAll()
end)

local function whole(value, low, high)
    if type(value) ~= "number" or value ~= math.floor(value) or value < low or value > high then return end
    return value
end

local function line(value, low, high)
    if not isstring(value) then return end
    value = string.Trim((string.gsub(value, "%c", " ")))
    local length = utf8.len(value)
    if not length or length < low or length > high then return end
    return value
end

local function sid64(value)
    if isstring(value) and string.match(value, "^%d+$") and #value <= 20 then return value end
end

local function online(value)
    local ply = sid64(value) and player.GetBySteamID64(value)
    if ply and IsValid(ply) then return ply end
end

local function ownRow(ply, data)
    local id = whole(data.id, 1, 2 ^ 31)
    local row = id and AG.Row(id)
    if row and row.sid == ply:SteamID64() then return row end
end

local function title(row)
    if row.name ~= "" then return row.name end
    local entry, src = AG.Config.vehicles[row.veh], AG.Resolve(row.veh)
    return entry and entry.name or src and src.name or row.veh
end

local handlers = {}

function handlers.open(ply)
    open(ply)
end

function handlers.close(ply)
    sessions[ply] = nil
end

function handlers.buy(ply, data)
    local place = placeFor(ply, "dealer")
    if not place then return end
    local entry = isstring(data.key) and AG.Config.vehicles[data.key]
    local color = whole(data.color, -1, 0xFFFFFF)
    if not entry or entry.service or not color or not AG.Serves(place, entry) then return fail(ply, "err_input") end
    if not AG.Allowed(ply, entry) then return fail(ply, "err_denied") end
    if not AG.Resolve(data.key) then return fail(ply, "err_missing") end
    if data.price ~= entry.price then return fail(ply, "err_price") end

    local sid = ply:SteamID64()
    if #AG.Rows(sid) >= AG.Config.general.owned then return fail(ply, "err_limit") end
    if not AG.CanPay(ply, entry.price) then return fail(ply, "err_money") end

    local paid = AG.Free() and 0 or entry.price
    local id = AG.Insert(sid, data.key, paid, color)
    if not id then return fail(ply, "err_input") end
    AG.Pay(ply, -paid)
    AG.Notify(ply, "msg_bought", 0, entry.name)
    hook.Run("AssiGarage_VehicleBought", ply, id, data.key, paid)
end

function handlers.sell(ply, data)
    if not placeFor(ply, "dealer") then return end
    local row = ownRow(ply, data)
    if not row then return fail(ply, "err_input") end
    if AG.Live(row.id) then return fail(ply, "err_live") end
    local value = AG.SellValue(row)
    if data.price ~= value then return fail(ply, "err_price") end
    if not AG.Delete(row.id) then return fail(ply, "err_input") end
    offers[row.id] = nil
    AG.Pay(ply, value)
    AG.Notify(ply, "msg_sold", 0, title(row), { m = value })
    hook.Run("AssiGarage_VehicleSold", ply, row.id, row.veh, value)
end

function handlers.spawn(ply, data)
    local place = placeFor(ply, "garage")
    if not place then return end
    local row = ownRow(ply, data)
    if not row then return fail(ply, "err_input") end
    if AG.Live(row.id) then return fail(ply, "err_live") end
    if row.health == 0 then return fail(ply, "err_broken") end
    local entry = AG.Config.vehicles[row.veh]
    if entry and not AG.Allowed(ply, entry) then return fail(ply, "err_denied") end
    if not AG.Serves(place, entry) then return fail(ply, "err_category") end

    local ent, reason = AG.Spawn(ply, place, row.veh, row)
    if not ent then return fail(ply, reason) end
    offers[row.id] = nil
    AG.Notify(ply, "msg_spawned", 0, title(row))
end

function handlers.service(ply, data)
    local place = placeFor(ply, "service")
    if not place then return end
    local entry = isstring(data.key) and AG.Config.vehicles[data.key]
    if not entry or not entry.service or not AG.Allowed(ply, entry) then return fail(ply, "err_denied") end
    if not AG.Serves(place, entry) then return fail(ply, "err_category") end
    local ent, reason = AG.Spawn(ply, place, data.key)
    if not ent then return fail(ply, reason) end
    AG.Notify(ply, "msg_spawned", 0, entry.name)
end

local function ownLive(ply, data)
    local id = whole(data.id, -2 ^ 31, 2 ^ 31)
    if not id then return end
    local ent, info = AG.Live(id)
    if ent and info.sid == ply:SteamID64() then return ent, info end
end

function handlers.store(ply, data)
    local ent, info = ownLive(ply, data)
    if not ent then return fail(ply, "err_input") end
    local place = placeFor(ply, info.service and "service" or "garage")
    if not place then return end
    if not near(ply, place, ent) then return fail(ply, "err_far") end
    if AG.Occupied(ent) then return fail(ply, "err_occupied") end
    AG.Despawn(ent)
    AG.Notify(ply, "msg_stored", 0, info.name)
end

function handlers.tow(ply, data)
    local ent, info = ownLive(ply, data)
    if not ent then return fail(ply, "err_input") end
    if AG.Occupied(ent) then return fail(ply, "err_occupied") end
    local cost = AG.Config.general.tow
    if not AG.CanPay(ply, cost) then return fail(ply, "err_money") end
    AG.Pay(ply, -cost)
    AG.Despawn(ent)
    AG.Notify(ply, "msg_towed", 0, info.name)
end

function handlers.repair(ply, data)
    if not placeFor(ply, "garage") then return end
    local row = ownRow(ply, data)
    if not row or row.health >= 100 then return fail(ply, "err_input") end
    if AG.Live(row.id) then return fail(ply, "err_live") end
    local cost = AG.RepairCost(row)
    if data.price ~= cost then return fail(ply, "err_price") end
    if not AG.CanPay(ply, cost) then return fail(ply, "err_money") end
    if not AG.Update(row.id, { health = 100 }) then return fail(ply, "err_input") end
    AG.Pay(ply, -cost)
    AG.Notify(ply, "msg_repaired", 0, title(row))
end

function handlers.lock(ply, data)
    if not AG.ToggleLock(ply, whole(data.id, -2 ^ 31, 2 ^ 31)) and data.id then fail(ply, "err_far") end
end

function handlers.fav(ply, data)
    local row = ownRow(ply, data)
    if row then AG.Update(row.id, { fav = 1 - row.fav }) end
end

function handlers.rename(ply, data)
    local row, name = ownRow(ply, data), line(data.name, 0, 30)
    if not row or not name then return fail(ply, "err_input") end
    AG.Update(row.id, { name = name })
    local _, info = AG.Live(row.id)
    row.name = name
    if info then info.name = title(row) end
    AG.Notify(ply, "msg_saved", 0)
end

function handlers.keyadd(ply, data)
    local row, other = ownRow(ply, data), online(data.sid)
    if not row or not other or other == ply then return fail(ply, "err_input") end
    local sid = other:SteamID64()
    AG.AddKey(row.id, sid, other:Nick())
    local _, info = AG.Live(row.id)
    if info then info.keys[sid] = true end
    AG.Notify(ply, "msg_key_given", 0, other:Nick())
    AG.Notify(other, "msg_key_got", 0, ply:Nick(), title(row))
end

function handlers.keydel(ply, data)
    local row, sid = ownRow(ply, data), sid64(data.sid)
    if not row or not sid then return fail(ply, "err_input") end
    AG.RemoveKey(row.id, sid)
    local _, info = AG.Live(row.id)
    if info then info.keys[sid] = nil end
end

function handlers.offer(ply, data)
    if not AG.Config.general.transfer then return fail(ply, "err_denied") end
    local row, other, price = ownRow(ply, data), online(data.sid), whole(data.price, 0, 1000000000)
    if not row or not other or other == ply or not price then return fail(ply, "err_input") end
    if AG.Live(row.id) then return fail(ply, "err_live") end
    offers[row.id] = { from = ply:SteamID64(), to = other:SteamID64(), who = ply:Nick(), name = title(row), price = price, till = CurTime() + OFFER_TIME }
    AG.Notify(ply, "msg_offer_sent", 0, other:Nick())
    AG.Notify(other, "msg_offer", 0, ply:Nick(), title(row))
end

function handlers.answer(ply, data)
    local id = whole(data.id, 1, 2 ^ 31)
    local offer, sid = id and offers[id], ply:SteamID64()
    if not offer or offer.to ~= sid then return fail(ply, "err_offer") end
    local seller = online(offer.from)
    if data.yes ~= true then
        offers[id] = nil
        if seller then AG.Notify(seller, "msg_offer_declined", 1, ply:Nick()) end
        return
    end

    local row = AG.Row(id)
    if not AG.Config.general.transfer or not seller or not row or row.sid ~= offer.from or AG.Live(id) or offer.till < CurTime() then
        offers[id] = nil
        return fail(ply, "err_offer")
    end
    if data.price ~= offer.price then return fail(ply, "err_price") end
    if #AG.Rows(sid) >= AG.Config.general.owned then return fail(ply, "err_limit") end
    if not AG.CanPay(ply, offer.price) then return fail(ply, "err_money") end
    if not AG.Update(id, { sid = sid, fav = 0 }) then return fail(ply, "err_input") end

    offers[id] = nil
    AG.ClearKeys(id)
    AG.Pay(ply, -offer.price)
    AG.Pay(seller, offer.price)
    if AssiCustoms and AssiCustoms.LoadTuning and AssiCustoms.SaveTuning then
        local tuning = "garage:" .. id
        for part, value in pairs(AssiCustoms.LoadTuning(offer.from, tuning)) do AssiCustoms.SaveTuning(sid, tuning, part, value) end
    end
    AG.Notify(ply, "msg_transfer_got", 0, offer.name)
    AG.Notify(seller, "msg_transfer_done", 0, offer.name, ply:Nick())
    hook.Run("AssiGarage_VehicleTransferred", seller, ply, id, offer.price)
end

local admin = {}

function admin.general(_, data)
    local new = {
        owned = whole(data.owned, 1, 1000),
        out = whole(data.out, 1, 100),
        sell = whole(data.sell, 0, 100),
        repair = whole(data.repair, 0, 100),
        tow = whole(data.tow, 0, 1000000000),
        radius = whole(data.radius, 100, 10000),
        leave = whole(data.leave, 0, 1440)
    }
    for _, key in ipairs({ "transfer", "state", "lock", "jobonly" }) do
        if type(data[key]) == "boolean" then new[key] = data[key] end
    end
    if table.Count(new) ~= table.Count(AG.Config.general) then return false end
    AG.Config.general = new
end

function admin.vadd(_, data)
    local price = whole(data.price, 0, 1000000000)
    if not price or not istable(data.keys) then return false end
    for _, key in pairs(data.keys) do
        local src = AG.Resolve(key)
        if src and not AG.Config.vehicles[key] then
            AG.Config.vehicles[key] = { name = src.name, cat = src.cat, model = src.model, price = price, service = false, jobs = {}, ranks = {} }
        end
    end
    catalogVersion = catalogVersion + 1
end

local function names(values, check)
    local result = {}
    if not istable(values) or table.Count(values) > 200 then return end
    for _, value in pairs(values) do
        value = line(value, 1, 60)
        if value and (not check or check(value)) and not table.HasValue(result, value) then result[#result + 1] = value end
    end
    return result
end

local function isTeam(name)
    for _, info in pairs(team.GetAllTeams()) do
        if info.Name == name then return true end
    end
    return false
end

local function modelPath(value, empty)
    value = line(value, 0, 200)
    if value == "" and empty then return value end
    if value and string.match(value, "^models/.+%.mdl$") then return value end
end

function admin.vsave(_, data)
    local entry = isstring(data.key) and AG.Config.vehicles[data.key]
    local name, cat, price, model = line(data.name, 1, 60), line(data.cat, 1, 60), whole(data.price, 0, 1000000000), modelPath(data.model, true)
    local jobs, ranks = names(data.jobs, isTeam), names(data.ranks)
    if not entry or not name or not cat or not price or not model or not jobs or not ranks then return false end
    AG.Config.vehicles[data.key] = { name = name, cat = cat, model = model, price = price, service = data.service == true, jobs = jobs, ranks = ranks }
    catalogVersion = catalogVersion + 1
end

function admin.vdel(_, data)
    if not isstring(data.key) or not AG.Config.vehicles[data.key] then return false end
    AG.Config.vehicles[data.key] = nil
    catalogVersion = catalogVersion + 1
end

local function spotAt(pos, yaw)
    return { x = math.Round(pos.x), y = math.Round(pos.y), z = math.Round(pos.z), yaw = math.Round(yaw) }
end

local function spot(ply)
    return spotAt(ply:GetPos(), ply:EyeAngles().y)
end

local function addPlace(place, name)
    name = line(name, 1, 40)
    if not name then return false end
    local places, id = AG.Places(), 1
    for _, other in ipairs(places) do id = math.max(id, other.id + 1) end
    place.id, place.name, place.kind, place.cats, place.jobs, place.slots = id, name, "both", {}, {}, {}
    place.model = "models/humans/group01/male_07.mdl"
    places[#places + 1] = place
    AG.SpawnNPCs()
end

function admin.pladd(ply, data)
    return addPlace(spot(ply), data.name)
end

local function onPlace(action)
    return function(ply, data)
        local place, index = AG.Place(data.id)
        if not place or action(ply, place, data, index) == false then return false end
        AG.SpawnNPCs()
    end
end

admin.plsave = onPlace(function(_, place, data)
    local name, model, cats, jobs = line(data.name, 1, 40), modelPath(data.model), names(data.cats), names(data.jobs, isTeam)
    if not name or not cats or not jobs or not KINDS[data.kind] or (data.kind == "job" and #jobs == 0) then return false end
    if not model or not file.Exists(model, "GAME") then return false end
    place.name, place.model, place.cats, place.jobs, place.kind = name, model, cats, jobs, data.kind
end)

admin.plmove = onPlace(function(ply, place)
    table.Merge(place, spot(ply))
end)

admin.pldel = onPlace(function(_, _, _, index)
    table.remove(AG.Places(), index)
end)

admin.slotadd = onPlace(function(ply, place)
    place.slots[#place.slots + 1] = spot(ply)
end)

admin.slotdel = onPlace(function(_, place, data)
    local index = whole(data.index, 1, #place.slots)
    if not index then return false end
    table.remove(place.slots, index)
end)

function admin.give(_, data)
    local sid = sid64(data.sid)
    if not sid or not isstring(data.key) or not AG.Resolve(data.key) then return false end
    local id = AG.Insert(sid, data.key, 0, -1)
    if not id then return false end
    hook.Run("AssiGarage_VehicleBought", online(sid), id, data.key, 0)
end

function admin.take(_, data)
    local id = whole(data.id, 1, 2 ^ 31)
    if not id or not AG.Row(id) then return false end
    local ent = AG.Live(id)
    if ent then AG.Despawn(ent) end
    offers[id] = nil
    return AG.Delete(id)
end

function admin.fetch(_, data)
    local ent = whole(data.id, 1, 2 ^ 31) and AG.Live(data.id)
    if not ent then return false end
    AG.Despawn(ent)
end

function admin.fix(_, data)
    local id = whole(data.id, 1, 2 ^ 31)
    if not id or not AG.Row(id) or AG.Live(id) then return false end
    return AG.Update(id, { health = 100, fuel = 100 })
end

for name, action in pairs(admin) do
    handlers[name] = function(ply, data)
        if not ply:IsSuperAdmin() then return end
        if action(ply, data) == false then return fail(ply, "err_input") end
        AG.SaveConfig()
        AG.Notify(ply, "msg_saved", 0)
        pushAll()
    end
end

function handlers.look(ply, data)
    if ply:IsSuperAdmin() and sessions[ply] then sessions[ply].look = sid64(data.sid) end
end

local function nearest(pos, slots, range)
    local best, found, index = range * range
    for _, place in ipairs(AG.Places()) do
        for i, point in ipairs(slots and place.slots or { place }) do
            local away = pos:DistToSqr(Vector(point.x, point.y, point.z))
            if away <= best then best, found, index = away, place, i end
        end
    end
    return found, index
end

local function toolDone()
    AG.SaveConfig()
    pushAll()
    return true
end

function AG.ToolPlace(ply, pos, name)
    if not ply:IsSuperAdmin() or addPlace(spotAt(pos, ply:EyeAngles().y + 180), name) == false then return false end
    AG.Notify(ply, "msg_saved", 0)
    return toolDone()
end

function AG.ToolSlot(ply, pos)
    if not ply:IsSuperAdmin() then return false end
    local place = nearest(pos, false, 100000)
    if not place then return fail(ply, "err_noplace") end
    place.slots[#place.slots + 1] = spotAt(pos, ply:EyeAngles().y)
    AG.Notify(ply, "msg_slot", 0, place.name)
    return toolDone()
end

function AG.ToolRemove(ply, pos)
    if not ply:IsSuperAdmin() then return false end
    local place, index = nearest(pos, true, 120)
    if not place then return fail(ply, "err_noslot") end
    table.remove(place.slots, index)
    AG.Notify(ply, "msg_slot_gone", 0, place.name)
    return toolDone()
end

function AG.ToolShow(ply)
    if ply:IsSuperAdmin() then send(ply, "places", AG.Places()) end
end

local function allowed(ply)
    local bucket = buckets[ply] or { tokens = BURST, time = CurTime() }
    bucket.tokens = math.min(BURST, bucket.tokens + (CurTime() - bucket.time) * REFILL)
    bucket.time = CurTime()
    buckets[ply] = bucket
    if bucket.tokens < 1 then return false end
    bucket.tokens = bucket.tokens - 1
    return true
end

net.Receive("AssiGarage", function(bits, ply)
    if not allowed(ply) or bits > (MAX_JSON + 64) * 8 then return end
    local handler = handlers[net.ReadString()]
    local data = util.JSONToTable(net.ReadString())
    if not handler or not istable(data) then return end
    handler(ply, data)
    push(ply)
end)

hook.Add("PlayerDisconnected", "AssiGarage_Net", function(ply)
    sessions[ply] = nil
    buckets[ply] = nil
end)

hook.Add("PlayerSay", "AssiGarage_Open", function(ply, text)
    text = string.lower(string.Trim(text))
    if text == "!garage" or text == "/garage" then
        open(ply)
        return ""
    end
end)
