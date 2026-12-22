Lang = {}
if Config and Config.Language then
    local langRaw = LoadResourceFile(GetCurrentResourceName(), ('locales/%s.json'):format(Config.Language))
    if langRaw then
        Lang = json.decode(langRaw) or {}
    end
end

CreateThread(function()
    Wait(500)
    TriggerEvent('rooney_logs:bot:init', Config, Channels)
end)

-- Send only safe client-side settings (never leak Discord bot token or guildId)
RegisterNetEvent('rooney_logs:server:getConfig', function()
    local src = source
    if not src or src == 0 then return end
    TriggerClientEvent('rooney_logs:client:setConfig', src, {
        language = Config.Language or 'en',
        weaponLog = Config.WeaponLog == true,
        damageLog = Config.DamageLog == true,
        deathLog = Config.DeathLog == true,
        weaponsNotLogged = Config.WeaponsNotLogged or {},
        AntiCheat = Config.AntiCheat or { enabled = false }
    })
end)

AddEventHandler('playerConnecting', function(name, setReason, deferrals)
    local src = source
    local playerName = GetPlayerName(src) or name or 'Unknown'
    local msg = (Lang.join and Lang.join.msg or '{name} is connecting to the server.'):gsub('{name}', playerName)
    ServerFunc.CreateLog({ EmbedMessage = msg, player_id = src, channel = 'join' })
end)

AddEventHandler('playerDropped', function(reason)
    local src = source
    local playerName = GetPlayerName(src) or 'Unknown'
    local msg = (Lang.leave and Lang.leave.msg or '{name} has left the server. ({reason})')
        :gsub('{name}', playerName)
        :gsub('{reason}', tostring(reason or 'Unknown'))
    ServerFunc.CreateLog({ EmbedMessage = msg, player_id = src, channel = 'leave' })
end)

AddEventHandler('chatMessage', function(source, name, msg)
    local src = source
    if not src or src == 0 or not msg then return end
    if msg:sub(1, 1) ~= '/' then
        local playerName = GetPlayerName(src) or name or 'Unknown'
        local logMsg = (Lang.chat and Lang.chat.msg or '**{name}**: {msg}')
            :gsub('{name}', playerName)
            :gsub('{msg}', msg)
        ServerFunc.CreateLog({ EmbedMessage = logMsg, player_id = src, channel = 'chat' })
    end
end)

AddEventHandler('onResourceStart', function(resourceName)
    if resourceName == GetCurrentResourceName() then return end
    local msg = (Lang.resource and Lang.resource.start_msg or 'Resource **{resource}** started.'):gsub('{resource}', tostring(resourceName))
    ServerFunc.CreateLog({ EmbedMessage = msg, channel = 'resource' })
end)

AddEventHandler('onResourceStop', function(resourceName)
    if resourceName == GetCurrentResourceName() then return end
    local msg = (Lang.resource and Lang.resource.stop_msg or 'Resource **{resource}** stopped.'):gsub('{resource}', tostring(resourceName))
    ServerFunc.CreateLog({ EmbedMessage = msg, channel = 'resource' })
end)

local explosionTypes = {
    'GRENADE', 'GRENADELAUNCHER', 'STICKYBOMB', 'MOLOTOV', 'ROCKET', 'TANKSHELL', 'HI_OCTANE', 'CAR', 'PLANE',
    'PETROL_PUMP', 'BIKE', 'DIR_STEAM', 'DIR_FLAME', 'DIR_GAS_CANISTER', 'BOAT', 'SHIP_DESTROY', 'TRUCK', 'BULLET',
    'SMOKEGRENADELAUNCHER', 'SMOKEGRENADE', 'BZGAS', 'FLARE', 'GAS_CANISTER', 'EXTINGUISHER', 'PROGRAMMABLEAR',
    'TRAIN', 'BARREL', 'PROPANE', 'BLIMP', 'DIR_FLAME_EXPLODE', 'TANKER', 'PLANE_ROCKET', 'VEHICLE_BULLET',
    'GAS_TANK', 'BIRD_CRAP', 'RAILGUN', 'BLIMP2', 'FIREWORK', 'SNOWBALL', 'PROXMINE', 'VALKYRIE_CANNON',
    'AIR_DEFENCE', 'PIPEBOMB', 'VEHICLEMINE', 'EXPLOSIVEAMMO', 'APCSHELL', 'BOMB_CLUSTER', 'BOMB_GAS',
    'BOMB_INCENDIARY', 'BOMB_STANDARD', 'TORPEDO', 'TORPEDO_UNDERWATER', 'BOMBUSHKA_CANNON',
    'BOMB_CLUSTER_SECONDARY', 'HUNTER_BARRAGE', 'HUNTER_CANNON', 'ROGUE_CANNON', 'MINE_UNDERWATER',
    'ORBITAL_CANNON', 'BOMB_STANDARD_WIDE', 'EXPLOSIVEAMMO_SHOTGUN', 'OPPRESSOR2_CANNON', 'MORTAR_KINETIC',
    'VEHICLEMINE_KINETIC', 'VEHICLEMINE_EMP', 'VEHICLEMINE_SPIKE', 'VEHICLEMINE_SLICK', 'VEHICLEMINE_TAR',
    'SCRIPT_DRONE', 'RAYGUN', 'BURIEDMINE', 'SCRIPT_MISSILE'
}

