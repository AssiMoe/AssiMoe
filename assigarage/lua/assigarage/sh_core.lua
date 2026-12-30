local AG = AssiGarage

AG.Lang = {
    de = {
        dealer = "Händler", garage = "Garage", admin = "Verwaltung", buy = "Kaufen", sell = "Verkaufen", spawn = "Ausparken",
        park = "Einparken", tow = "Abschleppen", repair = "Reparieren", fav = "Favorit", rename = "Umbenennen", give = "Übertragen",
        share = "Schlüssel geben", unshare = "Schlüssel nehmen", search = "Suchen", all = "Alle", duty = "Dienstfahrzeug",
        out = "Draußen", stored = "Geparkt", destroyed = "Zerstört", empty = "Keine Fahrzeuge", price = "Preis", category = "Kategorie",
        jobs = "Jobs (Komma, leer = alle)", ranks = "Ränge (Komma, leer = alle)", name = "Name", save = "Speichern", remove = "Entfernen",
        settings = "Einstellungen", vehicles = "Fahrzeuge", offered = "Im Angebot", addclass = "Eigene Entity-Klasse", add = "Hinzufügen",
        addall = "Alle gefilterten hinzufügen", close = "Schließen", confirm = "Wirklich?",
        sellPercent = "Verkauf (% vom Preis)", repairPercent = "Reparatur (% vom Preis)", towFee = "Abschleppgebühr", limit = "Fahrzeuglimit",
        rankLimits = "Limit je Rang (vip=20,...)", maxOut = "Gleichzeitig draußen", parkRadius = "Einparkradius", spawnRadius = "Suchradius Parkplätze",
        keepHealth = "Zustand speichern (0/1)", keepFuel = "Tank speichern (0/1)", lockOnSpawn = "Abgeschlossen ausparken (0/1)",
        removeOnJobChange = "Bei Jobwechsel einparken (0/1)",
        msg_bought = "Gekauft.", msg_sold = "Verkauft.", msg_spawned = "Fahrzeug steht bereit.", msg_parked = "Eingeparkt.",
        msg_saved = "Gespeichert.", msg_locked = "Abgeschlossen.", msg_unlocked = "Aufgeschlossen.", msg_done = "Erledigt.",
        err_money = "Nicht genug Geld.", err_limit = "Fahrzeuglimit erreicht.", err_access = "Dafür fehlt dir die Berechtigung.",
        err_space = "Kein freier Parkplatz in der Nähe.", err_out = "Du hast schon zu viele Fahrzeuge draußen.", err_far = "Zu weit weg.",
        err_destroyed = "Das Fahrzeug ist zerstört.", err_spawn = "Fahrzeug konnte nicht erstellt werden. Ist das Addon installiert?",
        err_input = "Ungültige Eingabe."
    },
    en = {
        dealer = "Dealer", garage = "Garage", admin = "Admin", buy = "Buy", sell = "Sell", spawn = "Retrieve",
        park = "Store", tow = "Tow", repair = "Repair", fav = "Favorite", rename = "Rename", give = "Transfer",
        share = "Give keys", unshare = "Take keys", search = "Search", all = "All", duty = "Service vehicle",
        out = "Out", stored = "Stored", destroyed = "Destroyed", empty = "No vehicles", price = "Price", category = "Category",
        jobs = "Jobs (comma, empty = all)", ranks = "Ranks (comma, empty = all)", name = "Name", save = "Save", remove = "Remove",
        settings = "Settings", vehicles = "Vehicles", offered = "Offered", addclass = "Custom entity class", add = "Add",
        addall = "Add all filtered", close = "Close", confirm = "Sure?",
        sellPercent = "Resale (% of price)", repairPercent = "Repair (% of price)", towFee = "Tow fee", limit = "Vehicle limit",
        rankLimits = "Limit per rank (vip=20,...)", maxOut = "Out at once", parkRadius = "Store radius", spawnRadius = "Spawn point radius",
        keepHealth = "Keep damage (0/1)", keepFuel = "Keep fuel (0/1)", lockOnSpawn = "Retrieve locked (0/1)",
        removeOnJobChange = "Store on job change (0/1)",
        msg_bought = "Bought.", msg_sold = "Sold.", msg_spawned = "Your vehicle is ready.", msg_parked = "Stored.",
        msg_saved = "Saved.", msg_locked = "Locked.", msg_unlocked = "Unlocked.", msg_done = "Done.",
        err_money = "Not enough money.", err_limit = "Vehicle limit reached.", err_access = "You are not allowed to do that.",
        err_space = "No free spawn point nearby.", err_out = "You already have too many vehicles out.", err_far = "Too far away.",
        err_destroyed = "That vehicle is destroyed.", err_spawn = "Could not create the vehicle. Is its addon installed?",
        err_input = "Invalid input."
    }
}

local bases = {
    lvs_base = "LVS", lunasflightschool_basescript = "LFS", base_glide = "Glide",
    wac_hc_base = "WAC", wac_pl_base = "WAC"
}

local function family(class)
    local seen, current = {}, class
    while current and not seen[current] do
        seen[current] = true
        if current ~= class and bases[current] then return bases[current] end
        local stored = scripted_ents.GetStored(current)
        current = stored and (stored.Base or (stored.t and stored.t.Base))
    end
end

function AG.Scan()
    local found = {}

    for name, v in pairs(list.Get("Vehicles")) do
        if v.Model and v.Class ~= "prop_vehicle_prisoner_pod" then
            found["veh:" .. name] = { name = v.Name or name, model = v.Model, source = "Source", cat = v.Category or "Source" }
        end
    end

    for name, v in pairs(list.Get("simfphys_vehicles")) do
        found["sim:" .. name] = { name = v.Name or name, model = v.Model, source = "simfphys", cat = v.Category or "simfphys" }
    end

    for class in pairs(scripted_ents.GetList()) do
        local source = family(class)
        local ent = source and scripted_ents.Get(class)
        if ent and ent.Spawnable then
            found["ent:" .. class] = {
                name = ent.PrintName or class, model = ent.MDL or ent.ChassisModel or ent.Model,
                source = source, cat = ent.Category or source
            }
        end
    end

    return found
end
