local AC = AssiCustoms

local HU_PER_MPH = 17.6
local classes = {
    prop_vehicle_jeep = true,
    prop_vehicle_jeep_old = true,
    prop_vehicle_apc = true,
    prop_vehicle_airboat = true
}

local function isBoat(ent)
    return ent:GetClass() == "prop_vehicle_airboat"
end

local function getParams(ent)
    if isBoat(ent) then return end
    local params = ent:GetVehicleParams()
    if istable(params) and istable(params.engine) and (params.engine.horsepower or 0) > 0 then return params end
end

local function hasBrakes(params)
    if not istable(params.axles) then return false end
    for _, axle in pairs(params.axles) do
        if (axle.brakeFactor or 0) > 0 then return true end
    end
    return false
end

AC.RegisterBase({
    id = "source",
    priority = 0,
    Detect = function(ent)
        return classes[ent:GetClass()] == true and not ent.sligwolf_vehicle
    end,
    Key = function(ent)
        return ent:GetModel()
    end,
    Name = function(ent)
        local entry = list.GetForEdit("Vehicles")[ent:GetVehicleClass()]
        return entry and entry.Name or string.GetFileFromFilename(string.StripExtension(ent:GetModel()))
    end,
    Hidden = function()
        return {}
    end,
    Features = function(ent)
        local params = getParams(ent)
        return {
            neon = not isBoat(ent),
            engine = params ~= nil,
            brakes = params ~= nil and hasBrakes(params),
            turbo = params ~= nil
        }
    end,
    Apply = function(ent, cfg)
        local params = getParams(ent)
        if not params then return end

        local engine = params.engine
        local stock = ent.AssiStock
        if not stock then
            stock = { horsepower = engine.horsepower, maxSpeed = (engine.maxSpeed or 0) / HU_PER_MPH, brakes = {} }
            for i, axle in pairs(params.axles or {}) do
                stock.brakes[i] = axle.brakeFactor
            end
            ent.AssiStock = stock
        end

        local power = AC.Mult("engine", cfg.engine) * AC.Mult("turbo", cfg.turbo)
        engine.horsepower = stock.horsepower * power
        engine.maxSpeed = stock.maxSpeed * (1 + (power - 1) * 0.4)
        engine.maxRevSpeed = (engine.maxRevSpeed or 0) / HU_PER_MPH
        engine.boostMaxSpeed = (engine.boostMaxSpeed or 0) / HU_PER_MPH

        for i, factor in pairs(stock.brakes) do
            params.axles[i].brakeFactor = factor * AC.Mult("brakes", cfg.brakes)
        end

        ent:SetVehicleParams(params)
    end
})
