-- Combat Log Client Handler (adapted from randol_combatlog for rooney_logs)
local activeGhosts = {}

local function requestModelSafe(model)
    if not IsModelInCdimage(model) then return false end
    RequestModel(model)
    local timeout = GetGameTimer() + 5000
    while not HasModelLoaded(model) do
        if GetGameTimer() > timeout then return false end
        Wait(50)
    end
    return true
end

local function requestAnimSafe(dict)
    RequestAnimDict(dict)
    local timeout = GetGameTimer() + 5000
    while not HasAnimDictLoaded(dict) do
        if GetGameTimer() > timeout then return false end
        Wait(50)
    end
    return true
end

local function cleanupGhost(key)
    local data = activeGhosts[key]
    if not data then return end

    if DoesEntityExist(data.ped) then
        if GetResourceState('ox_target') == 'started' then
            exports.ox_target:removeLocalEntity(data.ped, 'rooney_combatlog_info')
        elseif GetResourceState('qb-target') == 'started' then
            exports['qb-target']:RemoveTargetEntity(data.ped, 'View Disconnect Info')
        end
        DeleteEntity(data.ped)
    end
    if DoesEntityExist(data.prop) then
        DeleteEntity(data.prop)
    end
    activeGhosts[key] = nil
end

AddEventHandler('onResourceStop', function(res)
    if res ~= GetCurrentResourceName() then return end
    for key in pairs(activeGhosts) do
        cleanupGhost(key)
    end
end)

RegisterNetEvent('rooney_logs:client:combatLog', function(data)
    if type(data) ~= 'table' or not data.coords then return end

    local key = ('%s_%s'):format(tostring(data.id), tostring(GetGameTimer()))
    local model = data.model or `mp_m_freemode_01`
    if not requestModelSafe(model) then return end

    local ped = CreatePed(0, model, data.coords.x, data.coords.y, data.coords.z, data.coords.w, false, false)
    SetModelAsNoLongerNeeded(model)
    if not DoesEntityExist(ped) then return end

    SetEntityAsMissionEntity(ped, true, true)
    SetPedFleeAttributes(ped, 0, false)
    SetBlockingOfNonTemporaryEvents(ped, true)
    SetEntityInvincible(ped, true)
    FreezeEntityPosition(ped, true)
    SetEntityAlpha(ped, 180, false)

    if requestAnimSafe('mp_character_creation@customise@male_a') then
        TaskPlayAnim(ped, 'mp_character_creation@customise@male_a', 'loop', 5.0, 5.0, -1, 1, 0, false, false, false)
        RemoveAnimDict('mp_character_creation@customise@male_a')
    end

    local prop = 0
    local boardModel = `prop_police_id_board`
    if requestModelSafe(boardModel) then
        local pCoords = GetEntityCoords(ped)
        prop = CreateObject(boardModel, pCoords.x, pCoords.y, pCoords.z, false, false, false)
        if DoesEntityExist(prop) then
            AttachEntityToEntity(prop, ped, GetPedBoneIndex(ped, 58868), 0.12, 0.24, 0.0, 5.0, 0.0, 70.0, true, true, false, true, 1, true)
            SetEntityAlpha(prop, 180, false)
        end
        SetModelAsNoLongerNeeded(boardModel)
    end

    activeGhosts[key] = { ped = ped, prop = prop }

    local showInfo = function()
        local msg = ('Player: %s [%s] | License: %s | Reason: %s'):format(data.name, data.id, data.license, data.reason)
        if GetResourceState('ox_lib') == 'started' then
            exports.ox_lib:notify({ title = 'Combat Log', description = msg, type = 'inform', duration = 8000 })
        else
            TriggerEvent('chat:addMessage', { args = { '^3[Combat Log]', msg } })
        end
    end

    if GetResourceState('ox_target') == 'started' then
        exports.ox_target:addLocalEntity(ped, {
            {
                name = 'rooney_combatlog_info',
                icon = 'fa-solid fa-circle-info',
                label = 'View Disconnect Info',
                distance = 2.0,
                onSelect = showInfo
            }
        })
    elseif GetResourceState('qb-target') == 'started' then
        exports['qb-target']:AddTargetEntity(ped, {
            options = {
                {
                    icon = 'fa-solid fa-circle-info',
                    label = 'View Disconnect Info',
                    action = showInfo
                }
            },
            distance = 2.0
        })
    end

    SetTimeout(15000, function()
        cleanupGhost(key)
    end)
end)
