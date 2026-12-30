local config = Stadtwerke.Config
local METER = 0.01905

local blue, ink, muted = Color(15, 98, 254), Color(22, 22, 22, 235), Color(198, 198, 198)

surface.CreateFont("Stadtwerke_Text", { font = "Roboto", size = math.max(16, ScreenScale(6)), extended = true })
surface.CreateFont("Stadtwerke_Small", { font = "Roboto", size = math.max(14, ScreenScale(5)), extended = true })

local prop
local function model(id)
    if not IsValid(prop) then
        prop = ClientsideModel(Stadtwerke.Items[id].model)
        prop:SetNoDraw(true)
        prop.Item = id
    elseif prop.Item ~= id then
        prop:SetModel(Stadtwerke.Items[id].model)
        prop.Item = id
    end
    return prop
end

function Stadtwerke.DrawHeld(id, pos, ang, size)
    if not Stadtwerke.Items[id] then return end
    local ent = model(id)
    local mins, maxs = ent:GetModelBounds()
    local scale = size * 2 / (maxs - mins):Length()
    local center = (mins + maxs) * 0.5 * scale
    center:Rotate(ang)
    ent:SetModelScale(scale)
    ent:SetPos(pos - center)
    ent:SetAngles(ang)
    ent:SetupBones()
    ent:DrawModel()
end

hook.Add("PostDrawTranslucentRenderables", "Stadtwerke", function(depth, skybox)
    if depth or skybox then return end
    local weapon = LocalPlayer():GetActiveWeapon()
    if not IsValid(weapon) or weapon:GetClass() ~= "weapon_stadtwerke" then return end
    local item = Stadtwerke.Items[weapon:GetItem()]
    if not item or not item.carry then return end
    local pos, yaw = weapon:Placement()
    if not pos then return end

    local ent = model(item.id)
    ent:SetModelScale(1)
    Stadtwerke.Place(ent, pos, yaw)
    ent:SetupBones()
    render.SetBlend(0.5)
    ent:DrawModel()
    render.SetBlend(1)
end)

local function label(text, sub, x, y, accent)
    surface.SetFont("Stadtwerke_Text")
    local width, height = surface.GetTextSize(text)
    surface.SetFont("Stadtwerke_Small")
    local subWidth, subHeight = surface.GetTextSize(sub)
    local w, h = math.max(width, subWidth) + 24, height + subHeight + 14
    x = x - w / 2
    surface.SetDrawColor(ink)
    surface.DrawRect(x, y, w, h)
    surface.SetDrawColor(accent)
    surface.DrawRect(x, y, 3, h)
    draw.SimpleText(text, "Stadtwerke_Text", x + 12, y + 6, color_white)
    draw.SimpleText(sub, "Stadtwerke_Small", x + 12, y + 7 + height, muted)
end

function Stadtwerke.DrawTool(weapon)
    local x, y = ScrW() / 2, ScrH() * 0.62
    local item = Stadtwerke.Items[weapon:GetItem()]
    local target = weapon:Target()

    if target and weapon:GetDone() > 0 then
        local kind = config.Types[target:GetKind()]
        local progress = math.Clamp(1 - (weapon:GetDone() - CurTime()) / kind.time, 0, 1)
        local w = ScreenScale(100)
        draw.SimpleText(kind.name .. " wird repariert", "Stadtwerke_Text", x, y - 10, color_white, TEXT_ALIGN_CENTER, TEXT_ALIGN_BOTTOM)
        surface.SetDrawColor(ink)
        surface.DrawRect(x - w / 2, y, w, 8)
        surface.SetDrawColor(blue)
        surface.DrawRect(x - w / 2, y, w * progress, 8)
    elseif target then
        local tool = config.Types[target:GetKind()].tool
        local ready = tool == weapon:GetItem()
        label(ready and "Linke Maustaste halten" or "Falsches Werkzeug", ready and "Reparieren" or "Du brauchst: " .. Stadtwerke.Items[tool].name, x, y, blue)
    end

    local name = item and item.name or "Leere Hände"
    if item and item.carry then name = weapon:GetCount() .. " × " .. name end
    label(name, item and item.carry and "Linksklick stellt auf, E sammelt ein" or item and "Rechtsklick: Aufträge" or "Werkzeug liegt im Kofferraum",
        x, ScrH() * 0.9, blue)
end

