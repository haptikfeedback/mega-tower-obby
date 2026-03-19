--[[
    UIController.luau - All game UI for Mega Tower Obby
]]

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TweenService = game:GetService("TweenService")
local Shared = ReplicatedStorage:WaitForChild("Shared")
local GameConfig = require(Shared:WaitForChild("GameConfig"))
local player = Players.LocalPlayer
local playerGui = player:WaitForChild("PlayerGui")
local Remotes = ReplicatedStorage:WaitForChild("Remotes")
local DataUpdate = Remotes:WaitForChild("DataUpdate")
local Notification = Remotes:WaitForChild("Notification")
local SkipStage = Remotes:WaitForChild("SkipStage")
local GetPlayerData = Remotes:WaitForChild("GetPlayerData")
local PurchaseCosmetic = Remotes:WaitForChild("PurchaseCosmetic")
local EquipCosmetic = Remotes:WaitForChild("EquipCosmetic")
local UnequipCosmetic = Remotes:WaitForChild("UnequipCosmetic")
local GetCatalog = Remotes:WaitForChild("GetCatalog")
local PromptPurchase = Remotes:WaitForChild("PromptPurchase")

local UIController = {}
UIController._data = nil

local function formatNum(n)
    if n >= 1e6 then return string.format("%.1fM", n/1e6)
    elseif n >= 1e3 then return string.format("%.1fK", n/1e3) end
    return tostring(math.floor(n))
end

local function makeBtn(parent, text, size, pos, color)
    local b = Instance.new("TextButton")
    b.Size=size; b.Position=pos; b.BackgroundColor3=color or Color3.fromRGB(60,60,80)
    b.TextColor3=Color3.fromRGB(255,255,255); b.Text=text; b.Font=Enum.Font.GothamBold
    b.TextScaled=true; b.AutoButtonColor=true; b.Parent=parent
    local c=Instance.new("UICorner"); c.CornerRadius=UDim.new(0,8); c.Parent=b
    return b
end

local function makeFrame(parent, size, pos, color)
    local f = Instance.new("Frame")
    f.Size=size; f.Position=pos; f.BackgroundColor3=color or Color3.fromRGB(30,30,45)
    f.BorderSizePixel=0; f.Parent=parent
    local c=Instance.new("UICorner"); c.CornerRadius=UDim.new(0,12); c.Parent=f
    return f
end

