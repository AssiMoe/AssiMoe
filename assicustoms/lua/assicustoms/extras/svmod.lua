local AC = AssiCustoms

local tank = { max = "SV_GetMaxFuel", setMax = "SV_SetMaxFuel", get = "SV_GetFuel", set = "SV_SetFuel" }
local armor = { max = "SV_GetMaxHealth", setMax = "SV_SetMaxHealth", get = "SV_GetHealth", set = "SV_SetHealth" }

hook.Add("SV_VehicleLoaded", "AssiCustoms_SVMod", function(ent)
    AC.AddExtras(ent, { tank = SVMOD.CFG.Fuel.IsEnabled and tank or nil, armor = armor })
end)

hook.Add("SV_UnloadVehicle", "AssiCustoms_SVMod", function(ent)
    ent.AssiExtras = nil
end)
