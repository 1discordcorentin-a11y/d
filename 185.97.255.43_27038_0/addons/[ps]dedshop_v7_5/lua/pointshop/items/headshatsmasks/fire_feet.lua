-- oink.industries
-- lua source: addons/[ps]dedshop_v7_5/lua/pointshop/items/headshatsmasks/fire_feet.lua

ITEM.Name = "Искровые шаги"
ITEM.Price = 2500
ITEM.Model = "models/props_junk/flare.mdl"
function ITEM:OnEquip(ply) ply.PointShop_FireFeet = true end
function ITEM:OnHolster(ply) ply.PointShop_FireFeet = false end

