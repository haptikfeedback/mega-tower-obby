--[[
    init.server.luau
    Main server bootstrap for Mega Tower Obby
]]

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local GameConfig = require(Shared:WaitForChild("GameConfig"))
local StageData = require(Shared:WaitForChild("StageData"))

-- Require managers
local DataManager = require(script:WaitForChild("DataManager"))
local StageManager = require(script:WaitForChild("StageManager"))
local ShopManager = require(script:WaitForChild("ShopManager"))
local CosmeticManager = require(script:WaitForChild("CosmeticManager"))
local StageBuilder = require(script:WaitForChild("StageBuilder"))

-- Init
StageManager.Init(DataManager)
ShopManager.Init(DataManager, StageManager)
CosmeticManager.Init(DataManager)

-- Build all 100 stages procedurally
StageBuilder.BuildAll()

------------------------------------------------------------
-- REMOTES
------------------------------------------------------------
local Remotes = Instance.new("Folder")
Remotes.Name = "Remotes"
Remotes.Parent = ReplicatedStorage

local function makeEvent(name)
    local r = Instance.new("RemoteEvent"); r.Name = name; r.Parent = Remotes; return r
end
local function makeFunc(name)
    local r = Instance.new("RemoteFunction"); r.Name = name; r.Parent = Remotes; return r
end

-- Events
local DataUpdate = makeEvent("DataUpdate")
local Notification = makeEvent("Notification")
local TeleportToStage = makeEvent("TeleportToStage")
local PromptPurchase = makeEvent("PromptPurchase")

-- Functions
local CompleteStage = makeFunc("CompleteStage")
local SkipStage = makeFunc("SkipStage")
local GetPlayerData = makeFunc("GetPlayerData")
local PurchaseCosmetic = makeFunc("PurchaseCosmetic")
local EquipCosmetic = makeFunc("EquipCosmetic")
local UnequipCosmetic = makeFunc("UnequipCosmetic")
local GetCatalog = makeFunc("GetCatalog")
local StartStage = makeFunc("StartStage")

------------------------------------------------------------
-- HANDLERS
------------------------------------------------------------

StartStage.OnServerInvoke = function(player, stageNum)
    if type(stageNum) ~= "number" then return false end
    StageManager.StartStage(player, stageNum)
    return true
end

CompleteStage.OnServerInvoke = function(player, stageNum)
    if type(stageNum) ~= "number" then return 0, false end
    local coins, isSpeed = StageManager.CompleteStage(player, stageNum)
    if coins > 0 then
        local data = DataManager.GetData(player)
        if data then DataUpdate:FireClient(player, data) end
    end
    return coins, isSpeed
end

SkipStage.OnServerInvoke = function(player)
    local success, skipped = StageManager.SkipStage(player)
    if success then
        local data = DataManager.GetData(player)
        if data then
            DataUpdate:FireClient(player, data)
            Notification:FireClient(player, "Skipped stage " .. skipped .. "!")
        end
    end
    return success
end

GetPlayerData.OnServerInvoke = function(player)
    return DataManager.GetData(player)
end

PurchaseCosmetic.OnServerInvoke = function(player, cosType, cosName)
    if type(cosType) ~= "string" or type(cosName) ~= "string" then return false, "Invalid." end
    local ok, msg = CosmeticManager.Purchase(player, cosType, cosName)
    if ok then
        local data = DataManager.GetData(player)
        if data then DataUpdate:FireClient(player, data) end
    end
    return ok, msg
end

EquipCosmetic.OnServerInvoke = function(player, cosType, cosName)
    if type(cosType) ~= "string" or type(cosName) ~= "string" then return false end
    local ok, msg = CosmeticManager.Equip(player, cosType, cosName)
    if ok then
        local data = DataManager.GetData(player)
        if data then DataUpdate:FireClient(player, data) end
    end
    return ok, msg
end

