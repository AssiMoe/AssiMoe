local AC = AssiCustoms

local function isPlayer(value)
    return isentity(value) and IsValid(value) and value:IsPlayer()
end

function AC.Free()
    return DarkRP == nil
end

function AC.WalletReady(ply)
    return AC.Free() or (not ply.DarkRPUnInitialized and ply:getDarkRPVar("money") ~= nil)
end

function AC.CanPay(ply, amount)
    return AC.Free() or amount <= 0 or ply:canAfford(amount)
end

function AC.Pay(ply, amount)
    if amount ~= 0 and not AC.Free() then ply:addMoney(amount) end
end

function AC.IsTuner(ply)
    if #AC.Config.jobs == 0 then return AC.Free() end
    return table.HasValue(AC.Config.jobs, team.GetName(ply:Team()))
end

function AC.ZoneAt(pos)
    for _, zone in ipairs(AC.Config.zones[game.GetMap()] or {}) do
        if pos:DistToSqr(Vector(zone.x, zone.y, zone.z)) <= zone.r * zone.r then return zone end
    end
end

function AC.Near(ply, ent, distance)
    local pos = ply:GetPos()
    return pos:DistToSqr(ent:NearestPoint(pos)) <= distance * distance
end

function AC.Owner(ent)
    local owner = hook.Run("AssiCustoms_GetOwner", ent)
    if isPlayer(owner) then return owner end
    for _, garage in ipairs(AC.Garages) do
        owner = garage.Owner(ent)
        if isPlayer(owner) then return owner end
    end
end

function AC.VehicleId(ent, ply)
    local id = hook.Run("AssiCustoms_GetVehicleId", ent, ply) or ent.AssiId
    if id then return tostring(id) end
    for _, garage in ipairs(AC.Garages) do
        id = garage.VehicleId(ent, ply)
        if id then return id end
    end
end

function AC.ApplyExtras(ent)
    for key, extra in pairs(ent.AssiExtras or {}) do
        local level = ent.AssiCfg and ent.AssiCfg[key]
        if level then
            local api = extra.api
            local old, current = ent[api.max](ent), api.get and ent[api.get](ent)
            ent[api.setMax](ent, math.Round(extra.stock * AC.Mult(key, level)))
            local new = ent[api.max](ent)
            if new ~= old and current then
                ent[api.set](ent, math.Round(current / old * new))
            elseif new > old then
                ent[api.set](ent, new)
            end
        end
    end
end

local reported = {}

local function works(ent, api, stock)
    if pcall(ent[api.setMax], ent, stock) then return true end
    if not reported[api.setMax] then
        reported[api.setMax] = true
        MsgN("[AssiCustoms] " .. api.setMax .. " löst im fremden Addon einen Fehler aus. Die Option wird deshalb nicht angeboten.")
    end
    return false
end

function AC.AddExtras(ent, list)
    timer.Simple(0, function()
        if not IsValid(ent) then return end
        ent.AssiExtras = ent.AssiExtras or {}
        for key, api in pairs(list) do
            local stock = ent[api.setMax] and ent[api.max](ent) or 0
            if stock > 0 and not ent.AssiExtras[key] and works(ent, api, stock) then
                ent.AssiExtras[key] = { api = api, stock = stock }
            end
        end
        AC.ApplyExtras(ent)
    end)
end

function AC.Apply(ent, cfg)
    local base = AC.Base(ent)
    local hidden = base.Hidden(ent)
    local perf = false

    ent.AssiCfg = ent.AssiCfg or {}

    for key, value in pairs(cfg) do
        local bodygroup = AC.BodygroupId(key)
        if AC.Perf[key] then
            ent.AssiCfg[key] = value
            perf = true
        elseif key == "neon" then
            ent.AssiCfg.neon = value
            ent:SetNWInt("AssiNeon", value)
        elseif key == "skin" then
            if value < ent:SkinCount() then AC.ApplyVisual(ent, key, value) end
        elseif bodygroup then
            if not hidden[bodygroup] and value < ent:GetBodygroupCount(bodygroup) then AC.ApplyVisual(ent, key, value) end
        else
            AC.ApplyVisual(ent, key, value)
        end
    end

    if perf then
        base.Apply(ent, ent.AssiCfg)
        AC.ApplyExtras(ent)
    end
end

function AC.VehicleSpawned(ply, ent, id)
    local base = AC.Base(ent)
    if not isPlayer(ply) or not base then return false end

    ent.AssiLoaded = true
    ent.AssiOwner = ply
    if id ~= nil then ent.AssiId = tostring(id) end

    if base.Ready and not base.Ready(ent) then
        timer.Simple(0.1, function() AC.VehicleSpawned(ply, ent, id) end)
        return true
    end

    local cfg = AC.LoadTuning(ply:SteamID64(), AC.VehicleId(ent, ply))
    AC.Apply(ent, cfg)
    hook.Run("AssiCustoms_TuningApplied", ent, ply, cfg)
    return true
end

function AC.Options(ent)
    local base = AC.Base(ent)
    local hidden = base.Hidden(ent)
    local features = base.Features(ent)
    local extras = ent.AssiExtras or {}
    local cfg = ent.AssiCfg or {}
    local list = {}

    local function add(option, price)
        option.price = AC.Free() and 0 or AC.Config.prices[price]
        list[#list + 1] = option
    end

    add({ key = "color", cat = "paint", kind = "color", cur = AC.ToInt(ent:GetColor()) }, "color")

    if ent:SkinCount() > 1 then
        add({ key = "skin", cat = "paint", kind = "choice", n = ent:SkinCount(), cur = ent:GetSkin() }, "skin")
    end

    for _, group in ipairs(ent:GetBodyGroups()) do
        if group.num > 1 and not hidden[group.id] then
            add({ key = "bg" .. group.id, cat = "body", kind = "choice", name = group.name, n = group.num, cur = ent:GetBodygroup(group.id) }, "body")
        end
    end

    if features.neon then
        add({ key = "neon", cat = "neon", kind = "color", off = true, cur = cfg.neon or -1 }, "neon")
    end

    for _, key in ipairs({ "engine", "brakes", "turbo", "tank", "armor" }) do
        if features[key] or extras[key] then
            add({ key = key, cat = "perf", kind = "choice", mul = true, n = #AC.Perf[key] + 1, cur = cfg[key] or 0 }, key)
        end
    end

    return list
end

function AC.FindOption(options, key)
    for _, option in ipairs(options) do
        if option.key == key then return option end
    end
end

function AC.ValidValue(option, value)
    if type(value) ~= "number" or value ~= math.floor(value) or value == option.cur then return false end
    if option.kind == "color" then
        return value <= 0xFFFFFF and value >= (option.off and -1 or 0)
    end
    return value >= 0 and value < option.n
end

function AC.PriceOf(option, value)
    if value < 0 then return 0 end
    if option.mul then return option.price * value end
    return option.price
end
