--[[
    ObstacleAnimator.luau
    Client-side animations for moving platforms, spinners, disappearing blocks
]]

local RunService = game:GetService("RunService")
local Players = game:GetService("Players")

local ObstacleAnimator = {}

function ObstacleAnimator.Init()
    -- Wait for stages to be built
    local stages = workspace:WaitForChild("Stages", 30)
    if not stages then warn("[ObstacleAnimator] No Stages folder") return end

    -- Animate moving platforms
    local movingPlatforms = {}
    local spinners = {}
    local disappearing = {}

    for _, stageFolder in stages:GetChildren() do
        for _, part in stageFolder:GetDescendants() do
            if part:IsA("BasePart") then
                local moveDir = part:FindFirstChild("MoveDirection")
                local moveSpd = part:FindFirstChild("MoveSpeed")
                if moveDir and moveSpd then
                    table.insert(movingPlatforms, {
                        part = part,
                        origin = part.Position,
                        direction = moveDir.Value,
                        speed = moveSpd.Value,
                    })
                end

                local spinSpd = part:FindFirstChild("SpinSpeed")
                if spinSpd then
                    table.insert(spinners, {
                        part = part,
                        speed = spinSpd.Value,
                    })
                end

                local disDelay = part:FindFirstChild("DisappearDelay")
                if disDelay then
                    table.insert(disappearing, {
                        part = part,
                        delay = disDelay.Value,
                        originalTransparency = part.Transparency,
                        timer = 0,
                        touched = false,
                        gone = false,
                    })
                end
            end
        end
    end

    -- Moving platform animation
    RunService.Heartbeat:Connect(function(dt)
        local t = tick()
        for _, mp in movingPlatforms do
            local offset = mp.direction * math.sin(t * mp.speed * 0.5)
            mp.part.Position = mp.origin + offset
        end

        for _, sp in spinners do
            sp.part.CFrame = sp.part.CFrame * CFrame.Angles(0, sp.speed * dt, 0)
        end
    end)

    -- Disappearing platforms: detect touch and fade
    local player = Players.LocalPlayer
    for _, dp in disappearing do
        dp.part.Touched:Connect(function(hit)
            if dp.gone then return end
            local char = hit.Parent
            if not char then return end
            if char ~= player.Character then return end

            if not dp.touched then
                dp.touched = true
                task.delay(dp.delay, function()
                    dp.gone = true
                    dp.part.Transparency = 1
                    dp.part.CanCollide = false
                    -- Reappear after 3 seconds
                    task.delay(3, function()
                        dp.part.Transparency = dp.originalTransparency
                        dp.part.CanCollide = true
                        dp.gone = false
                        dp.touched = false
                    end)
                end)
            end
        end)
    end

    print("[ObstacleAnimator] Animating", #movingPlatforms, "moving,", #spinners, "spinners,", #disappearing, "disappearing")
end

return ObstacleAnimator
