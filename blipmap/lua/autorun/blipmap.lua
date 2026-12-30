local KEY = KEY_M

if SERVER then
    AddCSLuaFile("blipmap/html.lua")
    util.AddNetworkString("blipmap_open")
    util.AddNetworkString("blipmap_ready")
    util.AddNetworkString("blipmap_add")
    util.AddNetworkString("blipmap_remove")

    local str = sql.SQLStr
    local map = str(game.GetMap())

    local function query(text, ...)
        local result = sql.Query(string.format(text, ...))
        if result == false then
            ErrorNoHalt("[BlipMap] SQL: " .. tostring(sql.LastError()) .. "\n")
        end
        return result
    end

    query([[CREATE TABLE IF NOT EXISTS blipmap (
        id INTEGER PRIMARY KEY,
        map TEXT NOT NULL,
        name TEXT NOT NULL,
        icon TEXT NOT NULL,
        x INTEGER NOT NULL,
        y INTEGER NOT NULL
    )]])

    local function send(target, key, name, icon, x, y, pin)
        net.Start("blipmap_add")
        net.WriteString(key)
        net.WriteString(name)
        net.WriteString(icon)
        net.WriteInt(tonumber(x), 16)
        net.WriteInt(tonumber(y), 16)
        net.WriteBool(pin)
        net.Send(target)
    end

    local function sendRemove(target, key)
        net.Start("blipmap_remove")
        net.WriteString(key)
        net.Send(target)
    end

    local function sync(ply)
        local current = {}
        hook.Run("BlipMapCollect", ply, function(key, name, icon, pos, pin)
            current["addon:" .. key] = { name = name, icon = icon, x = math.Round(pos.x), y = math.Round(pos.y), pin = pin == true }
        end)

        local known = ply.BlipMapKnown
        ply.BlipMapKnown = current
        for key, blip in pairs(current) do
            local old = known[key]
            if not old or old.name ~= blip.name or old.icon ~= blip.icon or old.x ~= blip.x or old.y ~= blip.y then
                send(ply, key, blip.name, blip.icon, blip.x, blip.y, blip.pin)
            end
        end
        for key in pairs(known) do
            if not current[key] then sendRemove(ply, key) end
        end
    end

    timer.Create("BlipMap", 1, 0, function()
        for _, ply in ipairs(player.GetHumans()) do
            if ply.BlipMapKnown then sync(ply) end
        end
    end)

    net.Receive("blipmap_ready", function(_, ply)
        if ply.BlipMapKnown then return end
        ply.BlipMapKnown = {}
        for _, blip in ipairs(query("SELECT * FROM blipmap WHERE map = %s", map) or {}) do
            send(ply, blip.id, blip.name, blip.icon, blip.x, blip.y, true)
        end
    end)

    net.Receive("blipmap_add", function(_, ply)
        if not ply:IsSuperAdmin() then return end
        local id = net.ReadUInt(32)
        local name = string.Trim((net.ReadString():gsub("%c", " ")))
        local icon = net.ReadString()
        local x = net.ReadInt(16)
        local y = net.ReadInt(16)
        if name == "" or #name > 100 or #icon > 100 or not icon:match("^[%w_/%-]+%.png$") then return end

        if id == 0 then
            if query("INSERT INTO blipmap (map, name, icon, x, y) VALUES (%s, %s, %s, %d, %d)", map, str(name), str(icon), x, y) == false then return end
            id = sql.QueryValue("SELECT last_insert_rowid()")
        else
            local saved = query("UPDATE blipmap SET name = %s, icon = %s, x = %d, y = %d WHERE id = %d AND map = %s", str(name), str(icon), x, y, id, map)
            if saved == false or tonumber(sql.QueryValue("SELECT changes()")) == 0 then return end
        end
        send(player.GetHumans(), tostring(id), name, icon, x, y, true)
    end)

    net.Receive("blipmap_remove", function(_, ply)
        if not ply:IsSuperAdmin() then return end
        local id = net.ReadUInt(32)
        if query("DELETE FROM blipmap WHERE id = %d AND map = %s", id, map) == false then return end
        sendRemove(player.GetHumans(), tostring(id))
    end)

    hook.Add("PlayerButtonDown", "BlipMap", function(ply, button)
        if button ~= KEY then return end
        net.Start("blipmap_open")
        net.Send(ply)
    end)

    return
