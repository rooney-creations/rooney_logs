Config = nil
Lang = nil

local function loadLanguage(langCode)
    if not langCode then return end
    local raw = LoadResourceFile(GetCurrentResourceName(), ('locales/%s.json'):format(langCode))
    if raw then
        Lang = json.decode(raw)
    end
end

CreateThread(function()
    local attempts = 0
    while Config == nil and attempts < 30 do
        TriggerServerEvent('rooney_logs:server:getConfig')
        attempts = attempts + 1
        Wait(1000)
    end
end)

RegisterNetEvent('rooney_logs:client:setConfig', function(data)
    if type(data) ~= 'table' then return end
    Config = data
    if Lang == nil then
        loadLanguage(Config.language or 'en')
    end
end)

-- Backward-compatible exports
exports('discord', function(msg, player_1, player_2, color, channel)
    local args = {
        EmbedMessage = msg,
        color = color,
        channel = channel
    }
    if player_1 and player_1 ~= 0 then
        args.player_id = player_1
    end
    if player_2 and player_2 ~= 0 then
        args.player_2_id = player_2
    end
    TriggerServerEvent('rooney_logs:server:clientLog', args)
end)

exports('createLog', function(args)
    if type(args) ~= 'table' then return end
    TriggerServerEvent('rooney_logs:server:clientLog', args)
end)

-- Adaptive Shooting Log Thread
CreateThread(function()
    while Config == nil or Lang == nil do
        Wait(500)
    end

    local unarmedHash = `WEAPON_UNARMED`
    local fireWeapon = nil
    local timeout = 0
    local fireCount = 0

    while Config.weaponLog do
        local sleep = 250
        local ped = PlayerPedId()
        if DoesEntityExist(ped) then
            local currentWeapon = GetSelectedPedWeapon(ped)
            if currentWeapon ~= unarmedHash then
                sleep = 50
                if IsPedShooting(ped) then
                    sleep = 0
                    fireWeapon = currentWeapon
                    fireCount = fireCount + 1
                    timeout = 20 -- ~1s at 50ms or fast reset
                elseif fireCount > 0 then
                    sleep = 50
                    if fireWeapon ~= currentWeapon then
                        timeout = 0
                    else
                        timeout = timeout - 1
                    end

                    if timeout <= 0 then
                        local weaponKey = tostring(fireWeapon)
                        local weaponName = ClientTables and ClientTables.WeaponNames and ClientTables.WeaponNames[weaponKey]
                        if not weaponName then
                            TriggerServerEvent('rooney_logs:server:playerShotWeapon', Lang.shooting and Lang.shooting.undefined or 'Unknown Weapon', fireCount)
                        else
                            local isLogged = true
                            if Config.weaponsNotLogged then
                                for _, ignored in ipairs(Config.weaponsNotLogged) do
                                    if fireWeapon == GetHashKey(ignored) then
                                        isLogged = false
                                        break
                                    end
                                end
                            end
                            if isLogged then
                                TriggerServerEvent('rooney_logs:server:playerShotWeapon', weaponName, fireCount)
                            end
                        end
                        fireCount = 0
                        fireWeapon = nil
                    end
                end
            elseif fireCount > 0 then
                -- Switched to unarmed while counting
                fireCount = 0
                fireWeapon = nil
                timeout = 0
            end
        end
        Wait(sleep)
    end
end)

-- Adaptive Damage Log Thread
CreateThread(function()
    while Config == nil or Lang == nil do
        Wait(500)
    end

    local lastHealth = nil
    while Config.damageLog do
        local ped = PlayerPedId()
        if DoesEntityExist(ped) then
            local currentHealth = GetEntityHealth(ped)
            if lastHealth == nil or currentHealth > lastHealth then
                lastHealth = currentHealth
            elseif currentHealth < lastHealth then
                local dmg = math.floor((lastHealth - currentHealth) / 2)
                if dmg > 0 then
                    TriggerServerEvent('rooney_logs:server:playerDamage', dmg)
                end
                lastHealth = currentHealth
                Wait(500)
            end
        end
        Wait(500)
    end
end)

-- Adaptive Death Log Thread
CreateThread(function()
    while Config == nil or Lang == nil do
        Wait(500)
    end

    local hasLoggedDeath = false
    while Config.deathLog do
        local ped = PlayerPedId()
        if DoesEntityExist(ped) and IsEntityDead(ped) then
            if not hasLoggedDeath then
                hasLoggedDeath = true
                Wait(1000)
                local kPed = GetPedSourceOfDeath(ped)
                local cause = GetPedCauseOfDeath(ped)
                local deathCause = ClientTables and ClientTables.deatCause and ClientTables.deatCause[cause]
                local kPlayer = NetworkGetPlayerIndexFromPed(kPed)
                local playerName = GetPlayerName(PlayerId())
                local deathReason = ''
                local killerServerId = 0

                if kPlayer == PlayerId() then
                    if deathCause then
                        if deathCause[2] then
                            deathReason = Lang.death.suicide.weapon:gsub('{name}', playerName):gsub('{type}', deathCause[1]):gsub('{weapon}', deathCause[2])
                        else
                            deathReason = Lang.death.suicide.event:gsub('{name}', playerName):gsub('{type}', deathCause[1])
                        end
                    else
                        deathReason = Lang.death.suicide.unknown:gsub('{name}', playerName)
                    end
                elseif kPlayer and kPlayer ~= -1 and NetworkIsPlayerActive(kPlayer) then
                    killerServerId = GetPlayerServerId(kPlayer)
                    local killerName = GetPlayerName(kPlayer)
                    if deathCause then
                        if deathCause[2] then
                            deathReason = Lang.death.murder.weapon:gsub('{killer}', killerName):gsub('{name}', playerName):gsub('{type}', deathCause[1]):gsub('{weapon}', deathCause[2])
                        else
                            deathReason = Lang.death.murder.event:gsub('{killer}', killerName):gsub('{name}', playerName):gsub('{type}', deathCause[1])
                        end
                    else
                        deathReason = Lang.death.murder.unknown:gsub('{killer}', killerName):gsub('{name}', playerName)
                    end
                else
                    if deathCause then
                        if deathCause[2] then
                            deathReason = Lang.death.other.weapon:gsub('{name}', playerName):gsub('{type}', deathCause[1]):gsub('{weapon}', deathCause[2])
                        else
                            deathReason = Lang.death.other.event:gsub('{name}', playerName):gsub('{type}', deathCause[1])
                        end
                    else
                        deathReason = Lang.death.other.unknown:gsub('{name}', playerName)
                    end
                end

                TriggerServerEvent('rooney_logs:server:playerDied', {
                    reason = deathReason,
                    killerId = killerServerId
                })
            end
            Wait(1000)
        else
            hasLoggedDeath = false
            Wait(500)
        end
    end
end)
