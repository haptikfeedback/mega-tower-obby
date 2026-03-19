--[[
    StageBuilder.luau
    Procedurally generates obby stages in the workspace
]]

local Shared = game:GetService("ReplicatedStorage"):WaitForChild("Shared")
local GameConfig = require(Shared:WaitForChild("GameConfig"))
local StageData = require(Shared:WaitForChild("StageData"))

local StageBuilder = {}

local function createPart(parent, name, size, position, color, anchored, canCollide)
    local part = Instance.new("Part")
    part.Name = name
    part.Size = size
    part.Position = position
    part.Color = color
    part.Anchored = anchored ~= false
    part.CanCollide = canCollide ~= false
    part.Material = Enum.Material.SmoothPlastic
    part.TopSurface = Enum.SurfaceType.Smooth
    part.BottomSurface = Enum.SurfaceType.Smooth
    part.Parent = parent
    return part
end

local function createKillBrick(parent, size, position, color)
    local part = createPart(parent, "KillBrick", size, position, color, true, true)
    part.Material = Enum.Material.Neon
    local tag = Instance.new("BoolValue")
    tag.Name = "IsKillBrick"
    tag.Value = true
    tag.Parent = part
    return part
end

local function createCheckpoint(parent, stageNum, position, biome)
    local cp = Instance.new("SpawnLocation")
    cp.Name = "Checkpoint_" .. stageNum
    cp.Size = Vector3.new(10, 1, 10)
    cp.Position = position
    cp.Color = biome.color
    cp.Anchored = true
    cp.CanCollide = true
    cp.Material = Enum.Material.SmoothPlastic
    cp.TopSurface = Enum.SurfaceType.Smooth
    cp.Neutral = false
    cp.AllowTeamChangeOnTouch = false
    cp.Parent = parent

    local sv = Instance.new("IntValue")
    sv.Name = "StageNumber"
    sv.Value = stageNum
    sv.Parent = cp

    local bb = Instance.new("BillboardGui")
    bb.Size = UDim2.new(4, 0, 2, 0)
    bb.StudsOffset = Vector3.new(0, 4, 0)
    bb.AlwaysOnTop = false
    bb.Parent = cp

    local lbl = Instance.new("TextLabel")
    lbl.Size = UDim2.new(1, 0, 1, 0)
    lbl.BackgroundTransparency = 1
    lbl.TextColor3 = Color3.fromRGB(255, 255, 255)
    lbl.TextStrokeTransparency = 0.5
    lbl.Text = "Stage " .. stageNum
    lbl.Font = Enum.Font.GothamBold
    lbl.TextScaled = true
    lbl.Parent = bb

    return cp
end

