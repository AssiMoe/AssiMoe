local AG = AssiGarage

AG.Lang = AG.Lang or {}

local families = {
    { "glide", "base_glide" },
    { "lvs", "lvs_base" },
    { "lfs", "lunasflightschool_basescript" },
    { "wac", "wac_hc_base" },
    { "wac", "wac_pl_base" },
    { "scars", "sent_sakarias_scar_base" }
}

local function family(class)
    for _, item in ipairs(families) do
        if scripted_ents.IsBasedOn(class, item[2]) then return item[1] end
    end
    return "other"
end

local function text(...)
    for _, value in pairs({ ... }) do
        if isstring(value) and value ~= "" then return value end
    end
    return ""
end

local resolvers = {}

function resolvers.source(class)
    local entry = list.GetForEdit("Vehicles")[class]
    if not entry or (entry.Class == "prop_vehicle_prisoner_pod" and not entry.Is_SLIGWOLF) then return end
    return {
        family = entry.Is_SLIGWOLF and "sligwolf" or "source",
        name = text(entry.Name, class),
        cat = text(entry.Category, "Source"),
        model = text(entry.Model)
    }
end

function resolvers.simfphys(class)
    local entry = list.GetForEdit("simfphys_vehicles")[class]
    if not entry then return end
    return { family = "simfphys", name = text(entry.Name, class), cat = text(entry.Category, "simfphys"), model = text(entry.Model) }
end

function resolvers.ent(class)
    local stored = scripted_ents.GetStored(class)
    if not stored or not (stored.t.Spawnable or text(stored.t.GlideCategory) ~= "") then return end
    local member = scripted_ents.GetMember
    return {
        family = family(class),
        name = text(stored.t.PrintName, class),
        cat = text(stored.t.GlideCategory, stored.t.VehicleCategory, stored.t.Category, "Sonstige"),
        model = text(member(class, "MDL"), member(class, "ChassisModel"), member(class, "Model"))
    }
end

function AG.Resolve(key)
    if not isstring(key) then return end
    local kind, class = string.match(key, "^(%l+):(.+)$")
    local info = resolvers[kind] and resolvers[kind](class)
    if not info then return end
    info.key, info.kind, info.class = key, kind, class
    return info
end

function AG.Sources()
    local found = {}
    local function collect(kind, entries)
        for class in pairs(entries) do
            found[#found + 1] = AG.Resolve(kind .. ":" .. class)
        end
    end
    collect("source", list.GetForEdit("Vehicles"))
    collect("simfphys", list.GetForEdit("simfphys_vehicles"))
    collect("ent", scripted_ents.GetList())
    table.sort(found, function(a, b)
        if a.cat ~= b.cat then return a.cat < b.cat end
        if a.name ~= b.name then return a.name < b.name end
        return a.key < b.key
    end)
    return found
end

function AG.ToInt(color)
    return color.r * 65536 + color.g * 256 + color.b
end

function AG.ToColor(value, alpha)
    return Color(math.floor(value / 65536) % 256, math.floor(value / 256) % 256, value % 256, alpha or 255)
end

function AG.Phrase(lang, key, ...)
    local dict = AG.Lang[lang] or AG.Lang.en
    local phrase = dict[key] or AG.Lang.en[key] or key
    if select("#", ...) > 0 then return string.format(phrase, ...) end
    return phrase
end

hook.Add("canLockpick", "AssiGarage", function(ply, ent, trace)
    if IsValid(ent) and ent:GetNWString("AssiGarageSid", "") ~= "" then
        return trace.HitPos:DistToSqr(ply:GetShootPos()) <= 10000
    end
end)
