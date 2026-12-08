Config = {}
Channels = {}

-- ============================================================================
-- General & Discord Bot Settings
-- ============================================================================
Config.Prefix = '!rlogs '
Config.Token = '' -- Your Discord Bot Token
Config.GuildId = '' -- Your Discord Guild (Server) ID
Config.ServerName = 'Rooney Roleplay'
Config.ServerIcon = '' -- URL to your server icon
Config.TimezoneOffset = '+00:00'
Config.Language = 'en'
Config.MaxListeners = 30

-- ============================================================================
-- Permissions
-- ============================================================================
Config.NameChangePerms = 'rooney.staff'
Config.ScreenshotPerms = 'rooney.staff'

-- ============================================================================
-- Logging Toggles
-- ============================================================================
Config.AllLogs = true
Config.WeaponLog = true
Config.DamageLog = true
Config.DeathLog = true

-- ============================================================================
-- Player Metadata in Webhooks
-- ============================================================================
Config.PlayerId = true
Config.Postals = true
Config.PlayerHealth = true
Config.PlayerArmor = true
Config.PlayerPing = true

Config.IP = false
Config.SteamUrl = true
Config.DiscordId = { enabled = true, spoiler = true }
Config.SteamId = { enabled = true, spoiler = true }
Config.License = { enabled = true, spoiler = true }

-- ============================================================================
-- 1000+ Player Queue & Rate-Limit Protection
-- ============================================================================
Config.Queue = {
    enabled = true,
    batchIntervalMs = 1500, -- Flush interval in ms
    maxBatchSize = 5,       -- Max embeds per webhook message (Discord max: 10)
    maxQueueSize = 2000     -- Max queued embeds per channel
}

-- ============================================================================
-- Exclusions
-- ============================================================================
Config.WeaponsNotLogged = {
    'WEAPON_SNOWBALL',
    'WEAPON_FIREEXTINGUISHER',
    'WEAPON_PETROLCAN'
}

Config.ExplosionsNotLogged = {}

-- ============================================================================
-- Framework, Economy & Garage Bridge Settings
-- ============================================================================
Config.Bridge = {
    autoDetect = true,
    framework = 'auto', -- 'auto', 'qbx', 'qb', 'esx', 'standalone'
    inventory = 'auto'  -- 'auto', 'ox_inventory', 'qb-inventory', 'qs-inventory', 'none'
}

Config.Economy = {
    enabled = true,
    minLogAmount = 5000 -- Only log money changes >= this amount to prevent spam
}

Config.Garages = {
    enabled = true,
    -- Supported: 'jg-advancedgarages', 'qb-garages', 'qbx_garages', 'cd_garage', 'okokGarage', 'vms_garagesv2', 'esx_garage', 'loaf_garage'
    autoHookAll = true
}

-- ============================================================================
-- Anti-Cheat & Suspicious Activity (NOTIFY-ONLY — NEVER KICKS OR BANS)
-- ============================================================================
Config.AntiCheat = {
    enabled = true,
    notifyOnly = true, -- Strictly notify staff via Discord webhook; never kicks/bans
    maxExplosionsPerWindow = 3,
    explosionWindowMs = 10000,
    maxShotsPerSecond = 25,
    blacklistedWeapons = {
        'WEAPON_RAILGUN',
        'WEAPON_MINIGUN',
        'WEAPON_RPG',
        'WEAPON_HOMINGLAUNCHER',
        'WEAPON_RAYMINIGUN'
    },
    blacklistedVehicles = {
        'hydra',
        'lazer',
        'rhino',
        'khanjali',
        'oppressor2'
    }
}

-- ============================================================================
-- Live Server Status Embed
-- ============================================================================
Config.Status = {
    enabled = true,
    updateIntervalMs = 60000, -- Update every 60s
    maxPlayers = 1000
}

-- ============================================================================
-- Combat Log (Ghost Ped + Discord Webhook)
-- ============================================================================
Config.CombatLog = {
    enabled = true,
    radius = 100.0,
    durationMs = 15000,
    reasons = {
        ['exiting'] = 'Quit / Exited Game',
        ['disconnected'] = 'Disconnected',
        ['timed out'] = 'Timed Out / Crash',
        ['kicked'] = 'Kicked by Server/Staff',
        ['banned'] = 'Banned'
    }
}

-- ============================================================================
-- Inventory Logs (ox_inventory, qb-inventory, qs-inventory)
-- ============================================================================
Config.InventoryLogs = {
    enabled = true,
    logDrops = true,
    logPickups = true,
    logTransfers = true,
    logStashes = true,
    logTrunks = true,
    logShops = true,
    logCrafting = true,
    ignoredItems = {
        -- 'water', 'bread'
    }
}

-- ============================================================================
-- Discord Channel Configuration
-- ============================================================================
Channels = {
    all = { channelId = '', color = '#5865F2', embed = true },
    system = { channelId = '', icon = '🧾', color = '#99AAB5', embed = true },
    imageStore = { channelId = '', webhookID = '', webhookToken = '' },
    chat = { channelId = '', icon = '💬', color = '#57F287', embed = true },
    join = { channelId = '', icon = '📥', color = '#3AF241', embed = true },
    leave = { channelId = '', icon = '📤', color = '#F23A3A', embed = true },
    death = { channelId = '', icon = '💀', color = '#ED4245', embed = true },
    shooting = { channelId = '', icon = '🔫', color = '#3498DB', embed = true },
    resource = { channelId = '', icon = '🔧', color = '#FEE75C', embed = true },
    nameChange = { channelId = '', icon = '💠', color = '#1ABC9C', embed = true },
    explosion = { channelId = '', icon = '🧨', color = '#E67E22', embed = true },
    permission = { channelId = '', icon = '🔒', color = '#9B59B6', embed = true },
    screenshot = { channelId = '', icon = '📸', color = '#99AAB5', embed = true },
    txAdmin = { channelId = '', icon = '💻', color = '#FFFFFF', embed = true },
    damage = { channelId = '', icon = '🩸', color = '#E74C3C', embed = true },
    economy = { channelId = '', icon = '💰', color = '#2ECC71', embed = true },
    garage = { channelId = '', icon = '🚗', color = '#3498DB', embed = true },
    anticheat = { channelId = '', icon = '🚨', color = '#FF0000', embed = true },
    combatlog = { channelId = '', icon = '👻', color = '#F39C12', embed = true },
    inventory = { channelId = '', icon = '🎒', color = '#9B59B6', embed = true },
    status = { channelId = '', icon = '📊', color = '#5865F2', embed = true }
}