local function buildObstacles(folder, stageNum, startPos, biome, diff)
    local tier = StageData.DifficultyTiers[diff]
    if not tier then return startPos end

    local rng = Random.new(stageNum * 12345)
    local pos = startPos
    local count = rng:NextInteger(3, 5 + math.floor(stageNum / 10))

    for i = 1, count do
        local ot = tier.obstacles[rng:NextInteger(1, #tier.obstacles)]

        if ot == "platform" then
            pos = pos + Vector3.new(rng:NextNumber(-6,6), rng:NextNumber(0,3), rng:NextNumber(8, tier.gapRange[2]))
            local sz = tier.platformSize + Vector3.new(rng:NextNumber(-1,1), 0, rng:NextNumber(-1,1))
            createPart(folder, "Plat_"..i, sz, pos, biome.color)

        elseif ot == "moving_platform" then
            pos = pos + Vector3.new(rng:NextNumber(-4,4), rng:NextNumber(0,2), rng:NextNumber(8, tier.gapRange[2]))
            local p = createPart(folder, "MovPlat_"..i, tier.platformSize, pos, biome.color)
            local mv = Instance.new("Vector3Value"); mv.Name="MoveDirection"; mv.Value=Vector3.new(rng:NextNumber(-8,8),0,0); mv.Parent=p
            local sp = Instance.new("NumberValue"); sp.Name="MoveSpeed"; sp.Value=tier.speed*rng:NextNumber(0.5,1.5); sp.Parent=p

        elseif ot == "spinner" then
            pos = pos + Vector3.new(0, rng:NextNumber(1,3), rng:NextNumber(6,10))
            createPart(folder, "SpinBase_"..i, Vector3.new(12,1,12), pos-Vector3.new(0,1,0), biome.color)
            local s = createKillBrick(folder, Vector3.new(14,2,2), pos+Vector3.new(0,2,0), biome.killColor)
            s.Name = "Spinner_"..i
            local st = Instance.new("NumberValue"); st.Name="SpinSpeed"; st.Value=tier.speed*rng:NextNumber(0.3,1.0); st.Parent=s

        elseif ot == "disappearing" then
            pos = pos + Vector3.new(rng:NextNumber(-3,3), rng:NextNumber(0,2), rng:NextNumber(6,10))
            local p = createPart(folder, "Disap_"..i, tier.platformSize, pos, biome.color)
            p.Transparency = 0.2
            local dt = Instance.new("NumberValue"); dt.Name="DisappearDelay"; dt.Value=rng:NextNumber(1.0,2.5); dt.Parent=p

        elseif ot == "thin_beam" then
            pos = pos + Vector3.new(0, rng:NextNumber(0,2), rng:NextNumber(6,10))
            local bl = rng:NextNumber(8,16)
            createPart(folder, "Beam_"..i, Vector3.new(1.5,1,bl), pos, biome.color)
            pos = pos + Vector3.new(0, 0, bl/2)

        elseif ot == "lava_gap" then
            pos = pos + Vector3.new(0, 0, rng:NextNumber(4,8))
            createKillBrick(folder, Vector3.new(12,1,8), pos-Vector3.new(0,5,0), biome.killColor)
            pos = pos + Vector3.new(0, 0, rng:NextNumber(6, tier.gapRange[2]))
            createPart(folder, "Land_"..i, tier.platformSize, pos, biome.color)

        elseif ot == "wall_jump" then
            pos = pos + Vector3.new(0, rng:NextNumber(4,8), rng:NextNumber(4,8))
            createPart(folder, "WL_"..i, Vector3.new(1,12,4), pos+Vector3.new(-3,0,0), biome.color)
            createPart(folder, "WR_"..i, Vector3.new(1,12,4), pos+Vector3.new(3,0,0), biome.color)
            pos = pos + Vector3.new(0, 6, 0)
            createPart(folder, "WT_"..i, Vector3.new(8,2,4), pos, biome.color)

        elseif ot == "dropper" then
            pos = pos + Vector3.new(0, -rng:NextNumber(8,15), rng:NextNumber(4,8))
            createPart(folder, "Drop_"..i, Vector3.new(6,2,6), pos, biome.color)
            createKillBrick(folder, Vector3.new(20,1,20), pos-Vector3.new(0,1,0), biome.killColor)
        end
    end
    return pos
end

function StageBuilder.BuildAll()
    local stagesFolder = Instance.new("Folder")
    stagesFolder.Name = "Stages"
    stagesFolder.Parent = workspace

    local pos = Vector3.new(0, GameConfig.STAGE_BASE_Y, 0)

    for n = 1, GameConfig.TOTAL_STAGES do
        local biome = StageData.GetBiome(n)
        local diff = StageData.GetDifficulty(n)
        local sf = Instance.new("Folder"); sf.Name = "Stage_"..n; sf.Parent = stagesFolder
        createCheckpoint(sf, n, pos, biome)
        buildObstacles(sf, n, pos + Vector3.new(0,0,8), biome, diff)
        pos = Vector3.new(0, pos.Y + GameConfig.STAGE_HEIGHT_INCREMENT, 0)
    end

    -- Victory platform
    local vp = createPart(stagesFolder, "Victory", Vector3.new(20,2,20), pos, Color3.fromRGB(255,215,0))
    vp.Material = Enum.Material.Neon
    local bb = Instance.new("BillboardGui"); bb.Size=UDim2.new(8,0,4,0); bb.StudsOffset=Vector3.new(0,6,0); bb.AlwaysOnTop=true; bb.Parent=vp
    local lbl = Instance.new("TextLabel"); lbl.Size=UDim2.new(1,0,1,0); lbl.BackgroundTransparency=1; lbl.TextColor3=Color3.fromRGB(255,215,0)
    lbl.TextStrokeTransparency=0; lbl.Text="CONGRATULATIONS!\nYou beat all 100 stages!"; lbl.Font=Enum.Font.GothamBold; lbl.TextScaled=true; lbl.Parent=bb

    print("[StageBuilder] Built " .. GameConfig.TOTAL_STAGES .. " stages!")
end

return StageBuilder
