local AC = AssiCustoms

local function asPlayer(value)
    if isentity(value) and IsValid(value) and value:IsPlayer() then return value end
end

AC.RegisterGarage({
    id = "fallback",
    priority = 0,
    Owner = function(ent)
        return (ent.getDoorOwner and asPlayer(ent:getDoorOwner()))
            or (ent.CPPIGetOwner and asPlayer((ent:CPPIGetOwner())))
            or asPlayer(ent:GetCreator())
            or asPlayer(ent.AssiOwner)
    end,
    VehicleId = function(ent)
        local base = AC.Base(ent)
        return base.id .. ":" .. base.Key(ent)
    end
})

local function try(ent, left)
    if not IsValid(ent) or ent.AssiLoaded then return end
    local owner = AC.Owner(ent)
    if owner then
        AC.VehicleSpawned(owner, ent)
    elseif left > 0 then
        timer.Simple(1, function() try(ent, left - 1) end)
    end
end

hook.Add("OnEntityCreated", "AssiCustoms_Fallback", function(ent)
    timer.Simple(0, function()
        if AC.Base(ent) then
            timer.Simple(1, function() try(ent, 10) end)
        end
    end)
end)
