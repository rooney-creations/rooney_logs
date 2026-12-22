RegisterCommand('screenshot', function(source, args)
    local src = source
    if src ~= 0 and not Bridge.HasPermission(src, Config.ScreenshotPerms or 'rooney.staff') then
        TriggerClientEvent('chat:addMessage', src, {
            args = { '^1[rooney_logs]', 'You do not have permission to use this command.' }
        })
        return
    end

    local targetId = tonumber(args[1])
    if not targetId or not GetPlayerName(targetId) then
        if src == 0 then
            print('[rooney_logs] Usage: screenshot <player_id>')
        else
            TriggerClientEvent('chat:addMessage', src, {
                args = { '^1[rooney_logs]', 'Invalid player ID.' }
            })
        end
        return
    end

    ServerFunc.CreateLog({
        EmbedMessage = ('**Manual Screenshot** requested by **%s** for **%s** (`%d`)'):format(
            src == 0 and 'Console' or (GetPlayerName(src) or 'Staff'),
            GetPlayerName(targetId),
            targetId
        ),
        player_id = targetId,
        channel = 'screenshot',
        screenshot = true
    })
end, false)
