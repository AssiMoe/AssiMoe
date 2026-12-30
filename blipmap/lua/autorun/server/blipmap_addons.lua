hook.Add("BlipMapCollect", "AssiNotruf", function(ply, add)
    if not AssiNotruf or not AssiNotruf.Booted then return end
    local Incidents, Dispatch, Units = AssiNotruf.Incidents, AssiNotruf.Dispatch, AssiNotruf.Units

    for id, incident in pairs(Incidents.List) do
        if Incidents.IsActive(incident) and Incidents.CanSee(ply, incident) then
            add("einsatz_" .. id, AssiNotruf.L("incident_title", id, incident.name), "icon16/exclamation.png", incident.position, true)
        end
    end

    if AssiNotruf.Enabled("unit_markers") and Dispatch.LoggedIn(ply) then
        for index, unit in pairs(Units.List) do
            if unit.incident and IsValid(unit.entity) and Dispatch.Manages(ply, unit.org) then
                add("fahrzeug_" .. index, Units.Name(unit), "icon16/lorry.png", unit.entity:GetPos())
            end
        end
    end

    for id, place in pairs(AssiNotruf.Settings.Data.places) do
        if place.type == "station" or place.type == "hospital" then
            add("ort_" .. id, place.name, place.type == "hospital" and "icon16/pill.png" or "icon16/building.png", place.pos)
        end
    end
end)

hook.Add("BlipMapCollect", "Stadtwerke", function(ply, add)
    if not Stadtwerke or not Stadtwerke.IsWorker(ply) then return end
    for _, ent in ipairs(ents.FindByClass("stadtwerke_objekt")) do
        if ent:GetBroken() and ent:FreeFor(ply) then
            add("stadtwerke_" .. ent:EntIndex(), "Störung: " .. Stadtwerke.Config.Types[ent:GetKind()].name, "icon16/wrench_orange.png", ent:GetPos(), true)
        end
    end
end)

hook.Add("BlipMapCollect", "AssiGarage", function(ply, add)
    if not AssiGarage then return end
    for _, place in ipairs(AssiGarage.Places()) do
        if AssiGarage.HasJob(ply, place.jobs) then
            add("assigarage_" .. place.id, place.name, "icon16/car.png", place)
        end
    end
end)

hook.Add("BlipMapCollect", "AssiCustoms", function(_, add)
    if not AssiCustoms then return end
    for index, zone in ipairs(AssiCustoms.Config.zones[game.GetMap()] or {}) do
        add("assicustoms_" .. index, zone.name, "icon16/paintbrush.png", zone)
    end
end)
