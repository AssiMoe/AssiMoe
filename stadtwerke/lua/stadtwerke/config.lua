Stadtwerke.Config = {
    Job = {
        name = "Stadtwerke",
        color = Color(242, 106, 15),
        model = { "models/player/Group01/male_07.mdl", "models/player/Group01/female_02.mdl" },
        description = [[Du hältst die Stadt am Laufen.
Repariere Stromkästen, Laternen und Wasserleitungen.
Werkzeug und Absperrungen liegen im Kofferraum deines Fahrzeugs: ans Heck stellen und E drücken.
Rechtsklick mit dem Werkzeug zeigt die Aufträge.]],
        weapons = { "weapon_stadtwerke" },
        command = "stadtwerke",
        max = 4,
        salary = 45,
        admin = 0,
        vote = false,
        hasLicense = false
    },

    -- Dienstwagen im F4-Menü, false schaltet ihn ab
    Vehicle = { name = "Jeep", model = "models/buggy.mdl", price = 500 },

    -- Öffnet für Superadmins die Verwaltung
    ChatCommand = "!stadtwerke",

    -- Zahlen ab hier sind Startwerte, die Verwaltung im Spiel überschreibt sie
    BreakInterval = 120,
    MaxBroken = 3,
    ClaimTime = 300,

    Types = {
        strom = { name = "Stromkasten", tool = "zange", time = 8, pay = 250, effect = "spark" },
        laterne = { name = "Laterne", tool = "lampe", time = 6, pay = 200, effect = "spark" },
        wasser = { name = "Wasserleitung", tool = "rohrzange", time = 10, pay = 300, effect = "water" }
    },

    -- Auswahl in der Verwaltung, jedes andere Modell geht dort über den Pfad
    Props = {
        { kind = "strom", name = "Stromkasten", model = "models/props_lab/powerbox01a.mdl" },
        { kind = "strom", name = "Schaltkasten", model = "models/props_c17/substation_stripebox01a.mdl" },
        { kind = "strom", name = "Transformator", model = "models/props_c17/substation_transformer01d.mdl" },
        { kind = "laterne", name = "Straßenlaterne", model = "models/props_c17/lamppost03a_off.mdl" },
        { kind = "laterne", name = "Flutlicht", model = "models/props_c17/light_floodlight02_off.mdl" },
        { kind = "laterne", name = "Strahler", model = "models/props_wasteland/light_spotlight01_lamp.mdl" },
        { kind = "wasser", name = "Ventil", model = "models/props_pipes/valve003.mdl" },
        { kind = "wasser", name = "Rohrleitung", model = "models/props_c17/gaspipes006a.mdl" },
        { kind = "wasser", name = "Boiler", model = "models/props_c17/furnitureboiler001a.mdl" }
    },

    -- Workshop-IDs, die Spieler beim Verbinden laden, zum Beispiel { "922443220" }
    Workshop = {},

    -- carry macht aus einem Teil eine Absperrung: so viele trägt man auf einmal
    Items = {
        { id = "zange", name = "Isolierzange", model = "models/props_c17/tools_pliers01a.mdl", stock = 1 },
        { id = "lampe", name = "Ersatzlampe", model = "models/maxofs2d/light_tubular.mdl", stock = 1 },
        { id = "rohrzange", name = "Rohrzange", model = "models/props_c17/tools_wrench01a.mdl", stock = 1 },
        { id = "pylone", name = "Pylone", model = "models/props_junk/TrafficCone001a.mdl", stock = 8, carry = 4 },
        { id = "schranke", name = "Absperrschranke", model = "models/props_wasteland/barricade002a.mdl", stock = 4, carry = 1 },
        { id = "warnleuchte", name = "Warnleuchte", model = "models/props_junk/TrafficCone001a.mdl", stock = 4, carry = 2, light = true }
    }
}
