local root = arg[1] or "."
package.path = root .. "/tests/?.lua;" .. package.path
local G = require("gmod")

G.lists.Vehicles = {
    airtug = { Name = "Airtug", Category = "Autos", Class = "prop_vehicle_jeep", Model = "models/airtug.mdl", KeyValues = { vehiclescript = "x.txt" } },
    Chair = { Name = "Stuhl", Category = "Chairs", Class = "prop_vehicle_prisoner_pod", Model = "models/chair.mdl" },
    train = { Name = "Zug", Category = "Bahn", Class = "prop_vehicle_prisoner_pod", Model = "models/train.mdl", Is_SLIGWOLF = true }
}
G.lists.simfphys_vehicles = { sim_van = { Name = "Van", Category = "Transporter", Model = "models/van.mdl", SpawnAngleOffset = 90 } }

local function counter(names, start)
    return {
        [names[1]] = function(self) return self.v and self.v[names[1]] or start end,
        [names[3]] = function(self, n) self.v = self.v or {} self.v[names[1]] = n end,
        [names[2]] = function() return start end
    }
end
local function sent(data, ...)
    data.sent = true
    for _, extra in ipairs({ ... }) do for k, v in pairs(extra) do data[k] = v end end
    return data
end
G.classes = {
    prop_vehicle_jeep = {},
    prop_vehicle_prisoner_pod = {},
    assigarage_npc = {},
    gtav_infernus = sent({ PrintName = "Infernus", GlideCategory = "Sport", Base = "base_glide", ChassisModel = "models/infernus.mdl", MaxChassisHealth = 1000,
        GetChassisHealth = function(self) return self.hp or 1000 end, SetChassisHealth = function(self, n) self.hp = n end }),
    lvs_tank = sent({ PrintName = "Panzer", Spawnable = true, VehicleCategory = "Militär", Category = "[LVS]", Base = "lvs_base", MDL = "models/tank.mdl", SpawnNormalOffset = 15,
        GetlvsReady = function(self) return G.now >= (self.readyAt or 0) end }, counter({ "GetHP", "GetMaxHP", "SetHP" }, 500)),
    odd_hover = sent({ PrintName = "Hover", Spawnable = true, Base = "base_anim", Model = "models/hover.mdl",
        SpawnFunction = function(_, _, trace, class) local ent = G.server.ents.Create(class) ent:SetPos(trace.HitPos) ent:Spawn() return ent end }),
    hidden_base = sent({ PrintName = "Basis", Base = "lvs_base" })
}

local db = G.openDatabase()
local seen, clients, sv, AG

local function deliver(message, ply)
    if not ply then return end
    seen[ply] = seen[ply] or {}
    table.insert(seen[ply], { kind = message[1], data = G.decode(message[4]) })
    if clients[ply] then clients[ply].receive(message) end
end

local function boot(darkrp, files)
    for _, ent in ipairs(G.entities) do if not ent.player then ent.removed = true end end
    seen, clients = {}, {}
    sv = G.boot("sv", root, { darkrp = darkrp, db = db, files = files, deliver = deliver })
    AG = sv.AssiGarage
    sv.file.Exists = function(name) return sv.files[name] ~= nil or name:find("^models/") ~= nil end
    sv.simfphys = { SpawnVehicleSimple = function(class, pos, ang)
        local ent = sv.ents.Create("gmod_sent_vehicle_fphysics_base")
        ent.pos, ent.ang, ent.EnableSuspension = pos, ang, 1
        ent.IsInitialized = function() return true end
        for k, v in pairs(counter({ "GetCurHealth", "GetMaxHealth", "SetCurHealth" }, 1000)) do ent[k] = v end
        for k, v in pairs(counter({ "GetFuel", "GetMaxFuel", "SetFuel" }, 65)) do ent[k] = v end
        return ent
    end }
    return sv.files
end

local function advance(seconds)
    for _ = 1, seconds * 4 do
        G.now = G.now + 0.25
        sv.tick()
    end
