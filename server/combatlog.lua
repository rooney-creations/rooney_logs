-- Combat Log Server Handler (adapted from randol_combatlog for rooney_logs)
local function getNearbyPlayers(coords, radius)
    local players = GetPlayers()
    local list = {}
    for i = 1, #players do
        local ply = tonumber(players[i])
        if ply then
            local ped = GetPlayerPed(ply)
            if DoesEntityExist(ped) then
                local pos = GetEntityCoords(ped)
                if #(coords - pos) <= radius then
                    list[#list + 1] = ply
                end
            end
        end
    end
    return list
end

local function normalizeReason(reason)
    if not reason or reason == '' then return 'Unknown Reason' end
    local lower = string.lower(reason)
    if Config.CombatLog and Config.CombatLog.reasons then
        for key, label in pairs(Config.CombatLog.reasons) do
            if string.find(lower, key, 1, true) then
                return label
            end
        end
    end
    return reason
end

AddEventHandler('playerDropped', function(reason)
    if not Config.CombatLog or not Config.CombatLog.enabled then return end
    local src = source
    if not src or src == 0 then return end

    local ped = GetPlayerPed(src)
    if not DoesEntityExist(ped) then return end

    local coords = GetEntityCoords(ped)
    local heading = GetEntityHeading(ped)
    local model = GetEntityModel(ped)
    local ids = ServerFunc.ExtractIdentifiers(src)
    local charInfo = Bridge and Bridge.GetPlayerCharInfo and Bridge.GetPlayerCharInfo(src)
    local displayName = (charInfo and charInfo.charName) or GetPlayerName(src) or 'Unknown'
    local cleanReason = normalizeReason(reason)

    -- Send Discord Combat Log
    ServerFunc.CreateLog({
        EmbedMessage = ('**Combat Log / Disconnect**\n**Player:** %s (`%d`)\n**Reason:** `%s`\n**Location:** `%.1f, %.1f, %.1f`'):format(
            displayName, src, cleanReason, coords.x, coords.y, coords.z
        ),
        player_id = src,
        channel = 'combatlog'
    })

    -- Notify nearby players to spawn ghost ped
    local nearby = getNearbyPlayers(coords, Config.CombatLog.radius or 100.0)
    if #nearby > 0 then
        local payload = {
            id = src,
            name = displayName,
            license = ids.license or 'N/A',
            reason = cleanReason,
            coords = vector4(coords.x, coords.y, coords.z - 1.0, heading),
            model = model ~= 0 and model or `mp_m_freemode_01`
        }
        for i = 1, #nearby do
            if nearby[i] ~= src then
                TriggerClientEvent('rooney_logs:client:combatLog', nearby[i], payload)
            end
        end
    end
end)
