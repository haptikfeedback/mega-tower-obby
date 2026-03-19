--[[
    Types.luau
    Type definitions for Mega Tower Obby
]]

export type PlayerData = {
    currentStage: number,
    highestStage: number,
    coins: number,
    ownedCosmetics: { string },
    equippedTrail: string?,
    equippedAura: string?,
    stageTimes: { [string]: number },   -- best time per stage
    dailyChallenges: { DailyChallenge },
    lastDailyLogin: number,
    gamePasses: { string },
    joinDate: number,
    lastSave: number,
    skipsRemaining: number,  -- for SkipOne dev product
}

export type DailyChallenge = {
    id: string,
    description: string,
    target: number,
    progress: number,
    completed: boolean,
    reward: number,
}

export type CosmeticDef = {
    name: string,
    cost: number,
    color: Color3?,
}

return nil
