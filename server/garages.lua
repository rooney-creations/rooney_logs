-- Universal Garage Bridge for rooney_logs
-- Supports: jg-advancedgarages, qb-garages, qbx_garages, cd_garage, okokGarage, vms_garagesv2, esx_garage, loaf_garage

local function logGarageAction(src, action, plate, model, garageName)
    if not Config.Garages or not Config.Garages.enabled then return end
    if not src or src == 0 then return end

    ServerFunc.CreateLog({
        EmbedMessage = ('**Garage %s**\n**Player:** %s\n**Plate:** `%s`\n**Vehicle:** `%s`\n**Garage:** `%s`'):format(
            tostring(action),
            GetPlayerName(src) or 'Unknown',
            tostring(plate or 'UNKNOWN'),
            tostring(model or 'Unknown'),
            tostring(garageName or 'Default')
        ),
        player_id = src,
        channel = 'garage'
    })
end

-- Export for any custom garage script
exports('logGarage', function(src, action, plate, model, garageName)
    logGarageAction(src, action, plate, model, garageName)
end)

CreateThread(function()
    if not Config.Garages or not Config.Garages.enabled or not Config.Garages.autoHookAll then return end

    -- 1. jg-advancedgarages
    AddEventHandler('jg-advancedgarages:server:storeVehicle', function(plate, vehicleProps, garageId)
        logGarageAction(source, 'Stored', plate, vehicleProps and vehicleProps.model, garageId)
    end)
    AddEventHandler('jg-advancedgarages:server:takeOutVehicle', function(plate, garageId)
        logGarageAction(source, 'Taken Out', plate, nil, garageId)
    end)

    -- 2. qb-garages
    AddEventHandler('qb-garages:server:updateVehicleState', function(state, plate, garage)
        local action = (state == 1) and 'Stored' or 'Taken Out'
        logGarageAction(source, action, plate, nil, garage)
    end)

    -- 3. qbx_garages
    AddEventHandler('qbx_garages:server:vehicleIn', function(plate, garage)
        logGarageAction(source, 'Stored', plate, nil, garage)
    end)
    AddEventHandler('qbx_garages:server:vehicleOut', function(plate, garage)
        logGarageAction(source, 'Taken Out', plate, nil, garage)
    end)

    -- 4. cd_garage
    AddEventHandler('cd_garage:SaveAllVehicleData', function(plate, garage)
        logGarageAction(source, 'Stored', plate, nil, garage)
    end)

    -- 5. okokGarage
    AddEventHandler('okokGarage:StoreVehicle', function(plate, model, garage)
        logGarageAction(source, 'Stored', plate, model, garage)
    end)
    AddEventHandler('okokGarage:TakeOutVehicle', function(plate, model, garage)
        logGarageAction(source, 'Taken Out', plate, model, garage)
    end)

    -- 6. vms_garagesv2
    AddEventHandler('vms_garagesv2:storeVehicle', function(plate, garage)
        logGarageAction(source, 'Stored', plate, nil, garage)
    end)
    AddEventHandler('vms_garagesv2:takeOutVehicle', function(plate, garage)
        logGarageAction(source, 'Taken Out', plate, nil, garage)
    end)

    -- 7. esx_garage
    AddEventHandler('esx_garage:updateOwnedVehicle', function(stored, parking, plate)
        local action = stored and 'Stored' or 'Taken Out'
        logGarageAction(source, action, plate, nil, parking)
    end)

    -- 8. loaf_garage
    AddEventHandler('loaf_garage:storeVehicle', function(plate, garage)
        logGarageAction(source, 'Stored', plate, nil, garage)
    end)
    AddEventHandler('loaf_garage:takeOutVehicle', function(plate, garage)
        logGarageAction(source, 'Taken Out', plate, nil, garage)
    end)
end)
