local T = HL2Traffic
local config, frame
local view = {}
local active, received = {}, 0
local routeColor = Color(0, 255, 120)
local carColor = Color(255, 200, 0)
local selfColor = Color(60, 160, 255)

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
    surface.SetDrawColor(routeColor)

    for id, node in pairs(T.Nodes) do
        local x1, y1 = Project(node.pos)
        for _, target in ipairs(node.next) do
            if T.Nodes[target] then
                local x2, y2 = Project(T.Nodes[target].pos)
                local dx, dy = x2 - x1, y2 - y1
                local length = math.sqrt(dx * dx + dy * dy)
                DrawLine(x1, y1, x2, y2)

                if length > 40 or (length > 1 and id % 6 == 0) then
                    dx, dy = dx / length * 8, dy / length * 8
                    local x, y = (x1 + x2) / 2 + dx / 2, (y1 + y2) / 2 + dy / 2
                    DrawLine(x, y, x - dx - dy, y - dy + dx)
                    DrawLine(x, y, x - dx + dy, y - dy - dx)
                end
            end
        end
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
    draw.SimpleTextOutlined(text, "DermaDefaultBold", x, y - 12, color_white, TEXT_ALIGN_CENTER, TEXT_ALIGN_BOTTOM, 1, color_black)
end

local function BuildMap(parent)
    local jeeps = T.Jeeps()
    local nextPoll, dragX, dragY = 0, nil, nil
    local size = math.min(1024, ScrH())

    view = { target = GetRenderTarget("hl2_traffic_map", size, size) }
    local material = CreateMaterial("hl2_traffic_map", "UnlitGeneric", { ["$basetexture"] = view.target:GetName() })

    AddLabel(parent, "Ziehen verschiebt, Mausrad zoomt, Rechtsklick zeigt wieder alle Routen. Blickhöhe senken blendet Dächer und Decken aus.")
    local height = AddFields(parent, { { key = "height", label = "Blickhöhe", min = 0, max = 1 } }).height
    height.OnValueChanged = function(_, value)
        view.z = value
        view.dirty = true
    end

    local map = vgui.Create("DPanel", parent)
    map:Dock(FILL)
    map:DockMargin(4, 4, 4, 4)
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

        if RealTime() > nextPoll then
            nextPoll = RealTime() + 0.5
            Request("map")
        end

        surface.SetDrawColor(255, 255, 255)
        surface.SetMaterial(material)
        surface.DrawTexturedRect(0, 0, w, h)

        draw.NoTexture()
        DrawRoutes()

        local age = math.min(RealTime() - received, 1)
        for _, car in ipairs(active) do
            local rad = math.rad(car.yaw)
            local pos = car.pos + Vector(math.cos(rad), math.sin(rad), 0) * (car.speed * age)
            local title = jeeps[car.name] and jeeps[car.name].Name or car.name
            DrawMarker(pos, car.yaw, carColor, language.GetPhrase(title) .. " " .. math.Round(car.speed / T.KMH) .. " km/h")
        end

        DrawMarker(LocalPlayer():GetPos(), EyeAngles().y, selfColor, "Du")
        draw.SimpleTextOutlined(#active .. " Fahrzeuge aktiv", "DermaLarge", 10, 8, color_white, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP, 1, color_black)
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
    local map = vgui.Create("DPanel", tabs)
    tabs:AddSheet("Allgemein", general, "icon16/cog.png")
    tabs:AddSheet("Fahrzeuge", cars, "icon16/car.png")
    tabs:AddSheet("Karte", map, "icon16/map.png")
    BuildMap(map)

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
