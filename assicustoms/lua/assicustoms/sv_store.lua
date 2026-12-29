local AC = AssiCustoms

local DIR = "assicustoms"
local CONFIG = DIR .. "/config.json"
local BROKEN = DIR .. "/config_defekt.json"
local WEBHOOK = DIR .. "/webhook.txt"

local defaults = {
    lang = "de",
    commission = 15,
    seconds = 6,
    prices = { color = 500, skin = 400, body = 350, neon = 1500, engine = 2500, brakes = 1200, turbo = 4000, tank = 800, armor = 2500 },
    jobs = {},
    zones = {}
}

function AC.LoadConfig()
    file.CreateDir(DIR)
    if not file.Exists(WEBHOOK, "DATA") then file.Write(WEBHOOK, "") end

    local config = table.Copy(defaults)
    local raw = file.Read(CONFIG, "DATA")
    local stored = raw and util.JSONToTable(raw)

    if raw and not stored then
        file.Write(BROKEN, raw)
        ErrorNoHalt("[AssiCustoms] config.json ist kein gültiges JSON, Kopie in " .. BROKEN .. "\n")
    end

    for key, value in pairs(defaults) do
        if stored and type(stored[key]) == type(value) then
            if key == "prices" then
                for part in pairs(value) do
                    config.prices[part] = tonumber(stored.prices[part]) or config.prices[part]
                end
            else
                config[key] = stored[key]
            end
        end
    end

    AC.Config = config
    if not raw then AC.SaveConfig() end
end

function AC.SaveConfig()
    file.Write(CONFIG, util.TableToJSON(AC.Config, true))
end

local function query(text)
    local result = sql.Query(text)
    if result == false then
        ErrorNoHalt("[AssiCustoms] SQL: " .. tostring(sql.LastError()) .. "\n")
    end
    return result
end

query("CREATE TABLE IF NOT EXISTS assicustoms_tuning (sid TEXT NOT NULL, veh TEXT NOT NULL, data TEXT NOT NULL, PRIMARY KEY (sid, veh))")
query("CREATE TABLE IF NOT EXISTS assicustoms_escrow (id INTEGER PRIMARY KEY, sid TEXT NOT NULL, amount INTEGER NOT NULL)")

local last = query("SELECT MAX(id) AS id FROM assicustoms_escrow")
AC.NextOrder = AC.NextOrder or (last and tonumber(last[1].id) or 0) + 1

function AC.LoadTuning(sid, veh)
    local cfg = {}
    local rows = query("SELECT data FROM assicustoms_tuning WHERE sid = " .. sql.SQLStr(sid) .. " AND veh = " .. sql.SQLStr(veh))
    if rows then
        for key, value in string.gmatch(rows[1].data, "(%w+)=(-?%d+)") do
            cfg[key] = tonumber(value)
        end
    end
    return cfg
end

function AC.SaveTuning(sid, veh, key, value)
    local cfg = AC.LoadTuning(sid, veh)
    cfg[key] = value

    local parts = {}
    for k, v in pairs(cfg) do
        parts[#parts + 1] = string.format("%s=%d", k, v)
    end

    return query("REPLACE INTO assicustoms_tuning (sid, veh, data) VALUES (" .. sql.SQLStr(sid) .. ", " .. sql.SQLStr(veh) .. ", " .. sql.SQLStr(table.concat(parts, ";")) .. ")") ~= false
end

function AC.SetEscrow(id, sid, amount)
    if amount <= 0 then
        return query(string.format("DELETE FROM assicustoms_escrow WHERE id = %d", id)) ~= false
    end
    return query(string.format("REPLACE INTO assicustoms_escrow (id, sid, amount) VALUES (%d, %s, %d)", id, sql.SQLStr(sid), amount)) ~= false
end

local function claimEscrow(ply)
    local total = 0
    local rows = query("SELECT id, amount FROM assicustoms_escrow WHERE sid = " .. sql.SQLStr(ply:SteamID64())) or {}
    for _, row in ipairs(rows) do
        local id = tonumber(row.id)
        if not AC.Orders[id] and AC.SetEscrow(id, "", 0) then
            total = total + tonumber(row.amount)
        end
    end
    if total > 0 then
        AC.Pay(ply, total)
        AC.Notify(ply, "msg_refund", 0, { m = total })
    end
end

hook.Add("PlayerInitialSpawn", "AssiCustoms_Claim", function(ply)
    if not DarkRP then return end
    local name = "AssiCustoms_Claim_" .. ply:UserID()
    timer.Create(name, 3, 0, function()
        if not IsValid(ply) then
            timer.Remove(name)
        elseif AC.WalletReady(ply) then
            timer.Remove(name)
            claimEscrow(ply)
        end
    end)
end)

local request
local function getRequest()
    if request then return request end
    for _, name in ipairs({ "reqwest", "chttp" }) do
        if util.IsBinaryModuleInstalled(name) then pcall(require, name) end
    end
    request = reqwest or CHTTP or HTTP
    return request
end

function AC.Webhook(title, color, order, amount)
    local url = string.Trim(file.Read(WEBHOOK, "DATA") or "")
    if not string.match(url, "^https://") then return end

    local lang = AC.Config.lang
    local lines = {
        AC.Phrase(lang, "hook_customer", order.customerName),
        AC.Phrase(lang, "hook_vehicle", order.name),
        AC.Phrase(lang, "hook_tuner", order.tunerName or "-"),
        AC.Phrase(lang, "hook_amount", amount)
    }
    for _, item in ipairs(order.items) do
        local label = item.name or AC.Phrase(lang, "opt_" .. item.key)
        lines[#lines + 1] = (item.state == "done" and "[x] " or "[ ] ") .. label .. " (" .. item.price .. ")"
    end

    local text = string.gsub(string.sub(table.concat(lines, "\n"), 1, 3500), "@", "@\226\128\139")
    getRequest()({
        method = "POST",
        url = url,
        type = "application/json",
        headers = { ["User-Agent"] = "AssiCustoms" },
        body = util.TableToJSON({ embeds = { { title = AC.Phrase(lang, title, order.id), description = text, color = color } } }),
        success = function(code)
            if code >= 300 then MsgN("[AssiCustoms] Discord-Webhook: HTTP " .. code) end
        end,
        failed = function(reason)
            MsgN("[AssiCustoms] Discord-Webhook: " .. tostring(reason))
        end
    })
end

AC.LoadConfig()
