--[[
    SpeedBoostHandler.luau
    Applies speed boost and gravity coil effects from game passes
]]

local Players = game:GetService("Players")
local MarketplaceService = game:GetService("MarketplaceService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Shared = ReplicatedStorage:WaitForChild("Shared")
local GameConfig = require(Shared:WaitForChild("GameConfig"))

local player = Players.LocalPlayer

local SpeedBoostHandler = {}

function SpeedBoostHandler.Init()
    local function applyBoosts(character)
        if not character then return end
        local humanoid = character:WaitForChild("Humanoid", 5)
        if not humanoid then return end

        -- Default speeds
        local walkSpeed = 16
        local jumpPower = 50

        -- Speed Boost pass
        local ok1, hasSpeed = pcall(function()
            return MarketplaceService:UserOwnsGamePassAsync(player.UserId, GameConfig.GAME_PASSES.SpeedBoost.id)
        end)
        if ok1 and hasSpeed then
            walkSpeed = walkSpeed * GameConfig.SPEED_BOOST_MULTIPLIER
            jumpPower = jumpPower * GameConfig.SPEED_BOOST_MULTIPLIER
        end

        -- Gravity Coil pass
        local ok2, hasGravity = pcall(function()
            return MarketplaceService:UserOwnsGamePassAsync(player.UserId, GameConfig.GAME_PASSES.GravityCoil.id)
        end)
        if ok2 and hasGravity then
            jumpPower = jumpPower * (1 / GameConfig.GRAVITY_COIL_MULTIPLIER)
        end

        humanoid.WalkSpeed = walkSpeed
        humanoid.JumpPower = jumpPower
    end

    player.CharacterAdded:Connect(applyBoosts)
    if player.Character then applyBoosts(player.Character) end
end

return SpeedBoostHandler
