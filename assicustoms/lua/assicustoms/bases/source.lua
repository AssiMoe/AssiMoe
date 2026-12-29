local AC = AssiCustoms

local PUSH, BRAKE = 200, 400
local tuned = {}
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
    if not istable(params) or not istable(params.engine) or not istable(params.axles) or #params.axles < 2 then return end
    if (params.engine.horsepower or 0) > 0 and (params.engine.maxSpeed or 0) > 0 then return params end
end

local function hasBrakes(params)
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

        local power = AC.Mult("engine", cfg.engine) * AC.Mult("turbo", cfg.turbo)
        local line = params.axles[1].offset - params.axles[#params.axles].offset
        line.z = 0
        tuned[ent] = {
            line = line:GetNormalized(),
            push = PUSH * (power - 1),
            brake = BRAKE * (AC.Mult("brakes", cfg.brakes) - 1),
            limit = params.engine.maxSpeed * (1 + (power - 1) * 0.4)
        }
    end
})

local function drive(ent, tune, seconds)
    local ply, phys = ent:GetDriver(), ent:GetPhysicsObject()
    if not IsValid(ply) or not IsValid(phys) or ent:GetOperatingParams().wheelsInContact < 2 then return end

    local line = ent:LocalToWorld(tune.line) - ent:GetPos()
    local speed, throttle = phys:GetVelocity():Dot(line), ent:GetThrottle()
    local pace, change = math.abs(speed), 0

    if ply:KeyDown(IN_JUMP) or (ply:KeyDown(IN_BACK) and throttle == 0) then
        change = -math.min(tune.brake * seconds, pace)
    elseif throttle > 0 and pace > 10 then
        change = tune.push * math.min(throttle, 1) * math.Clamp((tune.limit - pace) / (tune.limit * 0.15), 0, 1) * seconds
    end

    if change ~= 0 then
        phys:ApplyForceCenter(line * ((speed < 0 and -1 or 1) * change * phys:GetMass()))
    end
end

if SERVER then
    hook.Add("Tick", "AssiCustoms_Source", function()
        local seconds = engine.TickInterval()
        for ent, tune in pairs(tuned) do
            if IsValid(ent) then drive(ent, tune, seconds) else tuned[ent] = nil end
        end
    end)
end