end

local IMAGE_SIZE = 4096
local MINI_SCALE = 20

local miniX = CreateClientConVar("blipmap_x", "0.01", true, false, "", 0, 1)
local miniY = CreateClientConVar("blipmap_y", "0.02", true, false, "", 0, 1)
local texture = GetRenderTargetEx("blipmap_image", IMAGE_SIZE, IMAGE_SIZE, RT_SIZE_LITERAL, MATERIAL_RT_DEPTH_SEPARATE, bit.bor(4, 8), 0, IMAGE_FORMAT_BGRA8888)
local image = CreateMaterial("blipmap_image", "UnlitGeneric", { ["$basetexture"] = texture:GetName() })
local ICONS = {
    "flag_red", "flag_yellow", "flag_green", "flag_blue", "star", "heart", "exclamation", "error", "information", "help",
    "house", "building", "door", "key", "lock", "shield", "user_suit", "user", "group", "medal_gold_1",
    "car", "lorry", "wrench", "wrench_orange", "cog", "paintbrush", "bricks", "box", "package", "anchor",
    "money", "coins", "creditcards", "cart", "basket", "cup", "drink", "cake", "cut", "bell",
    "pill", "lightning", "bomb", "weather_sun", "world", "map", "telephone", "phone", "email", "newspaper",
    "book", "computer", "television", "camera", "film", "music", "controller", "sport_soccer", "sport_golf", "bin"
}

local badge = Color(20, 22, 26, 230)
local blips = {}
local images = {}
local frame, mini, admin, selected, area, refresh, rendering

local function takeImage()
    local mins, maxs = game.GetWorld():GetModelBounds()
    local size = math.max(maxs.x - mins.x, maxs.y - mins.y) * 1.05
    area = { x = (mins.x + maxs.x) / 2, y = (mins.y + maxs.y) / 2, size = size }

    render.PushRenderTarget(texture)
    render.Clear(20, 22, 26, 255, true, true)
    rendering = true
    render.RenderView({
        origin = Vector(area.x, area.y, maxs.z + 2),
        angles = Angle(90, 90, 0),
        x = 0,
        y = 0,
        w = IMAGE_SIZE,
        h = IMAGE_SIZE,
        znear = 1,
        zfar = maxs.z - mins.z + 4,
        drawviewmodel = false,
        ortho = { left = -size / 2, right = size / 2, top = -size / 2, bottom = size / 2 }
    })
    rendering = false
    render.PopRenderTarget()
end

local function toScreen(x, y, w, h, center, scale)
    return w / 2 + (x - center.x) / scale, h / 2 - (y - center.y) / scale
end

