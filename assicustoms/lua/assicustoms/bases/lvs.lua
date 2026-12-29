local AC = AssiCustoms

local all = setmetatable({}, { __index = function() return true end })

local function isTrailer(ent)
    return ent:GetVehicleType() == "LBaseTrailer"
end

local function powerField(ent)
    if isTrailer(ent) or ent:GetClass() == "lunasflightschool_atte" then return end
    for _, field in ipairs({ "MaxThrustHeli", "ThrustUp", "MaxThrust", "EngineTorque" }) do
        if isnumber(ent[field]) then return field end
    end
end

AC.RegisterBase({
    id = "lvs",
    priority = 10,
    Detect = function(ent)
        return ent.LVS == true
    end,
    Ready = function(ent)
        return ent:GetlvsReady()
    end,
    Key = function(ent)
        return ent:GetClass()
    end,
    Name = function(ent)
        return ent.PrintName or ent:GetClass()
    end,
    Hidden = function(ent)
        if ent.OnLeftTrackDestroyed or ent.ThrustUp or ent.MaxThrustHeli or isTrailer(ent) then return all end
        return {}
    end,
    Features = function(ent)
        local field = powerField(ent)
        local ground = field == "EngineTorque"
        return {
            neon = ground,
            engine = field ~= nil,
            brakes = ground,
            turbo = ground and ent.AllowTurbo == true and IsValid(ent:GetEngine())
                and (IsValid(ent.AssiTurbo) or not IsValid(ent:GetTurbo()))
        }
    end,
    Apply = function(ent, cfg)
        local field = powerField(ent)
        if not field then return end

        local stock = ent.AssiStock
        if not stock then
            stock = { power = ent.OriginalTorque or ent[field], brakes = ent.WheelBrakeForce }
            ent.AssiStock = stock
        end

        if field == "EngineTorque" then
            if cfg.turbo ~= 1 then
                if IsValid(ent.AssiTurbo) then ent.AssiTurbo:Remove() end
            elseif ent.AllowTurbo and IsValid(ent:GetEngine()) and not IsValid(ent:GetTurbo()) then
                ent.AssiTurbo = ent:AddTurboCharger()
            end
            ent.WheelBrakeForce = stock.brakes * AC.Mult("brakes", cfg.brakes)
        end

        local bonus = stock.power * (AC.Mult("engine", cfg.engine) - 1)
        ent[field] = ent[field] - (ent.AssiBonus or 0) + bonus
        ent.AssiBonus = bonus
    end
})
