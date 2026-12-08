module.exports = {
    name: 'ready',
    once: true,
    execute(client) {
        console.log(`[rooney_logs] Discord bot logged in as ${client.user.tag} (${client.guilds.cache.size} guild(s)).`);
        client.user.setActivity(`${client.config.serverName || 'FXServer'} Logs`, { type: 'WATCHING' });
    }
};
