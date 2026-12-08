const fs = require('fs');
const path = require('path');
const { Client, Intents } = require('discord.js');
const WebhookQueue = require('./webhookQueue');
const LiveStatusManager = require('./status');

const resourcePath = GetResourcePath(GetCurrentResourceName());

let webhookQueue = null;

// Initialize from config.lua via server/main.lua
on('rooney_logs:bot:init', (cfg, ch) => {
    const normalizedConfig = {
        prefix: cfg.Prefix || '!rlogs ',
        token: cfg.Token || '',
        guildId: cfg.GuildId || '',
        serverName: cfg.ServerName || 'FXServer',
        serverIcon: cfg.ServerIcon || '',
        allLogs: cfg.AllLogs !== false,
        playerId: cfg.PlayerId !== false,
        postals: cfg.Postals !== false,
        playerHealth: cfg.PlayerHealth !== false,
        playerArmor: cfg.PlayerArmor !== false,
        playerPing: cfg.PlayerPing !== false,
        discordId: cfg.DiscordId || { enabled: true, spoiler: true },
        steamId: cfg.SteamId || { enabled: true, spoiler: true },
        license: cfg.License || { enabled: true, spoiler: true },
        queue: cfg.Queue || { enabled: true, batchIntervalMs: 1500, maxBatchSize: 5, maxQueueSize: 2000 },
        status: cfg.Status || { enabled: false, updateIntervalMs: 60000, maxPlayers: 1000 },
        maxListeners: cfg.MaxListeners || 30
    };

    client.config = normalizedConfig;
    client.channelsConfig = ch || {};
    webhookQueue = new WebhookQueue(client, normalizedConfig, client.channelsConfig);
    new LiveStatusManager(client, normalizedConfig, client.channelsConfig);

    if (normalizedConfig.maxListeners) {
        process.setMaxListeners(normalizedConfig.maxListeners);
    }

    if (normalizedConfig.token && normalizedConfig.token.trim() !== '') {
        client.login(normalizedConfig.token).catch(err => {
            console.error('[rooney_logs] Discord login failed:', err.message);
        });
    } else {
        console.warn('[rooney_logs] No Discord bot token configured in config.lua.');
    }
});

// Minimal intents for 1000+ member scalability (avoids heavy presence/member caching)
const client = new Client({
    intents: [
        Intents.FLAGS.GUILDS,
        Intents.FLAGS.GUILD_MESSAGES
    ],
    partials: ['CHANNEL']
});

client.config = config;
client.channelsConfig = channels;



// Load events
const eventsDir = path.join(resourcePath, 'bot', 'events');
if (fs.existsSync(eventsDir)) {
    for (const file of fs.readdirSync(eventsDir).filter(f => f.endsWith('.js'))) {
        const event = require(path.join(eventsDir, file));
        if (event.once) {
            client.once(event.name, (...args) => event.execute(...args, client));
        } else {
            client.on(event.name, (...args) => event.execute(...args, client));
        }
    }
}

// Load commands
const commandsDir = path.join(resourcePath, 'bot', 'commands');
if (fs.existsSync(commandsDir)) {
    for (const file of fs.readdirSync(commandsDir).filter(f => f.endsWith('.js'))) {
        const cmd = require(path.join(commandsDir, file));
        if (cmd.name) {
            client.on(cmd.name, (...args) => cmd.execute(...args, client));
        }
    }
}

// Receive logs from Lua server
on('rooney_logs:bot:sendLog', (payload) => {
    if (!payload || !webhookQueue) return;
    webhookQueue.enqueue(payload);
});

process.on('unhandledRejection', (err) => {
    console.error('[rooney_logs] Unhandled rejection:', err);
});

if (config.maxListeners) {
    process.setMaxListeners(config.maxListeners);
}

if (config.token && config.token.trim() !== '') {
    client.login(config.token).catch(err => {
        console.error('[rooney_logs] Discord login failed:', err.message);
    });
} else {
    console.warn('[rooney_logs] No Discord bot token configured in config/config.json.');
}
