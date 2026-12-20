-- oink.industries
-- lua source: addons/[ps]dedshop_v7_5/lua/pointshop/items/headshatsmasks/emoji_blood.lua

ITEM.Name = "Эффект попадания:Шары"
ITEM.Price = 1500
ITEM.Model = "models/props_lab/jar01a.mdl"
function ITEM:OnEquip(ply) ply.PointShop_EmojiBlood = true end
function ITEM:OnHolster(ply) ply.PointShop_EmojiBlood = false end

