Bridge = {
    Framework = 'standalone',
    Inventory = 'none'
}

local QBCore = nil
local ESX = nil

local function detectFramework()
    if Config.Bridge and Config.Bridge.framework ~= 'auto' then
        Bridge.Framework = Config.Bridge.framework
    elseif GetResourceState('qbx_core') == 'started' then
        Bridge.Framework = 'qbx'
    elseif GetResourceState('qb-core') == 'started' then
        Bridge.Framework = 'qb'
        QBCore = exports['qb-core']:GetCoreObject()
    elseif GetResourceState('es_extended') == 'started' then
        Bridge.Framework = 'esx'
        ESX = exports['es_extended']:getSharedObject()
    elseif GetResourceState('ox_core') == 'started' then
        Bridge.Framework = 'ox'
    else
        Bridge.Framework = 'standalone'
    end

    if Config.Bridge and Config.Bridge.inventory ~= 'auto' then
        Bridge.Inventory = Config.Bridge.inventory
    elseif GetResourceState('ox_inventory') == 'started' then
        Bridge.Inventory = 'ox_inventory'
    elseif GetResourceState('qb-inventory') == 'started' then
        Bridge.Inventory = 'qb-inventory'
    elseif GetResourceState('qs-inventory') == 'started' then
        Bridge.Inventory = 'qs-inventory'
    end

    print(('^2[rooney_logs]^0 Bridge initialized | Framework: ^3%s^0 | Inventory: ^3%s^0'):format(Bridge.Framework, Bridge.Inventory))
end

CreateThread(function()
    Wait(500)
    detectFramework()

    -- Economy Hooks (QBCore / QBX)
    if Config.Economy and Config.Economy.enabled then
        if Bridge.Framework == 'qb' or Bridge.Framework == 'qbx' then
            AddEventHandler('QBCore:Server:OnMoneyChange', function(src, moneyType, amount, action, reason)
                if not src or not amount then return end
                if math.abs(amount) < (Config.Economy.minLogAmount or 5000) then return end
                ServerFunc.CreateLog({
                    EmbedMessage = ('**Economy (%s)** | **%s** `%s` `$%s`\n**Reason:** %s'):format(
                        tostring(moneyType):upper(),
                        GetPlayerName(src) or 'Unknown',
                        tostring(action or 'changed'),
                        tostring(amount),
                        tostring(reason or 'N/A')
                    ),
                    player_id = src,
                    channel = 'economy'
                })
            end)
        end
    end

    -- Job Update Hooks
    if Bridge.Framework == 'qb' or Bridge.Framework == 'qbx' then
        AddEventHandler('QBCore:Server:OnJobUpdate', function(src, job)
            if not src or type(job) ~= 'table' then return end
            ServerFunc.CreateLog({
                EmbedMessage = ('**Job Updated** | **%s** is now `%s` (Grade: `%s`)'):format(
                    GetPlayerName(src) or 'Unknown',
                    tostring(job.label or job.name or 'Unknown'),
                    tostring(job.grade and job.grade.name or '0')
                ),
                player_id = src,
                channel = 'permission'
            })
        end)
    elseif Bridge.Framework == 'esx' then
        AddEventHandler('esx:setJob', function(src, job, lastJob)
            if not src or type(job) ~= 'table' then return end
            ServerFunc.CreateLog({
                EmbedMessage = ('**Job Updated** | **%s** changed from `%s` to `%s`'):format(
                    GetPlayerName(src) or 'Unknown',
                    tostring(lastJob and lastJob.label or 'Unknown'),
                    tostring(job.label or job.name or 'Unknown')
                ),
                player_id = src,
                channel = 'permission'
            })
        end)
    end
end)

function Bridge.GetPlayerCharInfo(src)
    if not src or src == 0 then return nil end
    if Bridge.Framework == 'qbx' then
        local player = exports.qbx_core:GetPlayer(src)
        if player and player.PlayerData then
            local pd = player.PlayerData
            return {
                citizenId = pd.citizenid,
                charName = pd.charinfo and (pd.charinfo.firstname .. ' ' .. pd.charinfo.lastname) or GetPlayerName(src),
                job = pd.job and pd.job.name or 'unemployed'
            }
        end
    elseif Bridge.Framework == 'qb' and QBCore then
        local player = QBCore.Functions.GetPlayer(src)
        if player and player.PlayerData then
            local pd = player.PlayerData
            return {
                citizenId = pd.citizenid,
                charName = pd.charinfo and (pd.charinfo.firstname .. ' ' .. pd.charinfo.lastname) or GetPlayerName(src),
                job = pd.job and pd.job.name or 'unemployed'
            }
        end
    elseif Bridge.Framework == 'esx' and ESX then
        local xPlayer = ESX.GetPlayerFromId(src)
        if xPlayer then
            return {
                citizenId = xPlayer.identifier,
                charName = xPlayer.getName and xPlayer.getName() or GetPlayerName(src),
                job = xPlayer.getJob and xPlayer.getJob().name or 'unemployed'
            }
        end
    elseif Bridge.Framework == 'ox' then
        local ok, player = pcall(function() return exports.ox_core:GetPlayer(src) end)
        if ok and player then
            return {
                citizenId = player.charId or player.stateId or tostring(src),
                charName = (player.firstName and player.lastName) and (player.firstName .. ' ' .. player.lastName) or GetPlayerName(src),
                job = player.activeGroup or 'unemployed'
            }
        end
    end
    return nil
end

function Bridge.HasPermission(src, acePerm)
    if not src or src == 0 then return true end
    local perm = acePerm or 'rooney.staff'

    -- 1. Standard ACE check (works for standalone, ox_core, Qbox, QBCore, ESX)
    if IsPlayerAceAllowed(src, perm) then
        return true
    end

    -- 2. Framework-native staff/admin checks
    if Bridge.Framework == 'qbx' then
        if IsPlayerAceAllowed(src, 'admin') or IsPlayerAceAllowed(src, 'god') or IsPlayerAceAllowed(src, 'mod') then
            return true
        end
    elseif Bridge.Framework == 'qb' and QBCore then
        if QBCore.Functions.HasPermission(src, 'god') or QBCore.Functions.HasPermission(src, 'admin') or QBCore.Functions.HasPermission(src, 'mod') then
            return true
        end
    elseif Bridge.Framework == 'esx' and ESX then
        local xPlayer = ESX.GetPlayerFromId(src)
        if xPlayer and xPlayer.getGroup then
            local grp = xPlayer.getGroup()
            if grp == 'superadmin' or grp == 'admin' or grp == 'mod' then
                return true
            end
        end
    elseif Bridge.Framework == 'ox' then
        local ok, player = pcall(function() return exports.ox_core:GetPlayer(src) end)
        if ok and player and player.getGroup then
            local grp = player:getGroup({ 'admin', 'mod', 'staff' })
            if grp then return true end
        end
    end

    return false
end

exports('hasPermission', function(src, acePerm)
    return Bridge.HasPermission(src, acePerm)
end)

exports('getPlayerCharInfo', function(src)
    return Bridge.GetPlayerCharInfo(src)
end)

exports('getFramework', function()
    return Bridge.Framework
end)

exports('getInventory', function()
    return Bridge.Inventory
end)
