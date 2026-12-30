local T = HL2Traffic
local config, frame
local view = {}
local active, walking, received = {}, {}, 0

local C = {
    canvas = Color(0, 0, 0),
    soft = Color(13, 13, 13),
    card = Color(26, 26, 26),
    elevated = Color(38, 38, 38),
    hairline = Color(60, 60, 60),
    muted = Color(126, 126, 126),
    body = Color(200, 200, 200),
    ink = Color(255, 255, 255),
    red = Color(226, 39, 24),
    amber = Color(244, 180, 0),
    green = Color(15, 163, 54),
    start = Color(12, 128, 42),
    route = Color(40, 220, 90),
    path = Color(0, 200, 220),
    blue = Color(60, 150, 255),
    shade = Color(0, 0, 0, 200)
}

surface.CreateFont("HL2Traffic.Title", { font = "Roboto", size = 28, weight = 700, extended = true })
surface.CreateFont("HL2Traffic.Number", { font = "Roboto", size = 38, weight = 700, extended = true })
surface.CreateFont("HL2Traffic.Label", { font = "Roboto", size = 14, weight = 700, extended = true })
surface.CreateFont("HL2Traffic.Body", { font = "Roboto", size = 16, weight = 400, extended = true })

local function Box(x, y, w, h, color)
    surface.SetDrawColor(color)
    surface.DrawRect(x, y, w, h)
end

local function Outline(w, h, color)
    surface.SetDrawColor(color)
    surface.DrawOutlinedRect(0, 0, w, h)
end

local SKIN = {}

SKIN.Colours = {
    Window = { TitleActive = C.ink, TitleInactive = C.ink },
    Button = { Normal = C.ink, Hover = C.ink, Down = C.ink, Disabled = C.muted },
    Label = { Default = C.body, Bright = C.ink, Dark = C.body, Highlight = C.amber }
}

function SKIN:PaintFrame(_, w, h)
    Box(0, 0, w, h, C.canvas)
    Outline(w, h, C.hairline)
end

function SKIN:PaintPanel(panel, w, h)
    if panel.m_bBackground and panel.m_bgColor then Box(0, 0, w, h, panel.m_bgColor) end
end

function SKIN:PaintButton(panel, w, h)
    if not panel.m_bBackground then return end
    if panel.fill then
        Box(0, 0, w, h, panel.fill)
        if panel.Hovered then Box(0, h - 3, w, 3, panel.fill == C.ink and C.amber or C.ink) end
    elseif panel.isHeader then
        Box(0, 0, w, h, C.card)
    elseif panel.isTab then
        if panel.page:IsVisible() then Box(12, h - 3, w - 24, 3, C.amber) end
        if panel.Hovered then Box(0, 0, w, h - 3, C.card) end
    else
        Box(0, 0, w, h, panel.Hovered and C.elevated or C.canvas)
        Outline(w, h, panel.Hovered and C.ink or C.hairline)
    end
end

function SKIN:PaintCheckBox(panel, w, h)
    Box(0, 0, w, h, C.elevated)
    Outline(w, h, C.muted)
    if panel:GetChecked() then Box(3, 3, w - 6, h - 6, C.amber) end
end

function SKIN:PaintNumSlider(panel, w, h)
    local y, filled = math.floor(h / 2), math.floor(panel:GetSlideX() * w)
    Box(0, y - 4, w, 8, C.elevated)
    for x = 6, w - 10, 20 do
        Box(x, y - 1, 10, 2, C.muted)
    end
    Box(0, y - 4, filled, 8, C.amber)
end

function SKIN:PaintSliderKnob(_, w, h)
    Box(math.floor(w / 2) - 3, -2, 6, h + 4, C.ink)
end

function SKIN:PaintListView(_, w, h)
    Box(0, 0, w, h, C.soft)
end

function SKIN:PaintListViewLine(panel, w, h)
    local selected = panel:IsLineSelected()
    if selected or panel.Hovered then Box(0, 0, w, h, selected and C.elevated or C.card) end
    if selected then Box(0, 0, 3, h, C.amber) end
    Box(0, h - 1, w, 1, C.card)

    local x = panel.Columns[3]:GetPos()
    draw.RoundedBox(5, x + 8, math.floor(h / 2) - 5, 10, 10, panel.on and C.green or C.red)
