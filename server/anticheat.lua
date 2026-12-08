-- Notify-Only Anti-Cheat & Suspicious Activity Alerts
-- STRICTLY NOTIFY-ONLY: Never kicks, never bans, never drops players.

local explosionTracker = {}

local function notifyStaff(src, alertType, details)
    if not Config.AntiCheat or not Config.AntiCheat.enabled then return end
    if not src or src == 0 then return end

    ServerFunc.CreateLog({
        EmbedMessage = ('🚨 **SUSPICIOUS ACTIVITY DETECTED (Notify-Only)**\n**Type:** `%s`\n**Player:** %s (`%d`)\n**Details:** %s'):format(
            tostring(alertType),
            GetPlayerName(src) or 'Unknown',
            src,
            tostring(details or 'N/A')
        ),
        player_id = src,
        channel = 'anticheat',
        color = '#FF0000'
    })
end

RegisterNetEvent('rooney_logs:server:acAlert', function(alertType, details)
    local src = source
    if not src or src == 0 then return end
    notifyStaff(src, alertType, details)
end)

-- Mass Explosion Spam Detection (Server-side)
AddEventHandler('explosionEvent', function(source, ev)
    local src = source
    if not Config.AntiCheat or not Config.AntiCheat.enabled then return end
    if not src or src == 0 then return end

    local now = GetGameTimer()
    local window = Config.AntiCheat.explosionWindowMs or 10000
    local maxExp = Config.AntiCheat.maxExplosionsPerWindow or 3

    explosionTracker[src] = explosionTracker[src] or {}
    local list = explosionTracker[src]

    -- Prune expired timestamps
    local valid = {}
    for _, ts in ipairs(list) do
        if (now - ts) <= window then
            valid[#valid + 1] = ts
        end
    end
    valid[#valid + 1] = now
    explosionTracker[src] = valid

    if #valid >= maxExp then
        notifyStaff(src, 'Explosion Spam', ('Triggered `%d` explosions within `%ds`.'):format(#valid, math.floor(window / 1000)))
        explosionTracker[src] = {}
    end
end)

AddEventHandler('playerDropped', function()
    explosionTracker[source] = nil
end)

exports('notifyStaff', function(src, alertType, details)
    notifyStaff(src, alertType, details)
end)
