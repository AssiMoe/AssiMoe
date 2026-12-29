local AC = AssiCustoms

local spawned, applied

local function reload(ply, ent)
    timer.Simple(0, function()
        if not IsValid(ent) then return end
        local id = ent.WCD_GetId and ent:WCD_GetId()
        AC.VehicleSpawned(ply, ent, id and "wcd:" .. id or nil)
    end)
end

local function install()
    if not WCD then return end
    local post, specifics = WCD.PostSpawnedVehicle, WCD.ApplySpecifics

    if post and post ~= spawned then
        spawned = function(self, ply, ent, ...)
            reload(ply, ent)
            return post(self, ply, ent, ...)
        end
        WCD.PostSpawnedVehicle = spawned
    end

    if specifics and specifics ~= applied then
        applied = function(self, ent, ...)
            if IsValid(ent) and ent.AssiOwner then reload(ent.AssiOwner, ent) end
            return specifics(self, ent, ...)
        end
        WCD.ApplySpecifics = applied
    end
end

hook.Add("InitPostEntity", "AssiCustoms_Williams", install)
hook.Add("SV_Enabled", "AssiCustoms_Williams", function()
    timer.Simple(0, install)
end)
