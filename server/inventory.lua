-- Universal Premium Inventory Logs for rooney_logs
-- Supports: ox_inventory, qb-inventory, ps-inventory, qs-inventory + custom export

local function isItemIgnored(itemName)
    if not itemName or not Config.InventoryLogs or not Config.InventoryLogs.ignoredItems then
        return false
    end
    for _, ignored in ipairs(Config.InventoryLogs.ignoredItems) do
        if ignored == itemName then
            return true
        end
    end
    return false
end

local function logInventoryAction(src, action, itemName, count, fromInv, toInv, targetSrc, metadata)
    if not Config.InventoryLogs or not Config.InventoryLogs.enabled then return end
    if not src or src == 0 or isItemIgnored(itemName) then return end

    local fields = {
        { name = '📦 Action', value = ('`%s`'):format(tostring(action or 'Transfer')), inline = true },
        { name = '🏷️ Item', value = ('`%s` x`%s`'):format(tostring(itemName or 'unknown'), tostring(count or 1)), inline = true },
        { name = '🔄 Route', value = ('`%s` → `%s`'):format(tostring(fromInv or 'N/A'), tostring(toInv or 'N/A')), inline = false }
    }

    if type(metadata) == 'table' and metadata.serial then
        fields[#fields + 1] = { name = '🔑 Serial', value = ('`%s`'):format(tostring(metadata.serial)), inline = true }
    end

    ServerFunc.CreateLog({
        EmbedMessage = ('**%s** | **%s** moved `%sx %s`'):format(
            tostring(action or 'Inventory'),
            GetPlayerName(src) or 'Unknown',
            tostring(count or 1),
            tostring(itemName or 'unknown')
        ),
        player_id = src,
        player_2_id = (targetSrc and targetSrc ~= 0) and targetSrc or nil,
        fields = fields,
        channel = 'inventory'
    })
end

exports('logInventory', function(src, action, itemName, count, fromInv, toInv, targetSrc, metadata)
    logInventoryAction(src, action, itemName, count, fromInv, toInv, targetSrc, metadata)
end)

CreateThread(function()
    Wait(1000)
    if not Config.InventoryLogs or not Config.InventoryLogs.enabled then return end

    -- 1. ox_inventory Hooks
    if GetResourceState('ox_inventory') == 'started' then
        exports.ox_inventory:registerHook('swapItems', function(payload)
            if type(payload) ~= 'table' or not payload.source then return true end
            local item = payload.fromSlot
            if type(item) ~= 'table' then return true end

            local fromType = tostring(payload.fromType or 'unknown')
            local toType = tostring(payload.toType or 'unknown')
            local action = 'Item Transfer'
            local targetSrc = nil

            if fromType == 'player' and toType == 'drop' then
                if not Config.InventoryLogs.logDrops then return true end
                action = 'Dropped Item'
            elseif fromType == 'drop' and toType == 'player' then
                if not Config.InventoryLogs.logPickups then return true end
                action = 'Picked Up Item'
            elseif fromType == 'player' and toType == 'player' then
                if not Config.InventoryLogs.logTransfers then return true end
                action = 'Player-to-Player'
                targetSrc = tonumber(payload.toInventory)
            elseif toType == 'stash' or fromType == 'stash' then
                if not Config.InventoryLogs.logStashes then return true end
                action = (toType == 'stash') and 'Stash Deposit' or 'Stash Withdraw'
            elseif toType == 'trunk' or fromType == 'trunk' or toType == 'glovebox' or fromType == 'glovebox' then
                if not Config.InventoryLogs.logTrunks then return true end
                action = (toType == 'trunk' or toType == 'glovebox') and 'Vehicle Deposit' or 'Vehicle Withdraw'
            end

            logInventoryAction(
                payload.source,
                action,
                item.name,
                payload.count or item.count or 1,
                payload.fromInventory,
                payload.toInventory,
                targetSrc,
                item.metadata
            )
            return true
        end)

        if Config.InventoryLogs.logShops then
            exports.ox_inventory:registerHook('buyItem', function(payload)
                if type(payload) ~= 'table' or not payload.source then return true end
                logInventoryAction(
                    payload.source,
                    'Shop Purchase',
                    payload.itemName,
                    payload.count or 1,
                    payload.shopType or 'Shop',
                    'Player Inventory',
                    nil,
                    payload.metadata
                )
                return true
            end)
        end

        if Config.InventoryLogs.logCrafting then
            exports.ox_inventory:registerHook('craftItem', function(payload)
                if type(payload) ~= 'table' or not payload.source then return true end
                logInventoryAction(
                    payload.source,
                    'Crafted Item',
                    payload.recipe and payload.recipe.name or 'unknown',
                    payload.recipe and payload.recipe.count or 1,
                    'Crafting Bench',
                    'Player Inventory',
                    nil,
                    nil
                )
                return true
            end)
        end
    end

    -- 2. qb-inventory / ps-inventory / qs-inventory Event Hooks
    if GetResourceState('qb-inventory') == 'started' or GetResourceState('ps-inventory') == 'started' or GetResourceState('qs-inventory') == 'started' then
        AddEventHandler('qb-inventory:server:SetInventoryData', function(fromInventory, toInventory, fromSlot, toSlot, fromAmount, toAmount)
            local src = source
            if not src or src == 0 then return end
            logInventoryAction(
                src,
                'Inventory Move',
                ('Slot %s'):format(tostring(fromSlot)),
                fromAmount or 1,
                fromInventory,
                toInventory,
                nil,
                nil
            )
        end)
    end
end)

AddEventHandler('onResourceStop', function(res)
    if res ~= GetCurrentResourceName() then return end
    if GetResourceState('ox_inventory') == 'started' then
        exports.ox_inventory:removeHooks()
    end
end)
