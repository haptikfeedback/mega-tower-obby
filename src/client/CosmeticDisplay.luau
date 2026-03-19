--[[
    CosmeticDisplay.luau
    Renders equipped trail and aura effects on player character
]]

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local GameConfig = require(Shared:WaitForChild("GameConfig"))

local Remotes = ReplicatedStorage:WaitForChild("Remotes")
local DataUpdate = Remotes:WaitForChild("DataUpdate")

local player = Players.LocalPlayer

local CosmeticDisplay = {}
CosmeticDisplay._trailAttachment = nil
CosmeticDisplay._trail = nil
CosmeticDisplay._auraParticle = nil

function CosmeticDisplay.Init()
    DataUpdate.OnClientEvent:Connect(function(data)
        if data then
            CosmeticDisplay._updateTrail(data.equippedTrail)
            CosmeticDisplay._updateAura(data.equippedAura)
        end
    end)

    player.CharacterAdded:Connect(function()
        CosmeticDisplay._trailAttachment = nil
        CosmeticDisplay._trail = nil
        CosmeticDisplay._auraParticle = nil
    end)
end

function CosmeticDisplay._getTrailColor(name)
    for _, t in GameConfig.TRAIL_COSTS do
        if t.name == name then return t.color end
    end
    return Color3.fromRGB(255, 255, 255)
end

function CosmeticDisplay._getAuraColor(name)
    for _, a in GameConfig.AURA_COSTS do
        if a.name == name then return a.color end
    end
    return Color3.fromRGB(255, 255, 255)
end

function CosmeticDisplay._updateTrail(trailName)
    local char = player.Character
    if not char then return end
    local root = char:FindFirstChild("HumanoidRootPart")
    if not root then return end

    -- Remove old trail
    if CosmeticDisplay._trail then
        CosmeticDisplay._trail:Destroy()
        CosmeticDisplay._trail = nil
    end

    if not trailName then return end

    -- Create attachments
    local a0 = root:FindFirstChild("TrailA0")
    if not a0 then
        a0 = Instance.new("Attachment"); a0.Name="TrailA0"
        a0.Position = Vector3.new(0, 1, 0); a0.Parent = root
    end
    local a1 = root:FindFirstChild("TrailA1")
    if not a1 then
        a1 = Instance.new("Attachment"); a1.Name="TrailA1"
        a1.Position = Vector3.new(0, -1, 0); a1.Parent = root
    end

    local trail = Instance.new("Trail")
    trail.Attachment0 = a0
    trail.Attachment1 = a1
    trail.Lifetime = 1
    trail.MinLength = 0.1
    trail.FaceCamera = true

    local color = CosmeticDisplay._getTrailColor(trailName)
    if color then
        trail.Color = ColorSequence.new(color)
    else
        -- Rainbow
        trail.Color = ColorSequence.new({
            ColorSequenceKeypoint.new(0, Color3.fromRGB(255,0,0)),
            ColorSequenceKeypoint.new(0.2, Color3.fromRGB(255,255,0)),
            ColorSequenceKeypoint.new(0.4, Color3.fromRGB(0,255,0)),
            ColorSequenceKeypoint.new(0.6, Color3.fromRGB(0,255,255)),
            ColorSequenceKeypoint.new(0.8, Color3.fromRGB(0,0,255)),
            ColorSequenceKeypoint.new(1, Color3.fromRGB(255,0,255)),
        })
    end

    trail.Parent = root
    CosmeticDisplay._trail = trail
end

function CosmeticDisplay._updateAura(auraName)
    local char = player.Character
    if not char then return end
    local root = char:FindFirstChild("HumanoidRootPart")
    if not root then return end

    if CosmeticDisplay._auraParticle then
        CosmeticDisplay._auraParticle:Destroy()
        CosmeticDisplay._auraParticle = nil
    end

    if not auraName then return end

    local color = CosmeticDisplay._getAuraColor(auraName) or Color3.fromRGB(255,255,255)

    local particle = Instance.new("ParticleEmitter")
    particle.Color = ColorSequence.new(color)
    particle.Size = NumberSequence.new({
        NumberSequenceKeypoint.new(0, 2),
        NumberSequenceKeypoint.new(1, 0),
    })
    particle.Transparency = NumberSequence.new({
        NumberSequenceKeypoint.new(0, 0.5),
        NumberSequenceKeypoint.new(1, 1),
    })
    particle.Lifetime = NumberRange.new(0.5, 1.5)
    particle.Rate = 20
    particle.Speed = NumberRange.new(1, 3)
    particle.SpreadAngle = Vector2.new(180, 180)
    particle.Parent = root

    CosmeticDisplay._auraParticle = particle
end

return CosmeticDisplay
