local T = HL2Traffic
local config, frame

local function Request(op, data)
    net.Start("hl2_traffic_admin")
    net.WriteString(op)
    net.WriteTable(data or {})
    net.SendToServer()
end

local function AddFields(parent, fields)
    local controls = {}

    for _, field in ipairs(fields) do
        local control = vgui.Create(field.min and "DNumSlider" or "DCheckBoxLabel", parent)
        control:Dock(TOP)
        control:DockMargin(10, 4, 10, 4)
        control:SetText(field.label)
        control:SetDark(true)

        if field.min then
            control:SetMinMax(field.min, field.max)
            control:SetDecimals(0)
        end

        controls[field.key] = control
    end

    return controls
end

local function SetFields(controls, fields, values)
    for _, field in ipairs(fields) do
        controls[field.key]:SetValue(values[field.key])
    end
end

local function GetFields(controls, fields)
    local values = {}
    for _, field in ipairs(fields) do
        local control = controls[field.key]
        if field.min then values[field.key] = control:GetValue() else values[field.key] = control:GetChecked() end
    end
    return values
end

local function AddLabel(parent, text)
    local label = vgui.Create("DLabel", parent)
    label:Dock(TOP)
    label:DockMargin(10, 6, 10, 6)
    label:SetDark(true)
    label:SetText(text)
    return label
end

local function AddButton(parent, text, click)
    local button = vgui.Create("DButton", parent)
    button:Dock(TOP)
    button:DockMargin(10, 4, 10, 0)
    button:SetTall(26)
    button:SetText(text)
    button.DoClick = click
end

local function BuildGeneral(parent)
    local status = AddLabel(parent, "")
    local controls = AddFields(parent, T.GeneralFields)

    AddButton(parent, "Übernehmen", function()
        Request("general", GetFields(controls, T.GeneralFields))
    end)

    AddButton(parent, "Übernehmen und Traffic starten", function()
        Request("start", GetFields(controls, T.GeneralFields))
    end)

    AddButton(parent, "Traffic stoppen", function()
        RunConsoleCommand("hl2_traffic_stop")
    end)

    AddButton(parent, "Alle Routen löschen", function()
        Derma_Query("Alle Routen auf dieser Map löschen?", "HL2 Traffic", "Löschen", function()
            RunConsoleCommand("hl2_traffic_clear")
        end, "Abbrechen")
    end)

    return function()
        status:SetText(("Traffic %s, %d Routenpunkte auf dieser Map"):format(config.on and "läuft" or "ist aus", table.Count(T.Nodes)))
        SetFields(controls, T.GeneralFields, config)
    end
end

local function BuildCars(parent)
    local jeeps = T.Jeeps()

    local side = vgui.Create("DScrollPanel", parent)
    side:Dock(RIGHT)
    side:SetWide(350)

    local search = vgui.Create("DTextEntry", parent)
    search:Dock(TOP)
    search:DockMargin(4, 4, 4, 4)
    search:SetPlaceholderText("Auto suchen")

    local view = vgui.Create("DListView", parent)
    view:Dock(FILL)
    view:DockMargin(4, 0, 4, 4)
    view:SetMultiSelect(true)
    for _, title in ipairs({ "Auto", "Kategorie", "Status", "Häufigkeit", "Tempo" }) do
        view:AddColumn(title)
    end

    local icon = vgui.Create("SpawnIcon", side)
    icon:Dock(TOP)
    icon:DockMargin(125, 8, 125, 4)
    icon:SetTall(100)
    icon:SetMouseInputEnabled(false)

    local controls = AddFields(side, T.CarFields)

    local function Send(op)
        local names = {}
        for _, line in pairs(view:GetSelected()) do
            table.insert(names, line.car)
        end
        Request(op, { names = names, values = GetFields(controls, T.CarFields) })
    end

    AddButton(side, "Für markierte Autos übernehmen", function() Send("tune") end)
    AddButton(side, "Markierte an", function() Send("on") end)
    AddButton(side, "Markierte aus", function() Send("off") end)
    AddButton(side, "Nur markierte fahren lassen", function() Send("only") end)
    AddLabel(side, "Mehrere Autos mit Strg oder Shift markieren.")

    view.OnRowSelected = function(_, _, line)
        local model = jeeps[line.car].Model
        icon:SetModel(model)
        controls.skin:SetMax(math.max(NumModelSkins(model) - 1, 0))
        SetFields(controls, T.CarFields, config.tune[line.car] or T.CarDefaults)
    end

    local function Refresh()
        for _, line in pairs(view:GetLines()) do
            local tune = config.tune[line.car] or T.CarDefaults
            local on = #config.cars == 0 or table.HasValue(config.cars, line.car)
            line:SetColumnText(3, on and "An" or "Aus")
            line:SetColumnText(4, tune.weight)
            line:SetColumnText(5, tune.speed > 0 and tune.speed or "allgemein")
        end
    end

    local function Fill()
        view:Clear()
        for name, data in SortedPairs(jeeps) do
            local title = language.GetPhrase(data.Name or name)
            if string.find(string.lower(title .. " " .. name), string.lower(search:GetValue()), 1, true) then
                view:AddLine(title, data.Category or "").car = name
            end
        end
        Refresh()
        view:SelectFirstItem()
    end

    search.OnChange = Fill
    Fill()
    return Refresh
end

local function Open()
    frame = vgui.Create("DFrame")
    frame:SetTitle("HL2 Traffic")
    frame:SetSize(math.min(920, ScrW() - 40), math.min(660, ScrH() - 40))
    frame:Center()
    frame:MakePopup()

    local tabs = vgui.Create("DPropertySheet", frame)
    tabs:Dock(FILL)

    local general = vgui.Create("DPanel", tabs)
    local cars = vgui.Create("DPanel", tabs)
    tabs:AddSheet("Allgemein", general, "icon16/cog.png")
    tabs:AddSheet("Fahrzeuge", cars, "icon16/car.png")

    local updateGeneral, updateCars = BuildGeneral(general), BuildCars(cars)
    frame.UpdateConfig = function()
        updateGeneral()
        updateCars()
    end
end

net.Receive("hl2_traffic_admin", function()
    local open = net.ReadBool()
    config = net.ReadTable()

    if not IsValid(frame) then
        if not open then return end
        Open()
    end

    frame.UpdateConfig()
end)

concommand.Add("hl2_traffic_menu", function()
    Request("open")
end)