function UIController.Init()
    local gui = Instance.new("ScreenGui")
    gui.Name="ObbyUI"; gui.ResetOnSpawn=false; gui.ZIndexBehavior=Enum.ZIndexBehavior.Sibling
    gui.Parent=playerGui; UIController._gui=gui

    -- Stage counter top center
    local sf = makeFrame(gui, UDim2.new(0.2,0,0.06,0), UDim2.new(0.4,0,0.02,0), Color3.fromRGB(40,40,60))
    local sl = Instance.new("TextLabel"); sl.Size=UDim2.new(1,0,1,0); sl.BackgroundTransparency=1
    sl.TextColor3=Color3.fromRGB(255,255,255); sl.Text="Stage 1 / 100"
    sl.Font=Enum.Font.GothamBold; sl.TextScaled=true; sl.Parent=sf
    UIController._stageLabel=sl

    -- Coins top left
    local cf = makeFrame(gui, UDim2.new(0.15,0,0.05,0), UDim2.new(0.02,0,0.02,0), Color3.fromRGB(40,40,60))
    local cl = Instance.new("TextLabel"); cl.Size=UDim2.new(1,0,1,0); cl.BackgroundTransparency=1
    cl.TextColor3=Color3.fromRGB(255,215,0); cl.Text="0"; cl.Font=Enum.Font.GothamBold
    cl.TextScaled=true; cl.Parent=cf
    UIController._coinLabel=cl

    -- Skip button
    local skipB = makeBtn(gui, "Skip", UDim2.new(0.08,0,0.04,0), UDim2.new(0.9,0,0.02,0), Color3.fromRGB(120,60,60))
    skipB.MouseButton1Click:Connect(function()
        local ok = SkipStage:InvokeServer()
        if not ok then UIController.ShowNotif("Need skip pass!") end
    end)

    -- Shop button
    local shopB = makeBtn(gui, "Shop", UDim2.new(0.08,0,0.04,0), UDim2.new(0.02,0,0.1,0), Color3.fromRGB(70,70,40))
    UIController._buildShop(gui, shopB)

    -- Cosmetics button
    local cosB = makeBtn(gui, "Cosmetics", UDim2.new(0.08,0,0.04,0), UDim2.new(0.02,0,0.15,0), Color3.fromRGB(70,40,70))
    UIController._buildCosmetics(gui, cosB)

    -- Notification label
    local nl = Instance.new("TextLabel"); nl.Size=UDim2.new(0.4,0,0.05,0); nl.Position=UDim2.new(0.3,0,0.3,0)
    nl.BackgroundColor3=Color3.fromRGB(30,30,50); nl.BackgroundTransparency=0.3
    nl.TextColor3=Color3.fromRGB(255,255,255); nl.Text=""; nl.Font=Enum.Font.GothamBold
    nl.TextScaled=true; nl.Visible=false; nl.Parent=gui
    local nc=Instance.new("UICorner"); nc.CornerRadius=UDim.new(0,8); nc.Parent=nl
    UIController._notifLabel=nl

    DataUpdate.OnClientEvent:Connect(function(d) UIController._data=d; UIController.Refresh() end)
    Notification.OnClientEvent:Connect(function(m) UIController.ShowNotif(m) end)
    task.spawn(function()
        local d = GetPlayerData:InvokeServer()
        if d then UIController._data=d; UIController.Refresh() end
    end)
end

function UIController._buildShop(gui, toggle)
    local p = makeFrame(gui, UDim2.new(0.3,0,0.5,0), UDim2.new(0.35,0,-0.55,0), Color3.fromRGB(25,30,40))
    p.ClipsDescendants=true
    local t=Instance.new("TextLabel"); t.Size=UDim2.new(1,0,0.08,0); t.BackgroundTransparency=1
    t.TextColor3=Color3.fromRGB(255,215,0); t.Text="Shop"; t.Font=Enum.Font.GothamBold; t.TextScaled=true; t.Parent=p
    local s=Instance.new("ScrollingFrame"); s.Size=UDim2.new(0.95,0,0.88,0); s.Position=UDim2.new(0.025,0,0.1,0)
    s.BackgroundTransparency=1; s.ScrollBarThickness=6; s.CanvasSize=UDim2.new(0,0,2,0); s.Parent=p
    local l=Instance.new("UIListLayout"); l.Padding=UDim.new(0,6); l.Parent=s

    for key, pass in GameConfig.GAME_PASSES do
        local b=makeBtn(s, key.." R$"..pass.robuxPrice, UDim2.new(0.95,0,0,40), UDim2.new(0,0,0,0), Color3.fromRGB(50,60,80))
        b.MouseButton1Click:Connect(function() PromptPurchase:FireServer("GamePass",key) end)
    end
    for key, prod in GameConfig.DEV_PRODUCTS do
        local b=makeBtn(s, prod.description.." R$"..prod.robuxPrice, UDim2.new(0.95,0,0,35), UDim2.new(0,0,0,0), Color3.fromRGB(50,80,50))
        b.MouseButton1Click:Connect(function() PromptPurchase:FireServer("DevProduct",key) end)
    end

    local open=false
    toggle.MouseButton1Click:Connect(function()
        open=not open
        local tp=open and UDim2.new(0.35,0,0.2,0) or UDim2.new(0.35,0,-0.55,0)
        TweenService:Create(p, TweenInfo.new(0.3), {Position=tp}):Play()
    end)
end

