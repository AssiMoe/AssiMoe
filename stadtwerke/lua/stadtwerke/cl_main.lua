local config = Stadtwerke.Config
local METER = 0.01905
local GRIP = Vector(3, -1.5, -2)
local TOOL_LENGTH = 14

local orange, ink, muted = Color(242, 106, 15), Color(23, 25, 26, 240), Color(200, 204, 206)

local font = system.IsWindows() and "Bahnschrift" or "Roboto"
surface.CreateFont("Stadtwerke_Text", { font = font, size = math.max(18, ScreenScale(7)), weight = 700, extended = true })
surface.CreateFont("Stadtwerke_Small", { font = font, size = math.max(14, ScreenScale(5)), extended = true })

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

local function drawModel(ent, pos, ang, scale)
    local mins, maxs = ent:GetModelBounds()
    local center = (mins + maxs) * 0.5 * scale
    center:Rotate(ang)
    ent:SetModelScale(scale)
    ent:SetPos(pos - center)
    ent:SetAngles(ang)
    ent:SetupBones()
    ent:DrawModel()
end

local function handMatrix(holder, side)
    local bone = holder:LookupBone("ValveBiped.Bip01_" .. side .. "_Hand")
    return bone and holder:GetBoneMatrix(bone)
end

function Stadtwerke.DrawInHand(id, holder, yaw)
    local hand = handMatrix(holder, "R")
    if not hand then return end
    local ent = model(id)
    local mins, maxs = ent:GetModelBounds()
    local length, grip = Stadtwerke.Grip(maxs - mins)
    grip.y = yaw
    local pos, ang = LocalToWorld(GRIP, grip, hand:GetTranslation(), hand:GetAngles())
    drawModel(ent, pos, ang, TOOL_LENGTH / length)
end

local function drawStack(id, count, pos, ang, length)
    local ent = model(id)
    local mins, maxs = ent:GetModelBounds()
    local size = maxs - mins
    local scale = math.min(1, length / Stadtwerke.Grip(size))
    if size.x > size.y then ang:RotateAroundAxis(ang:Up(), 90) end
    for i = 0, count - 1 do
        drawModel(ent, pos + ang:Up() * size.z * scale * 0.15 * i, ang, scale)
    end
end

function Stadtwerke.DrawCarriedView(id, count)
    local ang = EyeAngles()
    drawStack(id, count, EyePos() + ang:Forward() * 30 + ang:Right() * 5 - ang:Up() * 13, ang, 16)
end

function Stadtwerke.DrawCarried(id, count, ply)
    local right, left = handMatrix(ply, "R"), handMatrix(ply, "L")
    if not right or not left then return end
    local ang = Angle(0, ply:EyeAngles().y, 0)
    drawStack(id, count, (right:GetTranslation() + left:GetTranslation()) * 0.5 + ang:Forward() * 4, ang, 40)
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

local function label(text, sub, x, y, hot)
    surface.SetFont("Stadtwerke_Text")
    local width, height = surface.GetTextSize(text)
    surface.SetFont("Stadtwerke_Small")
    local subWidth, subHeight = surface.GetTextSize(sub)
    local w, h = math.max(width, subWidth) + 24, height + subHeight + 14
    x = x - w / 2
    surface.SetDrawColor(hot and orange or ink)
    surface.DrawRect(x, y, w, h)
    draw.SimpleText(text, "Stadtwerke_Text", x + 12, y + 6, hot and ink or color_white)
    draw.SimpleText(sub, "Stadtwerke_Small", x + 12, y + 7 + height, hot and ink or muted)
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
        surface.DrawRect(x - w / 2, y, w, 12)
        surface.SetDrawColor(orange)
        surface.DrawRect(x - w / 2, y, w * progress, 12)
    elseif target then
        local tool = config.Types[target:GetKind()].tool
        local ready = tool == weapon:GetItem()
        label(ready and "Linke Maustaste halten" or "Falsches Werkzeug", ready and "Reparieren" or "Du brauchst: " .. Stadtwerke.Items[tool].name, x, y, ready)
    end

    local name = item and item.name or "Leere Hände"
    if item and item.carry then name = weapon:GetCount() .. " × " .. name end
    label(name, item and item.carry and "Linksklick stellt auf, E sammelt ein" or item and "Rechtsklick: Aufträge" or "Werkzeug liegt im Kofferraum",
        x, ScrH() * 0.9)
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
                label(config.Types[ent:GetKind()].name, mine and distance .. ", dein Auftrag" or distance, pos.x, pos.y, mine)
            end
        end
    end

    local trace = ply:GetEyeTrace()
    if trace.HitPos:DistToSqr(EyePos()) < 130 * 130 and Stadtwerke.Trunk(ply, trace.Entity) then
        label("Kofferraum", "E zum Öffnen", ScrW() / 2, ScrH() * 0.55, true)
    end
