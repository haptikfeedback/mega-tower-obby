--[[
    StageManager.luau
    Tracks player stage progress, validates completions, handles checkpoints
]]

local Players = game:GetService("Players")
local MarketplaceService = game:GetService("MarketplaceService")

local Shared = game:GetService("ReplicatedStorage"):WaitForChild("Shared")
local GameConfig = require(Shared:WaitForChild("GameConfig"))
local StageData = require(Shared:WaitForChild("StageData"))

local DataManager -- set via Init

local StageManager = {}
StageManager._stageStartTimes = {} -- [Player] = os.clock() when they started current stage

function StageManager.Init(dataManager)
    DataManager = dataManager
end

-- Player starts a stage (record time for speed run)
function StageManager.StartStage(player: Player, stageNum: number)
    StageManager._stageStartTimes[player] = os.clock()
end

-- Player completes a stage — returns coins earned, isSpeedRun
function StageManager.CompleteStage(player: Player, stageNum: number): (number, boolean)
    local data = DataManager.GetData(player)
    if not data then return 0, false end

    -- Validate: must be their current stage or below (can replay)
    if stageNum > data.highestStage + 1 then
        return 0, false -- can't skip ahead
    end

    -- Calculate time
    local startTime = StageManager._stageStartTimes[player]
    local elapsed = startTime and (os.clock() - startTime) or 999
    StageManager._stageStartTimes[player] = nil

    -- Check speed run
    local parTime = StageData.GetParTime(stageNum)
    local isSpeedRun = elapsed <= parTime

    -- Record best time
    local stageKey = tostring(stageNum)
    if not data.stageTimes[stageKey] or elapsed < data.stageTimes[stageKey] then
        data.stageTimes[stageKey] = math.floor(elapsed * 100) / 100 -- 2 decimal places
    end

    -- Calculate coins
    local baseCoins = StageData.GetStageCoins(stageNum)
    local multiplier = 1.0

    -- VIP bonus
    local ok, hasVIP = pcall(function()
        return MarketplaceService:UserOwnsGamePassAsync(player.UserId, GameConfig.GAME_PASSES.VIP.id)
    end)
    if ok and hasVIP then
        multiplier *= GameConfig.VIP_COIN_MULTIPLIER
    end

    -- Speed run bonus
    if isSpeedRun then
        multiplier *= GameConfig.SPEED_BONUS_MULTIPLIER
    end

    local coinsEarned = math.floor(baseCoins * multiplier)
    data.coins += coinsEarned

    -- Advance progress
    if stageNum >= data.currentStage then
        data.currentStage = math.min(stageNum + 1, GameConfig.TOTAL_STAGES + 1)
    end
    if stageNum > data.highestStage then
        data.highestStage = stageNum
    end

    return coinsEarned, isSpeedRun
end

-- Skip a stage (game pass or dev product)
function StageManager.SkipStage(player: Player): (boolean, number)
    local data = DataManager.GetData(player)
    if not data then return false, 0 end

    if data.currentStage > GameConfig.TOTAL_STAGES then
        return false, 0 -- already completed all
    end

    -- Check for unlimited skip game pass
    local hasUnlimitedSkip = false
    local ok, result = pcall(function()
        return MarketplaceService:UserOwnsGamePassAsync(player.UserId, GameConfig.GAME_PASSES.SkipStage.id)
    end)
    if ok and result then
        hasUnlimitedSkip = true
    end

    if not hasUnlimitedSkip then
        -- Check dev product skips
        if data.skipsRemaining <= 0 then
            return false, 0
        end
        data.skipsRemaining -= 1
    end

    local skippedStage = data.currentStage
    data.currentStage += 1
    if skippedStage > data.highestStage then
        data.highestStage = skippedStage
    end

    -- Award half coins for skipped stage
    local coins = math.floor(StageData.GetStageCoins(skippedStage) * 0.5)
    data.coins += coins

    return true, skippedStage
end

-- Teleport player to their current stage checkpoint
function StageManager.GetCheckpointPosition(stageNum: number): Vector3
    -- Stages go upward in a tower
    local y = GameConfig.STAGE_BASE_Y + (stageNum - 1) * GameConfig.STAGE_HEIGHT_INCREMENT
    return Vector3.new(0, y + 5, 0) -- 5 studs above platform
end

-- Cleanup
function StageManager.OnPlayerLeaving(player: Player)
    StageManager._stageStartTimes[player] = nil
end

return StageManager