local function drawMap(left, top, w, h, center, scale, isMini)
    surface.SetDrawColor(20, 22, 26)
    surface.DrawRect(left, top, w, h)

    if area then
        local u = (center.x - area.x - w / 2 * scale) / area.size + 0.5
        local v = (area.y - center.y - h / 2 * scale) / area.size + 0.5
        surface.SetDrawColor(255, 255, 255)
        surface.SetMaterial(image)
        surface.DrawTexturedRectUV(left, top, w, h, u, v, u + w * scale / area.size, v + h * scale / area.size)
    end

    for key, blip in pairs(blips) do
        local x, y = toScreen(blip.x, blip.y, w, h, center, scale)
        if isMini and blip.pin then
            x, y = math.Clamp(x, 14, w - 14), math.Clamp(y, 14, h - 14)
        end
        if not isMini or x >= 14 and x <= w - 14 and y >= 14 and y <= h - 14 then
            x, y = left + x, top + y
            local iconW, iconH = blip.icon:Width(), blip.icon:Height()
            draw.RoundedBox(6, x - 14, y - 14, 28, 28, key == selected and color_white or badge)
            surface.SetDrawColor(255, 255, 255)
            surface.SetMaterial(blip.icon)
            surface.DrawTexturedRect(x - iconW / 2, y - iconH / 2, iconW, iconH)
            if not isMini then
                draw.SimpleTextOutlined(blip.name, "DermaDefaultBold", x, y + 17, color_white, TEXT_ALIGN_CENTER, TEXT_ALIGN_TOP, 1, color_black)
            end
        end
    end

    local pos = LocalPlayer():GetPos()
    local yaw = math.rad(LocalPlayer():GetAimVector():Angle().y)
    local x, y = toScreen(pos.x, pos.y, w, h, center, scale)
    x, y = left + x, top + y
    local dx, dy = math.cos(yaw), -math.sin(yaw)
    draw.RoundedBox(14, x - 14, y - 14, 28, 28, badge)
    draw.NoTexture()
    surface.SetDrawColor(255, 205, 40)
    surface.DrawPoly({
        { x = x + dx * 11, y = y + dy * 11 },
        { x = x - dx * 7 - dy * 7, y = y - dy * 7 + dx * 7 },
        { x = x - dx * 7 + dy * 7, y = y - dy * 7 - dx * 7 }
    })
end

local function miniBounds()
    local size = math.Round(ScrH() * 0.22)
    return math.Round(miniX:GetFloat() * (ScrW() - size)), math.Round(miniY:GetFloat() * (ScrH() - size)), size
end

local function close()
    local x, y = mini:GetPos()
    miniX:SetFloat(x / (ScrW() - mini:GetWide()))
    miniY:SetFloat(y / (ScrH() - mini:GetTall()))
    selected, blips.draft = nil, nil
    frame:Remove()
end

local function encode(path)
    if not images[path] then
        images[path] = util.Base64Encode(file.Read("materials/" .. path, "GAME") or "", true)
    end
    return images[path]
end

local function run(func, value)
    if not IsValid(admin) or not admin.Ready then return end
    local json = string.gsub(util.TableToJSON(value), "\226\128[\168\169]", " ")
    admin:QueueJavascript(func .. "(" .. json .. ");")
end

