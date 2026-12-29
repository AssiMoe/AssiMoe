local config = CornHub.Config

util.AddNetworkString("cornhub_open")
util.AddNetworkString("cornhub_state")
util.AddNetworkString("cornhub_update")
util.AddNetworkString("cornhub_action")
util.AddNetworkString("cornhub_admin")
util.AddNetworkString("cornhub_notice")

resource.AddSingleFile("materials/entities/weapon_cornhub.png")
resource.AddSingleFile("sound/cornhub/pop.wav")

local BATCH = 50
local BUCKET_SIZE = 12
local BUCKET_REFILL = 4

local categories = {}
for _, cat in ipairs(config.Categories) do
    categories[cat] = true
end

local function query(text, ...)
    local result = sql.Query(string.format(text, ...))
    if result == false then
        ErrorNoHalt("[CornHub] SQL: " .. tostring(sql.LastError()) .. "\n")
    end
    return result
end

local str = sql.SQLStr

sql.Begin()
query([[CREATE TABLE IF NOT EXISTS cornhub_videos (
    id TEXT PRIMARY KEY,
    title TEXT NOT NULL,
    duration INTEGER NOT NULL,
    cat TEXT NOT NULL,
    added INTEGER NOT NULL,
    views INTEGER NOT NULL DEFAULT 0,
    deleted INTEGER NOT NULL DEFAULT 0
)]])
query([[CREATE TABLE IF NOT EXISTS cornhub_votes (
    video TEXT NOT NULL,
    player TEXT NOT NULL,
    vote INTEGER NOT NULL,
    PRIMARY KEY (video, player)
)]])
query([[CREATE TABLE IF NOT EXISTS cornhub_favorites (
    video TEXT NOT NULL,
    player TEXT NOT NULL,
    PRIMARY KEY (video, player)
)]])
for _, video in ipairs(config.Videos) do
    query("INSERT OR IGNORE INTO cornhub_videos (id, title, duration, cat, added) VALUES (%s, %s, %d, %s, %d)",
        str(video.id), str(video.title), video.duration, str(video.cat), os.time())
end
sql.Commit()

local function parseID(link)
    link = string.Trim(link)
    local id = link:match("^[%w_%-]+$")
        or link:match("[?&]v=([%w_%-]+)")
        or link:match("youtu%.be/([%w_%-]+)")
        or link:match("youtube[%w%-]*%.com/%a+/([%w_%-]+)")
    return id and #id == 11 and id or nil
end

local function cleanTitle(title)
    title = string.Trim((title:gsub("%c", " "):gsub("\226\128[\168\169]", " ")))
    local length = utf8.len(title)
    return length and length >= 1 and length <= 100 and title or nil
end

local function allow(ply, cost)
    local now = SysTime()
    local tokens = math.min(BUCKET_SIZE, (ply.CornHubTokens or BUCKET_SIZE) + (now - (ply.CornHubTime or now)) * BUCKET_REFILL)
    ply.CornHubTime = now
    ply.CornHubTokens = tokens
    if tokens < cost then return false end
    ply.CornHubTokens = tokens - cost
    return true
end

local function notice(ply, key)
    net.Start("cornhub_notice")
    net.WriteString(key)
    net.Send(ply)
end

local function receive(name, cost, maxBits, callback)
    net.Receive(name, function(length, ply)
        if not IsValid(ply) or length > maxBits then return end
        if not allow(ply, cost) then
            if (ply.CornHubWarned or 0) < SysTime() then
                ply.CornHubWarned = SysTime() + 2
                notice(ply, "slow")
            end
            return
        end
        callback(ply)
    end)
end

local function steamID(ply)
    return str(ply:SteamID64() or "0")
end

local function fetch(ply, id)
    local player = steamID(ply)
    return query([[SELECT v.id, v.title, v.duration, v.cat, v.added, v.views,
        (SELECT COUNT(*) FROM cornhub_votes WHERE video = v.id AND vote = 1) AS likes,
        (SELECT COUNT(*) FROM cornhub_votes WHERE video = v.id AND vote = -1) AS dislikes,
        COALESCE((SELECT vote FROM cornhub_votes WHERE video = v.id AND player = %s), 0) AS vote,
        EXISTS (SELECT 1 FROM cornhub_favorites WHERE video = v.id AND player = %s) AS fav
        FROM cornhub_videos v WHERE v.deleted = 0 %s ORDER BY v.added DESC, v.rowid ASC]],
        player, player, id and "AND v.id = " .. str(id) or "") or {}
