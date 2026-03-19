--[[
    CosmeticManager.luau
    Handles cosmetic purchases (trails, auras) and equipping
]]

local Shared = game:GetService("ReplicatedStorage"):WaitForChild("Shared")
local GameConfig = require(Shared:WaitForChild("GameConfig"))

local DataManager

local CosmeticManager = {}

function CosmeticManager.Init(dataManager)
    DataManager = dataManager
end

-- Get all available cosmetics with ownership status
function CosmeticManager.GetCatalog(player: Player): any
    local data = DataManager.GetData(player)
    if not data then return {} end

    local catalog = { trails = {}, auras = {} }

    for _, trail in GameConfig.TRAIL_COSTS do
        table.insert(catalog.trails, {
            name = trail.name,
            cost = trail.cost,
            owned = table.find(data.ownedCosmetics, "trail:" .. trail.name) ~= nil,
            equipped = data.equippedTrail == trail.name,
        })
    end

    for _, aura in GameConfig.AURA_COSTS do
        table.insert(catalog.auras, {
            name = aura.name,
            cost = aura.cost,
            owned = table.find(data.ownedCosmetics, "aura:" .. aura.name) ~= nil,
            equipped = data.equippedAura == aura.name,
        })
    end

    return catalog
end

-- Purchase a cosmetic
function CosmeticManager.Purchase(player: Player, cosmeticType: string, cosmeticName: string): (boolean, string)
    local data = DataManager.GetData(player)
    if not data then return false, "Data not loaded." end

    local key = cosmeticType .. ":" .. cosmeticName

    -- Already owned?
    if table.find(data.ownedCosmetics, key) then
        return false, "Already owned!"
    end

    -- Find cost
    local cost = nil
    local list = cosmeticType == "trail" and GameConfig.TRAIL_COSTS or GameConfig.AURA_COSTS
    for _, item in list do
        if item.name == cosmeticName then
            cost = item.cost
            break
        end
    end

    if not cost then return false, "Unknown cosmetic." end
    if data.coins < cost then return false, "Not enough coins!" end

    -- Purchase
    data.coins -= cost
    table.insert(data.ownedCosmetics, key)

    return true, "Purchased " .. cosmeticName .. "!"
end

-- Equip a cosmetic
function CosmeticManager.Equip(player: Player, cosmeticType: string, cosmeticName: string): (boolean, string)
    local data = DataManager.GetData(player)
    if not data then return false, "Data not loaded." end

    local key = cosmeticType .. ":" .. cosmeticName

    if not table.find(data.ownedCosmetics, key) then
        return false, "Not owned!"
    end

    if cosmeticType == "trail" then
        data.equippedTrail = cosmeticName
    elseif cosmeticType == "aura" then
        data.equippedAura = cosmeticName
    else
        return false, "Unknown type."
    end

    return true, "Equipped " .. cosmeticName .. "!"
end

-- Unequip a cosmetic
function CosmeticManager.Unequip(player: Player, cosmeticType: string): boolean
    local data = DataManager.GetData(player)
    if not data then return false end

    if cosmeticType == "trail" then
        data.equippedTrail = nil
    elseif cosmeticType == "aura" then
        data.equippedAura = nil
    end

    return true
end

return CosmeticManager