end

function SKIN:PaintVScrollBar(_, w, h)
    Box(0, 0, w, h, C.soft)
end

function SKIN:PaintScrollBarGrip(panel, w, h)
    Box(4, 0, w - 8, h, (panel.Hovered or panel.Depressed) and C.amber or C.hairline)
end

function SKIN:PaintButtonUp() end
function SKIN:PaintButtonDown() end

function SKIN:PaintTextEntry(panel, w, h)
    local background = panel.m_bBackground
    if background then
        Box(0, 0, w, h, C.card)
        Box(0, h - 2, w, 2, panel:HasFocus() and C.amber or C.hairline)
    end

    panel.m_bBackground = false
    derma.GetNamedSkin("Default").PaintTextEntry(self, panel, w, h)
    panel.m_bBackground = background
end

derma.DefineSkin("HL2Traffic", "HL2 Traffic", SKIN)

local function Request(op, data)
    net.Start("hl2_traffic_admin")
    net.WriteString(op)
    net.WriteTable(data or {})
    net.SendToServer()
end

local function AddFields(parent, fields, gap)
    local controls = {}

    for _, field in ipairs(fields) do
        local control = vgui.Create(field.min and "DNumSlider" or "DCheckBoxLabel", parent)
        control:Dock(TOP)
        control:DockMargin(0, 0, 0, gap)
        control:SetText(field.label)

        if field.min then
            control:SetMinMax(field.min, field.max)
            control:SetDecimals(0)
            control.Label:SetFont("HL2Traffic.Body")
            control.TextArea:SetFont("HL2Traffic.Body")
        else
            control:SetFont("HL2Traffic.Body")
            control:DockMargin(0, 6, 0, 8)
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

local function AddLabel(parent, text, font, color)
    local label = vgui.Create("DLabel", parent)
    label:Dock(TOP)
    label:DockMargin(0, 0, 0, 10)
    label:SetFont(font)
    label:SetTextColor(color)
    label:SetText(text)
    label:SetWrap(true)
    label:SetAutoStretchVertical(true)
    return label
end

local function AddButton(parent, text, fill, click)
    local button = vgui.Create("DButton", parent)
    if not parent.isRow then button:Dock(TOP) end
    button:DockMargin(0, 0, 0, 8)
    button:SetTall(40)
    button:SetFont("HL2Traffic.Label")
    button:SetText(text)
    button.fill = fill
    button.DoClick = click
    if fill == C.ink or fill == C.amber then button:SetTextColor(C.canvas) end
    return button
end

