fx_version 'cerulean'
game 'gta5'
lua54 'yes'

name 'rooney_logs'
author 'Rooney'
description 'High-Performance FXServer Discord Logging & Moderation Suite '
version '1.0.0'

dependency 'yarn'
dependency 'screenshot-basic'

shared_scripts {
    'config.lua',
    'shared/tables.lua'
}

server_scripts {
    'server/explosions.lua',
    'server/functions.lua',
    'server/bridge.lua',
    'server/inventory.lua',
    'server/garages.lua',
    'server/anticheat.lua',
    'server/combatlog.lua',
    'server/main.lua',
    'server/commands.lua',
    'server/txAdmin.lua',
    'bot/index.js'
}

client_scripts {
    'client/main.lua',
    'client/events.lua',
    'client/anticheat.lua',
    'client/combatlog.lua'
}

files {
    'locales/*.json',
    'data/postals.json'
}
