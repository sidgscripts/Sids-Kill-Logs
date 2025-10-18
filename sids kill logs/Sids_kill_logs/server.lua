local function getDiscordId(playerServerId)
    if not playerServerId then return nil end
    local ids = GetPlayerIdentifiers(playerServerId)
    if not ids then return nil end
    for _, id in ipairs(ids) do
        if string.find(id, "discord:") then
            return id:gsub("discord:", "")
        end
    end
    return nil
end

local function getPlayerNameSafe(playerServerId)
    if not playerServerId then return "Unknown" end
    local name = GetPlayerName(playerServerId)
    if name == nil or name == "" then return "Unknown" end
    return name
end

local function sendToWebhook(payload)
    if not KILLLOGS or not KILLLOGS.webhook or KILLLOGS.webhook == "" then
        print("[killlogs] webhook not configured in config.lua")
        return
    end

    PerformHttpRequest(KILLLOGS.webhook, function(err, text, headers)
        if err ~= 204 and err ~= 200 then
            print(("[killlogs] webhook returned http code %s"):format(tostring(err)))
        end
    end, 'POST', json.encode(payload), { ['Content-Type'] = 'application/json' })
end

-- Helper to create embed
local function createEmbed(title, description, fields)
    local embed = {
        ["title"] = title,
        ["description"] = description,
        ["color"] = 15158332, -- red-ish (you can change color)
        ["timestamp"] = os.date("!%Y-%m-%dT%H:%M:%SZ")
    }
    if fields and #fields > 0 then
        embed.fields = fields
    end
    return embed
end

-- Handler for kill events
-- NOTE: this uses baseevents:onPlayerKilled server event signature.
-- baseevents typically triggers with (killerServerId, weaponHash) where 'source' is the victim's server id.
-- If your event has a different signature, adapt accordingly.
AddEventHandler('baseevents:onPlayerKilled', function(killerServerId, weaponHash)
    local victimServerId = source -- when baseevents triggers server-side, 'source' should be the victim
    local killerId = tonumber(killerServerId) or nil
    local victimId = tonumber(victimServerId) or nil

    -- Fallbacks if the event provides a table (rare): handle both cases
    if type(killerServerId) == "table" then
        -- if event sends a table, try to find fields
        local t = killerServerId
        killerId = t.killer or t.killerServerId or killerId
        weaponHash = t.weapon or t.weaponHash or weaponHash
    end

    local killerName = killerId and getPlayerNameSafe(killerId) or "World/Unknown"
    local victimName = victimId and getPlayerNameSafe(victimId) or "Unknown"

    local killerDiscord = killerId and getDiscordId(killerId) or nil
    local victimDiscord = victimId and getDiscordId(victimId) or nil

    local weapon = tostring(weaponHash or "unknown")

    -- Build mention strings (Discord mention format)
    local killerMention = killerDiscord and ("<@" .. killerDiscord .. ">") or killerName
    local victimMention = victimDiscord and ("<@" .. victimDiscord .. ">") or victimName

    -- Optionally disable mentions via config flags
    if not KILLLOGS.mentionKiller then killerMention = killerName end
    if not KILLLOGS.mentionVictim then victimMention = victimName end

    local title = "Player Kill"
    local description = ("%s killed %s"):format(killerName, victimName)

    local fields = {
        { name = "Killer", value = ("%s\nServer ID: %s"):format(killerMention, killerId or "N/A"), inline = true },
        { name = "Victim", value = ("%s\nServer ID: %s"):format(victimMention, victimId or "N/A"), inline = true },
        { name = "Weapon/Hash", value = weapon, inline = false },
    }

    local embed = createEmbed(title, description, fields)

    local payload = {
        username = KILLLOGS.username or "KillLogs",
        avatar_url = KILLLOGS.avatar_url or "",
        embeds = { embed },
    }

    -- If you want the webhook message to directly @mention the killer or victim in the message content (rather than only inside embed),
    -- you can add a `content` field. Be cautious: excessive mentions may annoy users.
    local contentParts = {}
    if killerDiscord and KILLLOGS.mentionKiller then table.insert(contentParts, "<@" .. killerDiscord .. ">") end
    if victimDiscord and KILLLOGS.mentionVictim then table.insert(contentParts, "<@" .. victimDiscord .. ">") end
    if #contentParts > 0 then
        payload.content = table.concat(contentParts, " ") .. " — kill event"
    end

    sendToWebhook(payload)
end)