AddEventHandler('explosionEvent', function(source, ev)
    local src = source
    if not src or src == 0 or not ev then return end
    local expKey = explosionTypes[(ev.explosionType or 0) + 1]
    if not expKey then return end

    if ServerFunc.has_val(Config.explosionsNotLogged, expKey) then
        return
    end

    local expName = (ServerExplosions and ServerExplosions.ExplosionNames and ServerExplosions.ExplosionNames[expKey]) or expKey
    local playerName = GetPlayerName(src) or 'Unknown'
    local msg = (Lang.explosion and Lang.explosion.msg or '{name} triggered an explosion ({type}).')
        :gsub('{name}', playerName)
        :gsub('{type}', expName)

    ServerFunc.CreateLog({ EmbedMessage = msg, player_id = src, channel = 'explosion' })
end)

AddEventHandler('playerJoining', function(newID, oldID)
    local src = newID
    if not src or src == 0 then return end

    local ids = ServerFunc.ExtractIdentifiers(src)
    if not ids.license or ids.license == '' then return end

    local kvpKey = 'rooney_logs:nameChange:' .. ids.license
    local currentName = GetPlayerName(src) or 'Unknown'
    local oldName = GetResourceKvpString(kvpKey)

    if oldName == nil then
        SetResourceKvp(kvpKey, currentName)
    elseif oldName ~= currentName then
        local msg = (Lang.nameChange and Lang.nameChange.msg or '{old_name} changed their name to {new_name}.')
            :gsub('{old_name}', oldName)
            :gsub('{new_name}', currentName)
        ServerFunc.CreateLog({ EmbedMessage = msg, player_id = src, channel = 'nameChange' })
        SetResourceKvp(kvpKey, currentName)

        local gameMsg = (Lang.nameChange and Lang.nameChange.game_msg or '{old_name} -> {new_name}')
            :gsub('{old_name}', oldName)
            :gsub('{new_name}', currentName)

        for _, playerId in ipairs(GetPlayers()) do
            if Bridge.HasPermission(tonumber(playerId), Config.NameChangePerms or 'rooney.staff') then
                TriggerClientEvent('chat:addMessage', playerId, {
                    template = '<div style="background-color: rgba(30, 30, 35, 0.9); text-align: center; border-radius: 0.5vh; padding: 0.7vh; font-size: 1.5vh;"><b>[Name Change]</b> {0}</div>',
                    args = { gameMsg }
                })
            end
        end
    end
end)

RegisterNetEvent('rooney_logs:server:clientLog', function(args)
    local src = source
    if not src or src == 0 or type(args) ~= 'table' then return end
    args.player_id = args.player_id or src
    ServerFunc.CreateLog(args)
end)

RegisterNetEvent('rooney_logs:server:playerShotWeapon', function(weaponName, count)
    local src = source
    if not src or src == 0 then return end
    local playerName = GetPlayerName(src) or 'Unknown'
    local msg = (Lang.shooting and Lang.shooting.msg or '{name} fired {weapon} ({count}x).')
        :gsub('{name}', playerName)
        :gsub('{weapon}', tostring(weaponName or 'Unknown'))
        :gsub('{count}', tostring(count or 1))
    ServerFunc.CreateLog({ EmbedMessage = msg, player_id = src, channel = 'shooting' })
end)

RegisterNetEvent('rooney_logs:server:playerDamage', function(damage)
    local src = source
    if not src or src == 0 then return end
    local playerName = GetPlayerName(src) or 'Unknown'
    local msg = (Lang.damage and Lang.damage.msg or '{name} took {damage} damage.')
        :gsub('{name}', playerName)
        :gsub('{damage}', tostring(damage or 0))
    ServerFunc.CreateLog({ EmbedMessage = msg, player_id = src, channel = 'damage' })
end)

RegisterNetEvent('rooney_logs:server:playerDied', function(data)
    local src = source
    if not src or src == 0 or type(data) ~= 'table' then return end
    ServerFunc.CreateLog({
        EmbedMessage = tostring(data.reason or 'Player died.'),
        player_id = src,
        player_2_id = (data.killerId and data.killerId ~= 0) and data.killerId or nil,
        channel = 'death'
    })
end)

RegisterNetEvent('rooney_logs:server:screenshotCB', function(args)
    local src = source
    if not src or src == 0 or type(args) ~= 'table' then return end
    args.screenshot = false
    args.screenshot_2 = false
    ServerFunc.CreateLog(args)
end)
