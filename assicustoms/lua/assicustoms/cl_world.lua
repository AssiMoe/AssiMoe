local AC = AssiCustoms

local NEON_RANGE = 3000 * 3000
local LIGHT_OFFSET = 8192

local lit = {}
local preview
local camera
local progress

function AC.Scale()
    return math.Clamp(ScrH() / 1080, 0.7, 2.5)
end

function AC.Font(name, size)
    surface.CreateFont(name, {
        font = system.IsWindows() and "Barlow Medium" or "Barlow-Medium.ttf",
        size = math.floor(math.Clamp(size * AC.Scale(), 4, 255)),
        weight = 500,
        extended = true
    })
    surface.SetFont(name)
end

AC.Font("AssiCustoms_Text", 24)
hook.Add("OnScreenSizeChanged", "AssiCustoms_Font", function() AC.Font("AssiCustoms_Text", 24) end)

timer.Create("AssiCustoms_NeonScan", 1, 0, function()
    lit = {}
    for _, ent in ipairs(ents.GetAll()) do
        if ent:GetNWInt("AssiNeon", -1) >= 0 then lit[ent] = true end
    end
end)

local function drawNeon(ent, eye)
    if not IsValid(ent) or ent:IsDormant() or ent:GetPos():DistToSqr(eye) > NEON_RANGE then return end

    local value = ent:GetNWInt("AssiNeon", -1)
    if preview and preview.ent == ent and preview.neon then value = preview.neon end
    if value < 0 then return end

    local light = DynamicLight(LIGHT_OFFSET + ent:EntIndex())
    if not light then return end

    local color = AC.ToColor(value)
    local mins, maxs = ent:OBBMins(), ent:OBBMaxs()
    light.pos = ent:LocalToWorld(Vector((mins.x + maxs.x) / 2, (mins.y + maxs.y) / 2, mins.z + 6))
    light.r = color.r
    light.g = color.g
    light.b = color.b
    light.brightness = 4
    light.size = math.max(maxs.x - mins.x, maxs.y - mins.y) * 1.1
    light.decay = 1000
    light.dietime = CurTime() + 0.2
end

hook.Add("Think", "AssiCustoms_Neon", function()
    local eye = EyePos()
    for ent in pairs(lit) do drawNeon(ent, eye) end
    if preview and preview.neon and not lit[preview.ent] then drawNeon(preview.ent, eye) end
end)

function AC.StartPreview(ent)
    AC.StopPreview()
    if not IsValid(ent) then return end

    preview = { ent = ent, color = ent:GetColor(), skin = ent:GetSkin(), groups = {} }
    for _, group in ipairs(ent:GetBodyGroups()) do
        preview.groups[group.id] = ent:GetBodygroup(group.id)
    end

    local size = ent:OBBMaxs() - ent:OBBMins()
    camera = { yaw = ent:GetAngles().y + 140, pitch = 14, distance = math.Clamp(size:Length() * 1.3, 150, 900) }
end

function AC.SetPreview(key, value)
    if not preview or not IsValid(preview.ent) then return end
    if key == "neon" then
        preview.neon = value
    else
        AC.ApplyVisual(preview.ent, key, value)
    end
end

function AC.StopPreview()
    if preview and IsValid(preview.ent) then
        preview.ent:SetColor(preview.color)
        preview.ent:SetSkin(preview.skin)
        for id, value in pairs(preview.groups) do preview.ent:SetBodygroup(id, value) end
    end
    preview = nil
    camera = nil
end

function AC.TurnCamera(x, y)
    if not camera then return end
    camera.yaw = camera.yaw - x * 0.3
    camera.pitch = math.Clamp(camera.pitch + y * 0.3, -5, 80)
end

function AC.ZoomCamera(delta)
    if camera then camera.distance = math.Clamp(camera.distance - delta * 25, 100, 1200) end
end

hook.Add("CalcView", "AssiCustoms_Preview", function(ply, _, _, fov)
    if not camera or not IsValid(preview.ent) then return end

    local ent = preview.ent
    local center = ent:LocalToWorld(ent:OBBCenter())
    local angles = Angle(camera.pitch, camera.yaw, 0)
    local target = center - angles:Forward() * camera.distance + angles:Right() * camera.distance * 0.25
    local trace = util.TraceLine({ start = center, endpos = target, mask = MASK_SOLID_BRUSHONLY })

    return { origin = trace.HitPos + trace.HitNormal * 4, angles = angles, fov = fov, drawviewer = true }
end)

function AC.SetProgress(data)
    progress = data.seconds and { label = data.name or AC.L("opt_" .. data.key), start = CurTime(), seconds = data.seconds } or nil
end

hook.Add("HUDPaint", "AssiCustoms_Progress", function()
    if not progress then return end

    local fraction = math.Clamp((CurTime() - progress.start) / progress.seconds, 0, 1)
    if fraction >= 1 and CurTime() - progress.start > progress.seconds + 2 then
        progress = nil
        return
    end

    local scale = AC.Scale()
    local w, h, pad = 520 * scale, 72 * scale, 24 * scale
    local x, y = (ScrW() - w) / 2, ScrH() * 0.93 - h
    surface.SetDrawColor(24, 24, 24, 240)
    surface.DrawRect(x, y, w, h)
    surface.SetDrawColor(74, 74, 74)
    surface.DrawRect(x, y + h - 5 * scale, w, 5 * scale)
    surface.SetDrawColor(218, 41, 28)
    surface.DrawRect(x, y + h - 5 * scale, w * fraction, 5 * scale)
    draw.SimpleText(progress.label, "AssiCustoms_Text", x + pad, y + h / 2 - 2, color_white, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
    draw.SimpleText(math.floor(fraction * 100) .. " %", "AssiCustoms_Text", x + w - pad, y + h / 2 - 2, color_white, TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)
end)

net.Receive("AssiCustoms_Anim", function()
    local ply, pos = net.ReadEntity(), net.ReadVector()
    if IsValid(ply) and ply:IsPlayer() then
        ply:AnimRestartGesture(GESTURE_SLOT_CUSTOM, ACT_GMOD_GESTURE_ITEM_PLACE, true)
    end
    local effect = EffectData()
    effect:SetOrigin(pos)
    util.Effect("ManhackSparks", effect)
end)
