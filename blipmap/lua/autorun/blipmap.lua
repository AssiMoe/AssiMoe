local KEY = KEY_M

if SERVER then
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

    local function send(target, id, name, icon, x, y)
        net.Start("blipmap_add")
        net.WriteUInt(tonumber(id), 32)
        net.WriteString(name)
        net.WriteString(icon)
        net.WriteInt(tonumber(x), 16)
        net.WriteInt(tonumber(y), 16)
        net.Send(target)
    end

    net.Receive("blipmap_ready", function(_, ply)
        if ply.BlipMapReady then return end
        ply.BlipMapReady = true
        for _, blip in ipairs(query("SELECT * FROM blipmap WHERE map = %s", map) or {}) do
            send(ply, blip.id, blip.name, blip.icon, blip.x, blip.y)
        end
    end)

    net.Receive("blipmap_add", function(_, ply)
        if not ply:IsSuperAdmin() then return end
        local name = string.Trim((net.ReadString():gsub("%c", " ")))
        local icon = net.ReadString()
        local x = net.ReadInt(16)
        local y = net.ReadInt(16)
        if name == "" or #name > 100 or #icon > 100 or not icon:match("^[%w_/%-]+%.png$") then return end

        if query("INSERT INTO blipmap (map, name, icon, x, y) VALUES (%s, %s, %s, %d, %d)", map, str(name), str(icon), x, y) == false then return end
        send(player.GetHumans(), sql.QueryValue("SELECT last_insert_rowid()"), name, icon, x, y)
    end)

    net.Receive("blipmap_remove", function(_, ply)
        if not ply:IsSuperAdmin() then return end
        local id = net.ReadUInt(32)
        if query("DELETE FROM blipmap WHERE id = %d AND map = %s", id, map) == false then return end
        net.Start("blipmap_remove")
        net.WriteUInt(id, 32)
        net.Broadcast()
    end)

    hook.Add("PlayerButtonDown", "BlipMap", function(ply, button)
        if button ~= KEY then return end
        net.Start("blipmap_open")
        net.Send(ply)
    end)

    return
end

local badge = Color(20, 22, 26, 230)
local blips = {}
local frame, dialog, rendering

local function askBlip(x, y)
    if IsValid(dialog) then dialog:Remove() end

    dialog = vgui.Create("DFrame", frame)
    dialog:SetTitle("Neuer Blip")
    dialog:SetSize(340, 380)
    dialog:Center()

    local name = vgui.Create("DTextEntry", dialog)
    name:Dock(TOP)
    name:SetPlaceholderText("Name (max. 100 Zeichen)")
    name:RequestFocus()

    local save = vgui.Create("DButton", dialog)
    save:Dock(BOTTOM)
    save:SetText("Speichern")

    local icon = vgui.Create("DIconBrowser", dialog)
    icon:Dock(FILL)
    icon:DockMargin(0, 5, 0, 5)
    icon:SelectIcon("icon16/flag_red.png")

    save.DoClick = function()
        local text = string.Trim(name:GetValue())
        if text == "" or #text > 100 then
            name:RequestFocus()
            return
        end
        net.Start("blipmap_add")
        net.WriteString(text)
        net.WriteString(icon:GetSelectedIcon())
        net.WriteInt(math.Clamp(math.Round(x), -32768, 32767), 16)
        net.WriteInt(math.Clamp(math.Round(y), -32768, 32767), 16)
        net.SendToServer()
        dialog:Remove()
    end
end

