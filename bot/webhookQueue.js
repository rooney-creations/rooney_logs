const { MessageEmbed, WebhookClient } = require('discord.js');

class WebhookQueue {
    constructor(client, config, channels) {
        this.client = client;
        this.config = config;
        this.channels = channels;
        this.queues = new Map(); // channelKey -> Array<MessageEmbed>
        this.webhooks = new Map(); // channelId -> WebhookClient
        this.maxQueueSize = (config.queue && config.queue.maxQueueSize) || 2000;
        this.batchIntervalMs = (config.queue && config.queue.batchIntervalMs) || 1500;
        this.maxBatchSize = Math.min((config.queue && config.queue.maxBatchSize) || 5, 10);

        this.timer = setInterval(() => this.flushAll(), this.batchIntervalMs);
    }

    formatPlayerField(player, label) {
        if (!player) return null;
        const lines = [];
        lines.push(`**Name:** \`${player.name}\``);
        if (this.config.playerId) lines.push(`**Server ID:** \`${player.id}\``);
        if (this.config.playerPing) lines.push(`**Ping:** \`${player.ping}ms\``);
        if (this.config.playerHealth || this.config.playerArmor) {
            const hp = this.config.playerHealth ? `HP: ${player.health}` : '';
            const arm = this.config.playerArmor ? `Armor: ${player.armor}` : '';
            lines.push(`**Vitals:** \`${[hp, arm].filter(Boolean).join(' | ')}\``);
        }
        if (this.config.postals && player.postal) {
            lines.push(`**Postal:** \`${player.postal}\``);
        }
        if (player.coords) {
            lines.push(`**Coords:** \`${player.coords.x}, ${player.coords.y}, ${player.coords.z}\``);
        }

        const ids = player.identifiers || {};
        if (this.config.discordId && this.config.discordId.enabled && ids.discord) {
            const dId = ids.discord.replace('discord:', '');
            const val = `<@${dId}> (\`${dId}\`)`;
            lines.push(`**Discord:** ${this.config.discordId.spoiler ? `||${val}||` : val}`);
        }
        if (this.config.steamId && this.config.steamId.enabled && ids.steam) {
            lines.push(`**Steam:** ${this.config.steamId.spoiler ? `||\`${ids.steam}\`||` : `\`${ids.steam}\``}`);
        }
        if (this.config.license && this.config.license.enabled && ids.license) {
            lines.push(`**License:** ${this.config.license.spoiler ? `||\`${ids.license}\`||` : `\`${ids.license}\``}`);
        }

        return {
            name: label,
            value: lines.join('\n').slice(0, 1024),
            inline: true
        };
    }

    buildEmbed(payload) {
        const chConfig = this.channels[payload.channel] || this.channels.system || {};
        const color = payload.color || chConfig.color || '#5865F2';
        const icon = chConfig.icon ? `${chConfig.icon} ` : '';
        const title = `${icon}${(payload.channel || 'system').toUpperCase()} LOG`;

        const embed = new MessageEmbed()
            .setColor(color)
            .setAuthor({
                name: title,
                iconURL: this.config.serverIcon || undefined
            })
            .setDescription((payload.EmbedMessage || 'No details provided.').slice(0, 4096))
            .setTimestamp()
            .setFooter({
                text: `rooney_logs • ${this.config.serverName || 'FXServer'}`
            });

        if (payload.player_1) {
            const f1 = this.formatPlayerField(payload.player_1, '👤 Player');
            if (f1) embed.addFields(f1);
        }
        if (payload.player_2) {
            const f2 = this.formatPlayerField(payload.player_2, '🎯 Target / Killer');
            if (f2) embed.addFields(f2);
        }
        if (Array.isArray(payload.fields)) {
            embed.addFields(payload.fields.slice(0, 10));
        }
        if (payload.imageUrl) {
            embed.setImage(payload.imageUrl);
        }

        return embed;
    }

    enqueue(payload) {
        const channelKey = payload.channel || 'system';
        const chConfig = this.channels[channelKey];
        if (!chConfig || !chConfig.channelId) return;

        const embed = this.buildEmbed(payload);
        this.pushToQueue(chConfig.channelId, embed);

        if (this.config.allLogs && this.channels.all && this.channels.all.channelId && channelKey !== 'all') {
            this.pushToQueue(this.channels.all.channelId, embed);
        }
    }

    pushToQueue(channelId, embed) {
        if (!this.queues.has(channelId)) {
            this.queues.set(channelId, []);
        }
        const q = this.queues.get(channelId);
        if (q.length >= this.maxQueueSize) {
            q.shift(); // Drop oldest if overloaded to protect memory
        }
        q.push(embed);
    }

    async getWebhook(channelId) {
        if (this.webhooks.has(channelId)) {
            return this.webhooks.get(channelId);
        }
        try {
            const channel = await this.client.channels.fetch(channelId);
            if (!channel || !channel.fetchWebhooks) return null;
            const hooks = await channel.fetchWebhooks();
            let hook = hooks.find(w => w.owner && w.owner.id === this.client.user.id);
            if (!hook) {
                hook = await channel.createWebhook('rooney_logs', {
                    avatar: this.config.serverIcon || undefined
                });
            }
            const wc = new WebhookClient({ id: hook.id, token: hook.token });
            this.webhooks.set(channelId, wc);
            return wc;
        } catch (err) {
            console.error(`[rooney_logs] Failed to get webhook for channel ${channelId}:`, err.message);
            return null;
        }
    }

    async flushAll() {
        if (!this.client.isReady()) return;

        for (const [channelId, queue] of this.queues.entries()) {
            if (queue.length === 0) continue;
            const batch = queue.splice(0, this.maxBatchSize);
            const webhook = await this.getWebhook(channelId);
            if (webhook) {
                webhook.send({
                    username: this.config.serverName || 'rooney_logs',
                    avatarURL: this.config.serverIcon || undefined,
                    embeds: batch
                }).catch(err => {
                    console.error(`[rooney_logs] Webhook send error (${channelId}):`, err.message);
                });
            }
        }
    }
}

module.exports = WebhookQueue;