hook.Add("HUDPaint", "Stadtwerke", function()
    local ply = LocalPlayer()
    if not Stadtwerke.IsWorker(ply) or not ply:Alive() then return end

    for _, ent in ipairs(ents.FindByClass("stadtwerke_objekt")) do
        if ent:GetBroken() and ent:FreeFor(ply) then
            local center = ent:WorldSpaceCenter()
            local pos = center:ToScreen()
            if pos.visible then
                local distance = math.Round(center:Distance(EyePos()) * METER) .. " m"
                local mine = ent:GetWorker() == ply
                label(config.Types[ent:GetKind()].name, mine and distance .. ", dein Auftrag" or distance, pos.x, pos.y, mine and blue or color_white)
            end
        end
    end

    local trace = ply:GetEyeTrace()
    if trace.HitPos:DistToSqr(EyePos()) < 130 * 130 and Stadtwerke.Trunk(ply, trace.Entity) then
        label("Kofferraum", "E zum Öffnen", ScrW() / 2, ScrH() * 0.55, blue)
    end
end)

local root, html, car, trunk, last, ready

local function close()
    if IsValid(root) then root:Remove() end
    root, html, car, trunk, last, ready = nil, nil, nil, nil, nil, nil
end

local function send(action, value)
    if action == "close" then return timer.Simple(0, close) end
    if action == "ready" then
        ready = true
        return
    end
    net.Start("stadtwerke_action")
    net.WriteString(tostring(action))
    net.WriteString(tostring(value or ""))
    net.SendToServer()
end

local function uses(id)
    local names = {}
    for _, kind in pairs(config.Types) do
        if kind.tool == id then names[#names + 1] = kind.name end
    end
    table.sort(names)
    return table.concat(names, ", ")
end

local function itemList()
    local list = {}
    for i, item in ipairs(config.Items) do
        local held = trunk.item == item.id and trunk.count or 0
        list[i] = {
            id = item.id,
            name = item.name,
            info = not item.carry and "Für " .. uses(item.id) or item.carry == 1 and "Einzeln tragbar" or "Bis zu " .. item.carry .. " auf einmal",
            stock = trunk.stock[item.id],
            max = item.stock,
            barrier = item.carry ~= nil,
            held = held,
            free = trunk.stock[item.id] > 0 and held < (item.carry or 1)
        }
    end
    return list
end

local function orderList()
    local ply, list = LocalPlayer(), {}
    for _, ent in ipairs(ents.FindByClass("stadtwerke_objekt")) do
        if ent:GetBroken() then
            local kind, worker = config.Types[ent:GetKind()], ent:GetWorker()
            list[#list + 1] = {
                id = ent:EntIndex(),
                name = kind.name,
                tool = Stadtwerke.Items[kind.tool].name,
                pay = DarkRP.formatMoney(kind.pay),
                distance = math.Round(ent:GetPos():Distance(ply:GetPos()) * METER),
                mine = worker == ply,
                worker = IsValid(worker) and worker ~= ply and worker:Nick() or nil
            }
        end
    end
    table.sort(list, function(a, b)
        if a.distance ~= b.distance then return a.distance < b.distance end
        return a.id < b.id
    end)
    return list
end

local function refresh()
    local json = util.TableToJSON({ items = trunk and itemList(), orders = orderList() })
    json = string.gsub(json, "\226\128[\168\169]", " ")
    -- Nur bei Änderung neu zeichnen, sonst verschluckt der Neuaufbau Klicks
    if json == last then return end
    last = json
    html:QueueJavascript("render(" .. json .. ");")
end

function Stadtwerke.Open(newCar, newTrunk)
    if not Stadtwerke.IsWorker(LocalPlayer()) then return end
    if IsValid(root) and newCar == car then
        trunk = newTrunk
        if ready then refresh() end
        return
    end
    close()
    car, trunk = newCar, newTrunk

    root = vgui.Create("EditablePanel")
    root:SetSize(ScrW(), ScrH())
    root:MakePopup()
    root.Paint = function(_, w, h)
        surface.SetDrawColor(0, 0, 0, 170)
        surface.DrawRect(0, 0, w, h)
    end
    root.OnMousePressed = close

    html = vgui.Create("DHTML", root)
    html:SetSize(math.min(ScrW() * 0.92, math.max(900, ScrH())), math.min(ScrH() * 0.92, math.max(750, ScrH() * 0.72)))
    html:Center()
    html:AddFunction("sw", "send", send)
    html.OnDocumentReady = function(self)
        self:AddFunction("sw", "send", send)
    end
    html:SetHTML(Stadtwerke.HTML)
    html:RequestFocus()

    local ply, nextRefresh = LocalPlayer(), 0
    root.Think = function()
        if gui.IsGameUIVisible() or not ply:Alive() or not Stadtwerke.IsWorker(ply) or (car and not Stadtwerke.Trunk(ply, car)) then
            return close()
        end
        if not ready or nextRefresh > RealTime() then return end
        nextRefresh = RealTime() + 0.5
        refresh()
    end
end

net.Receive("stadtwerke_trunk", function()
    local newCar = net.ReadEntity()
    Stadtwerke.Open(newCar, util.JSONToTable(net.ReadString()))
end)
