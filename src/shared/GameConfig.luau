--[[
    GameConfig.luau
    All tuning constants for Mega Tower Obby
]]

local GameConfig = {}

-- Stage system
GameConfig.TOTAL_STAGES = 100
GameConfig.STAGES_PER_BIOME = 25

-- Biomes (theme changes every 25 stages)
GameConfig.BIOMES = {
    { name = "Grassland",  startStage = 1,  color = Color3.fromRGB(76, 175, 80),  killColor = Color3.fromRGB(220, 50, 50) },
    { name = "Ice World",  startStage = 26, color = Color3.fromRGB(100, 180, 255), killColor = Color3.fromRGB(220, 50, 50) },
    { name = "Lava World", startStage = 51, color = Color3.fromRGB(255, 100, 50),  killColor = Color3.fromRGB(255, 50, 0) },
    { name = "Space",      startStage = 76, color = Color3.fromRGB(80, 50, 150),   killColor = Color3.fromRGB(200, 0, 200) },
}

-- Coins per stage (scales with difficulty)
GameConfig.COINS_PER_STAGE = {
    easy = 5,       -- stages 1-25
    medium = 15,    -- stages 26-50
    hard = 35,      -- stages 51-75
    extreme = 75,   -- stages 76-100
}

-- Speed run bonus (if under par time)
GameConfig.SPEED_BONUS_MULTIPLIER = 2.0

-- Par times per difficulty tier (seconds)
GameConfig.PAR_TIMES = {
    easy = 30,
    medium = 45,
    hard = 60,
    extreme = 90,
}

-- Daily login bonus
GameConfig.DAILY_LOGIN_COINS = 100

-- Cosmetics
GameConfig.TRAIL_COSTS = {
    { name = "Sparkle",      cost = 100,   color = Color3.fromRGB(255, 255, 200) },
    { name = "Fire",         cost = 300,   color = Color3.fromRGB(255, 100, 0) },
    { name = "Ice",          cost = 300,   color = Color3.fromRGB(100, 200, 255) },
    { name = "Rainbow",      cost = 750,   color = nil }, -- special: cycles colors
    { name = "Neon",         cost = 500,   color = Color3.fromRGB(0, 255, 100) },
    { name = "Shadow",       cost = 1000,  color = Color3.fromRGB(30, 0, 50) },
    { name = "Galaxy",       cost = 2500,  color = Color3.fromRGB(100, 50, 200) },
    { name = "Golden",       cost = 5000,  color = Color3.fromRGB(255, 215, 0) },
}

GameConfig.AURA_COSTS = {
    { name = "Glow",         cost = 200,   color = Color3.fromRGB(255, 255, 150) },
    { name = "Flame Aura",   cost = 500,   color = Color3.fromRGB(255, 80, 0) },
    { name = "Frost Aura",   cost = 500,   color = Color3.fromRGB(100, 200, 255) },
    { name = "Electric",     cost = 1000,  color = Color3.fromRGB(255, 255, 50) },
    { name = "Dark Aura",    cost = 2000,  color = Color3.fromRGB(50, 0, 80) },
    { name = "Divine",       cost = 7500,  color = Color3.fromRGB(255, 255, 255) },
}

-- Game Pass IDs (replace with real IDs after creating in Studio)
GameConfig.GAME_PASSES = {
    SkipStage   = { id = 300001, robuxPrice = 99,  description = "Skip any stage (unlimited)" },
    SpeedBoost  = { id = 300002, robuxPrice = 149, description = "+25% walk/jump speed" },
    VIP         = { id = 300003, robuxPrice = 299, description = "2x coins, VIP badge, exclusive trail" },
    Radio       = { id = 300004, robuxPrice = 49,  description = "Play music in-game" },
    GravityCoil = { id = 300005, robuxPrice = 99,  description = "Lower gravity jumps" },
}

-- Developer Product IDs
GameConfig.DEV_PRODUCTS = {
    SkipOne     = { id = 400001, robuxPrice = 19,  description = "Skip 1 stage" },
    Coins500    = { id = 400002, robuxPrice = 49,  coins = 500, description = "500 Coins" },
    Revive      = { id = 400003, robuxPrice = 9,   description = "Respawn at current stage" },
}

-- Speed boost from game pass
GameConfig.SPEED_BOOST_MULTIPLIER = 1.25
-- Gravity coil jump multiplier
GameConfig.GRAVITY_COIL_MULTIPLIER = 0.6
-- VIP coin multiplier
GameConfig.VIP_COIN_MULTIPLIER = 2.0

-- DataStore
GameConfig.DATA_STORE_NAME = "MegaTowerObbyData_v1"
GameConfig.DATA_STORE_RETRIES = 3
GameConfig.AUTO_SAVE_INTERVAL = 60

-- Stage generation parameters
GameConfig.STAGE_HEIGHT_INCREMENT = 15  -- studs between stages
GameConfig.STAGE_BASE_Y = 10

return GameConfig
