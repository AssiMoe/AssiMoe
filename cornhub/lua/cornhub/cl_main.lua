include("cornhub/ui/css.lua")
include("cornhub/ui/js.lua")
include("cornhub/ui/html.lua")

local introVar = CreateClientConVar("cornhub_intro", "1", true, false)
local languageVar = CreateClientConVar("cornhub_lang", "auto", true, false)
local aliases = { nb = "no", nn = "no" }
local frame, html, ready

local function call(name, ...)
    if IsValid(html) and ready then
        html:RunJavascript("CH." .. name .. "(" .. table.concat({ ... }, ",") .. ")")
    end
end

local function language()
    local code = languageVar:GetString()
    if code == "auto" then
        code = string.lower(GetConVar("gmod_language"):GetString()):match("^%a+") or "en"
        code = aliases[code] or code
    end
    return CornHub.Lang[code] and code or "en"
end

local function setup()
    local code = language()
    local languages = {}
    for key, strings in SortedPairs(CornHub.Lang) do
        languages[#languages + 1] = { code = key, name = strings.name }
    end
    call("setup", util.TableToJSON({
        lang = code,
        choice = languageVar:GetString(),
        langs = languages,
        text = table.Merge(table.Copy(CornHub.Lang.en), CornHub.Lang[code]),
        cats = CornHub.Config.Categories,
        player = CornHub.Config.PlayerURL,
        intro = introVar:GetBool()
    }))
end

local function start()
    setup()
    call("open")
    net.Start("cornhub_state")
    net.SendToServer()
end

local function close()
    call("close")
    if IsValid(frame) then frame:SetVisible(false) end
end

local function sendAction(action, id, value)
    net.Start("cornhub_action")
    net.WriteUInt(action, 2)
    net.WriteString(tostring(id))
    net.WriteInt(math.Clamp(math.floor(tonumber(value) or 0), -1, 1), 3)
    net.SendToServer()
end

local function build()
    ready = false
    frame = vgui.Create("EditablePanel")
    frame.Paint = function(_, width, height)
        surface.SetDrawColor(0, 0, 0)
        surface.DrawRect(0, 0, width, height)
    end

    html = vgui.Create("DHTML", frame)
    html:Dock(FILL)
    html.OnDocumentReady = function()
        if ready then return end
        ready = true
        start()
    end

    html:AddFunction("cornhub", "close", close)
    html:AddFunction("cornhub", "pop", function()
        surface.PlaySound("cornhub/pop.wav")
    end)
    html:AddFunction("cornhub", "view", function(id)
        sendAction(1, id, 0)
    end)
    html:AddFunction("cornhub", "vote", function(id, value)
        sendAction(2, id, value)
    end)
    html:AddFunction("cornhub", "fav", function(id, value)
        sendAction(3, id, value)
    end)
    html:AddFunction("cornhub", "admin", function(action, link, title, cat, duration)
        net.Start("cornhub_admin")
        net.WriteUInt(math.Clamp(math.floor(tonumber(action) or 0), 0, 3), 2)
        net.WriteString(string.sub(tostring(link), 1, 300))
        net.WriteString(string.sub(tostring(title), 1, 500))
        net.WriteString(string.sub(tostring(cat), 1, 50))
        net.WriteUInt(math.Clamp(math.floor(tonumber(duration) or 0), 0, 100000), 17)
        net.SendToServer()
    end)
    html:AddFunction("cornhub", "lang", function(code)
        if code == "auto" or CornHub.Lang[code] then
            languageVar:SetString(code)
            setup()
        end
    end)
    html:AddFunction("cornhub", "intro", function(enabled)
        introVar:SetBool(tobool(enabled))
    end)

    html:SetHTML(CornHub.HTML)
end

function CornHub.Open()
    if IsValid(frame) and frame:IsVisible() then return end

    local reuse = IsValid(frame)
    if not reuse then build() end

    frame:SetSize(ScrW(), ScrH())
    frame:SetPos(0, 0)
    frame:SetVisible(true)
    frame:MakePopup()
    html:RequestFocus()

    if reuse and ready then start() end
end

net.Receive("cornhub_open", CornHub.Open)

net.Receive("cornhub_state", function()
    local first, last, admin = net.ReadBool(), net.ReadBool(), net.ReadBool()
    call("state", net.ReadString(), tostring(first), tostring(last), tostring(admin))
end)

net.Receive("cornhub_update", function()
    call("update", net.ReadString())
end)

net.Receive("cornhub_notice", function()
    call("notice", '"' .. string.JavascriptSafe(net.ReadString()) .. '"')
end)

concommand.Add("cornhub", CornHub.Open)

hook.Add("OnPauseMenuShow", "CornHub", function()
    if IsValid(frame) and frame:IsVisible() then
        close()
        return false
    end
end)