end)

local root, html, car, trunk, last, ready

local function close()
    if IsValid(root) then root:Remove() end
    root, html, car, trunk, last, ready = nil, nil, nil, nil, nil, nil
end

local function run(func, value)
    local json = string.gsub(util.TableToJSON(value), "\226\128[\168\169]", " ")
    html:QueueJavascript(func .. "(" .. json .. ");")
end

local function manage(action, index, value)
    net.Start("stadtwerke_admin")
    net.WriteString(tostring(action))
    net.WriteUInt(tonumber(index) or 0, 13)
    net.WriteString(tostring(value))
    net.SendToServer()
end

local function uses(id)
    local names = {}
    for _, kind in SortedPairs(config.Types) do
        if kind.tool == id then names[#names + 1] = kind.name end
    end
    return table.concat(names, ", ")
end

local function itemList()
    local list = {}
    for i, item in ipairs(config.Items) do
        local held = trunk.item == item.id and trunk.count or 0
        list[i] = {
            id = item.id,
            name = item.name,
            info = "Für " .. uses(item.id),
            stock = trunk.stock[item.id],
            max = item.stock,
            barrier = item.carry ~= nil,
            held = held,
            free = trunk.stock[item.id] > 0 and held < (item.carry or 1)
        }
    end
    return list
end

local function objectList()
    local ply, list = LocalPlayer(), {}
    for _, ent in ipairs(ents.FindByClass("stadtwerke_objekt")) do
        local kind, worker = config.Types[ent:GetKind()], ent:GetWorker()
        list[#list + 1] = {
            id = ent:EntIndex(),
            number = ent:GetNumber(),
            kind = ent:GetKind(),
            name = kind.name,
            broken = ent:GetBroken(),
            tool = Stadtwerke.Items[kind.tool].name,
            time = kind.time,
            pay = DarkRP.formatMoney(kind.pay),
            distance = math.Round(ent:GetPos():Distance(ply:GetPos()) * METER),
            mine = worker == ply,
            worker = IsValid(worker) and worker:Nick() or nil
        }
    end
    table.sort(list, function(a, b) return a.number < b.number end)
    return list
end

local function orderList(objects)
    local list = {}
    for _, object in ipairs(objects) do
        if object.broken then list[#list + 1] = object end
    end
    table.sort(list, function(a, b)
        if a.mine ~= b.mine then return a.mine end
        if a.distance ~= b.distance then return a.distance < b.distance end
        return a.number < b.number
    end)
    return list
end

local function adminData(objects)
    local ply, lists = LocalPlayer(), Stadtwerke.Lists
    local data = { objects = objects, kinds = {}, settings = {}, props = config.Props, cars = {}, jobs = {} }
    for id, kind in SortedPairs(config.Types) do
        data.kinds[#data.kinds + 1] = { id = id, name = kind.name }
    end
    for i, entry in ipairs(Stadtwerke.Settings) do
        data.settings[i] = { id = entry.id, name = entry.name, min = entry.min, max = entry.max, normal = entry.default, value = entry.target[entry.field] }
    end
    for model, name in SortedPairs(lists.cars) do
        data.cars[#data.cars + 1] = { model = model, name = name }
    end
    for index, job in SortedPairs(RPExtraTeams) do
        data.jobs[#data.jobs + 1] = {
            command = job.command,
            name = job.name,
            color = string.format("rgb(%d,%d,%d)", job.color.r, job.color.g, job.color.b),
            players = team.NumPlayers(index),
            on = lists.jobs[job.command] == true
        }
    end

    local aimed = ply:GetEyeTrace().Entity
    -- Dünne Props trifft der Blick nicht, dann gilt das zuletzt aufgestellte
    local prop = IsValid(aimed) and Stadtwerke.Convertible[aimed:GetClass()] and aimed or ply:GetNWEntity("StadtwerkeProp")
    if IsValid(prop) then data.prop = { id = prop:EntIndex(), model = prop:GetModel() } end
    local car = Stadtwerke.Vehicle(ply:InVehicle() and ply:GetVehicle() or aimed)
    if car then
        local model = string.lower(car:GetModel())
        data.car = { id = car:EntIndex(), model = model, known = lists.cars[model] ~= nil }
    end
    return data
end

local function refresh()
    local ply, objects = LocalPlayer(), objectList()
    local data = {
        items = trunk and itemList(),
        orders = Stadtwerke.IsWorker(ply) and orderList(objects) or nil,
        admin = ply:IsSuperAdmin() and adminData(objects) or nil
    }
    -- Nur bei Änderung neu zeichnen, sonst verschluckt der Neuaufbau Klicks
    local json = util.TableToJSON(data)
    if json == last then return end
    last = json
    run("render", data)
end

function Stadtwerke.Open(view, newCar, newTrunk)
    local ply = LocalPlayer()
    if not Stadtwerke.IsWorker(ply) and not ply:IsSuperAdmin() then return end
    if IsValid(root) and newCar and newCar == car then
        trunk = newTrunk
        if ready then refresh() end
        return
    end
    close()
    car, trunk = newCar, newTrunk

    local function send(action, value)
        if action == "close" then return timer.Simple(0, close) end
        if action == "ready" then
            html:QueueJavascript("show('" .. view .. "');")
            ready = true
            return
        end
        net.Start("stadtwerke_action")
        net.WriteString(tostring(action))
        net.WriteString(tostring(value or ""))
        net.SendToServer()
    end

    root = vgui.Create("EditablePanel")
    root:SetSize(ScrW(), ScrH())
    root:MakePopup()
    root.Paint = function(_, w, h)
        surface.SetDrawColor(0, 0, 0, 170)
        surface.DrawRect(0, 0, w, h)
    end
    root.OnMousePressed = close

    html = vgui.Create("DHTML", root)
    html:SetSize(math.min(ScrW() * 0.92, math.max(1080, ScrH() * 1.05)), math.min(ScrH() * 0.92, math.max(680, ScrH() * 0.72)))
    html:Center()
    html:AddFunction("sw", "send", send)
    html:AddFunction("sw", "manage", manage)
    html.OnDocumentReady = function(self)
        self:AddFunction("sw", "send", send)
        self:AddFunction("sw", "manage", manage)
    end
    html:SetHTML(Stadtwerke.HTML)
    html:RequestFocus()

    local nextRefresh = 0
    root.Think = function()
        local allowed = Stadtwerke.IsWorker(ply) or ply:IsSuperAdmin()
        if gui.IsGameUIVisible() or not ply:Alive() or not allowed or (car and not Stadtwerke.Trunk(ply, car)) then
            return close()
        end
        if not ready or nextRefresh > RealTime() then return end
        nextRefresh = RealTime() + 0.5
        refresh()
    end
end

net.Receive("stadtwerke_trunk", function()
    local newCar = net.ReadEntity()
    Stadtwerke.Open("items", newCar, util.JSONToTable(net.ReadString()))
end)

net.Receive("stadtwerke_admin", function()
    local text = net.ReadString()
    if ready then run("note", { text = text }) else chat.AddText(orange, "[Stadtwerke] ", color_white, text) end
end)

net.Receive("stadtwerke_config", function()
    local data = util.JSONToTable(net.ReadString())
    if not data then return end
    Stadtwerke.Apply(data.values)
    Stadtwerke.Lists = data.lists
end)

hook.Add("InitPostEntity", "Stadtwerke", function()
    net.Start("stadtwerke_config")
    net.SendToServer()
end)

concommand.Add("stadtwerke_admin", function()
    if LocalPlayer():IsSuperAdmin() then Stadtwerke.Open("admin") end
end)