end
local function send(ply, action, data)
    G.now = G.now + 0.5
    sv.receive({ name = "AssiGarage", action, G.encode(data or {}) }, ply)
end
local function last(ply, kind)
    for i = #seen[ply], 1, -1 do if seen[ply][i].kind == kind then return seen[ply][i].data end end
end
local function note(ply) return last(ply, "msg").key end
local function eq(actual, expected, name)
    if actual ~= expected then error(name .. ": erwartet " .. tostring(expected) .. ", ist " .. tostring(actual), 2) end
end
local function person(nick, sid, money, extra)
    local data = { player = true, class = "player", nick = nick, sid = sid, team = 1, money = money, pos = G.vec(0, 0, 0) }
    for k, v in pairs(extra or {}) do data[k] = v end
    return G.spawn(data)
end

local anna = person("Anna", "76561198000000001", 50000)
local ben = person("Ben", "76561198000000002", 5000)
local chef = person("Chef", "76561198000000003", 0, { super = true })

local files = boot(true, {})
local events = {}
for _, name in ipairs({ "Bought", "Sold", "Spawned", "Stored", "Destroyed", "Transferred" }) do
    sv.hook.Add("AssiGarage_Vehicle" .. name, "test", function() events[name] = (events[name] or 0) + 1 end)
