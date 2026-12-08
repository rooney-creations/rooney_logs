# rooney_logs

High-performance, 1000+ player optimized FXServer Discord logging, moderation, and monitoring suite.

## Key Features
- **1000+ Player Rate-Limit Protection:** Per-channel `WebhookQueue` batching (`1500ms` flush interval, up to 10 embeds per request) prevents Discord `429` rate limits during mass joins, combat, or chat bursts.
- **Minimal Discord Intents:** Uses only `GUILDS` and `GUILD_MESSAGES` to keep bot memory and CPU low on large Discord servers.
- **Adaptive Client `resmon`:** Client threads dynamically scale `Wait()` intervals (`250ms–1500ms` idle, `0ms` only while actively shooting).
- **Single-File Configuration:** All settings and channels live in `config.lua`.
- **Framework & Inventory Auto-Detection:** Supports `qbx_core`, `qb-core`, `es_extended`, `ox_inventory`, `qb-inventory`, `ps-inventory`, and `qs-inventory`.
- **Universal Garage Bridge:** Auto-hooks `jg-advancedgarages`, `qb-garages`, `qbx_garages`, `cd_garage`, `okokGarage`, `vms_garagesv2`, `esx_garage`, and `loaf_garage`.
- **Notify-Only Anti-Cheat:** Alerts staff in Discord for explosion spam, blacklisted weapons, and blacklisted vehicles without ever kicking or banning players.
- **Combat Log Ghost Ped:** Spawns a semi-transparent ghost ped with disconnect info (`ox_target` / `qb-target`) at the disconnect location and logs to Discord.
- **Live Server Status Embed:** Auto-updating Discord embed showing online status, player count (`X / 1000`), and server uptime.

## Installation
1. Place `rooney_logs` in your server's `resources/` directory.
2. Add `ensure rooney_logs` to your `server.cfg` (after `yarn`, `screenshot-basic`, and your framework/inventory).
3. Configure your Discord bot `Config.Token`, `Config.GuildId`, and `Channels` in `config.lua`.
4. Grant staff permissions in `server.cfg`:
   ```cfg
   add_ace group.admin rooney.staff allow
   ```

## Exports

### Server Exports
```lua
exports['rooney_logs']:createLog(args)
exports['rooney_logs']:discord(msg, player_1, player_2, color, channel)
exports['rooney_logs']:GetPlayers()
exports['rooney_logs']:getPlayerDetails(src)
exports['rooney_logs']:extractIdentifiers(src)
exports['rooney_logs']:getPlayerCharInfo(src)
exports['rooney_logs']:getFramework()
exports['rooney_logs']:getInventory()
exports['rooney_logs']:logGarage(src, action, plate, model, garageName)
exports['rooney_logs']:logInventory(src, action, itemName, count, fromInv, toInv, targetSrc, metadata)
exports['rooney_logs']:notifyStaff(src, alertType, details)
```

### Client Exports
```lua
exports['rooney_logs']:createLog(args)
exports['rooney_logs']:discord(msg, player_1, player_2, color, channel)
```
