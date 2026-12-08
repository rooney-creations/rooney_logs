-- Notify-Only Client Suspicious Activity Monitor (Adaptive Resmon)
CreateThread(function()
    while Config == nil do
        Wait(500)
    end

    local blacklistedWeaponHashes = {}
    if Config.AntiCheat and Config.AntiCheat.blacklistedWeapons then
        for _, w in ipairs(Config.AntiCheat.blacklistedWeapons) do
            blacklistedWeaponHashes[GetHashKey(w)] = w
        end
    end

    local blacklistedVehicleHashes = {}
    if Config.AntiCheat and Config.AntiCheat.blacklistedVehicles then
        for _, v in ipairs(Config.AntiCheat.blacklistedVehicles) do
            blacklistedVehicleHashes[GetHashKey(v)] = v
        end
    end

    local lastAlert = {}
    local function canAlert(key)
        local now = GetGameTimer()
        if not lastAlert[key] or (now - lastAlert[key]) > 15000 then
            lastAlert[key] = now
            return true
        end
        return false
    end

    while Config.AntiCheat and Config.AntiCheat.enabled do
        local ped = PlayerPedId()
        if DoesEntityExist(ped) then
            -- 1. Blacklisted Weapon Check
            local weapon = GetSelectedPedWeapon(ped)
            if blacklistedWeaponHashes[weapon] and canAlert('weapon_' .. weapon) then
                TriggerServerEvent('rooney_logs:server:acAlert', 'Blacklisted Weapon', ('Holding `%s`'):format(blacklistedWeaponHashes[weapon]))
            end

            -- 2. Blacklisted Vehicle Check
            if IsPedInAnyVehicle(ped, false) then
                local veh = GetVehiclePedIsIn(ped, false)
                if DoesEntityExist(veh) then
                    local model = GetEntityModel(veh)
                    if blacklistedVehicleHashes[model] and canAlert('veh_' .. model) then
                        TriggerServerEvent('rooney_logs:server:acAlert', 'Blacklisted Vehicle', ('Inside `%s`'):format(blacklistedVehicleHashes[model]))
                    end
                end
            end
        end
        Wait(1500)
    end
end)