end
local tuned = {}
sv.AssiCustoms = {
    VehicleSpawned = function(_, ent, id) tuned[#tuned + 1] = { ent = ent, id = id } end,
    LoadTuning = function() return { engine = 2 } end,
    SaveTuning = function(sid, id, key, value) tuned.moved = sid .. id .. key .. value end
}

local found = {}
for _, item in ipairs(AG.Sources()) do found[item.key] = item.family end
eq(found["source:airtug"], "source", "Source erkannt")
eq(found["source:Chair"], nil, "Stühle ausgeblendet")
eq(found["source:train"], "sligwolf", "SligWolf erkannt")
eq(found["simfphys:sim_van"], "simfphys", "simfphys erkannt")
eq(found["ent:gtav_infernus"], "glide", "Glide erkannt")
eq(found["ent:lvs_tank"], "lvs", "LVS erkannt")
eq(found["ent:odd_hover"], "other", "andere erkannt")
eq(found["ent:hidden_base"], nil, "Basisklassen ausgeblendet")

send(anna, "vadd", { price = 1, keys = { "source:airtug" } })
eq(next(AG.Config.vehicles), nil, "nur Superadmin darf ändern")

send(chef, "open")
send(chef, "vadd", { price = 10000, keys = { "source:airtug", "simfphys:sim_van", "ent:gtav_infernus", "ent:lvs_tank", "ent:odd_hover", "source:gibtsnicht" } })
eq(sv.table.Count(AG.Config.vehicles), 5, "Fahrzeuge übernommen")
eq(#last(chef, "catalog"), 5, "Katalog neu gesendet")
send(chef, "pladd", { name = "Stadtgarage" })
eq(#sv.ents.FindByClass("assigarage_npc"), 1, "Figur steht")
local place = AG.Places()[1]

sv.AssiGarage.OpenPlace(anna, place.id)
eq(last(anna, "state").place.name, "Stadtgarage", "Standort geöffnet")
send(anna, "buy", { key = "source:airtug", price = 1, color = -1 })
eq(note(anna), "err_price", "falscher Preis abgelehnt")
send(anna, "buy", { key = "source:airtug", price = 10000, color = 0xFF0000 })
eq(note(anna), "msg_bought", "gekauft")
eq(anna.money, 40000, "Geld abgezogen")
send(ben, "buy", { key = "source:airtug", price = 10000, color = -1 })
eq(note(ben), "err_place", "Kauf nur am Standort")
sv.AssiGarage.OpenPlace(ben, place.id)
send(ben, "buy", { key = "source:airtug", price = 10000, color = -1 })
eq(note(ben), "err_money", "kein Kauf ohne Geld")

local car = AG.Rows(anna.sid)[1]
send(ben, "spawn", { id = car.id })
eq(note(ben), "err_input", "fremdes Fahrzeug nicht ausparkbar")
send(anna, "spawn", { id = car.id })
eq(note(anna), "err_noslots", "ohne Platz kein Ausparken")

chef.pos, chef.yaw = G.vec(500, 0, 0), 90
send(chef, "slotadd", { id = place.id })
chef.pos = G.vec(0, 200, 0)
local wall = G.spawn({ class = "prop_physics", pos = G.vec(500, 0, 0) })
send(anna, "spawn", { id = car.id })
eq(note(anna), "err_blocked", "belegter Platz erkannt")
wall:Remove()
send(anna, "spawn", { id = car.id })
eq(note(anna), "msg_spawned", "ausgeparkt")
local ent, info = AG.Live(car.id)
eq(ent.kv.vehiclescript, "x.txt", "KeyValues gesetzt")
eq(ent.ang.y, 0, "Front zeigt in Blickrichtung")
eq(ent.color.r, 255, "Farbe gesetzt")
eq(ent.color.g, 0, "Farbe gesetzt")
eq(ent.cppi, anna, "Besitzer gesetzt")
eq(ent.nonOwnable, true, "DarkRP kann es nicht verkaufen")
eq(sv.hook.Run("playerSellVehicle", anna, ent), false, "kein Verkauf über DarkRP")
eq(tuned[1].id, "garage:" .. car.id, "AssiCustoms bekommt die ID")
eq(sv.hook.Run("AssiCustoms_GetOwner", ent), anna, "AssiCustoms bekommt den Besitzer")
send(anna, "spawn", { id = car.id })
eq(note(anna), "err_live", "kein zweites Exemplar")
send(anna, "sell", { id = car.id, price = AG.SellValue(car) })
eq(note(anna), "err_live", "kein Verkauf unterwegs")

eq(info.locked, true, "abgeschlossen ausgeparkt")
eq(sv.hook.Run("PlayerUse", ben, ent), false, "Fremde kommen nicht rein")
local seat = G.spawn({ class = "prop_vehicle_prisoner_pod", parent = ent })
eq(sv.hook.Run("CanPlayerEnterVehicle", ben, seat), false, "Sitze sind mit abgeschlossen")
anna.pos, ben.pos = G.vec(450, 0, 0), G.vec(450, 0, 0)
send(ben, "lock")
eq(info.locked, true, "Fremde schließen nicht auf")
send(anna, "keyadd", { id = car.id, sid = ben.sid })
send(ben, "lock")
eq(info.locked, false, "Schlüssel funktioniert")
eq(ent.native, false, "DarkRP-Schloss folgt")
eq(sv.hook.Run("PlayerUse", ben, ent), nil, "offen heißt offen")
send(anna, "keydel", { id = car.id, sid = ben.sid })
send(ben, "lock")
eq(info.locked, false, "abgenommener Schlüssel ist wirkungslos")
sv.hook.Run("PlayerLeaveVehicle", ben, seat)
send(anna, "lock")
eq(sv.hook.Run("CanPlayerEnterVehicle", ben, seat), nil, "Sitzwechsel im abgeschlossenen Fahrzeug")
advance(2)
eq(sv.hook.Run("CanPlayerEnterVehicle", ben, seat), false, "danach wieder zu")
sv.hook.Run("onLockpickCompleted", ben, true, ent)
eq(info.locked, false, "Dietrich öffnet")

anna.pos, ben.pos = G.vec(0, 0, 0), G.vec(0, 0, 0)
advance(4)
ent.color = { r = 0, g = 0, b = 255, a = 255 }
anna.seated, anna.seat = true, ent
send(anna, "store", { id = car.id })
eq(note(anna), "err_occupied", "nicht einparken, solange jemand drin sitzt")
anna.seated = nil
ent.pos = G.vec(5000, 0, 0)
send(anna, "store", { id = car.id })
eq(note(anna), "err_far", "zu weit weg")
ent.pos = G.vec(300, 0, 0)
send(anna, "store", { id = car.id })
eq(note(anna), "msg_stored", "eingeparkt")
eq(ent.removed, true, "Fahrzeug ist weg")
eq(AG.Row(car.id).color, 255, "Farbe gemerkt")

send(anna, "buy", { key = "simfphys:sim_van", price = 10000, color = -1 })
local van = AG.Rows(anna.sid)[2]
send(anna, "spawn", { id = van.id })
ent = AG.Live(van.id)
eq(ent.ang.y, 90, "simfphys-Drehung")
advance(4)
ent:SetCurHealth(400)
ent:SetFuel(13)
advance(1)
local money = anna.money
send(anna, "tow", { id = van.id })
eq(anna.money, money - 250, "Abschleppgebühr")
eq(AG.Row(van.id).health, 40, "Schaden gemerkt")
eq(AG.Row(van.id).fuel, 20, "Tank gemerkt")
send(anna, "spawn", { id = van.id })
ent = AG.Live(van.id)
eq(ent:GetCurHealth(), 400, "Schaden wiederhergestellt")
eq(ent:GetFuel(), 13, "Tank wiederhergestellt")
ent.destroyed = true
ent:Remove()
eq(events.Destroyed, 1, "Zerstörung gemeldet")
eq(AG.Row(van.id).health, 0, "zerstört gespeichert")
send(anna, "spawn", { id = van.id })
eq(note(anna), "err_broken", "Wrack nicht ausparkbar")
money = anna.money
send(anna, "repair", { id = van.id, price = 2000 })
eq(anna.money, money - 2000, "Werkstattgebühr")
eq(AG.Row(van.id).health, 100, "repariert")

send(anna, "buy", { key = "ent:gtav_infernus", price = 10000, color = -1 })
local glide = AG.Rows(anna.sid)[3]
send(anna, "spawn", { id = glide.id })
ent = AG.Live(glide.id)
eq(ent.ang.y, 90, "Glide zeigt in Blickrichtung")
advance(4)
ent.hp, ent.hasExploded = 0, true
ent:Remove()
eq(events.Destroyed, 2, "Glide-Explosion gemeldet")

send(ben, "sell", { id = van.id, price = 6000 })
eq(note(ben), "err_input", "fremdes Fahrzeug nicht verkaufbar")
money = anna.money
send(anna, "sell", { id = van.id, price = 6000 })
eq(anna.money, money + 6000, "Verkaufswert")
send(anna, "sell", { id = van.id, price = 6000 })
eq(anna.money, money + 6000, "kein doppelter Verkauf")

send(anna, "offer", { id = car.id, sid = ben.sid, price = 3000 })
eq(last(ben, "msg").key, "msg_offer", "Angebot kommt an")
send(chef, "answer", { id = car.id, price = 3000, yes = true })
eq(note(chef), "err_offer", "nur der Empfänger nimmt an")
money = anna.money
send(ben, "answer", { id = car.id, price = 3000, yes = true })
eq(AG.Row(car.id).sid, ben.sid, "Besitzer gewechselt")
eq(ben.money, 2000, "Käufer zahlt")
eq(anna.money, money + 3000, "Verkäufer bekommt Geld")
eq(tuned.moved, ben.sid .. "garage:" .. car.id .. "engine2", "Tuning wandert mit")

send(chef, "vsave", { key = "ent:lvs_tank", name = "Dienstpanzer", cat = "Militär", price = 0, model = "", service = true, jobs = { "Tuner", "Quatsch" }, ranks = {} })
eq(#AG.Config.vehicles["ent:lvs_tank"].jobs, 1, "unbekannte Jobs verworfen")
send(ben, "service", { key = "ent:lvs_tank" })
eq(note(ben), "err_denied", "Dienstfahrzeug nur im Job")
ben.team = 2
send(ben, "service", { key = "ent:lvs_tank" })
eq(note(ben), "msg_spawned", "Dienstfahrzeug ausgeparkt")
ent = AG.GetVehicles(ben)[1]
eq(ent.pos.z, 15, "LVS-Höhe")
send(ben, "spawn", { id = car.id })
eq(note(ben), "err_out", "Grenze für ausgeparkte Fahrzeuge")
ben.team = 1
advance(2)
eq(ent.removed, true, "Jobwechsel entfernt das Dienstfahrzeug")
eq(note(ben), "msg_service_gone", "Meldung nach Jobwechsel")

send(chef, "plsave", { id = place.id, name = "Hafen", kind = "both", model = "models/x.mdl", cats = { "Boote" }, jobs = {} })
send(ben, "spawn", { id = car.id })
eq(note(ben), "err_category", "Standort nur für seine Kategorien")
send(chef, "plsave", { id = place.id, name = "Hafen", kind = "both", model = "models/x.mdl", cats = {}, jobs = {} })
send(chef, "plsave", { id = place.id, name = "Hafen", kind = "both", model = "../cfg/server.cfg", cats = {}, jobs = {} })
eq(note(chef), "err_input", "nur echte Modelle")

eq(AG.ToolSlot(anna, G.vec(700, 0, 0)), false, "Toolgun nur für Superadmin")
eq(AG.ToolPlace(chef, G.vec(9000, 0, 0), "Flughafen"), true, "Toolgun stellt Figur auf")
AG.ToolSlot(chef, G.vec(9300, 0, 0))
eq(#AG.Places()[2].slots, 1, "Platz gehört zur nächsten Figur")
eq(#place.slots, 1, "andere Figur unverändert")
AG.ToolRemove(chef, G.vec(9310, 0, 0))
eq(#AG.Places()[2].slots, 0, "Toolgun löscht Platz")
eq(AG.ToolRemove(chef, G.vec(20000, 0, 0)), false, "nichts zu löschen")

local function job(id, kind, jobs, name)
    send(chef, "plsave", { id = id, name = name or "Wache", kind = kind, model = "models/x.mdl", cats = {}, jobs = jobs })
end
local station = AG.Places()[2]
job(station.id, "job", {})
eq(note(chef), "err_input", "Job-Garage braucht einen Job")
job(station.id, "job", { "Tuner" })
eq(station.kind, "job", "Job-Garage gespeichert")
AG.ToolSlot(chef, G.vec(9300, 0, 0))
send(chef, "vadd", { price = 0, keys = { "ent:gtav_infernus" } })
send(chef, "vsave", { key = "ent:gtav_infernus", name = "Streife", cat = "Dienst", price = 0, model = "", service = true, jobs = {}, ranks = {} })
ben.pos = G.vec(9000, 0, 0)
seen[ben] = {}
AG.OpenPlace(ben, station.id)
eq(note(ben), "err_job", "falscher Job kommt nicht in die Job-Garage")
eq(last(ben, "state"), nil, "Menü bleibt zu")
ben.team = 2
AG.OpenPlace(ben, station.id)
eq(last(ben, "state").place.job, true, "richtiger Job kommt rein")
eq(last(ben, "state").wallet, ben.money, "Bargeld wird angezeigt")
eq(#last(ben, "state").service, 2, "Dienstfahrzeuge im Angebot")
send(ben, "spawn", { id = car.id })
eq(note(ben), "err_private", "keine eigenen Fahrzeuge an der Job-Garage")
send(ben, "service", { key = "ent:gtav_infernus" })
eq(note(ben), "msg_spawned", "Dienstfahrzeug an der Job-Garage")
ent = AG.GetVehicles(ben)[1]
send(ben, "store", { id = AG.Active[ent].id })
eq(note(ben), "msg_stored", "Dienstfahrzeug zurückgegeben")
send(ben, "service", { key = "ent:gtav_infernus" })
ent = AG.GetVehicles(ben)[1]
ben.team = 1
advance(4)
eq(ent.removed, true, "Fahrzeug ohne eigene Jobliste verschwindet mit dem Job der Garage")
eq(last(ben, "state").place, nil, "Jobwechsel beendet den Zutritt")
send(ben, "service", { key = "ent:gtav_infernus" })
eq(note(ben), "err_place", "nach Jobwechsel kein Ausparken")
ben.pos = G.vec(0, 0, 0)
AG.OpenPlace(ben, place.id)
AG.Config.general.jobonly = true
send(ben, "service", { key = "ent:gtav_infernus" })
eq(note(ben), "err_jobonly", "Schalter sperrt Dienstfahrzeuge an normalen Garagen")
AG.Config.general.jobonly = false
job(place.id, "both", { "Tuner" }, "Hafen")
AG.OpenPlace(ben, place.id)
eq(note(ben), "err_job", "auch normale Standorte lassen sich auf Jobs begrenzen")
job(place.id, "both", {}, "Hafen")

send(chef, "give", { sid = anna.sid, key = "ent:odd_hover" })
local gift = AG.Rows(anna.sid)[2]
eq(AG.SellValue(gift), 0, "Geschenke lassen sich nicht zu Geld machen")
send(anna, "spawn", { id = gift.id })
ent = AG.Live(gift.id)
eq(ent.class, "odd_hover", "fremde Entity ausgeparkt")
anna.removed = true
advance(200)
eq(ent.removed, nil, "Fahrzeug bleibt nach dem Verlassen kurz stehen")
advance(120)
eq(ent.removed, true, "danach eingeparkt")
anna.removed = nil

send(chef, "general", { owned = 1, out = 1, sell = 50, repair = 10, tow = 0, radius = 500, leave = 0, transfer = false, state = true, lock = false, jobonly = false })
eq(AG.Config.general.sell, 50, "Regeln gespeichert")
send(chef, "general", { owned = 0, out = 1, sell = 50, repair = 10, tow = 0, radius = 500, leave = 0, transfer = false, state = true, lock = false, jobonly = false })
eq(AG.Config.general.owned, 1, "ungültige Regeln verworfen")
AG.OpenPlace(anna, place.id)
send(anna, "buy", { key = "source:airtug", price = 10000, color = -1 })
eq(note(anna), "err_limit", "Garage voll")

files["assigarage/config.json"] = files["assigarage/config.json"]:gsub('"jobonly":%s*false,?', ""):gsub(",(%s*})", "%1")
files = boot(false, files)
eq(AG.Config.general.sell, 50, "Regeln überstehen den Neustart")
eq(AG.Config.general.jobonly, false, "alte Regeldatei bekommt den neuen Schalter")
eq(AG.Places()[2].jobs[1], "Tuner", "Job-Garage übersteht den Neustart")
eq(AG.Row(car.id).sid, ben.sid, "Besitz übersteht den Neustart")
send(chef, "general", { owned = 9, out = 1, sell = 50, repair = 10, tow = 0, radius = 500, leave = 0, transfer = true, state = true, lock = false, jobonly = false })
AG.OpenPlace(anna, 1)
money = anna.money
send(anna, "buy", { key = "source:airtug", price = 10000, color = -1 })
eq(note(anna), "msg_bought", "ohne DarkRP kostenlos")
eq(anna.money, money, "ohne DarkRP kein Geld")

local cl = G.boot("cl", root, { db = db, deliver = function(message)
    if message and clients[anna] then sv.receive(message, anna) end
end })
clients[anna] = cl
AG.OpenPlace(anna, 1)
cl.bridge("ready", "{}")
cl.tick()
eq(cl.js[1]:sub(1, 8), "AG.init(", "Oberfläche startet")
cl.bridge("sources", "{}")
cl.tick()
eq(cl.js[#cl.js]:sub(1, 11), "AG.sources(", "Spawnliste kommt an")

for i = 1, 40 do sv.receive({ name = "AssiGarage", "open", "{}" }, ben) end
eq(#seen[ben] < 60, true, "Nachrichtenflut gebremst")

files["assigarage/config.json"] = "{kaputt"
local fine, message = pcall(boot, false, files)
eq(fine == false and message:find("config_defekt") ~= nil, true, "kaputte Datei wird gemeldet")
eq(files["assigarage/config_defekt.json"], "{kaputt", "kaputte Datei wird gesichert")

print("ok")
