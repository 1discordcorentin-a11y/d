-- oink.industries
-- lua source: addons/vg_addons/lua/vg/addons/gangs/core/shop/skin_sh.lua
local gangs = vg.addons.gangs
local PLAYER = FindMetaTable('Player')

gangs.originalPlayerColor = gangs.originalPlayerColor or PLAYER.GetPlayerColor

function PLAYER:GetPlayerColor()
    if self:GetNWBool('vg.gangs.skin') and not self:IsDisguised() then
        local item = gangs.config.getShopItem(gangs.config.shop.SKIN)

        if self:GetModel() == item.model and self:GetGangInfo() then
            return self:GetGangColor():ToVector()
        end
    end

    return gangs.originalPlayerColor(self)
end