end

local function exists(id)
    return query("SELECT 1 FROM cornhub_videos WHERE id = %s AND deleted = 0", str(id)) ~= nil
end

local function sendState(ply)
    local rows = fetch(ply)
    local first = 1
    repeat
        local batch = {}
        for i = first, math.min(first + BATCH - 1, #rows) do
            batch[#batch + 1] = rows[i]
        end
        net.Start("cornhub_state")
        net.WriteBool(first == 1)
        net.WriteBool(first + BATCH > #rows)
        net.WriteBool(ply:IsSuperAdmin())
        net.WriteString(util.TableToJSON(batch))
        net.Send(ply)
        first = first + BATCH
    until first > #rows
end

function CornHub.SendOpen(ply)
    net.Start("cornhub_open")
    net.Send(ply)
end

receive("cornhub_state", 3, 8, sendState)

local actions = {
    [1] = function(ply, id)
        ply.CornHubViews = ply.CornHubViews or {}
        if (ply.CornHubViews[id] or 0) > SysTime() then return end
        ply.CornHubViews[id] = SysTime() + config.ViewCooldown
        query("UPDATE cornhub_videos SET views = views + 1 WHERE id = %s", str(id))
        return true
    end,
    [2] = function(ply, id, value)
        if value < -1 or value > 1 then return end
        if value == 0 then
            query("DELETE FROM cornhub_votes WHERE video = %s AND player = %s", str(id), steamID(ply))
        else
            query("INSERT OR REPLACE INTO cornhub_votes (video, player, vote) VALUES (%s, %s, %d)", str(id), steamID(ply), value)
        end
        return true
    end,
    [3] = function(ply, id, value)
        if value == 1 then
            query("INSERT OR IGNORE INTO cornhub_favorites (video, player) VALUES (%s, %s)", str(id), steamID(ply))
        elseif value == 0 then
            query("DELETE FROM cornhub_favorites WHERE video = %s AND player = %s", str(id), steamID(ply))
        else
            return
        end
        return true
    end
}

receive("cornhub_action", 1, 256, function(ply)
    local action = actions[net.ReadUInt(2)]
    local id = parseID(net.ReadString())
    local value = net.ReadInt(3)
    if not action or not id or not exists(id) then return end

    if action(ply, id, value) then
        net.Start("cornhub_update")
        net.WriteString(util.TableToJSON(fetch(ply, id)[1]))
        net.Send(ply)
    end
end)

receive("cornhub_admin", 2, 8 * 2048, function(ply)
    if not ply:IsSuperAdmin() then
        notice(ply, "denied")
        return
    end

    local action = net.ReadUInt(2)
    local id = parseID(net.ReadString())
    local title = cleanTitle(net.ReadString())
    local cat = net.ReadString()
    local duration = net.ReadUInt(17)

    if action == 3 then
        if not id or not exists(id) then
            notice(ply, "invalid")
            return
        end
        sql.Begin()
        query("UPDATE cornhub_videos SET deleted = 1 WHERE id = %s", str(id))
        query("DELETE FROM cornhub_votes WHERE video = %s", str(id))
        query("DELETE FROM cornhub_favorites WHERE video = %s", str(id))
        sql.Commit()
        notice(ply, "deleted")
        sendState(ply)
        return
    end

    local editing = action == 2
    if (action ~= 1 and not editing) or not id or not title or not categories[cat] or duration < 1 or duration > 86400 then
        notice(ply, "invalid")
        return
    end
    if exists(id) ~= editing then
        notice(ply, editing and "invalid" or "exists")
        return
    end

    if editing then
        query("UPDATE cornhub_videos SET title = %s, duration = %d, cat = %s WHERE id = %s", str(title), duration, str(cat), str(id))
    else
        query("INSERT OR REPLACE INTO cornhub_videos (id, title, duration, cat, added) VALUES (%s, %s, %d, %s, %d)",
            str(id), str(title), duration, str(cat), os.time())
    end
    notice(ply, "saved")
    sendState(ply)
end)

hook.Add("PlayerSay", "CornHub", function(ply, text)
    if string.lower(string.Trim(text)) == config.ChatCommand then
        CornHub.SendOpen(ply)
        return ""
    end
end)
