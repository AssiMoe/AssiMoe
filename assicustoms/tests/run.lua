local root = arg[1] or "."
package.path = root .. "/tests/?.lua;" .. package.path
local G = require("gmod")

local sv, clients
local db = G.openDatabase()
local seen

local function deliver(message, list)
    if not list then return end
    for _, ply in ipairs(list) do
        seen[ply] = seen[ply] or {}
        table.insert(seen[ply], { kind = message[1], data = G.decode(message[3] or "[]") })
        if clients[ply] then clients[ply].receive(message) end
    end
end

local function start(darkrp, files)
    seen, clients = {}, {}
    sv = G.boot("sv", root, { darkrp = darkrp, db = db, files = files, deliver = deliver })
    return sv.AssiCustoms
end

local function advance(seconds)
    for _ = 1, seconds * 4 do
        G.now = G.now + 0.25
        sv.tick()
        for _, cl in pairs(clients) do cl.tick() end
    end
end

local function send(ply, action, data)
    G.now = G.now + 0.5
    sv.receive({ name = "AssiCustoms", action, G.encode(data) }, ply)
end

local function lastNote(ply)
    for i = #seen[ply], 1, -1 do if seen[ply][i].kind == "msg" then return seen[ply][i].data.key end end
end

local function eq(actual, expected, name)
    if actual ~= expected then error(name .. ": erwartet " .. tostring(expected) .. ", ist " .. tostring(actual), 2) end
end

local function near(actual, expected, name)
    if math.abs(actual - expected) > 0.001 then error(name .. ": erwartet " .. expected .. ", ist " .. actual, 2) end
end

local function person(nick, sid, job, money)
    return G.spawn({ player = true, class = "player", nick = nick, sid = sid, team = job, money = money })
end

local function glide(owner, stockTurbo)
    local ent = G.spawn({ class = "gtav_infernus", model = "infernus.mdl", IsGlideVehicle = true, PrintName = "Infernus", creator = owner, skins = 3,
        LightBodygroups = { { bodyGroupId = 5 } },
        groups = { { id = 0, name = "body", num = 1 }, { id = 1, name = "bumper", num = 3 }, { id = 5, name = "light", num = 2 } } })
    local v = { MinRPMTorque = 3000, MaxRPMTorque = 4000, BrakePower = 2000, TurboCharged = stockTurbo or false }
    for key in pairs(v) do
        ent["Get" .. key] = function() return v[key] end
        ent["Set" .. key] = function(_, value) v[key] = value end
    end
    return ent
end

local function order(ply, ent, tuner, items, total)
    send(tuner, "offer", { ent = ent.index })
    send(ply, "order", { items = items, total = total })
end

local AC = start(true)
local customer = person("Kunde", "76561190000000001", 1, 20000)
local tuner = person("Tuner", "76561190000000002", 2, 0)
local admin = person("Admin", "76561190000000003", 1, 0)
admin.super = true

