local AG = AssiGarage

local SIGN_RANGE = 700 * 700
local HINT_RANGE = 200

local key = CreateClientConVar("assigarage_key", "l", true, false)

function AG.Scale()
    return math.Clamp(ScrH() / 1080, 0.7, 2.5)
end

function AG.L(phrase, ...)
    return AG.Phrase(GetConVar("gmod_language"):GetString() == "de" and "de" or "en", phrase, ...)
end

local function font(name, size)
    surface.CreateFont(name, {
        font = system.IsWindows() and "Barlow Medium" or "Barlow-Medium.ttf",
        size = math.floor(size),
        weight = 500,
        extended = true
    })
end

local function fonts()
    font("AssiGarage_Text", 24 * AG.Scale())
    font("AssiGarage_Sign", 96)
    font("AssiGarage_Small", 48)
end
fonts()
hook.Add("OnScreenSizeChanged", "AssiGarage", fonts)

function AG.DrawSign(ent)
    if ent:GetPos():DistToSqr(EyePos()) > SIGN_RANGE then return end
    local angle = Angle(0, EyeAngles().y - 90, 90)
    cam.Start3D2D(ent:GetPos() + Vector(0, 0, 88), angle, 0.06)
        draw.SimpleTextOutlined(ent:GetNWString("AssiGarageName", ""), "AssiGarage_Sign", 0, 0, color_white, TEXT_ALIGN_CENTER, TEXT_ALIGN_BOTTOM, 3, color_black)
        draw.SimpleTextOutlined(AG.L("kind_" .. ent:GetNWString("AssiGarageKind", "both")), "AssiGarage_Small", 0, 4, Color(210, 210, 210), TEXT_ALIGN_CENTER, TEXT_ALIGN_TOP, 2, color_black)
    cam.End3D2D()
end

local function vehicle(ent)
    for _ = 1, 4 do
        if not IsValid(ent) then return end
        if ent:GetNWString("AssiGarageSid", "") ~= "" then return ent end
        ent = ent:GetParent()
    end
end

hook.Add("HUDPaint", "AssiGarage", function()
    local ply = LocalPlayer()
    if not IsValid(ply) or ply:InVehicle() or not ply:Alive() then return end

    local trace = ply:GetEyeTrace()
    if trace.StartPos:Distance(trace.HitPos) > HINT_RANGE then return end
    local ent = vehicle(trace.Entity)
    if not ent then return end

    local x, y, step = ScrW() / 2, ScrH() * 0.6, 28 * AG.Scale()
    draw.SimpleTextOutlined(AG.L("hud_owner", ent:GetNWString("AssiGarageOwner", "")), "AssiGarage_Text", x, y, color_white, TEXT_ALIGN_CENTER, TEXT_ALIGN_TOP, 1, color_black)
    local locked = ent:GetNWBool("AssiGarageLocked", false)
    local text = AG.L(locked and "hud_locked" or "hud_unlocked")
    if ent:GetNWString("AssiGarageSid", "") == ply:SteamID64() then
        text = AG.L(locked and "hud_unlock" or "hud_lock", string.upper(key:GetString()))
    end
    draw.SimpleTextOutlined(text, "AssiGarage_Text", x, y + step, Color(210, 210, 210), TEXT_ALIGN_CENTER, TEXT_ALIGN_TOP, 1, color_black)
end)

hook.Add("HUDDrawDoorData", "AssiGarage", function(ent)
    if vehicle(ent) then return true end
end)

hook.Add("PlayerButtonDown", "AssiGarage", function(ply, button)
    if ply == LocalPlayer() and IsFirstTimePredicted() and button == input.GetKeyCode(key:GetString()) then AG.Request("lock", "{}") end
end)

local places, held, heldUntil = {}, {}, 0

function AG.HoldSlots(list)
    held, heldUntil = list, CurTime() + 2
end

function AG.ShowSlots(list)
    places = list
end

function AG.SlotsShown()
    return #places > 0
end

hook.Add("PostDrawTranslucentRenderables", "AssiGarage", function(depth, sky)
    if depth or sky then return end
    for _, place in ipairs(heldUntil > CurTime() and held or places) do
        for index, slot in ipairs(place.slots) do
            local pos, angle = Vector(slot.x, slot.y, slot.z), Angle(0, slot.yaw, 0)
            render.DrawWireframeBox(pos, angle, Vector(-100, -45, 0), Vector(100, 45, 60), Color(218, 41, 28), true)
            render.DrawLine(pos + Vector(0, 0, 30), pos + Vector(0, 0, 30) + angle:Forward() * 140, color_white, true)
            cam.Start3D2D(pos + Vector(0, 0, 75), Angle(0, EyeAngles().y - 90, 90), 0.2)
                draw.SimpleTextOutlined(place.name .. " " .. index, "AssiGarage_Small", 0, 0, color_white, TEXT_ALIGN_CENTER, TEXT_ALIGN_BOTTOM, 2, color_black)
            cam.End3D2D()
        end
    end
end)