function UIController._buildCosmetics(gui, toggle)
    local p = makeFrame(gui, UDim2.new(0.3,0,0.6,0), UDim2.new(-0.31,0,0.2,0), Color3.fromRGB(25,25,40))
    p.ClipsDescendants=true
    local s=Instance.new("ScrollingFrame"); s.Size=UDim2.new(0.95,0,0.94,0); s.Position=UDim2.new(0.025,0,0.05,0)
    s.BackgroundTransparency=1; s.ScrollBarThickness=6; s.CanvasSize=UDim2.new(0,0,3,0); s.Parent=p
    local l=Instance.new("UIListLayout"); l.Padding=UDim.new(0,6); l.Parent=s
    UIController._cosScroll=s

    local open=false
    toggle.MouseButton1Click:Connect(function()
        open=not open
        local tp=open and UDim2.new(0.02,0,0.2,0) or UDim2.new(-0.31,0,0.2,0)
        TweenService:Create(p, TweenInfo.new(0.3), {Position=tp}):Play()
        if open then UIController._refreshCos() end
    end)
end

function UIController._refreshCos()
    local s=UIController._cosScroll; if not s then return end
    for _,c in s:GetChildren() do if not c:IsA("UIListLayout") then c:Destroy() end end
    local cat = GetCatalog:InvokeServer(); if not cat then return end

    for _,trail in cat.trails or {} do
        local txt=trail.name..(trail.owned and (trail.equipped and " [ON]" or " [own]") or (" "..trail.cost.."c"))
        local col=trail.equipped and Color3.fromRGB(60,120,60) or (trail.owned and Color3.fromRGB(60,60,80) or Color3.fromRGB(80,40,40))
        local b=makeBtn(s, txt, UDim2.new(0.95,0,0,32), UDim2.new(0,0,0,0), col)
        b.MouseButton1Click:Connect(function()
            if trail.equipped then UnequipCosmetic:InvokeServer("trail")
            elseif trail.owned then EquipCosmetic:InvokeServer("trail",trail.name)
            else local ok,m=PurchaseCosmetic:InvokeServer("trail",trail.name); UIController.ShowNotif(m or "") end
            task.wait(0.2); UIController._refreshCos()
        end)
    end
    for _,aura in cat.auras or {} do
        local txt=aura.name..(aura.owned and (aura.equipped and " [ON]" or " [own]") or (" "..aura.cost.."c"))
        local col=aura.equipped and Color3.fromRGB(60,120,60) or (aura.owned and Color3.fromRGB(60,60,80) or Color3.fromRGB(80,40,40))
        local b=makeBtn(s, txt, UDim2.new(0.95,0,0,32), UDim2.new(0,0,0,0), col)
        b.MouseButton1Click:Connect(function()
            if aura.equipped then UnequipCosmetic:InvokeServer("aura")
            elseif aura.owned then EquipCosmetic:InvokeServer("aura",aura.name)
            else local ok,m=PurchaseCosmetic:InvokeServer("aura",aura.name); UIController.ShowNotif(m or "") end
            task.wait(0.2); UIController._refreshCos()
        end)
    end
end

function UIController.ShowNotif(msg)
    local l=UIController._notifLabel; if not l then return end
    l.Text=msg; l.Visible=true; l.BackgroundTransparency=0.3; l.TextTransparency=0
    task.delay(3, function()
        if l.Text==msg then
            local tw=TweenService:Create(l, TweenInfo.new(0.5), {BackgroundTransparency=1, TextTransparency=1})
            tw:Play(); tw.Completed:Connect(function() if l.Text==msg then l.Visible=false end end)
        end
    end)
end

function UIController.Refresh()
    local d=UIController._data; if not d then return end
    if UIController._stageLabel then UIController._stageLabel.Text="Stage "..math.min(d.currentStage,100).." / 100" end
    if UIController._coinLabel then UIController._coinLabel.Text=formatNum(d.coins).." coins" end
end

return UIController