local function open()
    if IsValid(frame) then
        frame:Remove()
        return
    end

    local w, h = ScrW(), ScrH()
    local center = LocalPlayer():GetPos()
    local scale = 8
    local lastX, lastY = 0, 0

    local help = "Ziehen: Verschieben   |   Mausrad: Zoom   |   " .. string.upper(input.GetKeyName(KEY)) .. ": Schließen"
    if LocalPlayer():IsSuperAdmin() then
        help = help .. "   |   Rechtsklick: Blip setzen / löschen"
    end

    local function toScreen(x, y)
        return w / 2 + (x - center.x) / scale, h / 2 - (y - center.y) / scale
    end

    frame = vgui.Create("EditablePanel")
    frame:SetSize(w, h)
    frame:SetCursor("sizeall")
    frame:MakePopup()

    frame.Paint = function()
        surface.SetDrawColor(20, 22, 26)
        surface.DrawRect(0, 0, w, h)

        rendering = true
        render.RenderView({
            origin = Vector(center.x, center.y, 16384),
            angles = Angle(90, 90, 0),
            x = 0,
            y = 0,
            w = w,
            h = h,
            znear = 1,
            zfar = 32768,
            drawviewmodel = false,
            ortho = {
                left = -w / 2 * scale,
                right = w / 2 * scale,
                top = -h / 2 * scale,
                bottom = h / 2 * scale
            }
        })
        rendering = false

        for _, blip in pairs(blips) do
            local x, y = toScreen(blip.x, blip.y)
            local iconW, iconH = blip.icon:Width(), blip.icon:Height()
            draw.RoundedBox(6, x - 14, y - 14, 28, 28, badge)
            surface.SetDrawColor(255, 255, 255)
            surface.SetMaterial(blip.icon)
            surface.DrawTexturedRect(x - iconW / 2, y - iconH / 2, iconW, iconH)
            draw.SimpleTextOutlined(blip.name, "DermaDefaultBold", x, y + 17, color_white, TEXT_ALIGN_CENTER, TEXT_ALIGN_TOP, 1, color_black)
        end

        local pos = LocalPlayer():GetPos()
        local yaw = math.rad(LocalPlayer():GetAimVector():Angle().y)
        local x, y = toScreen(pos.x, pos.y)
        local dx, dy = math.cos(yaw), -math.sin(yaw)
        draw.RoundedBox(14, x - 14, y - 14, 28, 28, badge)
        draw.NoTexture()
        surface.SetDrawColor(255, 205, 40)
        surface.DrawPoly({
            { x = x + dx * 11, y = y + dy * 11 },
            { x = x - dx * 7 - dy * 7, y = y - dy * 7 + dx * 7 },
            { x = x - dx * 7 + dy * 7, y = y - dy * 7 - dx * 7 }
        })

        draw.SimpleTextOutlined(help, "DermaDefaultBold", w / 2, h - 16, color_white, TEXT_ALIGN_CENTER, TEXT_ALIGN_BOTTOM, 1, color_black)
    end

    frame.OnCursorMoved = function(_, x, y)
        if input.IsMouseDown(MOUSE_LEFT) then
            center.x = math.Clamp(center.x - (x - lastX) * scale, -16384, 16384)
            center.y = math.Clamp(center.y + (y - lastY) * scale, -16384, 16384)
        end
        lastX, lastY = x, y
    end

    frame.OnMouseWheeled = function(_, delta)
        scale = math.Clamp(scale * 0.8 ^ delta, 0.5, 40)
    end

    frame.OnMousePressed = function(_, button)
        if button ~= MOUSE_RIGHT or not LocalPlayer():IsSuperAdmin() then return end

        local x, y = frame:CursorPos()
        local menu = DermaMenu(false, frame)
        for id, blip in pairs(blips) do
            local blipX, blipY = toScreen(blip.x, blip.y)
            if math.Distance(x, y, blipX, blipY) <= 16 then
                menu:AddOption("Löschen: " .. blip.name, function()
                    net.Start("blipmap_remove")
                    net.WriteUInt(id, 32)
                    net.SendToServer()
                end):SetIcon("icon16/delete.png")
            end
        end
        local worldX, worldY = center.x + (x - w / 2) * scale, center.y - (y - h / 2) * scale
        menu:AddOption("Blip hier setzen", function()
            askBlip(worldX, worldY)
        end):SetIcon("icon16/add.png")
        menu:Open()
    end

    frame.OnKeyCodePressed = function(_, key)
        if key == KEY and not IsValid(dialog) then frame:Remove() end
    end
end

net.Receive("blipmap_open", open)

net.Receive("blipmap_add", function()
    local id = net.ReadUInt(32)
    local name = net.ReadString()
    local icon = Material(net.ReadString())
    local x = net.ReadInt(16)
    local y = net.ReadInt(16)
    blips[id] = { name = name, icon = icon, x = x, y = y }
end)

net.Receive("blipmap_remove", function()
    blips[net.ReadUInt(32)] = nil
end)

hook.Add("InitPostEntity", "BlipMap", function()
    net.Start("blipmap_ready")
    net.SendToServer()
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
        frame:Remove()
        return false
    end
end)
