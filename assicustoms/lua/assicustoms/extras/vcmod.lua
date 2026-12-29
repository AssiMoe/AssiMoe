local AC = AssiCustoms

local tank = { max = "VC_fuelGetMax", setMax = "VC_fuelSetMax", set = "VC_fuelSet" }

hook.Add("VC_postVehicleInit", "AssiCustoms_VCMod", function(ent)
    AC.AddExtras(ent, { tank = tank })
end)
