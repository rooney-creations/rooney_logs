ServerFunc = {}

-- Cache postals once at startup for O(N) fast lookup without repeated JSON decoding
local cachedPostals = nil
CreateThread(function()
    local raw = LoadResourceFile(GetCurrentResourceName(), 'data/postals.json')
    if raw then
        cachedPostals = json.decode(raw)
    end
end)

function ServerFunc.ExtractIdentifiers(src)
    local identifiers = {
        steam = '',
        ip = '',
        discord = '',
        license = '',
        xbl = '',
        live = '',
        fivem = ''
    }

    if not src or src == 0 then
        return identifiers
    end

    local numIds = GetNumPlayerIdentifiers(src)
    for i = 0, numIds - 1 do
        local id = GetPlayerIdentifier(src, i)
        if id then
            if id:find('^steam:') then
                identifiers.steam = id
            elseif id:find('^ip:') then
                identifiers.ip = id
            elseif id:find('^discord:') then
                identifiers.discord = id
            elseif id:find('^license:') then
                identifiers.license = id
            elseif id:find('^xbl:') then
                identifiers.xbl = id
            elseif id:find('^live:') then
                identifiers.live = id
            elseif id:find('^fivem:') then
                identifiers.fivem = id
            end
        end
    end

    return identifiers
end

function ServerFunc.GetPlayerDetails(src)
    if not src or src == 0 then return nil end
    local name = GetPlayerName(src)
    if not name then return nil end

    local ids = ServerFunc.ExtractIdentifiers(src)
    local ped = GetPlayerPed(src)
    local coords = DoesEntityExist(ped) and GetEntityCoords(ped) or vector3(0.0, 0.0, 0.0)
    local health = DoesEntityExist(ped) and GetEntityHealth(ped) or 0
    local armor = DoesEntityExist(ped) and GetPedArmour(ped) or 0
    local ping = GetPlayerPing(src) or 0

    local postal = 'N/A'
    if Config and Config.postals and cachedPostals then
        local minDist = math.huge
        for i = 1, #cachedPostals do
            local p = cachedPostals[i]
            local dx = coords.x - p.x
            local dy = coords.y - p.y
            local dist = dx * dx + dy * dy
            if dist < minDist then
                minDist = dist
                postal = tostring(p.code)
            end
        end
    end

    return {
        id = src,
        name = name,
        ping = ping,
        health = health,
        armor = armor,
        postal = postal,
        coords = { x = math.floor(coords.x), y = math.floor(coords.y), z = math.floor(coords.z) },
        identifiers = ids
    }
end

function ServerFunc.has_val(tab, val, cb)
    if type(tab) ~= 'table' then
        if cb then cb(false) end
        return false
    end
    for _, value in ipairs(tab) do
        if value == val then
            if cb then cb(true) end
            return true
        end
    end
    if cb then cb(false) end
    return false
end

function ServerFunc.CreateLog(args)
    if type(args) ~= 'table' then return end

    local channel = args.channel or 'system'
    local payload = {
        channel = channel,
        EmbedMessage = args.EmbedMessage or '',
        color = args.color,
        imageUrl = args.imageUrl,
        imageUrl_2 = args.imageUrl_2,
        fields = args.fields,
        player_1 = args.player_id and ServerFunc.GetPlayerDetails(args.player_id) or nil,
        player_2 = args.player_2_id and ServerFunc.GetPlayerDetails(args.player_2_id) or nil
    }

    if args.screenshot and args.player_id and Channels and Channels.imageStore and Channels.imageStore.webhookID ~= '' then
        args.url = ('%s/%s'):format(Channels.imageStore.webhookID, Channels.imageStore.webhookToken)
        TriggerClientEvent('rooney_logs:client:takeScreenshot', args.player_id, args)
        return
    end

    TriggerEvent('rooney_logs:bot:sendLog', payload)
end

-- Exports
exports('discord', function(msg, player_1, player_2, color, channel)
    ServerFunc.CreateLog({
        EmbedMessage = msg,
        player_id = (player_1 and player_1 ~= 0) and player_1 or nil,
        player_2_id = (player_2 and player_2 ~= 0) and player_2 or nil,
        color = color,
        channel = channel
    })
end)

exports('createLog', function(args)
    ServerFunc.CreateLog(args)
end)

exports('GetPlayers', function()
    return GetPlayers()
end)

exports('getPlayerDetails', function(src)
    return ServerFunc.GetPlayerDetails(src)
end)

exports('extractIdentifiers', function(src)
    return ServerFunc.ExtractIdentifiers(src)
end)
