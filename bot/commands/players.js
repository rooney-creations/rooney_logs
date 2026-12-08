const { MessageEmbed } = require('discord.js');

module.exports = {
    name: 'messageCreate',
    async execute(message, client) {
        if (message.author.bot || !message.guild) return;
        const prefix = (client.config && client.config.prefix) || '!rlogs ';
        if (!message.content.toLowerCase().startsWith(`${prefix}players`)) return;

        if (!message.member || !message.member.permissions.has('MANAGE_MESSAGES')) {
            return message.reply({ content: '⛔ Missing permissions (`MANAGE_MESSAGES` required).' });
        }

        const players = await exports[GetCurrentResourceName()].GetPlayers();
        const entries = Object.values(players || {});
        if (entries.length === 0) {
            return message.reply({
                embeds: [new MessageEmbed().setColor('#5865F2').setTitle('Online Players (0)').setDescription('No players online.')]
            });
        }

        // Chunk player list to stay under Discord's 4096-char embed limit for 1000+ players
        const lines = entries.map((id, idx) => `**${idx + 1}.** ${GetPlayerName(id) || 'Unknown'} — ID: \`${id}\``);
        const chunks = [];
        let current = '';
        for (const line of lines) {
            if ((current + '\n' + line).length > 3800) {
                chunks.push(current);
                current = line;
            } else {
                current = current ? `${current}\n${line}` : line;
            }
        }
        if (current) chunks.push(current);

        for (let i = 0; i < chunks.length; i++) {
            const embed = new MessageEmbed()
                .setColor('#5865F2')
                .setTitle(`Online Players (${entries.length}) — Page ${i + 1}/${chunks.length}`)
                .setDescription(chunks[i])
                .setTimestamp();
            await message.channel.send({ embeds: [embed] });
        }
    }
};
