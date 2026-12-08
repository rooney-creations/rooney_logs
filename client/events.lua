RegisterNetEvent('rooney_logs:client:takeScreenshot', function(args)
    if type(args) ~= 'table' or not args.url then return end
    if GetResourceState('screenshot-basic') ~= 'started' then return end

    exports['screenshot-basic']:requestScreenshotUpload(('https://discord.com/api/webhooks/%s'):format(args.url), 'files[]', function(data)
        if not data then return end
        local resp = json.decode(data)
        if resp and resp.attachments and resp.attachments[1] and resp.attachments[1].url then
            if args.screenshot then
                args.imageUrl = resp.attachments[1].url
                args.screenshot = false
            elseif args.screenshot_2 then
                args.imageUrl_2 = resp.attachments[1].url
                args.screenshot_2 = false
            end
            TriggerServerEvent('rooney_logs:server:screenshotCB', args)
        end
    end)
end)
