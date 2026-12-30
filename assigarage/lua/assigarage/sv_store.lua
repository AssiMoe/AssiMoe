local AG = AssiGarage

local DIR = "assigarage"
local CONFIG = DIR .. "/config.json"
local BROKEN = DIR .. "/config_defekt.json"

local defaults = {
    owned = 10,
    out = 1,
    sell = 60,
    repair = 20,
    tow = 250,
    radius = 600,
    leave = 5,
    transfer = true,
    state = true,
    lock = true,
    jobonly = false
}

function AG.LoadConfig()
    file.CreateDir(DIR)

    local raw = file.Read(CONFIG, "DATA")
    local stored = raw and util.JSONToTable(raw)
    if raw and not stored then
        file.Write(BROKEN, raw)
        ErrorNoHalt("[AssiGarage] config.json ist kein gültiges JSON, Kopie in " .. BROKEN .. "\n")
    end
    stored = stored or {}

    local general = table.Copy(defaults)
    for key, value in pairs(istable(stored.general) and stored.general or {}) do
        if type(value) == type(defaults[key]) then general[key] = value end
    end

    AG.Config = {
        general = general,
        vehicles = istable(stored.vehicles) and stored.vehicles or {},
        maps = istable(stored.maps) and stored.maps or {}
    }
    for key, entry in pairs(AG.Config.vehicles) do
        if istable(entry) then
            entry.name, entry.cat, entry.model = tostring(entry.name or key), tostring(entry.cat or "-"), tostring(entry.model or "")
            entry.price, entry.service = math.max(0, math.floor(tonumber(entry.price) or 0)), entry.service == true
            entry.jobs, entry.ranks = istable(entry.jobs) and entry.jobs or {}, istable(entry.ranks) and entry.ranks or {}
        else
            AG.Config.vehicles[key] = nil
        end
    end
    for _, places in pairs(AG.Config.maps) do
        for _, place in ipairs(places) do
            place.cats, place.slots, place.jobs = place.cats or {}, place.slots or {}, place.jobs or {}
        end
    end
    if not raw then AG.SaveConfig() end
end

function AG.SaveConfig()
    file.Write(CONFIG, util.TableToJSON(AG.Config, true))
end

function AG.Places()
    local map = game.GetMap()
    AG.Config.maps[map] = AG.Config.maps[map] or {}
    return AG.Config.maps[map]
end

function AG.Place(id)
    for index, place in ipairs(AG.Places()) do
        if place.id == id then return place, index end
    end
end

local function query(text)
    local result = sql.Query(text)
    if result == false then
        ErrorNoHalt("[AssiGarage] SQL: " .. tostring(sql.LastError()) .. "\n")
    end
    return result
end

query([[CREATE TABLE IF NOT EXISTS assigarage_vehicles (
    id INTEGER PRIMARY KEY AUTOINCREMENT,
    sid TEXT NOT NULL,
    veh TEXT NOT NULL,
    name TEXT NOT NULL DEFAULT '',
    paid INTEGER NOT NULL DEFAULT 0,
    fav INTEGER NOT NULL DEFAULT 0,
    health INTEGER NOT NULL DEFAULT 100,
    fuel INTEGER NOT NULL DEFAULT 100,
    color INTEGER NOT NULL DEFAULT -1,
    skin INTEGER NOT NULL DEFAULT -1
)]])
query("CREATE INDEX IF NOT EXISTS assigarage_vehicles_sid ON assigarage_vehicles (sid)")
query("CREATE TABLE IF NOT EXISTS assigarage_keys (id INTEGER NOT NULL, sid TEXT NOT NULL, name TEXT NOT NULL, PRIMARY KEY (id, sid))")

local numbers = { "id", "paid", "fav", "health", "fuel", "color", "skin" }

local function convert(rows)
    for _, row in ipairs(rows or {}) do
        for _, field in ipairs(numbers) do row[field] = tonumber(row[field]) end
    end
    return rows or {}
end

function AG.Rows(sid)
    return convert(query("SELECT * FROM assigarage_vehicles WHERE sid = " .. sql.SQLStr(sid) .. " ORDER BY fav DESC, id"))
end

function AG.Row(id)
    return convert(query(string.format("SELECT * FROM assigarage_vehicles WHERE id = %d", id)))[1]
end

function AG.Insert(sid, veh, paid, color)
    if query(string.format("INSERT INTO assigarage_vehicles (sid, veh, paid, color) VALUES (%s, %s, %d, %d)", sql.SQLStr(sid), sql.SQLStr(veh), paid, color)) == false then return end
    return tonumber(query("SELECT last_insert_rowid() AS id")[1].id)
end

function AG.Update(id, fields)
    local parts = {}
    for field, value in pairs(fields) do
        parts[#parts + 1] = field .. " = " .. (isnumber(value) and string.format("%d", value) or sql.SQLStr(value))
    end
    return query("UPDATE assigarage_vehicles SET " .. table.concat(parts, ", ") .. string.format(" WHERE id = %d", id)) ~= false
end

function AG.Delete(id)
    AG.ClearKeys(id)
    return query(string.format("DELETE FROM assigarage_vehicles WHERE id = %d", id)) ~= false
end

function AG.Keys(id)
    return query(string.format("SELECT sid, name FROM assigarage_keys WHERE id = %d ORDER BY name", id)) or {}
end

function AG.AddKey(id, sid, name)
    query(string.format("REPLACE INTO assigarage_keys (id, sid, name) VALUES (%d, %s, %s)", id, sql.SQLStr(sid), sql.SQLStr(name)))
end

function AG.RemoveKey(id, sid)
    query(string.format("DELETE FROM assigarage_keys WHERE id = %d AND sid = %s", id, sql.SQLStr(sid)))
end

function AG.ClearKeys(id)
    query(string.format("DELETE FROM assigarage_keys WHERE id = %d", id))
end

AG.LoadConfig()
