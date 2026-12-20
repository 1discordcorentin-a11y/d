-- oink.industries
-- lua source: addons/fishing_mod_2673488164/lua/fishing_mod/sh_init.lua
-- ============================================================================
-- IRONCLAD FISHING MOD V2.0 — SHARED CONFIG, TITLES, RARITIES & BAITS
-- ============================================================================
fishingmod = fishingmod or {}

-- Цены апгрейдов в поинтах DedShop (сбалансировано под новую экономику)
fishingmod.RodLengthPrice    = 250
fishingmod.MaxRodLength      = 30

fishingmod.StringLengthPrice = 180
fishingmod.MaxStringLength   = 50

fishingmod.ReelSpeedPrice    = 250
fishingmod.MaxReelSpeed      = 100

fishingmod.HookForcePrice    = 200
fishingmod.MaxHookForce      = 50

fishingmod.Rarities = {
    common    = { name = "Обычный",     col = Color(190, 200, 220) },
    uncommon  = { name = "Необычный",   col = Color(72, 235, 145) },
    rare      = { name = "Редкий",      col = Color(0, 210, 255) },
    epic      = { name = "Эпический",   col = Color(186, 104, 255) },
    legendary = { name = "Легендарный", col = Color(255, 198, 48) },
    mythic    = { name = "Мифический",  col = Color(255, 68, 108) },
}

function fishingmod.GetFisherTitle(lvl)
    local l = tonumber(lvl) or 0
    if l >= 50 then return "Легенда Дедушки" end
    if l >= 40 then return "Повелитель морей" end
    if l >= 30 then return "Охотник глубин" end
    if l >= 20 then return "Мастер спиннинга" end
    if l >= 10 then return "Опытный рыбак" end
    if l >= 5  then return "Любитель клёва" end
    return "Новичок с поплавком"
end

function fishingmod.GetEconMult()
    if _G.Ironclad and _G.Ironclad.GetEconomyMultiplier then
        return math.Clamp(tonumber(_G.Ironclad.GetEconomyMultiplier()) or 1.0, 0.1, 5.0)
    end
    return 1.0
end

local PLAYER = FindMetaTable("Player")

function PLAYER:GetFishingRod()
    return IsValid(self:GetNWEntity("fishing rod")) and self:GetNWEntity("fishing rod") or false
end

function fishingmod.FriedToColor(amount)
    local a = tonumber(amount) or 0
    local colorvalue = math.Clamp(a / 800 * -255 + 255, 0, 255)
    local redvalue   = math.Clamp(a / 1000 * -255 + 255, 0, 255)
    return redvalue, colorvalue, colorvalue, 255
end

local pow  = 1.45
local mult = 120

function fishingmod.ExpToLevel(exp)
    local e = math.max(0, tonumber(exp) or 0)
    return math.min(50, math.floor((e / mult) ^ (1 / pow)))
end

function fishingmod.LevelToExp(level)
    local l = math.max(0, tonumber(level) or 0)
    return math.floor((l ^ pow) * mult)
end

function fishingmod.ExpLeft(exp, level)
    local e = math.max(0, tonumber(exp) or 0)
    if level then return math.max(0, fishingmod.LevelToExp(level) - e) end
    return math.max(0, fishingmod.LevelToExp(fishingmod.ExpToLevel(e) + 1) - e)
end

function fishingmod.PercentToNextLevel(exp)
    local e = math.max(0, tonumber(exp) or 0)
    local curLvl = fishingmod.ExpToLevel(e)
    if curLvl >= 50 then return 100 end
    local lo = fishingmod.LevelToExp(curLvl)
    local hi = fishingmod.LevelToExp(curLvl + 1)
    if hi <= lo then return 100 end
    return math.Clamp(math.floor(((e - lo) / (hi - lo)) * 100), 0, 100)
end

fishingmod.BaitTable = {}

for key, catch in pairs(fishingmod.CatchTable or {}) do
    if type(catch.bait) == "table" and #catch.bait > 0 then
        local basePrice = math.max(15, math.floor((tonumber(catch.value) or 40) * 0.25))
        fishingmod.BaitTable[key] = {
            price      = basePrice,
            models     = catch.bait,
            multiplier = 1,
            rarity     = catch.rarity or "common",
        }
    end
end

