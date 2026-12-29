local AC = AssiCustoms

local function entry(ent)
    if not ent:IsVehicle() then return end
    local vehicles = list.GetForEdit("Vehicles")
    local item = vehicles[ent:GetVehicleClass()] or vehicles[ent.VehicleName]
    if item and item.Is_SLIGWOLF then return item end
end

local function source()
    for _, base in ipairs(AC.Bases) do
        if base.id == "source" then return base end
    end
end

local function drives(ent)
    return ent:GetClass() ~= "prop_vehicle_prisoner_pod" and not SligWolf_Addons.Coupling.IsTrailer(ent)
end

AC.RegisterBase({
    id = "sligwolf",
    priority = 10,
    Detect = function(ent)
        return entry(ent) ~= nil
    end,
    Ready = function(ent)
        return ent.sligwolf_headVehicle == true
    end,
    Key = function(ent)
        return entry(ent).SLIGWOLF_Spawnname
    end,
    Name = function(ent)
        return entry(ent).Name
    end,
    Hidden = function()
        return {}
    end,
    Features = function(ent)
        return drives(ent) and source().Features(ent) or {}
    end,
    Apply = function(ent, cfg)
        if drives(ent) then source().Apply(ent, cfg) end
    end
})
