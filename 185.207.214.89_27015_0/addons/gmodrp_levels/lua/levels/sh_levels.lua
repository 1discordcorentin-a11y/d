-- oink.industries
-- lua source: addons/gmodrp_levels/lua/levels/sh_levels.lua
local function writeLevelNum(v, bits)
    if v == nil then
        net.WriteBool(false)
        return
    end

    net.WriteBool(true)
    net.WriteUInt(math.floor(math.Clamp(v, 0, 2 ^ bits - 1)), bits)
end

local function readLevelNum(bits)
    if not net.ReadBool() then return end

    return net.ReadUInt(bits)
end

nw.Register('PlayerLevel')
    :Write(function(v)
        v = v or {}

        writeLevelNum(v.level, 16)
        writeLevelNum(v.exp, 32)
        writeLevelNum(v.minutes, 24)
        writeLevelNum(v.claimed, 16)

        if v.nextGiveTime == nil then
            net.WriteBool(false)
        else
            net.WriteBool(true)
            net.WriteFloat(v.nextGiveTime)
        end
    end)
    :Read(function()
        local level = readLevelNum(16)
        local exp = readLevelNum(32)
        local minutes = readLevelNum(24)
        local claimed = readLevelNum(16)
        local nextGiveTime = net.ReadBool() and net.ReadFloat() or nil

        return {
            level = level,
            exp = exp,
            minutes = minutes,
            claimed = claimed,
            nextGiveTime = nextGiveTime,
        }
    end)
    :SetPlayer()

/*
    {
        level = 1, // текущий
        exp = 30, // опыт
        minutes = 0, // наиграно минут
        claimed = 60, // уровень до которого пользователь забрал награды
    }
*/

---@class Player
local meta = FindMetaTable('Player')

function meta:GetLevelData()
    return self:GetNetVar('PlayerLevel') or {}
end

function meta:GetLevel()
    return self:GetLevelData().level or 1
end

function meta:AddLuckyFuel(n)
    self:SetPData( 'PlayerLuckyFuel', self:GetPData( 'PlayerLuckyFuel', 0 ) + n )
end

---@class Levels
LEVELS = LEVELS or {
}
LEVELS.config = LEVELS.config or {}
LEVELS.config.awards = LEVELS.config.awards or {}

---Создание награды для уровня
---@param level number Уровень для которого создается награда
---@param awards table Список объектов наград
---@param main_award? table Необязательный параметр ( объект главной награды, будет показываться на всю карточку )
function LEVELS:CreateAward(level, awards, main_award)
    self.config.awards[level] = {
        index = level,
        awards = awards,
        main_award = main_award
    }
end

function LEVELS:GetAwards()
    return self.config.awards
end

function LEVELS:IsNightTime()
    local hour = tonumber(os.date("%H"))
    return hour >= 22 or hour < 7
end

-- расчёт опыта для уровня
function LEVELS:GetNeededExp(level)
    if level <= 20 then
        return 300 + (level - 1) * 68
    else
        local base = 300 + (20 - 1) * 68 -- 1582
        local growth = 1.065
        return math.floor(base * (growth ^ (level - 20)))
    end
end

function LEVELS:GetPropExp(pl)
    if not IsValid(pl) then return 0 end
    local step = self.config.exp_per_props_step or 0
    if step <= 0 then return 0 end
    local exp = math.floor((pl:GetPropCount() or 0) / step) * (self.config.exp_per_props or 0)
    local max = self.config.exp_per_props_max or 0
    if max > 0 then exp = math.min(exp, max) end
    return exp
end

-- расчёт цены для уровней
function LEVELS:GetLevelBuyCost(startLevel, count)
    local cost = 0

    for i = 1, count do
        local lvl = startLevel + i
        if lvl <= 19 then
            cost = cost + 500
        elseif lvl <= 49 then
            cost = cost + 750
        elseif lvl <= 69 then
            cost = cost + 1000
        elseif lvl <= 89 then
            cost = cost + 1250
        elseif lvl <= 99 then
            cost = cost + 1500
        else
            cost = cost + 3000
        end
    end

    return cost
end

function LEVELS:GetTickExp(pl)
    local amount = (self.config.exp_per_minute or 10) * 10
    local tier = SERVER and pl.MB_TierXP or pl:GetNWBool("MB_XP")
    if tier and self:IsNightTime() then
        amount = amount * 3
    elseif tier or self:IsNightTime() then
        amount = amount * 2
    end
    return amount + self:GetPropExp(pl)
end

