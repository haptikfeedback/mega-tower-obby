--[[
    DataManager.luau
    Player data save/load with DataStoreService
]]

local DataStoreService = game:GetService("DataStoreService")
local Players = game:GetService("Players")

local Shared = game:GetService("ReplicatedStorage"):WaitForChild("Shared")
local GameConfig = require(Shared:WaitForChild("GameConfig"))

local DataManager = {}
DataManager._playerData = {}
DataManager._dataStore = DataStoreService:GetDataStore(GameConfig.DATA_STORE_NAME)

function DataManager.GetDefaultData(): any
    return {
        currentStage = 1,
        highestStage = 1,
        coins = 0,
        ownedCosmetics = {},
        equippedTrail = nil,
        equippedAura = nil,
        stageTimes = {},
        dailyChallenges = {},
        lastDailyLogin = 0,
        skipsRemaining = 0,
        joinDate = os.time(),
        lastSave = os.time(),
    }
end

function DataManager.LoadData(player: Player): (boolean, any)
    local key = "Player_" .. player.UserId
    local data = nil
    local success = false

    for attempt = 1, GameConfig.DATA_STORE_RETRIES do
        local ok, result = pcall(function()
            return DataManager._dataStore:GetAsync(key)
        end)

        if ok then
            data = result
            success = true
            break
        else
            warn("[DataManager] Load attempt " .. attempt .. " failed for " .. player.Name .. ": " .. tostring(result))
            if attempt < GameConfig.DATA_STORE_RETRIES then
                task.wait(1)
            end
        end
    end

    if success then
        if data then
            local defaults = DataManager.GetDefaultData()
            for k, v in defaults do
                if data[k] == nil then
                    data[k] = v
                end
            end
        else
            data = DataManager.GetDefaultData()
        end
        DataManager._playerData[player] = data
        return true, data
    else
        warn("[DataManager] CRITICAL: Failed to load data for " .. player.Name)
        local defaults = DataManager.GetDefaultData()
        DataManager._playerData[player] = defaults
        return false, defaults
    end
end

function DataManager.SaveData(player: Player): boolean
    local data = DataManager._playerData[player]
    if not data then return false end

    data.lastSave = os.time()
    local key = "Player_" .. player.UserId

    for attempt = 1, GameConfig.DATA_STORE_RETRIES do
        local ok, err = pcall(function()
            DataManager._dataStore:SetAsync(key, data)
        end)
        if ok then return true end
        warn("[DataManager] Save attempt " .. attempt .. " failed: " .. tostring(err))
        if attempt < GameConfig.DATA_STORE_RETRIES then task.wait(1) end
    end

    warn("[DataManager] CRITICAL: Failed to save data for " .. player.Name)
    return false
end

function DataManager.GetData(player: Player): any?
    return DataManager._playerData[player]
end

function DataManager.RemoveData(player: Player)
    DataManager._playerData[player] = nil
end

function DataManager.StartAutoSave()
    task.spawn(function()
        while true do
            task.wait(GameConfig.AUTO_SAVE_INTERVAL)
            for _, player in Players:GetPlayers() do
                if DataManager._playerData[player] then
                    DataManager.SaveData(player)
                end
            end
        end
    end)
end

return DataManager
