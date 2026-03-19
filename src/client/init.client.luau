--[[
    init.client.luau
    Main client bootstrap for Mega Tower Obby
]]

local UIController = require(script:WaitForChild("UIController"))
local ObstacleAnimator = require(script:WaitForChild("ObstacleAnimator"))
local CosmeticDisplay = require(script:WaitForChild("CosmeticDisplay"))
local SpeedBoostHandler = require(script:WaitForChild("SpeedBoostHandler"))

UIController.Init()
ObstacleAnimator.Init()
CosmeticDisplay.Init()
SpeedBoostHandler.Init()

print("[Mega Tower Obby] Client initialized!")
