local AC = AssiCustoms

AC.RegisterBase({
    id = "glide",
    priority = 10,
    Detect = function(ent)
        return ent.IsGlideVehicle == true
    end,
    Key = function(ent)
        return ent:GetClass()
    end,
    Name = function(ent)
        return ent.PrintName or ent:GetClass()
    end,
    Hidden = function(ent)
        local ids = {}
        for _, light in ipairs(ent.LightBodygroups or {}) do
            ids[light.bodyGroupId] = true
        end
        for _, light in ipairs(ent.SirenLights or {}) do
            if light.bodygroup then ids[light.bodygroup] = true end
        end
        return ids
    end,
    Features = function(ent)
        local stock = ent.AssiStock
        local turbo = isfunction(ent.SetTurboCharged)
        if turbo then
            local factory
            if stock then factory = stock.turbo else factory = ent:GetTurboCharged() end
            turbo = not factory
        end
        return {
            neon = isfunction(ent.SetBrakePower),
            engine = isfunction(ent.SetMinRPMTorque) and isfunction(ent.SetMaxRPMTorque),
            brakes = isfunction(ent.SetBrakePower),
            turbo = turbo
        }
    end,
    Apply = function(ent, cfg)
        if not isfunction(ent.SetMinRPMTorque) or not isfunction(ent.SetBrakePower) then return end

        local stock = ent.AssiStock
        if not stock then
            stock = {
                minTorque = ent:GetMinRPMTorque(),
                maxTorque = ent:GetMaxRPMTorque(),
                brakes = ent:GetBrakePower(),
                turbo = ent:GetTurboCharged()
            }
            ent.AssiStock = stock
        end

        local power = AC.Mult("engine", cfg.engine)
        ent:SetMinRPMTorque(stock.minTorque * power)
        ent:SetMaxRPMTorque(stock.maxTorque * power)
        ent:SetBrakePower(stock.brakes * AC.Mult("brakes", cfg.brakes))
        ent:SetTurboCharged(stock.turbo or cfg.turbo == 1)
        ent.shouldUpdateWheelParams = true
    end
})
