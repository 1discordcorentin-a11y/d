-- oink.industries
-- lua source: addons/cloud-gaming/lua/cloud-gaming-shit/plugins/ffa/sh_ffa.lua
FFA = FFA or {}

nw.Register "inFFA"
    :Write(net.WriteBool)
    :Read(net.ReadBool)
    :SetPlayer()

nw.Register "ffaLevel"
    :Write(net.WriteUInt, 8)
    :Read(net.ReadUInt, 8)
    :SetPlayer()

nw.Register "ffaXP"
    :Write(net.WriteUInt, 32)
    :Read(net.ReadUInt, 32)
    :SetLocalPlayer()

nw.Register "ffaKills"
    :Write(net.WriteUInt, 32)
    :Read(net.ReadUInt, 32)
    :SetPlayer()

nw.Register "ffaDeaths"
    :Write(net.WriteUInt, 32)
    :Read(net.ReadUInt, 32)
    :SetPlayer()

nw.Register "ffaMatchKills"
    :Write(net.WriteUInt, 16)
    :Read(net.ReadUInt, 16)
    :SetPlayer()

nw.Register "ffaMatchDeaths"
    :Write(net.WriteUInt, 16)
    :Read(net.ReadUInt, 16)
    :SetPlayer()

nw.Register "ffaKillstreak"
    :Write(net.WriteUInt, 16)
    :Read(net.ReadUInt, 16)
    :SetPlayer()

nw.Register "ffaRank"
    :Write(net.WriteString)
    :Read(net.ReadString)
    :SetPlayer()

nw.Register "ffaSelectedWeapon"
    :Write(net.WriteString)
    :Read(net.ReadString)
    :SetPlayer()

nw.Register "ffaInDuel"
    :Write(net.WriteBool)
    :Read(net.ReadBool)
    :SetPlayer()

nw.Register "ffaInAirstrike"
    :Write(net.WriteBool)
    :Read(net.ReadBool)
    :SetPlayer()

nw.Register "ffaHasUAV"
    :Write(net.WriteBool)
    :Read(net.ReadBool)
    :SetLocalPlayer()

nw.Register "ffaSpeedBoost"
    :Write(net.WriteBool)
    :Read(net.ReadBool)
    :SetLocalPlayer()

nw.Register "ffaAirstrikeWeapon"
    :Write(net.WriteUInt, 3)
    :Read(net.ReadUInt, 3)
    :SetLocalPlayer()

local PLAYER = FindMetaTable("Player")

function PLAYER:InFFA()
    return self:GetNetVar("inFFA")
end

function PLAYER:GetFFALevel()
    return self:GetNetVar("ffaLevel") or 1
end

function PLAYER:GetFFAXP()
    return self:GetNetVar("ffaXP") or 0
end

function PLAYER:GetFFAKills()
    return self:GetNetVar("ffaKills") or 0
end

function PLAYER:GetFFADeaths()
    return self:GetNetVar("ffaDeaths") or 0
end

function PLAYER:GetFFAMatchKills()
    return self:GetNetVar("ffaMatchKills") or 0
end

function PLAYER:GetFFAMatchDeaths()
    return self:GetNetVar("ffaMatchDeaths") or 0
end

function PLAYER:GetFFAKillstreak()
    return self:GetNetVar("ffaKillstreak") or 0
end

function PLAYER:GetFFARank()
    return self:GetNetVar("ffaRank") or "User"
end

function PLAYER:GetFFARankColor()
    local rank = self:GetFFARank()
    local rankData = FFA.Config.Ranks[rank]
    if rankData then
        return rankData.color
    end
    return Color(200, 200, 200)
end

function PLAYER:GetFFAKDR()
    local kills = self:GetFFAKills()
    local deaths = self:GetFFADeaths()
    if deaths == 0 then return kills end
    return math.Round(kills / deaths, 2)
end

function PLAYER:HasFFAWeaponUnlocked(class)
    local unlock = FFA.Config.WeaponUnlocks[class]
    if not unlock then return false end
    return self:GetFFALevel() >= unlock.level
end

function PLAYER:GetFFAXPForNextLevel()
    local level = self:GetFFALevel()
    if level >= FFA.Config.XP.MaxLevel then return 0 end
    return FFA.Config.XPPerLevel[level] or 0
end

function PLAYER:GetFFAXPProgress()
    local level = self:GetFFALevel()
    if level >= FFA.Config.XP.MaxLevel then return 100 end

    local currentLevelXP = 0
    if level > 1 then
        currentLevelXP = FFA.Config.XPPerLevel[level - 1] or 0
    end

    local nextLevelXP = FFA.Config.XPPerLevel[level] or 1
    local totalXP = self:GetFFAXP()
    local progressXP = totalXP - currentLevelXP
    local neededXP = nextLevelXP - currentLevelXP

    if neededXP <= 0 then return 100 end
    return math.Clamp(math.floor((progressXP / neededXP) * 100), 0, 100)
end

if SERVER then
    function PLAYER:GetFFAData(key)
        self._ffaData = self._ffaData or {}
        return self._ffaData[key]
    end

    function PLAYER:SetFFAData(key, value)
        self._ffaData = self._ffaData or {}
        self._ffaData[key] = value
        if key == "selectedWeapon" then
            self:SetNetVar("ffaSelectedWeapon", isstring(value) and value or "")
        end
    end
end

if CLIENT then
    function PLAYER:GetFFAData(key)
        if key == "selectedWeapon" then
            local s = self:GetNetVar("ffaSelectedWeapon") or ""
            if s == "" then return nil end
            return s
        end
        return nil
    end
end

local oldOutOfRP = PLAYER.OutOfRP
if oldOutOfRP then
    function PLAYER:OutOfRP()
        return oldOutOfRP(self) or self:GetNetVar("inFFA")
    end
end

if SERVER then
    FFA.ActivePlayers = FFA.ActivePlayers or {}

    function FFA.GetPlayers()
        local result = {}
        for ply in pairs(FFA.ActivePlayers) do
            if IsValid(ply) and ply:InFFA() then
                table.insert(result, ply)
            else
                FFA.ActivePlayers[ply] = nil
            end
        end
        return result
    end
else
    function FFA.GetPlayers()
        local result = {}
        for _, ply in ipairs(player.GetAll()) do
            if IsValid(ply) and ply:InFFA() then
                table.insert(result, ply)
            end
        end
        return result
    end
end

function FFA.IsValidWeapon(class)
    return FFA.Config.WeaponUnlocks[class] ~= nil
end


