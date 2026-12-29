local AC = AssiCustoms

local function entry(ent)
    return list.GetForEdit("simfphys_vehicles")[ent:GetSpawn_List()]
end

AC.RegisterBase({
    id = "simfphys",
    priority = 10,
    Detect = function(ent)
        return ent:GetClass() == "gmod_sent_vehicle_fphysics_base"
    end,
    Key = function(ent)
        return entry(ent) and ent:GetSpawn_List() or ent:GetModel()
    end,
    Name = function(ent)
        local vehicle = entry(ent)
        return vehicle and vehicle.Name or string.GetFileFromFilename(string.StripExtension(ent:GetModel()))
    end,
    Hidden = function(ent)
        local lights = list.GetForEdit("simfphys_lights")[ent:GetLights_List()]
        local groups = lights and lights.BodyGroups
        if not groups then return {} end
        return { [groups.On[1]] = true, [groups.Off[1]] = true }
    end,
    Features = function(ent)
        local stock = ent.AssiStock
        local factory
        if stock then factory = stock.turbo else factory = ent:GetTurboCharged() end
        return { neon = true, engine = true, brakes = true, turbo = not factory }
    end,
    Apply = function(ent, cfg)
        local stock = ent.AssiStock
        if not stock then
            stock = { torque = ent:GetMaxTorque(), brakes = ent:GetBrakePower(), turbo = ent:GetTurboCharged() }
            ent.AssiStock = stock
        end

        ent:SetMaxTorque(stock.torque * AC.Mult("engine", cfg.engine))
        ent:SetBrakePower(stock.brakes * AC.Mult("brakes", cfg.brakes))
        ent:SetTurboCharged(stock.turbo or cfg.turbo == 1)
    end
})
