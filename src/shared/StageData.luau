--[[
    StageData.luau
    Stage definitions and procedural stage generation helpers
    Each stage defines obstacle types and difficulty parameters
]]

local GameConfig = require(script.Parent:WaitForChild("GameConfig"))

local StageData = {}

-- Obstacle types that can appear in stages
StageData.ObstacleTypes = {
    "platform",         -- static platform jump
    "moving_platform",  -- platform that moves side to side
    "spinner",          -- rotating beam to dodge/jump over
    "disappearing",     -- platform that vanishes after stepping on it
    "thin_beam",        -- narrow walkway
    "wall_jump",        -- wall-to-wall climbing section
    "dropper",          -- fall and dodge obstacles
    "lava_gap",         -- gap with kill brick below
}

-- Difficulty tiers determine which obstacles and how tricky
StageData.DifficultyTiers = {
    easy = {
        obstacles = { "platform", "lava_gap" },
        platformSize = Vector3.new(8, 2, 8),
        gapRange = { 4, 8 },
        speed = 0, -- no moving parts
    },
    medium = {
        obstacles = { "platform", "moving_platform", "lava_gap", "thin_beam" },
        platformSize = Vector3.new(6, 2, 6),
        gapRange = { 6, 12 },
        speed = 8,
    },
    hard = {
        obstacles = { "platform", "moving_platform", "spinner", "disappearing", "thin_beam", "lava_gap" },
        platformSize = Vector3.new(4, 2, 4),
        gapRange = { 8, 16 },
        speed = 14,
    },
    extreme = {
        obstacles = { "moving_platform", "spinner", "disappearing", "thin_beam", "wall_jump", "dropper", "lava_gap" },
        platformSize = Vector3.new(3, 1.5, 3),
        gapRange = { 10, 20 },
        speed = 20,
    },
}

-- Get difficulty tier for a given stage number
function StageData.GetDifficulty(stageNum: number): string
    if stageNum <= 25 then return "easy"
    elseif stageNum <= 50 then return "medium"
    elseif stageNum <= 75 then return "hard"
    else return "extreme"
    end
end

-- Get biome for a given stage number
function StageData.GetBiome(stageNum: number): any
    for i = #GameConfig.BIOMES, 1, -1 do
        if stageNum >= GameConfig.BIOMES[i].startStage then
            return GameConfig.BIOMES[i]
        end
    end
    return GameConfig.BIOMES[1]
end

-- Get coins earned for completing a stage
function StageData.GetStageCoins(stageNum: number): number
    local diff = StageData.GetDifficulty(stageNum)
    return GameConfig.COINS_PER_STAGE[diff] or 5
end

-- Get par time for a stage
function StageData.GetParTime(stageNum: number): number
    local diff = StageData.GetDifficulty(stageNum)
    return GameConfig.PAR_TIMES[diff] or 30
end

return StageData
