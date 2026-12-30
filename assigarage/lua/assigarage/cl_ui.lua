local AG = AssiGarage

local STAGE_LEFT, STAGE_TOP, STAGE_HEIGHT = 0.4, 72, 0.42

local root, html, stage
local ready, state, catalog
local buffers = {}

local function dictionary()
    local dict = table.Copy(AG.Lang.en)
    if GetConVar("gmod_language"):GetString() == "de" then table.Merge(dict, AG.Lang.de) end
    return dict
end

function AG.Request(action, json)
    net.Start("AssiGarage")
    net.WriteString(action)
    net.WriteString(json)
    net.SendToServer()
end

local function run(func, data)
    if not IsValid(html) then return end
    local json = string.gsub(util.TableToJSON(data), "\226\128[\168\169]", " ")
    html:QueueJavascript("AG." .. func .. "(" .. json .. ");")
end

local function translate(name)
    if isstring(name) and string.sub(name, 1, 1) == "#" then return language.GetPhrase(string.sub(name, 2)) end
    return name
end

local function close()
    if IsValid(root) then
        root:Remove()
        AG.Request("close", "{}")
    end
    root, html, stage, ready, state = nil, nil, nil, nil, nil
end

local function currency()
    local config = DarkRP and GAMEMODE.Config or {}
    return { free = DarkRP == nil, sign = config.currency or "$", left = config.currencyLeft ~= false, sep = config.currencyThousandSeparator or "," }
end

local function frame(ent)
    local mins, maxs = ent:GetRenderBounds()
    local center, size = (mins + maxs) / 2, math.max((maxs - mins):Length(), 20)
    stage:SetFOV(30)
    stage:SetLookAt(center)
    stage:SetCamPos(center + Vector(1, 0, 0.28):GetNormalized() * size * 1.75)
    stage.FarZ = math.max(4096, size * 4)
    stage.spin = stage.spin or 55
    ent:SetPos(vector_origin)
end

local function buildStage()
    stage = vgui.Create("DModelPanel", root)
    local x, y = html:GetPos()
    local w, h = html:GetSize()
    local top = STAGE_TOP * AG.Scale()
    stage:SetPos(x + w * STAGE_LEFT, y + top)
    stage:SetSize(w * (1 - STAGE_LEFT), (h - top) * STAGE_HEIGHT)
    stage:SetCursor("sizewe")
    stage.LayoutEntity = function(self, ent)
        if self.dragX then
            local mouse = gui.MouseX()
            self.spin = self.spin + (mouse - self.dragX) * 0.4
            self.dragX = mouse
        else
            self.spin = self.spin + FrameTime() * 12
        end
        ent:SetAngles(Angle(0, self.spin, 0))
    end
    stage.OnMousePressed = function(self)
        self.dragX = gui.MouseX()
        self:MouseCapture(true)
    end
    stage.OnMouseReleased = function(self)
        self.dragX = nil
        self:MouseCapture(false)
    end
    stage:Hide()
end

local bridge = {
    ready = function()
        if ready then return end
        ready = true
        run("init", { lang = dictionary(), money = currency(), scale = AG.Scale(), slots = AG.SlotsShown(), catalog = catalog or {}, state = state or {} })
    end,
    close = close,
    preview = function(data)
        if not IsValid(stage) then return end
        if not isstring(data.model) or data.model == "" or not util.IsValidModel(data.model) then return stage:Hide() end
        if stage:GetModel() ~= data.model then stage:SetModel(data.model) end
        local ent = stage:GetEntity()
        if not IsValid(ent) then return stage:Hide() end
        frame(ent)
        ent:SetSkin(math.max(0, tonumber(data.skin) or 0))
        stage:SetColor(AG.ToColor(isnumber(data.color) and data.color >= 0 and data.color or 0xFFFFFF))
        stage:Show()
    end,
    sources = function()
        local list = AG.Sources()
        for _, item in ipairs(list) do
            item.name, item.group, item.cat, item.kind, item.class = translate(item.name), translate(item.cat), nil, nil, nil
        end
        run("sources", list)
    end,
    slots = function(data)
        AG.ShowSlots(data.on == true and state and state.places or {})
    end
}

local function onMessage(action, json)
    local handler = bridge[action]
    if not handler then return AG.Request(action, json) end
    timer.Simple(0, function() handler(util.JSONToTable(json) or {}) end)
end

local function open()
    root = vgui.Create("EditablePanel")
    root:SetSize(ScrW(), ScrH())
    root:MakePopup()
    root.Paint = function(_, w, h)
        surface.SetDrawColor(0, 0, 0, 190)
        surface.DrawRect(0, 0, w, h)
    end

    html = vgui.Create("DHTML", root)
    html:SetSize(math.min(ScrW() * 0.92, ScrH() * 1.4), ScrH() * 0.84)
    html:Center()
    html:AddFunction("assi", "send", onMessage)
    html.OnDocumentReady = function(self)
        self:AddFunction("assi", "send", onMessage)
    end
    buildStage()
    html:SetHTML(AG.HTML)
    html:RequestFocus()
end

local receivers = {}

function receivers.catalog(data)
    catalog = data
    for _, entry in ipairs(catalog) do entry.name, entry.group = translate(entry.name), translate(entry.cat) end
    if ready then run("catalog", catalog) end
end

function receivers.state(data)
    if not data.tab and not IsValid(root) then return end
    for _, row in ipairs(data.owned or {}) do row.orig = translate(row.orig) end
    for _, row in ipairs(data.look and data.look.vehicles or {}) do row.orig = translate(row.orig) end
    if AG.SlotsShown() and data.places then AG.ShowSlots(data.places) end

    local tab = data.tab or (not ready and state and state.tab) or nil
    state = data
    state.tab = tab
    if not IsValid(root) then
        ready = false
        open()
    elseif ready then
        run("state", state)
    end
end

function receivers.places(data)
    AG.HoldSlots(data)
end

function receivers.msg(data)
    local money = currency()
    local args = {}
    for i, value in ipairs(data.args or {}) do
        if istable(value) then
            local text = string.Comma(value.m, money.sep)
            args[i] = money.left and money.sign .. text or text .. money.sign
        else
            args[i] = translate(tostring(value))
        end
    end
    notification.AddLegacy(AG.L(data.key, unpack(args)), data.kind == 1 and NOTIFY_ERROR or NOTIFY_GENERIC, 6)
    surface.PlaySound(data.kind == 1 and "buttons/button10.wav" or "buttons/button15.wav")
end

net.Receive("AssiGarage", function()
    local kind, last = net.ReadString(), net.ReadBool()
    local size = net.ReadUInt(16)
    buffers[kind] = (buffers[kind] or "") .. net.ReadData(size)
    if not last then return end
    local json = util.Decompress(buffers[kind])
    buffers[kind] = nil
    local data = json and util.JSONToTable(json)
    if data and receivers[kind] then receivers[kind](data) end
end)

concommand.Add("assigarage", function()
    AG.Request("open", "{}")
end)
