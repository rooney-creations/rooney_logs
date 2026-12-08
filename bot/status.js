const { MessageEmbed } = require('discord.js');

class LiveStatusManager {
    constructor(client, config, channels) {
        this.client = client;
        this.config = config;
        this.channels = channels;
        this.statusMessageId = null;
        this.startTime = Date.now();
        this.intervalMs = (config.status && config.status.updateIntervalMs) || 60000;
        this.maxPlayers = (config.status && config.status.maxPlayers) || 1000;

        if (config.status && config.status.enabled && channels.status && channels.status.channelId) {
            this.timer = setInterval(() => this.updateStatus(), this.intervalMs);
            setTimeout(() => this.updateStatus(), 5000);
        }
    }

    formatUptime(ms) {
        const totalSec = Math.floor(ms / 1000);
        const hours = Math.floor(totalSec / 3600);
        const mins = Math.floor((totalSec % 3600) / 60);
        return `${hours}h ${mins}m`;
    }

    async updateStatus() {
        if (!this.client.isReady()) return;
        const channelId = this.channels.status && this.channels.status.channelId;
        if (!channelId) return;

        try {
            const channel = await this.client.channels.fetch(channelId);
            if (!channel || !channel.send) return;

            const players = await exports[GetCurrentResourceName()].GetPlayers();
            const playerCount = Object.keys(players || {}).length;
            const uptime = this.formatUptime(Date.now() - this.startTime);

            const embed = new MessageEmbed()
                .setColor((this.channels.status && this.channels.status.color) || '#5865F2')
                .setTitle(`📊 ${this.config.serverName || 'FXServer'} — Live Status`)
                .addFields(
                    { name: '🟢 Status', value: '`Online`', inline: true },
                    { name: '👥 Players', value: `\`${playerCount} / ${this.maxPlayers}\``, inline: true },
                    { name: '⏱️ Uptime', value: `\`${uptime}\``, inline: true }
                )
                .setTimestamp()
                .setFooter({ text: 'rooney_logs • Auto-updating status' });

            if (this.statusMessageId) {
                try {
                    const msg = await channel.messages.fetch(this.statusMessageId);
                    if (msg) {
                        await msg.edit({ embeds: [embed] });
                        return;
                    }
                } catch {
                    this.statusMessageId = null;
                }
            }

            const sent = await channel.send({ embeds: [embed] });
            this.statusMessageId = sent.id;
        } catch (err) {
            console.error('[rooney_logs] LiveStatus update error:', err.message);
        }
    }
}

module.exports = LiveStatusManager;