local function sendList()
    local list = {}
    for key, blip in pairs(blips) do
        local id = tonumber(key)
        if id then list[#list + 1] = { id = id, name = blip.name, image = encode(blip.path) } end
    end
    table.sort(list, function(a, b)
        if a.name ~= b.name then return a.name < b.name end
        return a.id < b.id
    end)
    run("render", list)
end

local function selectBlip(key)
    selected = key
    if key ~= "draft" then blips.draft = nil end
    local blip = blips[key]
    run("edit", blip and { id = tonumber(key) or 0, name = key == "draft" and "" or blip.name, icon = blip.path, image = encode(blip.path) } or {})
end

local function sendBlip(id, name, icon, x, y)
    net.Start("blipmap_add")
    net.WriteUInt(id, 32)
    net.WriteString(name)
    net.WriteString(icon)
    net.WriteInt(math.Clamp(math.Round(x), -32768, 32767), 16)
    net.WriteInt(math.Clamp(math.Round(y), -32768, 32767), 16)
    net.SendToServer()
end

local function removeBlip(id)
    net.Start("blipmap_remove")
    net.WriteUInt(id, 32)
    net.SendToServer()
end

local function moveTo(center, pos)
    center.x, center.y = pos.x, pos.y
end

local function openAdmin(center)
    if IsValid(admin) then return end

    local actions = {}

    function actions.ready()
        admin.Ready = true
        local list = {}
        for _, name in ipairs(ICONS) do
            local path = "icon16/" .. name .. ".png"
            if encode(path) ~= "" then list[#list + 1] = { path = path, image = encode(path) } end
        end
        run("setup", list)
        sendList()
        selectBlip(selected)
    end

    function actions.close()
        selectBlip(nil)
        admin:Remove()
        admin = nil
        frame:RequestFocus()
    end

    function actions.cancel()
        selectBlip(nil)
    end

    function actions.select(data)
        local key = tostring(math.floor(tonumber(data.id) or 0))
        if not blips[key] then return end
        moveTo(center, blips[key])
        selectBlip(key)
    end

    function actions.here()
        local pos = LocalPlayer():GetPos()
        moveTo(center, pos)
        frame.Place(pos.x, pos.y)
    end

    function actions.save(data)
        local blip = blips[selected]
        if not blip then return end
        sendBlip(tonumber(selected) or 0, tostring(data.name), tostring(data.icon), blip.x, blip.y)
        selectBlip(nil)
    end

    function actions.remove()
        local id = tonumber(selected)
        if id then removeBlip(id) end
        selectBlip(nil)
    end

    local function send(action, json)
        timer.Simple(0, function()
            if IsValid(admin) and actions[action] then actions[action](util.JSONToTable(json) or {}) end
        end)
    end

    admin = vgui.Create("DHTML", frame)
    admin:SetSize(380, ScrH() - 48)
    admin:SetPos(ScrW() - 404, 24)
    admin:AddFunction("bm", "send", send)
    admin.OnDocumentReady = function(self)
        self:AddFunction("bm", "send", send)
    end
    admin:SetHTML(include("blipmap/html.lua"))
    admin:RequestFocus()
end

local function open()
    if IsValid(frame) then
        close()
        return
    end

    refresh = true
    local w, h = ScrW(), ScrH()
    local center = LocalPlayer():GetPos()
    local scale = 8
    local lastX, lastY = 0, 0

    local help = "Ziehen: Verschieben   |   Mausrad: Zoom   |   " .. string.upper(input.GetKeyName(KEY)) .. ": Schließen"
    if LocalPlayer():IsSuperAdmin() then
        help = help .. "   |   Rechtsklick: Blip setzen / ändern"
    end

    frame = vgui.Create("EditablePanel")
    frame:SetSize(w, h)
    frame:SetCursor("sizeall")
    frame:MakePopup()

    frame.Paint = function()
        drawMap(0, 0, w, h, center, scale)
        draw.SimpleTextOutlined(help, "DermaDefaultBold", w / 2, h - 16, color_white, TEXT_ALIGN_CENTER, TEXT_ALIGN_BOTTOM, 1, color_black)
    end

    local left, top, size = miniBounds()
    mini = vgui.Create("DFrame", frame)
    mini:SetTitle("Minimap: hier ziehen")
    mini:ShowCloseButton(false)
    mini:SetScreenLock(true)
    mini:SetSize(size, size)
    mini:SetPos(left, top)
    mini.Paint = function()
        drawMap(0, 0, size, size, LocalPlayer():GetPos(), MINI_SCALE, true)
        surface.SetDrawColor(20, 22, 26, 230)
        surface.DrawRect(0, 0, size, 24)
        surface.DrawOutlinedRect(0, 0, size, size, 2)
    end

    frame.OnCursorMoved = function(_, x, y)
        if input.IsMouseDown(MOUSE_LEFT) then
            center.x = math.Clamp(center.x - (x - lastX) * scale, -16384, 16384)
            center.y = math.Clamp(center.y + (y - lastY) * scale, -16384, 16384)
        end
        lastX, lastY = x, y
    end

    frame.OnMouseWheeled = function(_, delta)
        scale = math.Clamp(scale * 0.8 ^ delta, 1, 40)
    end

    frame.OnMousePressed = function(_, button)
        if button ~= MOUSE_RIGHT or not LocalPlayer():IsSuperAdmin() then return end

        local x, y = frame:CursorPos()
        local menu = DermaMenu(false, frame)
        for key, blip in pairs(blips) do
            local id = tonumber(key)
            local blipX, blipY = toScreen(blip.x, blip.y, w, h, center, scale)
            if id and math.Distance(x, y, blipX, blipY) <= 16 then
                menu:AddOption("Bearbeiten: " .. blip.name, function()
                    openAdmin(center)
                    selectBlip(key)
                end):SetIcon("icon16/pencil.png")
                menu:AddOption("Löschen: " .. blip.name, function()
                    removeBlip(id)
                end):SetIcon("icon16/delete.png")
            end
        end

        local worldX, worldY = center.x + (x - w / 2) * scale, center.y - (y - h / 2) * scale
        local id, blip = tonumber(selected), blips[selected]
        if id and blip then
            menu:AddOption("Hierher verschieben: " .. blip.name, function()
                sendBlip(id, blip.name, blip.path, worldX, worldY)
            end):SetIcon("icon16/arrow_right.png")
        end
        menu:AddOption("Blip hier setzen", function()
            frame.Place(worldX, worldY)
        end):SetIcon("icon16/add.png")
        menu:Open()
    end

    frame.Place = function(x, y)
        openAdmin(center)
        if selected == "draft" then
            blips.draft.x, blips.draft.y = x, y
            return
        end
        blips.draft = { name = "Neuer Blip", path = "icon16/flag_red.png", icon = Material("icon16/flag_red.png"), x = x, y = y }
        selectBlip("draft")
    end

    if LocalPlayer():IsSuperAdmin() then
        local manage = vgui.Create("DButton", frame)
        manage:SetText("Blips verwalten")
        manage:SetFont("DermaDefaultBold")
        manage:SetTextColor(color_white)
        manage:SetSize(150, 40)
        manage:SetPos(w - 174, 24)
        manage.Paint = function(_, width, height)
            draw.RoundedBox(20, 0, 0, width, height, color_black)
        end
        manage.DoClick = function()
            openAdmin(center)
        end
    end

    frame.OnKeyCodePressed = function(_, key)
        if key == KEY and not IsValid(admin) then close() end
    end
end

net.Receive("blipmap_open", open)

net.Receive("blipmap_add", function()
    local key = net.ReadString()
    local name = net.ReadString()
    local path = net.ReadString()
    local x = net.ReadInt(16)
    local y = net.ReadInt(16)
    blips[key] = { name = name, path = path, icon = Material(path), x = x, y = y, pin = net.ReadBool() }
    if tonumber(key) then sendList() end
end)

net.Receive("blipmap_remove", function()
    local key = net.ReadString()
    blips[key] = nil
    if key == selected then selectBlip(nil) end
    if tonumber(key) then sendList() end
end)

hook.Add("InitPostEntity", "BlipMap", function()
    refresh = true
    net.Start("blipmap_ready")
    net.SendToServer()
end)

hook.Add("OnScreenSizeChanged", "BlipMap", function()
    refresh = true
end)

hook.Add("PostRender", "BlipMap", function()
    if not refresh then return end
    refresh = false
    takeImage()
end)

hook.Add("HUDPaint", "BlipMap", function()
    if IsValid(frame) then return end
    local left, top, size = miniBounds()
    drawMap(left, top, size, size, LocalPlayer():GetPos(), MINI_SCALE, true)
    surface.SetDrawColor(20, 22, 26, 230)
    surface.DrawOutlinedRect(left, top, size, size, 2)
end)

hook.Add("PrePlayerDraw", "BlipMap", function()
    if rendering then return true end
end)

hook.Add("SetupWorldFog", "BlipMap", function()
    if not rendering then return end
    render.FogMode(MATERIAL_FOG_NONE)
    return true
end)

hook.Add("PreDrawSkyBox", "BlipMap", function()
    if rendering then return true end
end)

hook.Add("OnPauseMenuShow", "BlipMap", function()
    if IsValid(frame) then
        close()
        return false
    end
end)
