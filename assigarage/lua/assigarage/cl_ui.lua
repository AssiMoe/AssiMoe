local AG = AssiGarage

local root, html, preview, state, adminData, ready
local points, pointsAt = nil, 0

local function german()
    return GetConVar("gmod_language"):GetString() == "de"
end

function AG.L(key)
    return (german() and AG.Lang.de or AG.Lang.en)[key] or key
end

local function send(action, data)
    net.Start("AssiGarage")
    net.WriteString(action)
    net.WriteString(data or "{}")
    net.SendToServer()
end

local function run(func, data)
    if not IsValid(html) or not ready then return end
    local json = string.gsub(util.TableToJSON(data), "\226\128[\168\169]", " ")
    html:QueueJavascript("AG." .. func .. "(" .. json .. ");")
end

local function close()
    if IsValid(root) then root:Remove() end
    root, html, preview, state, adminData, ready = nil, nil, nil, nil, nil, false
end

local function showModel(model)
    if not IsValid(preview) then return end
    if not isstring(model) or not util.IsValidModel(model) then return preview:SetVisible(false) end
    preview:SetVisible(true)
    preview:SetModel(model)
    local mins, maxs = preview.Entity:GetRenderBounds()
    local size = mins:Distance(maxs)
    preview:SetLookAt((mins + maxs) / 2)
    preview:SetCamPos((mins + maxs) / 2 + Vector(size, size, size * 0.4) * 0.75)
    preview:SetFOV(45)
end

local function open()
    root = vgui.Create("EditablePanel")
    local w, h = math.min(ScrW() * 0.94, 1500), ScrH() * 0.86
    root:SetSize(w, h)
    root:Center()
    root:MakePopup()

    html = vgui.Create("DHTML", root)
    html:SetSize(w * 0.66, h)
    preview = vgui.Create("DModelPanel", root)
    preview:SetPos(w * 0.66, 0)
    preview:SetSize(w * 0.34, h)
    preview:SetVisible(false)
    root.Paint = function(_, pw, ph)
        surface.SetDrawColor(24, 24, 24)
        surface.DrawRect(0, 0, pw, ph)
    end

    local function message(action, json)
        timer.Simple(0, function()
            if action == "close" then return close() end
            if action == "preview" then return showModel((util.JSONToTable(json) or {}).model) end
            if action == "ready" then
                if ready then return end
                ready = true
                run("init", { lang = german() and AG.Lang.de or AG.Lang.en })
                if state then run("state", state) end
                if adminData then run("admin", adminData) end
                return
            end
            send(action, json)
        end)
    end
    html:AddFunction("assi", "send", message)
    html.OnDocumentReady = function(self) self:AddFunction("assi", "send", message) end
    html:SetHTML(AG.HTML)
    html:RequestFocus()
end

local receivers = {}

function receivers.state(data)
    if not IsValid(root) then
        if not data.tab then return end
        open()
    end
    state = data
    run("state", data)
    if data.tab == "admin" then send("admin") end
end

function receivers.admin(data)
    adminData = data
    run("admin", data)
end

function receivers.msg(data)
    notification.AddLegacy(AG.L(data.key), data.bad and NOTIFY_ERROR or NOTIFY_GENERIC, 5)
    surface.PlaySound(data.bad and "buttons/button10.wav" or "buttons/button15.wav")
end

function receivers.points(data)
    points, pointsAt = data, CurTime()
end

net.Receive("AssiGarage", function()
    local kind = net.ReadString()
    local json = util.Decompress(net.ReadData(net.ReadUInt(16)))
    local data = json and util.JSONToTable(json)
    if data and receivers[kind] then receivers[kind](data) end
end)

hook.Add("PostDrawTranslucentRenderables", "AssiGarage", function()
    if not points or CurTime() - pointsAt > 2 then return end
    render.SetColorMaterial()
    for _, spot in pairs(points.spots or {}) do
        local pos, ang = Vector(spot.x, spot.y, spot.z), Angle(0, spot.yaw, 0)
        render.DrawWireframeBox(pos, ang, Vector(-90, -45, 0), Vector(90, 45, 60), Color(218, 41, 28))
        render.DrawLine(pos + Vector(0, 0, 30), pos + Vector(0, 0, 30) + ang:Forward() * 130, color_white)
    end
    for _, npc in pairs(points.npcs or {}) do
        render.DrawWireframeBox(Vector(npc.x, npc.y, npc.z), angle_zero, Vector(-18, -18, 0), Vector(18, 18, 74), color_white)
    end
end)
