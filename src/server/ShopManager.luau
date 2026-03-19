--[[
    ShopManager.luau
    Game Pass ownership and Developer Product purchase handling
]]

local MarketplaceService = game:GetService("MarketplaceService")
local Players = game:GetService("Players")

local Shared = game:GetService("ReplicatedStorage"):WaitForChild("Shared")
local GameConfig = require(Shared:WaitForChild("GameConfig"))

local DataManager
local StageManager

local ShopManager = {}

function ShopManager.Init(dataManager, stageManager)
    DataManager = dataManager
    StageManager = stageManager
end

function ShopManager.OwnsGamePass(player: Player, passKey: string): boolean
    local passDef = GameConfig.GAME_PASSES[passKey]
    if not passDef then return false end
    local ok, result = pcall(function()
        return MarketplaceService:UserOwnsGamePassAsync(player.UserId, passDef.id)
    end)
    return ok and result or false
end

function ShopManager.PromptGamePass(player: Player, passKey: string)
    local passDef = GameConfig.GAME_PASSES[passKey]
    if not passDef then return end
    MarketplaceService:PromptGamePassPurchase(player, passDef.id)
end

function ShopManager.PromptDevProduct(player: Player, productKey: string)
    local productDef = GameConfig.DEV_PRODUCTS[productKey]
    if not productDef then return end
    MarketplaceService:PromptProductPurchase(player, productDef.id)
end

-- Build reverse lookup
local productIdToKey = {}
for key, def in GameConfig.DEV_PRODUCTS do
    productIdToKey[def.id] = key
end

function ShopManager.SetupProcessReceipt()
    MarketplaceService.ProcessReceipt = function(receiptInfo)
        local player = Players:GetPlayerByUserId(receiptInfo.PlayerId)
        if not player then
            return Enum.ProductPurchaseDecision.NotProcessedYet
        end

        local data = DataManager.GetData(player)
        if not data then
            return Enum.ProductPurchaseDecision.NotProcessedYet
        end

        local productKey = productIdToKey[receiptInfo.ProductId]
        if not productKey then
            warn("[ShopManager] Unknown product: " .. receiptInfo.ProductId)
            return Enum.ProductPurchaseDecision.NotProcessedYet
        end

        local granted = false

        if productKey == "SkipOne" then
            data.skipsRemaining += 1
            granted = true
        elseif productKey == "Coins500" then
            data.coins += GameConfig.DEV_PRODUCTS.Coins500.coins
            granted = true
        elseif productKey == "Revive" then
            -- Revive: just acknowledge. Client handles respawn at current stage.
            granted = true
        end

        if granted then
            DataManager.SaveData(player)
            local remotes = game:GetService("ReplicatedStorage"):FindFirstChild("Remotes")
            if remotes then
                local updateEvent = remotes:FindFirstChild("DataUpdate")
                if updateEvent then
                    updateEvent:FireClient(player, data)
                end
            end
            return Enum.ProductPurchaseDecision.PurchaseGranted
        end

        return Enum.ProductPurchaseDecision.NotProcessedYet
    end
end

function ShopManager.SetupGamePassListener()
    MarketplaceService.PromptGamePassPurchaseFinished:Connect(function(player, gamePassId, wasPurchased)
        if not wasPurchased then return end
        local remotes = game:GetService("ReplicatedStorage"):FindFirstChild("Remotes")
        if remotes then
            local updateEvent = remotes:FindFirstChild("DataUpdate")
            if updateEvent then
                local data = DataManager.GetData(player)
                if data then
                    updateEvent:FireClient(player, data)
                end
            end
        end
    end)
end

return ShopManager
