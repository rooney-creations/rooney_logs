-- txAdmin Event Logging for rooney_logs
AddEventHandler('txAdmin:events:scheduledRestart', function(eventData)
    if not eventData then return end
    ServerFunc.CreateLog({
        EmbedMessage = ('**Scheduled Restart** in `%s` seconds.'):format(tostring(eventData.secondsRemaining or '?')),
        channel = 'txAdmin'
    })
end)

AddEventHandler('txAdmin:events:playerKicked', function(eventData)
    if not eventData then return end
    ServerFunc.CreateLog({
        EmbedMessage = ('**Player Kicked**\n**Target:** %s\n**Author:** %s\n**Reason:** %s'):format(
            GetPlayerName(eventData.target) or tostring(eventData.target),
            tostring(eventData.author or 'txAdmin'),
            tostring(eventData.reason or 'No reason')
        ),
        channel = 'txAdmin'
    })
end)

AddEventHandler('txAdmin:events:playerWarned', function(eventData)
    if not eventData then return end
    ServerFunc.CreateLog({
        EmbedMessage = ('**Player Warned**\n**Target:** %s\n**Author:** %s\n**Reason:** %s'):format(
            GetPlayerName(eventData.target) or tostring(eventData.target),
            tostring(eventData.author or 'txAdmin'),
            tostring(eventData.reason or 'No reason')
        ),
        channel = 'txAdmin'
    })
end)

AddEventHandler('txAdmin:events:playerBanned', function(eventData)
    if not eventData then return end
    ServerFunc.CreateLog({
        EmbedMessage = ('**Player Banned**\n**Target:** %s\n**Author:** %s\n**Reason:** %s\n**Duration:** %s'):format(
            tostring(eventData.targetName or 'Unknown'),
            tostring(eventData.author or 'txAdmin'),
            tostring(eventData.reason or 'No reason'),
            tostring(eventData.durationTranslated or 'Permanent')
        ),
        channel = 'txAdmin'
    })
end)

AddEventHandler('txAdmin:events:announcement', function(eventData)
    if not eventData then return end
    ServerFunc.CreateLog({
        EmbedMessage = ('**Announcement**\n**Author:** %s\n**Message:** %s'):format(
            tostring(eventData.author or 'txAdmin'),
            tostring(eventData.message or '')
        ),
        channel = 'txAdmin'
    })
end)