UnequipCosmetic.OnServerInvoke = function(player, cosType)
    if type(cosType) ~= "string" then return false end
    CosmeticManager.Unequip(player, cosType)
    local data = DataManager.GetData(player)
    if data then DataUpdate:FireClient(player, data) end
    return true
end

GetCatalog.OnServerInvoke = function(player)
    return CosmeticManager.GetCatalog(player)
end

-- Shop purchases
PromptPurchase.OnServerEvent:Connect(function(player, purchaseType, purchaseKey)
    if type(purchaseType) ~= "string" or type(purchaseKey) ~= "string" then return end
    if purchaseType == "GamePass" then
        ShopManager.PromptGamePass(player, purchaseKey)
    elseif purchaseType == "DevProduct" then
        ShopManager.PromptDevProduct(player, purchaseKey)
    end
end)

------------------------------------------------------------
-- PLAYER LIFECYCLE
------------------------------------------------------------

Players.PlayerAdded:Connect(function(player)
    local success, data = DataManager.LoadData(player)
    if not success then
        Notification:FireClient(player, "Warning: Save data could not be loaded.")
    end
    DataUpdate:FireClient(player, data)

    -- Handle character respawn: teleport to current stage
    player.CharacterAdded:Connect(function(character)
        task.wait(0.5)
        local data2 = DataManager.GetData(player)
        if data2 then
            local pos = StageManager.GetCheckpointPosition(math.min(data2.currentStage, GameConfig.TOTAL_STAGES))
            local root = character:WaitForChild("HumanoidRootPart", 5)
            if root then
                root.CFrame = CFrame.new(pos)
            end
        end
    end)
end)

Players.PlayerRemoving:Connect(function(player)
    DataManager.SaveData(player)
    StageManager.OnPlayerLeaving(player)
    DataManager.RemoveData(player)
end)

game:BindToClose(function()
    for _, player in Players:GetPlayers() do
        DataManager.SaveData(player)
    end
end)

------------------------------------------------------------
-- START
------------------------------------------------------------
DataManager.StartAutoSave()
ShopManager.SetupProcessReceipt()
ShopManager.SetupGamePassListener()

-- Kill brick detection
local function onTouched(hit, killBrick)
    local character = hit.Parent
    if not character then return end
    local humanoid = character:FindFirstChild("Humanoid")
    if humanoid and humanoid.Health > 0 then
        humanoid.Health = 0
    end
end

-- Connect kill bricks after stages are built
task.defer(function()
    local stages = workspace:FindFirstChild("Stages")
    if not stages then return end
    for _, stageFolder in stages:GetChildren() do
        for _, part in stageFolder:GetDescendants() do
            if part:IsA("BasePart") and part:FindFirstChild("IsKillBrick") then
                part.Touched:Connect(function(hit)
                    onTouched(hit, part)
                end)
            end
        end
    end
end)

-- Checkpoint detection
task.defer(function()
    local stages = workspace:FindFirstChild("Stages")
    if not stages then return end
    for _, stageFolder in stages:GetChildren() do
        for _, part in stageFolder:GetDescendants() do
            if part:IsA("SpawnLocation") and part:FindFirstChild("StageNumber") then
                local stageNum = part.StageNumber.Value
                part.Touched:Connect(function(hit)
                    local character = hit.Parent
                    if not character then return end
                    local player = Players:GetPlayerFromCharacter(character)
                    if not player then return end
                    local data = DataManager.GetData(player)
                    if data and stageNum > data.highestStage then
                        local coins, isSpeed = StageManager.CompleteStage(player, stageNum - 1)
                        if coins > 0 then
                            DataUpdate:FireClient(player, data)
                            local msg = "Stage " .. (stageNum-1) .. " complete! +" .. coins .. " coins"
                            if isSpeed then msg = msg .. " (SPEED BONUS!)" end
                            Notification:FireClient(player, msg)
                        end
                    end
                    StageManager.StartStage(player, stageNum)
                end)
            end
        end
    end
end)

print("[Mega Tower Obby] Server initialized!")
