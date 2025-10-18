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

local function createEmbed(title, description, fields)
    local embed = {
        ["title"] = title,
        ["description"] = description,
        ["color"] = 15158332, -- red-ish
        ["timestamp"] = os.date("!%Y-%m-%dT%H:%M:%SZ")
    }
    if fields and #fields > 0 then
        embed.fields = fields
    end
    return embed
end

-- 🧩 NEW: Get the player's in-game entity ID (ped handle)
local function getPlayerEntityId(serverId)
    local ped = GetPlayerPed(serverId)
    if ped and ped ~= 0 then
        return ped
    else
        return "N/A"
    end
end

-- Main kill event handler
AddEventHandler('baseevents:onPlayerKilled', function(killerServerId, weaponHash)
    local victimServerId = source
    local killerId = tonumber(killerServerId) or nil
    local victimId = tonumber(victimServerId) or nil

    if type(killerServerId) == "table" then
        local t = killerServerId
        killerId = t.killer or t.killerServerId or killerId
        weaponHash = t.weapon or t.weaponHash or weaponHash
    end

    local killerName = killerId and getPlayerNameSafe(killerId) or "World/Unknown"
    local victimName = victimId and getPlayerNameSafe(victimId) or "Unknown"

    local killerDiscord = killerId and getDiscordId(killerId) or nil
    local victimDiscord = victimId and getDiscordId(victimId) or nil

    local weapon = tostring(weaponHash or "unknown")

    local killerMention = killerDiscord and ("<@" .. killerDiscord .. ">") or killerName
    local victimMention = victimDiscord and ("<@" .. victimDiscord .. ">") or victimName

    if not KILLLOGS.mentionKiller then killerMention = killerName end
    if not KILLLOGS.mentionVictim then victimMention = victimName end

    -- 🆕 Get in-game entity IDs (ped handles)
    local killerEntityId = killerId and getPlayerEntityId(killerId) or "N/A"
    local victimEntityId = victimId and getPlayerEntityId(victimId) or "N/A"

    local title = "💀 Player Kill Logged"
    local description = ("%s killed %s"):format(killerName, victimName)

    local fields = {
        { name = "Killer", value = ("%s\nServer ID: `%s`\nEntity ID: `%s`"):format(killerMention, killerId or "N/A", killerEntityId), inline = true },
        { name = "Victim", value = ("%s\nServer ID: `%s`\nEntity ID: `%s`"):format(victimMention, victimId or "N/A", victimEntityId), inline = true },
        { name = "Weapon", value = "`" .. weapon .. "`", inline = false },
    }

    local embed = createEmbed(title, description, fields)

    local payload = {
        username = KILLLOGS.username or "KillLogs",
        avatar_url = KILLLOGS.avatar_url or "",
        embeds = { embed },
    }

    local contentParts = {}
    if killerDiscord and KILLLOGS.mentionKiller then table.insert(contentParts, "<@" .. killerDiscord .. ">") end
    if victimDiscord and KILLLOGS.mentionVictim then table.insert(contentParts, "<@" .. victimDiscord .. ">") end
    if #contentParts > 0 then
        payload.content = table.concat(contentParts, " ") .. " — kill event"
    end

    sendToWebhook(payload)
end)
