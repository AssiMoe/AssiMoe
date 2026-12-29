local AC = AssiCustoms

local all = setmetatable({}, { __index = function() return true end })

local function isPlane(ent)
    return scripted_ents.IsBasedOn(ent:GetClass(), "wac_pl_base")
end

AC.RegisterBase({
    id = "wac",
    priority = 10,
    Detect = function(ent)
        return ent.isWacAircraft == true
    end,
    Key = function(ent)
        return ent:GetClass()
    end,
    Name = function(ent)
        return ent.PrintName or ent:GetClass()
    end,
    Hidden = function(ent)
        return isPlane(ent) and all or {}
    end,
    Features = function(ent)
        return { engine = isPlane(ent) or ent.UsePhysRotor == true }
    end,
    Apply = function(ent, cfg)
        local stock = ent.AssiStock
        if not stock then
            stock = { force = ent.EngineForce, thrust = ent.Agility.Thrust }
            ent.AssiStock = stock
        end

        if isPlane(ent) then
            local agility = table.Copy(ent.Agility)
            agility.Thrust = stock.thrust * AC.Mult("engine", cfg.engine)
            ent.Agility = agility
        else
            ent.EngineForce = stock.force * AC.Mult("engine", cfg.engine)
        end
    end
})
