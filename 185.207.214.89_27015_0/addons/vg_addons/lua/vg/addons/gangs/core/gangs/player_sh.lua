-- oink.industries
-- lua source: addons/vg_addons/lua/vg/addons/gangs/core/gangs/player_sh.lua
local gangs = vg.addons.gangs

local PLAYER = FindMetaTable('Player')

function PLAYER:GetGang()
    return gangs.getByMember(self:SteamID64())
end

function PLAYER:InGang()
    return self:GetGang() ~= nil
end

function PLAYER:GetGangRank()
    local gang = self:GetGang()
    if not gang then return end

    return gang:GetMemberRank(self:SteamID64())
end

function PLAYER:HasGangPermission(permission)
    local gang = self:GetGang()
    if not gang then return false end

    return gang:HasPermission(self:SteamID64(), permission)
end

function PLAYER:GetGangInfo()
    return vg.nw.getNetVar(self, 'gang')
end

function PLAYER:GetGangName()
    local info = self:GetGangInfo()

    return info and info.name
end

function PLAYER:GetGangColor()
    local info = self:GetGangInfo()

    return vg.color(info and info.color or gangs.config.defaultColor)
end

function PLAYER:GetGangAvatar()
    local info = self:GetGangInfo()

    return info and gangs.normalizeAvatarURL(info.avatar)
end

function PLAYER:GetGangProps()
    local gang = self:GetGang()
    if not gang then return 0 end

    return gang:GetExtraProps(self:SteamID64())
end

function PLAYER:HasGangBlackMarket()
    local gang = self:GetGang()

    return gang ~= nil and gang:HasShopItem(gangs.config.shop.MARKET)
end

