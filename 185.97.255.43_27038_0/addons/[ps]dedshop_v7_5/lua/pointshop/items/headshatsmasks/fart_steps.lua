-- oink.industries
-- lua source: addons/[ps]dedshop_v7_5/lua/pointshop/items/headshatsmasks/fart_steps.lua

ITEM.Name = "Пердящие шаги"
ITEM.Price = 1000
ITEM.Model = "models/props_junk/garbage_bag001a.mdl"
function ITEM:OnEquip(ply) ply.PointShop_FartSteps = true end
function ITEM:OnHolster(ply) ply.PointShop_FartSteps = false end