local function AddRow(parent, height)
    local row = vgui.Create("Panel", parent)
    row:Dock(TOP)
    row:DockMargin(0, 0, 0, 8)
    row:SetTall(height)
    row.isRow = true
    row.PerformLayout = function(self, w, h)
        local cells = self:GetChildren()
        local width = (w - 8 * (#cells - 1)) / #cells
        for i, cell in ipairs(cells) do
            cell:SetPos(math.Round((i - 1) * (width + 8)), 0)
            cell:SetSize(math.Round(width), h)
        end
    end
    return row
end

local function AddCard(parent, dock, title)
    local card = vgui.Create("DPanel", parent)
    card:Dock(dock)
    card:DockPadding(16, 14, 16, 8)
    card:SetBackgroundColor(C.soft)
    if title then AddLabel(card, title, "HL2Traffic.Label", C.muted) end
    return card
end

local function AddCell(row, title, value)
    local cell = vgui.Create("DPanel", row)
    cell.Paint = function(_, w, h)
        local text, color = value()
        Box(0, 0, w, h, C.soft)
        Box(0, 0, 3, h, color)
        draw.SimpleText(title, "HL2Traffic.Label", 18, 16, C.muted)
        draw.SimpleText(text, "HL2Traffic.Number", 18, 38, C.ink)
    end
end

local function BuildGeneral(parent)
    local length = 0

    local cells = AddRow(parent, 92)
    AddCell(cells, "STATUS", function() return config.on and "LÄUFT" or "GESTOPPT", config.on and C.green or C.red end)
    AddCell(cells, "FAHRZEUGE", function() return #active .. " / " .. config.max, C.amber end)
    AddCell(cells, "FUSSGÄNGER", function() return #walking .. " / " .. config.walkers, C.path end)
    AddCell(cells, "TEMPO", function() return config.speed .. " KM/H", C.amber end)
    AddCell(cells, "STRECKE", function() return (("%.1f KM"):format(length / 39370):gsub("%.", ",")), C.amber end)

    local control = AddCard(parent, RIGHT, "STEUERUNG")
    control:SetWide(300)
    control:DockMargin(8, 0, 0, 0)

    local settings = AddCard(parent, FILL, "EINSTELLUNGEN")
    local controls = AddFields(settings, T.GeneralFields, 14)

    AddButton(control, "TRAFFIC STARTEN", C.start, function()
        Request("start", GetFields(controls, T.GeneralFields))
    end)

    AddButton(control, "TRAFFIC STOPPEN", C.red, function()
        RunConsoleCommand("hl2_traffic_stop")
    end)

    AddButton(control, "EINSTELLUNGEN ÜBERNEHMEN", C.ink, function()
        Request("general", GetFields(controls, T.GeneralFields))
    end)

    local confirmUntil = 0
    local clear = AddButton(control, "ALLE ROUTEN LÖSCHEN", nil, function(self)
        if RealTime() < confirmUntil then
            confirmUntil = 0
            RunConsoleCommand("hl2_traffic_clear")
        else
            confirmUntil = RealTime() + 4
            self:SetText("WIRKLICH ALLE LÖSCHEN?")
        end
    end)
    clear.Think = function(self)
        self.fill = RealTime() < confirmUntil and C.red or nil
        if not self.fill and self:GetText() ~= "ALLE ROUTEN LÖSCHEN" then self:SetText("ALLE ROUTEN LÖSCHEN") end
    end

    return function()
        length = 0
        for _, node in pairs(T.Nodes) do
            for _, target in ipairs(node.walk and {} or node.next) do
                if T.Nodes[target] then length = length + node.pos:Distance(T.Nodes[target].pos) end
            end
        end
        SetFields(controls, T.GeneralFields, config)
    end
end

local function BuildPicker(parent, hint, columns, items, status, select)
    local title = ""

    local side = AddCard(parent, RIGHT)
    side:SetWide(390)
    side:DockMargin(8, 0, 0, 0)
    side:DockPadding(0, 0, 0, 0)

    local viewer = vgui.Create("DModelPanel", side)
    viewer:Dock(TOP)
    viewer:SetTall(170)
    viewer:SetFOV(35)
    viewer:SetMouseInputEnabled(false)
    viewer.PaintOver = function(_, _, h)
        Box(0, h - 34, 3, 24, C.amber)
        draw.SimpleText(title, "HL2Traffic.Title", 16, h - 36, C.ink)
    end

    local scroll = vgui.Create("DScrollPanel", side)
    scroll:Dock(FILL)
    scroll:DockMargin(16, 8, 8, 8)

    local search = vgui.Create("DTextEntry", parent)
    search:Dock(TOP)
    search:DockMargin(0, 0, 0, 8)
    search:SetTall(36)
    search:SetFont("HL2Traffic.Body")
    search:SetTextColor(C.ink)
    search:SetCursorColor(C.ink)
    search:SetPlaceholderColor(C.muted)
    search:SetPlaceholderText(hint)

    local list = vgui.Create("DListView", parent)
    list:Dock(FILL)
    list:SetMultiSelect(true)
    list:SetHeaderHeight(32)
    list:SetDataHeight(32)
    for i, name in ipairs(columns) do
        local column = list:AddColumn(name)
        column.Header.isHeader = true
        column.Header:SetFont("HL2Traffic.Label")
        column.Header:SetTextColor(C.muted)
        column.Header:SetContentAlignment(4)
        column.Header:SetTextInset(10, 0)
        if i > 2 then column:SetFixedWidth(100) end
    end

    list.OnRowSelected = function(_, _, line)
        local item = items[line.key]
        title = item.text
        viewer:SetModel(item.model)

        if IsValid(viewer.Entity) then
            local mins, maxs = viewer.Entity:GetRenderBounds()
            local center = Vector(0, 0, (mins.z + maxs.z) / 2)
            local size = math.max((maxs - mins):Length(), (maxs.z - mins.z) * 3.2)
            viewer:SetLookAt(center)
            viewer:SetCamPos(center + Vector(3, 0, 0.9) * (size / 2))
        end

        if select then select(line.key, item) end
    end

    local function Refresh()
        for _, line in pairs(list:GetLines()) do status(line, line.key) end
    end

    local function Fill()
        list:Clear()
        for key, item in SortedPairs(items) do
            if string.find(string.lower(item.text .. " " .. key), string.lower(search:GetValue()), 1, true) then
                local line = list:AddLine(item.text, item.group)
                line.key = key
                for i, label in ipairs(line.Columns) do
                    label:SetFont("HL2Traffic.Body")
                    label:SetTextInset(i == 3 and 26 or 10, 0)
                end
            end
        end
        Refresh()
        list:SelectFirstItem()
    end

    local function Selected()
        local names = {}
        for _, line in pairs(list:GetSelected()) do
            table.insert(names, line.key)
        end
        return names
    end

    local function AddSwitches(send)
        local row = AddRow(scroll, 40)
        AddButton(row, "AN", C.start, function() send("on") end)
        AddButton(row, "AUS", C.red, function() send("off") end)
        AddButton(row, "NUR DIESE", nil, function() send("only") end)
        AddLabel(scroll, "Mehrere mit Strg oder Shift markieren.", "HL2Traffic.Body", C.muted)
    end

    search.OnChange = Fill
    return { scroll = scroll, viewer = viewer, Selected = Selected, AddSwitches = AddSwitches, Fill = Fill, Refresh = Refresh }
end

local function SetStatus(line, current)
    line.on = #current == 0 or table.HasValue(current, line.key)
    line:SetColumnText(3, line.on and "An" or "Aus")
end

local function BuildCars(parent)
    local items, controls = {}, nil
    for name, data in pairs(T.Jeeps()) do
        items[name] = { text = language.GetPhrase(data.Name or name), group = data.Category or "", model = data.Model }
    end

    local picker = BuildPicker(parent, "Auto suchen", { "AUTO", "KATEGORIE", "STATUS", "HÄUFIGKEIT", "TEMPO" }, items, function(line, key)
        local tune = config.tune[key] or T.CarDefaults
        SetStatus(line, config.cars)
        line:SetColumnText(4, tune.weight)
        line:SetColumnText(5, tune.speed > 0 and tune.speed .. " km/h" or "allgemein")
    end, function(key, item)
        controls.skin:SetMax(math.max(NumModelSkins(item.model) - 1, 0))
        SetFields(controls, T.CarFields, config.tune[key] or T.CarDefaults)
    end)

    controls = AddFields(picker.scroll, T.CarFields, 2)
    controls.skin.OnValueChanged = function(_, value)
        if IsValid(picker.viewer.Entity) then picker.viewer.Entity:SetSkin(math.max(math.Round(value), 0)) end
    end

    local function Send(op)
        Request(op, { names = picker.Selected(), values = GetFields(controls, T.CarFields) })
    end

    AddButton(picker.scroll, "FÜR MARKIERTE ÜBERNEHMEN", C.ink, function() Send("tune") end)
    picker.AddSwitches(Send)
    picker.Fill()
    return picker.Refresh
end

local function BuildPeople(parent)
    local items = {}
    for name, model in pairs(player_manager.AllValidModels()) do
        items[name] = { text = name, group = string.match(model, "([^/]+)%.mdl$") or model, model = model }
    end

    local picker = BuildPicker(parent, "Figur suchen", { "FIGUR", "MODELL", "STATUS" }, items, function(line)
        SetStatus(line, config.people)
    end)

    AddLabel(picker.scroll, "Gilt für Fußgänger und für die Fahrer in den Autos.", "HL2Traffic.Body", C.muted)
    picker.AddSwitches(function(op)
        Request(op, { people = true, names = picker.Selected() })
    end)

    local controls = AddFields(picker.scroll, T.PeopleFields, 2)
    AddButton(picker.scroll, "FUSSGÄNGER ÜBERNEHMEN", C.ink, function()
        Request("people", GetFields(controls, T.PeopleFields))
    end)

    picker.Fill()
    return function()
        SetFields(controls, T.PeopleFields, config)
        picker.Refresh()
    end
end

hook.Add("RenderScene", "hl2_traffic_map", function()
    if not view.dirty then return end

    local halfW, halfH = view.w / 2 * view.scale, view.h / 2 * view.scale
    view.dirty = false
    view.capturing = true

    render.PushRenderTarget(view.target)
    render.Clear(30, 30, 30, 255, true, true)
    render.RenderView({
        origin = Vector(view.x, view.y, view.z),
        angles = Angle(90, 90, 0),
        x = 0,
        y = 0,
        w = view.target:Width(),
        h = view.target:Height(),
        ortho = { left = -halfW, right = halfW, top = -halfH, bottom = halfH },
        znear = 1,
        zfar = 32768,
        drawviewmodel = false,
        drawhud = false,
        drawmonitors = false,
        dopostprocess = false
    })
    render.PopRenderTarget()

    view.capturing = false
end)

hook.Add("SetupWorldFog", "hl2_traffic_map", function()
    if not view.capturing then return end
    render.FogMode(MATERIAL_FOG_NONE)
    return true
end)

hook.Add("PreDrawSkyBox", "hl2_traffic_map", function()
    if view.capturing then return true end
end)

net.Receive("hl2_traffic_cars", function()
    active = net.ReadTable()
    walking = net.ReadTable()
    received = RealTime()
end)

local function Project(pos)
    return view.w / 2 + (pos.x - view.x) / view.scale, view.h / 2 - (pos.y - view.y) / view.scale
end

local function DrawLine(x1, y1, x2, y2)
    local dx, dy = x2 - x1, y2 - y1
    surface.DrawTexturedRectRotated((x1 + x2) / 2, (y1 + y2) / 2, math.sqrt(dx * dx + dy * dy), 3, -math.deg(math.atan2(dy, dx)))
end

local function DrawRoutes()
    for id, node in pairs(T.Nodes) do
        local x1, y1 = Project(node.pos)
        surface.SetDrawColor(node.walk and C.path or C.route)

        for _, target in ipairs(node.next) do
            if T.Nodes[target] and (not node.walk or id < target) then
                local x2, y2 = Project(T.Nodes[target].pos)
                local dx, dy = x2 - x1, y2 - y1
                local length = math.sqrt(dx * dx + dy * dy)
                DrawLine(x1, y1, x2, y2)

                if not node.walk and (length > 40 or (length > 1 and id % 6 == 0)) then
                    dx, dy = dx / length * 8, dy / length * 8
                    local x, y = (x1 + x2) / 2 + dx / 2, (y1 + y2) / 2 + dy / 2
                    DrawLine(x, y, x - dx - dy, y - dy + dx)
                    DrawLine(x, y, x - dx + dy, y - dy - dx)
                end
            end
        end
    end
end

local function DrawCrossings()
    surface.SetDrawColor(C.ink)
    for _, group in ipairs(T.Crossings) do
        local x1, y1 = Project(group.pos + group.dir * group.lo)
        local x2, y2 = Project(group.pos + group.dir * group.hi)
        surface.DrawTexturedRectRotated((x1 + x2) / 2, (y1 + y2) / 2, math.sqrt((x2 - x1) ^ 2 + (y2 - y1) ^ 2), 7, -math.deg(math.atan2(y2 - y1, x2 - x1)))
    end
end

local function DrawMarker(pos, yaw, color, text)
    local x, y = Project(pos)
    local dx, dy = math.cos(math.rad(yaw)), -math.sin(math.rad(yaw))

    draw.NoTexture()
    surface.SetDrawColor(color)
    surface.DrawPoly({
        { x = x + dx * 11, y = y + dy * 11 },
        { x = x - dx * 7 - dy * 7, y = y - dy * 7 + dx * 7 },
        { x = x - dx * 7 + dy * 7, y = y - dy * 7 - dx * 7 }
    })
    draw.WordBox(4, x, y - 14, text, "HL2Traffic.Label", C.shade, C.ink, TEXT_ALIGN_CENTER, TEXT_ALIGN_BOTTOM)
end

local function BuildMap(parent)
    local jeeps = T.Jeeps()
    local dragX, dragY
    local size = math.min(1024, ScrH())

    view = { target = GetRenderTarget("hl2_traffic_map", size, size) }
    local material = CreateMaterial("hl2_traffic_map", "UnlitGeneric", { ["$basetexture"] = view.target:GetName() })

    local bar = AddCard(parent, BOTTOM)
    bar:SetTall(74)
    bar:DockMargin(0, 8, 0, 0)
    local height = AddFields(bar, { { key = "height", label = "Blickhöhe (blendet Dächer aus)", min = 0, max = 1 } }, 0).height
    height.OnValueChanged = function(_, value)
        view.z = value
        view.dirty = true
    end
    AddLabel(bar, "Ziehen verschiebt, Mausrad zoomt, Rechtsklick zeigt wieder alle Routen.", "HL2Traffic.Body", C.muted)

    local map = vgui.Create("DPanel", parent)
    map:Dock(FILL)
    map:SetCursor("sizeall")

    local function Fit()
        local points = {}
        for _, node in pairs(T.Nodes) do
            table.insert(points, node.pos)
        end
        if #points == 0 then points[1] = LocalPlayer():GetPos() end

        local minX, minY, minZ = math.huge, math.huge, math.huge
        local maxX, maxY, maxZ = -math.huge, -math.huge, -math.huge

        for _, pos in ipairs(points) do
            local sky = util.TraceLine({ start = pos + Vector(0, 0, 20), endpos = pos + Vector(0, 0, 32768), mask = MASK_SOLID_BRUSHONLY })
            minX, maxX = math.min(minX, pos.x), math.max(maxX, pos.x)
            minY, maxY = math.min(minY, pos.y), math.max(maxY, pos.y)
            minZ, maxZ = math.min(minZ, pos.z), math.max(maxZ, sky.HitSky and sky.HitPos.z - 10 or pos.z + 100)
        end

        view.x, view.y, view.z = (minX + maxX) / 2, (minY + maxY) / 2, maxZ
        view.scale = math.max((maxX - minX) / view.w, (maxY - minY) / view.h, 5) * 1.2
        height:SetMinMax(minZ, maxZ)
        height:SetValue(maxZ)
        view.dirty = true
    end

    map.Paint = function(_, w, h)
        if view.w ~= w or view.h ~= h then
            view.w, view.h = w, h
            Fit()
        end

        surface.SetDrawColor(255, 255, 255)
        surface.SetMaterial(material)
        surface.DrawTexturedRect(0, 0, w, h)

        draw.NoTexture()
        DrawRoutes()
        DrawCrossings()

        for _, pos in ipairs(walking) do
            local x, y = Project(pos)
            draw.RoundedBox(6, x - 6, y - 6, 12, 12, C.canvas)
            draw.RoundedBox(4, x - 4, y - 4, 8, 8, C.path)
        end

        local age = math.min(RealTime() - received, 1)
        for _, car in ipairs(active) do
            local rad = math.rad(car.yaw)
            local pos = car.pos + Vector(math.cos(rad), math.sin(rad), 0) * (car.speed * age)
            local title = jeeps[car.name] and jeeps[car.name].Name or car.name
            DrawMarker(pos, car.yaw, C.amber, language.GetPhrase(title) .. "  " .. math.Round(car.speed / T.KMH) .. " km/h")
        end

        DrawMarker(LocalPlayer():GetPos(), EyeAngles().y, C.blue, "Du")

        for i, stat in ipairs({ { "FAHRZEUGE", #active, C.amber }, { "FUSSGÄNGER", #walking, C.path } }) do
            local x = (i - 1) * 130
            Box(x, 0, 130, 74, C.shade)
            Box(x, 0, 3, 74, stat[3])
            draw.SimpleText(stat[1], "HL2Traffic.Label", x + 16, 10, C.muted)
            draw.SimpleText(stat[2], "HL2Traffic.Number", x + 16, 28, C.ink)
        end
        Outline(w, h, C.hairline)
    end

    map.OnMouseWheeled = function(_, delta)
        view.scale = math.Clamp(view.scale * (delta > 0 and 0.8 or 1.25), 1, 80)
        view.dirty = true
        return true
    end

    map.OnMousePressed = function(self, code)
        if code == MOUSE_RIGHT then
            Fit()
        elseif code == MOUSE_LEFT then
            dragX, dragY = self:CursorPos()
            self:MouseCapture(true)
        end
    end

    map.OnMouseReleased = function(self)
        dragX = nil
        self:MouseCapture(false)
    end

    map.OnCursorMoved = function(_, x, y)
        if not dragX then return end
        view.x = view.x - (x - dragX) * view.scale
        view.y = view.y + (y - dragY) * view.scale
        view.dirty = true
        dragX, dragY = x, y
    end
end

local function BuildHeader()
    local nextPoll = 0

    local header = vgui.Create("DPanel", frame)
    header:Dock(TOP)
    header:SetTall(64)
    header.OnMousePressed = function()
        frame.Dragging = { gui.MouseX() - frame.x, gui.MouseY() - frame.y }
        frame:MouseCapture(true)
    end
    header.Think = function()
        if RealTime() < nextPoll then return end
        nextPoll = RealTime() + 0.5
        Request("map")
    end
    header.Paint = function()
        draw.RoundedBox(4, 16, 8, 20, 48, C.elevated)
        draw.RoundedBox(6, 20, 12, 12, 12, config.on and C.hairline or C.red)
        draw.RoundedBox(6, 20, 26, 12, 12, C.hairline)
        draw.RoundedBox(6, 20, 40, 12, 12, config.on and C.green or C.hairline)
        draw.SimpleText("TRAFFIC CONTROL", "HL2Traffic.Title", 50, 10, C.ink)
        draw.SimpleText(game.GetMap(), "HL2Traffic.Body", 50, 37, C.muted)
    end

    local road = vgui.Create("DPanel", frame)
    road:Dock(TOP)
    road:SetTall(10)
    road.Paint = function(_, w, h)
        Box(0, 0, w, h, C.card)
        for x = config.on and RealTime() * 60 % 40 - 40 or 0, w, 40 do
            Box(math.floor(x), 4, 24, 2, C.amber)
        end
    end

    return header
end

local function Open()
    frame = vgui.Create("DFrame")
    frame:SetSkin("HL2Traffic")
    frame:SetTitle("")
    frame:ShowCloseButton(false)
    frame:DockPadding(1, 1, 1, 1)
    frame:SetSize(math.min(1100, ScrW() - 40), math.min(730, ScrH() - 40))
    frame:Center()
    frame:MakePopup()

    local header = BuildHeader()
    local pages, updates = {}, {}

    local close = vgui.Create("DButton", header)
    close:Dock(RIGHT)
    close:SetWide(56)
    close:SetFont("HL2Traffic.Title")
    close:SetText("×")
    close.Paint = function(self, w, h)
        if self.Hovered then Box(0, 0, w, h, C.red) end
    end
    close.DoClick = function() frame:Close() end

    for _, tab in ipairs({ { "KARTE", BuildMap }, { "FUSSGÄNGER", BuildPeople }, { "FAHRZEUGE", BuildCars }, { "ALLGEMEIN", BuildGeneral } }) do
        local page = vgui.Create("Panel", frame)
        page:Dock(FILL)
        page:DockMargin(16, 16, 16, 16)
        page:SetVisible(tab[2] == BuildGeneral)
        table.insert(pages, page)
        updates[#updates + 1] = tab[2](page)

        local button = vgui.Create("DButton", header)
        button:Dock(RIGHT)
        button:SetWide(130)
        button:SetFont("HL2Traffic.Label")
        button:SetText(tab[1])
        button.isTab = true
        button.page = page
        button.DoClick = function()
            for _, other in ipairs(pages) do
                other:SetVisible(other == page)
            end
            frame:InvalidateLayout()
        end
    end

    frame.UpdateConfig = function()
        for _, update in ipairs(updates) do
            update()
        end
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
