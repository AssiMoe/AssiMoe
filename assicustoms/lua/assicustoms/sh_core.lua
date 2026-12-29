local AC = AssiCustoms

AC.Lang = AC.Lang or {}
AC.Bases = AC.Bases or {}
AC.Garages = AC.Garages or {}

AC.Perf = {
    engine = { 1.10, 1.20, 1.30 },
    brakes = { 1.15, 1.30, 1.45 },
    turbo = { 1.15 },
    tank = { 1.25, 1.50 },
    armor = { 1.25, 1.50 }
}

local function register(list, item)
    for i = #list, 1, -1 do
        if list[i].id == item.id then table.remove(list, i) end
    end
    list[#list + 1] = item
    table.sort(list, function(a, b) return a.priority > b.priority end)
end

function AC.RegisterBase(base)
    register(AC.Bases, base)
end

function AC.RegisterGarage(garage)
    register(AC.Garages, garage)
end

function AC.Base(ent)
    if not IsValid(ent) then return end
    for _, base in ipairs(AC.Bases) do
        if base.Detect(ent) then return base end
    end
end

function AC.Mult(key, level)
    return AC.Perf[key][level or 0] or 1
end

function AC.ToInt(color)
    return color.r * 65536 + color.g * 256 + color.b
end

function AC.ToColor(value, alpha)
    return Color(math.floor(value / 65536) % 256, math.floor(value / 256) % 256, value % 256, alpha or 255)
end

function AC.BodygroupId(key)
    return tonumber(string.match(key, "^bg(%d+)$"))
end

function AC.ApplyVisual(ent, key, value)
    local bodygroup = AC.BodygroupId(key)
    if key == "color" then
        ent:SetColor(AC.ToColor(value, ent:GetColor().a))
    elseif key == "skin" then
        ent:SetSkin(value)
    elseif bodygroup then
        ent:SetBodygroup(bodygroup, value)
    end
end

function AC.Phrase(lang, key, ...)
    local dict = AC.Lang[lang] or AC.Lang.en
    local text = dict[key] or AC.Lang.en[key] or key
    if select("#", ...) > 0 then return string.format(text, ...) end
    return text
end
