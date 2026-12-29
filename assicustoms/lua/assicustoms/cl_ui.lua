local AC = AssiCustoms

local root, html
local mode, payload
local shade = Material("vgui/gradient-d")

function AC.L(key, ...)
    return AC.Phrase(GetConVar("gmod_language"):GetString() == "de" and "de" or "en", key, ...)
end

local function dictionary()
    local dict = table.Copy(AC.Lang.en)
    if GetConVar("gmod_language"):GetString() == "de" then table.Merge(dict, AC.Lang.de) end
    return dict
end

local function send(action, json)
    net.Start("AssiCustoms")
    net.WriteString(action)
    net.WriteString(json)
    net.SendToServer()
end

local function run(func, data)
    if not IsValid(html) then return end
    local json = util.TableToJSON(data)
    json = string.gsub(json, "\226\128[\168\169]", " ")
    html:QueueJavascript("AC." .. func .. "(" .. json .. ");")
end

local function close(silent)
    AC.StopPreview()
    if IsValid(root) then root:Remove() end
    root, html = nil, nil
    if mode and not silent then send("close", "{}") end
    mode, payload = nil, nil
end

local function currency()
    local config = DarkRP and GAMEMODE.Config or {}
    return { sign = config.currency or "$", left = config.currencyLeft ~= false, sep = config.currencyThousandSeparator or "," }
end

local ready
local bridge = {
    ready = function()
        if ready then return end
        ready = true
        run("init", { lang = dictionary(), money = currency(), perf = AC.Perf, scale = AC.Scale(), mode = mode, data = payload })
    end,
    preview = function(data)
        if isstring(data.key) and isnumber(data.value) then AC.SetPreview(data.key, data.value) end
    end,
    close = function()
        close()
    end
}

local function onMessage(action, json)
    local handler = bridge[action]
    if not handler then return send(action, json) end
    timer.Simple(0, function() handler(util.JSONToTable(json) or {}) end)
end

local function buildCatalog(data)
    local scale = AC.Scale()
    local panel = math.Clamp(ScrW() * 0.28, 420, 900)
    local left, room = 64 * scale, ScrW() - panel - 128 * scale
    local by = AC.L("ui_catalog") .. " " .. AC.L("ui_by") .. " " .. data.tuner

    AC.Font("AssiCustoms_Title", 104)
    local width, height = surface.GetTextSize(data.name)
    if width > room then
        AC.Font("AssiCustoms_Title", 104 * room / width)
        width, height = surface.GetTextSize(data.name)
    end

    root.Paint = function(_, w, h)
        surface.SetMaterial(shade)
        surface.SetDrawColor(0, 0, 0, 230)
        surface.DrawTexturedRect(0, h * 0.6, w, h * 0.4)
        local y = h - 56 * scale
        draw.SimpleText(AC.L("ui_drag"), "AssiCustoms_Text", left, y, Color(200, 200, 200), TEXT_ALIGN_LEFT, TEXT_ALIGN_BOTTOM)
        y = y - 40 * scale
        draw.SimpleText(data.name, "AssiCustoms_Title", left, y, color_white, TEXT_ALIGN_LEFT, TEXT_ALIGN_BOTTOM)
        draw.SimpleText(by, "AssiCustoms_Text", left, y - height, Color(200, 200, 200), TEXT_ALIGN_LEFT, TEXT_ALIGN_BOTTOM)
    end
    root:SetCursor("sizeall")
    root.OnMousePressed = function(self)
        self.dragX, self.dragY = self:CursorPos()
        self:MouseCapture(true)
    end
    root.OnMouseReleased = function(self)
        self.dragX = nil
        self:MouseCapture(false)
    end
    root.OnCursorMoved = function(self, x, y)
        if not self.dragX then return end
        AC.TurnCamera(x - self.dragX, y - self.dragY)
        self.dragX, self.dragY = x, y
    end
    root.OnMouseWheeled = function(_, delta)
        AC.ZoomCamera(delta)
    end
    html:Dock(RIGHT)
    html:SetWide(panel)
end

local function buildMenu()
    root.Paint = function(_, w, h)
        surface.SetDrawColor(0, 0, 0, 190)
        surface.DrawRect(0, 0, w, h)
    end
    html:SetSize(math.min(ScrW() * 0.92, ScrH() * 1.35), ScrH() * 0.8)
    html:Center()
end

local function open(newMode, data)
    close(true)
    mode, payload, ready = newMode, data, false

    root = vgui.Create("EditablePanel")
    root:SetSize(ScrW(), ScrH())
    root:MakePopup()

    html = vgui.Create("DHTML", root)
    if mode == "catalog" then buildCatalog(data) else buildMenu() end
    html:AddFunction("assi", "send", onMessage)
    html.OnDocumentReady = function(self)
        self:AddFunction("assi", "send", onMessage)
    end
    html:SetHTML(AC.HTML)
    html:RequestFocus()
end

local function translate(name)
    if isstring(name) and string.sub(name, 1, 1) == "#" then return language.GetPhrase(string.sub(name, 2)) end
    return name
end

local function visible(options, index)
    local ent = Entity(index)
    local base = AC.Base(ent)
    if not base then return options end

    local hidden, list = base.Hidden(ent), {}
    for _, option in ipairs(options) do
        if not hidden[AC.BodygroupId(option.key) or -1] then list[#list + 1] = option end
    end
    return list
end

local function prepareOrder(order)
    order.name = translate(order.name)
    if order.extras then order.extras = visible(order.extras, order.ent) end
end

local receivers = {}

function receivers.catalog(data)
    local ent = Entity(data.ent)
    if not IsValid(ent) then return send("close", "{}") end
    data.name = translate(data.name)
    data.options = visible(data.options, data.ent)
    open("catalog", data)
    AC.StartPreview(ent)
end

function receivers.state(data)
    if not data.tab and mode ~= "menu" then return end

    for _, customer in ipairs(data.customers or {}) do customer.name = translate(customer.name) end
    for _, order in ipairs(data.orders or {}) do prepareOrder(order) end
    if data.own then prepareOrder(data.own) end

    if mode ~= "menu" then
        open("menu", data)
    elseif ready then
        run("state", data)
    else
        data.tab = data.tab or payload.tab
        payload = data
    end
end

function receivers.close()
    if mode == "catalog" then close() end
end

function receivers.progress(data)
    AC.SetProgress(data)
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
    notification.AddLegacy(AC.L(data.key, unpack(args)), data.kind == 1 and NOTIFY_ERROR or NOTIFY_GENERIC, 6)
    surface.PlaySound(data.kind == 1 and "buttons/button10.wav" or "buttons/button15.wav")
end

net.Receive("AssiCustoms", function()
    local kind = net.ReadString()
    local size = net.ReadUInt(16)
    local json = util.Decompress(net.ReadData(size))
    local data = json and util.JSONToTable(json)
    if data and receivers[kind] then receivers[kind](data) end
end)

concommand.Add("assicustoms", function()
    send("open", "{}")
end)