send(customer, "zoneadd", { name = "X", radius = 500 })
eq(AC.Config.zones.rp_test, nil, "Zone nur für Admins")
send(admin, "zoneadd", { name = "Halle", radius = 500 })
eq(#AC.Config.zones.rp_test, 1, "Zone angelegt")
eq(AC.IsTuner(tuner), false, "ohne Job kein Tuner")
local prices = { color = 500, skin = 400, body = 350, neon = 1500, engine = 2500, brakes = 1200, turbo = 4000, tank = 800, armor = 2500 }
send(admin, "config", { prices = prices, commission = 101, seconds = 2, jobs = { "Tuner" } })
eq(lastNote(admin), "err_input", "Provision über 100 abgelehnt")
send(admin, "config", { prices = prices, commission = 10, seconds = 2, jobs = { "Tuner", "Erfunden" } })
eq(#AC.Config.jobs, 1, "nur echte Jobs")
eq(AC.IsTuner(tuner), true, "Tuner-Job")

local car = glide(customer)
eq(AC.FindOption(AC.Options(car), "bg5"), nil, "Lichtgruppe ausgeblendet")
eq(AC.FindOption(AC.Options(car), "bg0"), nil, "Gruppe mit einer Variante ausgeblendet")

send(customer, "offer", { ent = car.index })
eq(lastNote(customer), "err_job", "Kunde darf keinen Katalog öffnen")
customer.seated = true
send(tuner, "offer", { ent = car.index })
eq(lastNote(tuner), "err_exit", "Kunde sitzt im Fahrzeug")
customer.seated = false
send(customer, "order", { items = { { k = "turbo", v = 1 } }, total = 4000 })
eq(next(AC.Orders), nil, "keine Bestellung ohne Katalog")

for name, attempt in pairs({
    falscherPreis = { items = { { k = "turbo", v = 1 } }, total = 1 },
    doppelt = { items = { { k = "turbo", v = 1 }, { k = "turbo", v = 1 } }, total = 8000 },
    stufeZuHoch = { items = { { k = "engine", v = 4 } }, total = 10000 },
    negativ = { items = { { k = "engine", v = -1 } }, total = 0 },
    bruch = { items = { { k = "engine", v = 1.5 } }, total = 3750 },
    lichtgruppe = { items = { { k = "bg5", v = 1 } }, total = 350 },
    unveraendert = { items = { { k = "color", v = 0xFFFFFF } }, total = 500 },
    text = { items = { { k = "color", v = "1" } }, total = 500 },
    leer = { items = {}, total = 0 }
}) do
    send(tuner, "offer", { ent = car.index })
    send(customer, "order", attempt)
    eq(next(AC.Orders), nil, name)
    eq(customer.money, 20000, name .. " Geld")
    advance(3)
end

customer.pos = G.vec(5000, 0, 0)
order(customer, car, tuner, { { k = "turbo", v = 1 } }, 4000)
eq(next(AC.Orders), nil, "Kunde zu weit weg")
customer.pos = G.vec()

customer.money = 100
order(customer, car, tuner, { { k = "turbo", v = 1 } }, 4000)
eq(lastNote(customer), "err_money", "zu wenig Geld")
customer.money = 20000

local picks = { { k = "color", v = 0xE22718 }, { k = "engine", v = 2 }, { k = "brakes", v = 1 }, { k = "bg1", v = 2 } }
order(customer, car, tuner, picks, 500 + 5000 + 1200 + 350)
local job = AC.OrderOf("customer", customer)
eq(customer.money, 20000 - 7050, "abgebucht")
eq(car.color.g, 255, "Fahrzeug unverändert bis zum Einbau")

send(customer, "accept", { id = job.id })
eq(job.tuner, nil, "Kunde kann nicht annehmen")
send(tuner, "accept", { id = job.id })
eq(job.tuner, tuner, "angenommen")

tuner.pos = G.vec(300, 0, 0)
send(tuner, "install", { id = job.id, key = "color" })
eq(lastNote(tuner), "err_far", "Tuner zu weit weg")
tuner.pos = G.vec()
send(tuner, "install", { id = job.id, key = "color" })
advance(1)
tuner.pos = G.vec(300, 0, 0)
advance(3)
eq(job.items[1].state, "paid", "Abbruch beim Weggehen")
tuner.pos = G.vec()

for _, key in ipairs({ "color", "engine", "brakes" }) do
    send(tuner, "install", { id = job.id, key = key })
    eq(job.busy, key, "Einbau läuft")
    advance(3)
end
eq(car.color.r, 0xE2, "Farbe eingebaut")
near(car:GetMaxRPMTorque(), 4800, "Motor Stufe 2")
near(car:GetBrakePower(), 2300, "Bremsen Stufe 1")
eq(car.shouldUpdateWheelParams, true, "Glide übernimmt Bremsen")

send(tuner, "propose", { id = job.id, key = "turbo", value = 1 })
eq(job.items[5].state, "ask", "Zusatzteil wartet")
send(tuner, "answer", { id = job.id, key = "turbo", yes = true })
eq(job.items[5].state, "ask", "Tuner kann nicht selbst bestätigen")
send(tuner, "install", { id = job.id, key = "turbo" })
eq(job.busy, nil, "unbestätigtes Teil nicht einbaubar")
send(customer, "answer", { id = job.id, key = "turbo", yes = true })
eq(customer.money, 20000 - 11050, "Zusatzteil bezahlt")
send(customer, "answer", { id = job.id, key = "turbo", yes = true })
eq(customer.money, 20000 - 11050, "Zusatzteil nur einmal bezahlt")
send(customer, "answer", { id = job.id, key = "turbo", yes = false })
eq(#job.items, 5, "bezahltes Teil nicht mehr ablehnbar")
send(tuner, "finish", { id = job.id })
eq(AC.Orders[job.id], job, "Abschluss erst wenn alles eingebaut")
for _, key in ipairs({ "turbo", "bg1" }) do
    send(tuner, "install", { id = job.id, key = key })
    advance(3)
end
eq(car:GetTurboCharged(), true, "Turbo eingebaut")
send(tuner, "finish", { id = job.id })
eq(AC.Orders[job.id], nil, "abgeschlossen")
eq(tuner.money, 1105, "Provision")
eq(sv.sql.Query("SELECT * FROM assicustoms_escrow"), nil, "kein Restbetrag")

car.removed = true
local fresh = glide(customer)
sv.hook.Run("OnEntityCreated", fresh)
advance(3)
eq(fresh.color.r, 0xE2, "Farbe nach Ausparken")
eq(fresh:GetBodygroup(1), 2, "Anbauteil nach Ausparken")
near(fresh:GetMaxRPMTorque(), 4800, "Motor nach Ausparken")
AC.Apply(fresh, { engine = 3 })
near(fresh:GetMaxRPMTorque(), 5200, "Leistung stapelt sich nicht")
eq(AC.FindOption(AC.Options(glide(admin, true)), "turbo"), nil, "Serien-Turbo wird nicht verkauft")

local before = customer.money
order(customer, fresh, tuner, { { k = "skin", v = 1 }, { k = "neon", v = 0x1C69D4 } }, 1900)
job = AC.OrderOf("customer", customer)
send(tuner, "accept", { id = job.id })
send(tuner, "install", { id = job.id, key = "skin" })
advance(3)
send(admin, "cancel", { id = job.id })
eq(AC.Orders[job.id], job, "Fremder kann nicht stornieren")
send(customer, "cancel", { id = job.id })
eq(customer.money, before - 400, "nur offenes Teil erstattet")
eq(tuner.money, 1105 + 40, "Provision für eingebautes Teil")

before = customer.money
order(customer, fresh, tuner, { { k = "neon", v = 0x1C69D4 } }, 1500)
job = AC.OrderOf("customer", customer)
send(tuner, "accept", { id = job.id })
tuner.team = 1
advance(3)
eq(job.tuner, nil, "Jobwechsel gibt Auftrag frei")
tuner.team = 2
sv.hook.Run("EntityRemoved", fresh)
fresh.removed = true
eq(customer.money, before, "Erstattung bei gelöschtem Fahrzeug")

local third = glide(customer)
order(customer, third, tuner, { { k = "neon", v = 0x1C69D4 } }, 1500)
sv.hook.Run("PlayerDisconnected", customer)
eq(customer.money, before, "Erstattung bei Disconnect")

order(customer, third, tuner, { { k = "neon", v = 0x1C69D4 } }, 1500)
eq(customer.money, before - 1500, "vor Absturz abgebucht")
AC = start(true, sv.files)
eq(AC.Config.commission, 10, "Einstellungen geladen")
customer.DarkRPUnInitialized = true
sv.hook.Run("PlayerInitialSpawn", customer)
advance(4)
eq(customer.money, before - 1500, "wartet auf Kontodaten")
customer.DarkRPUnInitialized = nil
advance(4)
eq(customer.money, before, "Erstattung nach Absturz")
advance(8)
eq(customer.money, before, "Erstattung nur einmal")

sv.files["assicustoms/webhook.txt"] = "https://example.invalid/hook"
customer.nick = "@everyone"
order(customer, third, tuner, { { k = "neon", v = 0x1C69D4 } }, 1500)
assert(sv.request and not sv.request.body:find("@everyone", 1, true), "Webhook ohne Erwähnung")
send(customer, "cancel", { id = AC.OrderOf("customer", customer).id })
sv.files["assicustoms/webhook.txt"] = ""

seen[customer] = {}
for _ = 1, 50 do sv.receive({ name = "AssiCustoms", "offer", G.encode({ ent = 1 }) }, customer) end
assert(#seen[customer] <= 12, "Rate-Limit")
advance(5)
sv.receive({ name = "AssiCustoms", "open", "kaputt" }, customer)
sv.receive({ name = "AssiCustoms", "gibtsnicht", "{}" }, customer)
sv.receive({ name = "AssiCustoms", "order", '{"items":[1,"a",{}],"total":{}}' }, customer)

local jeep = G.spawn({ class = "prop_vehicle_jeep", model = "models/tdmcars/test.mdl", creator = customer, params = {
    engine = { horsepower = 200, maxSpeed = 1760, maxRevSpeed = 352, boostMaxSpeed = 0 }, axles = { { brakeFactor = 0.5, offset = G.vec(0, 60, 5) }, { brakeFactor = 0.5, offset = G.vec(0, -60, 0) } } } })
AC.Apply(jeep, { engine = 1 })
AC.Apply(jeep, { engine = 2, brakes = 3 })
local function tick(ent, speed, throttle, keys)
    ent.driver, ent.velocity, ent.throttle, customer.keys = customer, G.vec(0, speed, 0), throttle, keys
    sv.hook.Run("Tick")
    return ent.velocity.y - speed
end
near(tick(jeep, 500, 1), 200 * 0.2 * 0.015, "Source Motor schiebt")
near(tick(jeep, 500, 0.5), 200 * 0.2 * 0.015 / 2, "Source halbes Gas")
near(tick(jeep, 1760 * 1.08, 1), 0, "Source Höchsttempo")
eq(tick(jeep, 0, 1), 0, "Source steht")
eq(tick(jeep, 500, 0), 0, "Source rollt ohne Gas")
near(tick(jeep, 500, 0, { [16] = true }), -400 * 0.45 * 0.015, "Source Bremsen")
near(tick(jeep, 500, 1, { [2] = true }), -400 * 0.45 * 0.015, "Source Handbremse schlägt Gas")
near(tick(jeep, -500, 0, { [2] = true }), 400 * 0.45 * 0.015, "Source bremst rückwärts")
near(tick(jeep, 1, 0, { [2] = true }), -1, "Source Bremse kehrt nicht um")
eq(tick(jeep, -500, -1, { [16] = true }), 0, "Source Rückwärtsgang bleibt Serie")
jeep.wheels = 0
eq(tick(jeep, 500, 1), 0, "Source kein Schub in der Luft")
jeep.wheels = 4
AC.Apply(jeep, { engine = 0, brakes = 0 })
eq(tick(jeep, 500, 1), 0, "Source wieder Serie")
AC.Apply(jeep, { engine = 3, turbo = 1 })
near(tick(jeep, 500, 1), 200 * 0.495 * 0.015, "Source Motor und Turbo")
jeep.removed = true
jeep.GetDriver = function() error("Zugriff auf gelöschtes Fahrzeug") end
eq(tick(jeep, 500, 1), 0, "Source gelöschtes Fahrzeug")
local boat = G.spawn({ class = "prop_vehicle_airboat", model = "models/airboat.mdl", creator = customer })
eq(#AC.Options(boat), 1, "Boot nur Farbe")
eq(AC.Base(G.spawn({ class = "prop_vehicle_prisoner_pod", model = "seat.mdl" })), nil, "Sitze sind keine Fahrzeuge")

local function accessors(ent, values)
    for key in pairs(values) do
        ent["Get" .. key] = function() return values[key] end
        ent["Set" .. key] = function(_, value) values[key] = value end
    end
    return ent
end

local function simfphys(turbo)
    return accessors(G.spawn({ class = "gmod_sent_vehicle_fphysics_base", model = "models/buggy.mdl", creator = customer,
        groups = { { id = 1, name = "spoiler", num = 3 }, { id = 8, name = "lights", num = 2 } } }),
        { Spawn_List = "sim_jeep", Lights_List = "jeep", MaxTorque = 200, BrakePower = 40, TurboCharged = turbo or false })
end

sv.lists.simfphys_vehicles = { sim_jeep = { Name = "HL2 Jeep" } }
sv.lists.simfphys_lights = { jeep = { BodyGroups = { On = { 8, 0 }, Off = { 8, 1 } } } }
local sim = simfphys()
eq(AC.Base(sim).Name(sim), "HL2 Jeep", "simfphys Name")
eq(AC.VehicleId(sim, customer), "simfphys:sim_jeep", "simfphys Fahrzeug-ID")
assert(AC.FindOption(AC.Options(sim), "bg1"), "simfphys Anbauteil")
eq(AC.FindOption(AC.Options(sim), "bg8"), nil, "simfphys Lichtgruppe ausgeblendet")
AC.Apply(sim, { engine = 1 })
AC.Apply(sim, { engine = 3, brakes = 1, turbo = 1 })
near(sim:GetMaxTorque(), 260, "simfphys Motor")
near(sim:GetBrakePower(), 46, "simfphys Bremsen")
eq(sim:GetTurboCharged(), true, "simfphys Turbo")
assert(AC.FindOption(AC.Options(sim), "turbo"), "simfphys Turbo ausbaubar")
AC.Apply(sim, { turbo = 0 })
eq(sim:GetTurboCharged(), false, "simfphys Turbo ausgebaut")
local boosted = simfphys(true)
eq(AC.FindOption(AC.Options(boosted), "turbo"), nil, "simfphys Serien-Turbo wird nicht verkauft")
AC.Apply(boosted, { engine = 1 })
eq(boosted:GetTurboCharged(), true, "simfphys Serien-Turbo bleibt")

local function lvs(data, values)
    values.lvsReady = values.lvsReady ~= false
    data.LVS, data.class, data.creator = true, data.class or "lvs_wheeldrive_test", customer
    data.model, data.groups = "models/lvs.mdl", { { id = 1, name = "teil", num = 3 } }
    data.GetVehicleType = function() return data.type or "car" end
    return accessors(G.spawn(data), values)
end

local function lvsCar(data)
    data.EngineTorque, data.WheelBrakeForce, data.AllowTurbo = 350, 400, true
    local ent = lvs(data, { Engine = G.spawn({ class = "lvs_wheeldrive_engine" }), Turbo = sv.NULL, lvsReady = data.ready })
    function ent:AddTurboCharger()
        self.OriginalTorque = self.OriginalTorque or self.EngineTorque
        self.EngineTorque = self.EngineTorque + 50
        local turbo = G.spawn({ class = "lvs_item_turbo" })
        function turbo.Remove() turbo.removed = true self.EngineTorque = self.EngineTorque - 50 end
        self:SetTurbo(turbo)
        return turbo
    end
    return ent
end

local function keys(ent)
    local list = {}
    for i, option in ipairs(AC.Options(ent)) do list[i] = option.key end
    return table.concat(list, " ")
end

local lcar = lvsCar({})
eq(keys(lcar), "color bg1 neon engine turbo", "LVS Auto")
AC.Apply(lcar, { engine = 3 })
near(lcar.EngineTorque, 455, "LVS Motor")
AC.Apply(lcar, { turbo = 1, brakes = 3 })
near(lcar.EngineTorque, 505, "LVS Motor und Turbo")
eq(lcar.WheelBrakeForce, 400, "LVS Bremsen bleiben Serie")
AC.Apply(lcar, { engine = 1 })
near(lcar.EngineTorque, 435, "LVS Leistung stapelt sich nicht")
assert(AC.FindOption(AC.Options(lcar), "turbo"), "LVS Turbo ausbaubar")
AC.Apply(lcar, { turbo = 0, engine = 0 })
near(lcar.EngineTorque, 350, "LVS wieder Serie")
lcar:AddTurboCharger()
eq(AC.FindOption(AC.Options(lcar), "turbo"), nil, "LVS fremder Turbo wird nicht verkauft")
AC.Apply(lcar, { turbo = 0 })
near(lcar.EngineTorque, 400, "LVS fremder Turbo bleibt")
local swapped = lvsCar({})
swapped:AddTurboCharger()
AC.Apply(swapped, { engine = 3 })
near(swapped.EngineTorque, 505, "LVS Motorstufe rechnet ohne fremden Turbo")

eq(keys(lvsCar({ OnLeftTrackDestroyed = function() end })), "color neon engine turbo", "LVS Panzer ohne Kettengruppen")
local plane = lvs({ MaxThrust = 250 }, {})
eq(keys(plane), "color bg1 engine", "LVS Flugzeug")
AC.Apply(plane, { engine = 2 })
near(plane.MaxThrust, 300, "LVS Schub")
local lfs = lvs({ MaxThrust = 500, MaxThrustHeli = 10 }, {})
AC.Apply(lfs, { engine = 1 })
near(lfs.MaxThrustHeli, 11, "LFS Helikopter Schub")
near(lfs.MaxThrust, 500, "LFS Helikopter ohne Flugzeugschub")
eq(keys(lvs({ ThrustUp = 1 }, {})), "color engine", "LVS Helikopter")
eq(keys(lvs({ MaxThrust = 1000, EngineTorque = 350, WheelBrakeForce = 400, AllowTurbo = false }, { Engine = sv.NULL })), "color bg1 engine", "LVS Boot")
eq(keys(lvs({ MaxThrust = 500, MaxThrustHeli = 10 }, {})), "color engine", "LFS Helikopter")
eq(keys(lvs({ class = "lunasflightschool_atte", MaxThrust = 500 }, {})), "color bg1", "LFS Läufer ohne Leistung")
local trailer = lvs({ type = "LBaseTrailer", EngineTorque = 350, WheelBrakeForce = 400, AllowTurbo = false }, { Engine = lcar })
eq(keys(trailer), "color", "LVS Anhänger")
AC.Apply(trailer, { engine = 3 })
eq(trailer.EngineTorque, 350, "LVS Anhänger ohne Leistung")

AC.SaveTuning(customer.sid, "lvs:lvs_wheeldrive_test", "color", 255)
AC.SaveTuning(customer.sid, "lvs:lvs_wheeldrive_test", "turbo", 1)
local late = lvsCar({ ready = false })
eq(AC.VehicleSpawned(customer, late), true, "LVS vor dem Aufbau gemeldet")
advance(1)
eq(late.color.r, 255, "LVS wartet auf Aufbau")
late:SetlvsReady(true)
advance(1)
eq(late.color.r, 0, "LVS Farbe nach Aufbau")
near(late.EngineTorque, 400, "LVS Turbo nach Aufbau")

sv.hook.Run("InitPostEntity")
eq(G.Entity.SetActiveCar, nil, "ohne ONX bleibt der Adapter inaktiv")
sv.OCarDealer = {}
function G.Entity:SetActiveCar(ent, name) self.ActiveVeh, self.ActiveVehName = ent, name end
sv.hook.Run("InitPostEntity")
AC.SaveTuning(customer.sid, "onx:sim_jeep", "engine", 1)
local parked = simfphys()
customer:SetActiveCar(parked, "sim_jeep")
eq(customer.ActiveVeh, parked, "ONX läuft weiter")
advance(1)
near(parked:GetMaxTorque(), 220, "ONX Tuning nach Ausparken")
eq(AC.VehicleId(parked, customer), "onx:sim_jeep", "ONX Fahrzeug-ID")
customer:SetActiveCar(nil, nil)
advance(1)
G.Entity.SetActiveCar, sv.OCarDealer = nil, nil

sv.hook.Run("InitPostEntity")
eq(sv.WCD, nil, "ohne William's bleibt der Adapter inaktiv")
local function red(ent) ent:SetColor({ r = 200, g = 0, b = 0, a = 255 }) end
local function williams(id)
    local ent = simfphys()
    ent.WCD_GetId = function() return id end
    return ent
end
sv.WCD = { calls = 0 }
function sv.WCD:ApplySpecifics(ent) red(ent) return "angewendet" end
function sv.WCD:PostSpawnedVehicle(ply, ent, customize, isEnt)
    self.calls = self.calls + 1
    self.last = { ply, ent, customize, isEnt }
    red(ent)
    return "fertig"
end
sv.hook.Run("InitPostEntity")
AC.SaveTuning(customer.sid, "wcd:7", "color", 255)
AC.SaveTuning(customer.sid, "wcd:7", "engine", 1)
local wcar = williams(7)
eq(sv.WCD:PostSpawnedVehicle(customer, wcar, false, true), "fertig", "William's Rückgabe bleibt")
eq(sv.WCD.last[4], true, "William's Parameter bleiben")
advance(1)
eq(wcar.color.b, 255, "William's Farbe nach Ausparken")
near(wcar:GetMaxTorque(), 220, "William's Motor nach Ausparken")
eq(AC.VehicleId(wcar, customer), "wcd:7", "William's Fahrzeug-ID")
eq(sv.WCD:ApplySpecifics(wcar), "angewendet", "William's Werte bleiben")
eq(wcar.color.r, 200, "William's setzt eigene Farbe")
advance(1)
eq(wcar.color.b, 255, "Tuning folgt auf William's Werte")
near(wcar:GetMaxTorque(), 220, "William's Leistung stapelt sich nicht")
local other = williams(8)
sv.WCD:PostSpawnedVehicle(customer, other)
advance(1)
eq(other.color.r, 200, "William's anderes Fahrzeug bleibt unverändert")
function sv.WCD:PostSpawnedVehicle(_, ent) self.svmod = true red(ent) end
sv.hook.Run("SV_Enabled")
advance(1)
wcar = williams(7)
sv.WCD:PostSpawnedVehicle(customer, wcar)
advance(1)
eq(sv.WCD.svmod, true, "SVMod-Funktion läuft weiter")
eq(wcar.color.b, 255, "William's mit SVMod")
local post, specifics = sv.WCD.PostSpawnedVehicle, sv.WCD.ApplySpecifics
sv.hook.Run("SV_Enabled")
advance(1)
eq(sv.WCD.PostSpawnedVehicle, post, "William's Ausparken nur einmal eingehängt")
eq(sv.WCD.ApplySpecifics, specifics, "William's Werte nur einmal eingehängt")
sv.WCD = nil

local function wac(data)
    data.isWacAircraft, data.creator, data.UsePhysRotor = true, customer, data.UsePhysRotor ~= false
    data.EngineForce, data.Agility = 20, { Thrust = 5, Rotate = G.vec(1, 1, 1) }
    data.groups = { { id = 1, name = "teil", num = 3 } }
    return G.spawn(data)
end
local heli = wac({ class = "wac_hc_test" })
eq(keys(heli), "color bg1 engine", "WAC Helikopter")
AC.Apply(heli, { engine = 3 })
AC.Apply(heli, { engine = 1 })
near(heli.EngineForce, 22, "WAC Helikopter Motor stapelt sich nicht")
eq(heli.Agility.Thrust, 5, "WAC Helikopter schwebt wie Serie")
eq(keys(wac({ class = "wac_hc_test", UsePhysRotor = false })), "color bg1", "WAC Helikopter ohne wirksame Motorkraft")
local wplane = wac({ class = "wac_pl_test" })
local shared = wplane.Agility
eq(keys(wplane), "color engine", "WAC Flugzeug ohne Fahrwerksgruppen")
AC.Apply(wplane, { engine = 3 })
AC.Apply(wplane, { engine = 2 })
near(wplane.Agility.Thrust, 6, "WAC Flugzeug Schub stapelt sich nicht")
eq(wplane.Agility.Rotate.x, 1, "WAC Flugzeug Steuerung bleibt")
eq(shared.Thrust, 5, "WAC Klassentabelle unverändert")
eq(wplane.EngineForce, 20, "WAC Flugzeug nutzt nur den Schub")
eq(AC.VehicleId(wplane, customer), "wac:wac_pl_test", "WAC Fahrzeug-ID")

local function motor()
    return { engine = { horsepower = 200, maxSpeed = 1760, maxRevSpeed = 352, boostMaxSpeed = 0 }, axles = { { brakeFactor = 0.5, offset = G.vec(0, 60, 0) }, { brakeFactor = 0.5, offset = G.vec(0, -60, 0) } } }
end
local function sligwolf(class, name, data)
    data = data or {}
    data.class, data.vclass, data.creator, data.params = class, name, customer, motor()
    data.model, data.groups = "models/sligwolf/test.mdl", { { id = 1, name = "teil", num = 2 } }
    return G.spawn(data)
end
sv.lists.Vehicles = {
    sw_truck = { Name = "SW Truck", Is_SLIGWOLF = true, SLIGWOLF_Spawnname = "sw_truck" },
    sw_train = { Name = "SW Zug", Is_SLIGWOLF = true, SLIGWOLF_Spawnname = "sw_train" },
    Pod = { Name = "Sitz" }
}
sv.SligWolf_Addons = { Coupling = { IsTrailer = function(ent) return ent.trailer == true end } }
local truck = sligwolf("prop_vehicle_jeep", "sw_truck", { sligwolf_vehicle = true })
eq(keys(truck), "color bg1 neon engine brakes turbo", "SligWolf Auto")
eq(AC.Base(truck).Name(truck), "SW Truck", "SligWolf Name")
AC.SaveTuning(customer.sid, "sligwolf:sw_truck", "engine", 1)
AC.SaveTuning(customer.sid, "sligwolf:sw_truck", "color", 255)
eq(AC.VehicleSpawned(customer, truck), true, "SligWolf vor dem Aufbau gemeldet")
advance(1)
eq(truck.color.r, 255, "SligWolf wartet auf Aufbau")
truck.sligwolf_headVehicle = true
advance(1)
eq(truck.color.r, 0, "SligWolf Farbe nach Aufbau")
near(tick(truck, 500, 1), 200 * 0.1 * 0.015, "SligWolf Motor nach Aufbau")
local wagon = sligwolf("prop_vehicle_jeep", "sw_truck", { trailer = true })
eq(keys(wagon), "color bg1", "SligWolf Anhänger ohne Leistung")
AC.Apply(wagon, { engine = 3 })
eq(tick(wagon, 500, 1), 0, "SligWolf Anhänger bleibt Serie")
eq(keys(sligwolf("prop_vehicle_prisoner_pod", "sw_train")), "color bg1", "SligWolf Zug")
local viaGarage = sligwolf("prop_vehicle_jeep", nil, { VehicleName = "sw_truck" })
eq(AC.Base(viaGarage).id, "sligwolf", "SligWolf aus fremder Garage")
eq(AC.Base(sligwolf("prop_vehicle_prisoner_pod", "Pod")), nil, "fremde Sitze sind keine SligWolf-Fahrzeuge")
eq(AC.Base(sligwolf("prop_vehicle_jeep", nil, { sligwolf_vehicle = true })), nil, "SligWolf Bauteile sind keine Fahrzeuge")
eq(AC.Base(sligwolf("prop_vehicle_jeep", nil)).id, "source", "Source bleibt Source")
sv.lists.Vehicles, sv.SligWolf_Addons = nil, nil

local function svmod(ent, fuel)
    ent.v = { max = 100, health = 100, maxFuel = fuel, fuel = fuel }
    function ent:SV_GetMaxHealth() return self.v.max end
    function ent:SV_SetMaxHealth(n) self.v.max = math.floor(n) end
    function ent:SV_GetHealth() return self.v.health end
    function ent:SV_SetHealth(n) self.v.health = math.floor(math.max(0, math.min(n, self.v.max))) end
    function ent:SV_GetMaxFuel() return self.v.maxFuel end
    function ent:SV_SetMaxFuel(n) self.v.maxFuel = math.min(n, 300) end
    function ent:SV_GetFuel() return self.v.fuel end
    function ent:SV_SetFuel(n) self.v.fuel = math.min(n, self.v.maxFuel) end
    sv.hook.Run("SV_VehicleLoaded", ent)
    advance(1)
    return ent
end
local function source()
    return G.spawn({ class = "prop_vehicle_jeep", model = "models/tdmcars/svmod.mdl", creator = customer, params = motor() })
end
sv.SVMOD = { CFG = { Fuel = { IsEnabled = true } } }
eq(keys(source()), "color neon engine brakes turbo", "ohne SVMod und VCMod keine Zusätze")
local tough = svmod(source(), 60)
eq(keys(tough), "color neon engine brakes turbo tank armor", "SVMod Zusätze")
tough.v.health, tough.v.fuel = 50, 30
AC.Apply(tough, { armor = 2, tank = 1 })
eq(tough.v.max, 150, "SVMod Karosserie")
eq(tough.v.health, 75, "SVMod Schaden bleibt anteilig")
eq(tough.v.maxFuel, 75, "SVMod Tank")
eq(tough.v.fuel, 38, "SVMod Füllstand bleibt anteilig")
AC.Apply(tough, { engine = 1 })
eq(tough.v.max, 150, "SVMod Karosserie stapelt sich nicht")
eq(tough.v.fuel, 38, "SVMod kein Gratis-Sprit")
AC.Apply(tough, { armor = 0 })
eq(tough.v.max, 100, "SVMod wieder Serie")
eq(tough.v.health, 50, "SVMod keine Gratis-Reparatur")
local huge = svmod(source(), 250)
AC.Apply(huge, { tank = 2 })
huge.v.fuel = 150
AC.Apply(huge, { engine = 1 })
eq(huge.v.maxFuel, 300, "SVMod Obergrenze")
eq(huge.v.fuel, 150, "SVMod kein Gratis-Sprit an der Obergrenze")
AC.SaveTuning(customer.sid, "source:models/tdmcars/svmod.mdl", "armor", 1)
local early = source()
AC.VehicleSpawned(customer, early)
svmod(early, 60)
eq(early.v.max, 125, "SVMod lädt nach der Garage")
eq(early.v.health, 125, "SVMod unbeschädigt nach Ausparken")
sv.hook.Run("SV_UnloadVehicle", early)
early.SV_SetMaxHealth, early.SV_SetMaxFuel = nil, nil
eq(keys(early), "color neon engine brakes turbo", "SVMod abgeschaltet")
AC.Apply(early, { engine = 1 })
eq(svmod(early, 60).v.max, 125, "SVMod wieder eingeschaltet")
sv.SVMOD.CFG.Fuel.IsEnabled = false
eq(AC.FindOption(AC.Options(svmod(source(), 60)), "tank"), nil, "SVMod ohne Verbrauch kein Tank")
sv.SVMOD = nil

local function vcmod(ent, fuel)
    ent.v = { max = fuel, fuel = fuel }
    function ent:VC_fuelGetMax() return self.v.max end
    function ent:VC_fuelSetMax(n) self.v.max = n end
    function ent:VC_fuelSet(n) self.v.fuel = n end
    sv.hook.Run("VC_postVehicleInit", ent)
    advance(1)
    return ent
end
local vcar = vcmod(source(), 60)
eq(keys(vcar), "color neon engine brakes turbo tank", "VCMod Zusatz")
vcar.v.fuel = 10
AC.Apply(vcar, { tank = 2 })
eq(vcar.v.max, 90, "VCMod Tank")
eq(vcar.v.fuel, 90, "VCMod neuer Tank ist voll")
vcar.v.fuel = 10
AC.Apply(vcar, { engine = 1 })
sv.hook.Run("VC_postVehicleInit", vcar)
advance(1)
eq(vcar.v.max, 90, "VCMod Tank stapelt sich nicht")
AC.Apply(vcar, { tank = 0 })
eq(vcar.v.max, 60, "VCMod wieder Serie")
eq(vcar.v.fuel, 10, "VCMod kein Gratis-Sprit")
eq(AC.FindOption(AC.Options(vcmod(source(), 0)), "tank"), nil, "VCMod ohne Tank")
local dated = source()
function dated:VC_fuelGetMax() return 60 end
sv.hook.Run("VC_postVehicleInit", dated)
advance(1)
eq(AC.FindOption(AC.Options(dated), "tank"), nil, "alte VCMod-Version ohne Tank")

local function crash() error("attempt to index local 'object' (a number value)") end
for _ = 1, 2 do
    local faulty = source()
    function faulty:VC_fuelGetMax() return 60 end
    faulty.VC_fuelSetMax = crash
    faulty.AssiCfg = { tank = 1 }
    sv.hook.Run("VC_postVehicleInit", faulty)
    advance(1)
    eq(AC.FindOption(AC.Options(faulty), "tank"), nil, "defektes VC_fuelSetMax wird nicht verkauft")
    AC.Apply(faulty, { tank = 1, engine = 1 })
end
eq(#sv.printed, 1, "Hinweis in der Konsole nur einmal")

local late = vcmod(source(), 60)
late.creator = customer
local wallet = customer.money
order(customer, late, tuner, { { k = "tank", v = 1 }, { k = "engine", v = 1 } }, 800 + 2500)
job = AC.OrderOf("customer", customer)
send(tuner, "accept", { id = job.id })
late.VC_fuelSetMax = crash
send(tuner, "install", { id = job.id, key = "tank" })
advance(3)
eq(job.items[1].state, "paid", "gescheiterter Einbau bleibt offen")
eq(job.busy, nil, "gescheiterter Einbau blockiert nicht")
eq(late.AssiCfg.tank, nil, "gescheiterter Einbau zählt nicht als verbaut")
eq(lastNote(customer), "err_install", "Kunde erfährt vom Fehler")
eq(lastNote(tuner), "err_install", "Tuner erfährt vom Fehler")
send(tuner, "install", { id = job.id, key = "engine" })
advance(3)
eq(job.items[2].state, "done", "anderes Teil geht trotzdem")
send(tuner, "cancel", { id = job.id })
eq(customer.money, wallet - 2500, "gescheitertes Teil wird erstattet")

AC.SaveTuning(customer.sid, "simfphys:sim_jeep", "color", 255)
local dealer = simfphys()
dealer.creator = nil
local doorOwner
function dealer:getDoorOwner() return doorOwner end
sv.hook.Run("OnEntityCreated", dealer)
advance(3)
eq(dealer.color.b, 255, "Serienfarbe ohne Besitzer")
eq(dealer.color.r, 255, "ohne Besitzer kein Tuning")
doorOwner = customer
advance(2)
eq(dealer.color.r, 0, "Tuning sobald der DarkRP-Besitzer feststeht")

local api = glide(customer)
eq(AC.VehicleSpawned(customer, api, 77), true, "öffentliche Funktion")
AC.SaveTuning(customer.sid, "77", "color", 255)
api = glide(customer)
AC.VehicleSpawned(customer, api, 77)
eq(api.color.b, 255, "eigene Fahrzeug-ID")
eq(api.color.r, 0, "eigene Fahrzeug-ID getrennt gespeichert")

clients[customer] = G.boot("cl", root, { darkrp = true, deliver = function(message)
    G.now = G.now + 0.5
    sv.receive(message, customer)
end })
local cl = clients[customer]
third.PrintName = string.rep("W", 40)
send(tuner, "offer", { ent = third.index })
cl.bridge("ready", "{}")
advance(1)
assert(cl.js[1]:find("^AC.init%("), "Katalog in der Oberfläche")
assert(cl.js[1]:find('"perf":{', 1, true), "Leistungswerte in der Oberfläche")
cl.root:Paint(1920, 1080)
assert(cl.texts[third.PrintName], "Fahrzeugname im Bild")
eq(cl.fonts.AssiCustoms_Title, 81, "langer Fahrzeugname passt neben den Katalog")
local red = third.color.r
cl.bridge("preview", '{"key":"color","value":255}')
cl.bridge("preview", '{"key":"neon","value":255}')
advance(1)
eq(third.color.r, 0, "Vorschau sichtbar")
cl.hook.Run("Think")
eq(cl.light.b, 255, "Neon-Vorschau")
assert(cl.hook.Run("CalcView", customer, nil, nil, 75).drawviewer, "Vorschau-Kamera")
cl.bridge("order", G.encode({ items = { { k = "neon", v = 255 } }, total = 1500 }))
eq(third.color.r, red, "Vorschau zurückgesetzt")
eq(cl.notice, "Auftrag " .. AC.OrderOf("customer", customer).id .. " bestellt. Bezahlt: $1500", "Meldung")
eq(cl.hook.Run("CalcView", customer, nil, nil, 75), nil, "Kamera aus")
send(customer, "open", {})
cl.bridge("ready", "{}")
advance(1)
assert(cl.js[#cl.js]:find('"own"', 1, true), "Mein Auftrag in der Oberfläche")
send(tuner, "accept", { id = AC.OrderOf("customer", customer).id })
send(tuner, "install", { id = AC.OrderOf("customer", customer).id, key = "neon" })
cl.hook.Run("HUDPaint")
assert(cl.texts["0 %"], "Fortschritt in Prozent")
advance(3)
eq(third:GetNWInt("AssiNeon", -1), 255, "Neon eingebaut")
clients[customer] = nil

AC = start(false, {})
eq(AC.IsTuner(customer), true, "ohne DarkRP darf jeder tunen")
send(admin, "zoneadd", { name = "Halle", radius = 500 })
local free = glide(customer)
before = customer.money
order(customer, free, customer, { { k = "engine", v = 3 } }, 0)
job = AC.OrderOf("customer", customer)
send(customer, "accept", { id = job.id })
send(customer, "install", { id = job.id, key = "engine" })
advance(7)
send(customer, "finish", { id = job.id })
near(free:GetMaxRPMTorque(), 5200, "kostenlos eingebaut")
eq(customer.money, before, "ohne DarkRP kostenlos")

print("Alle Tests bestanden")
