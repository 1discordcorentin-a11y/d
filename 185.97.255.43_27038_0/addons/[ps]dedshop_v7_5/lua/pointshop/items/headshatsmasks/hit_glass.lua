-- oink.industries
-- lua source: addons/[ps]dedshop_v7_5/lua/pointshop/items/headshatsmasks/hit_glass.lua

ITEM.Name = "Эффект попадания: Стекло"
ITEM.Price = 1200
ITEM.Model = "models/props_junk/garbage_glassbottle003a.mdl"
function ITEM:OnEquip(ply) ply.PointShop_HitEffect = "GlassImpact" end
function ITEM:OnHolster(ply) ply.PointShop_HitEffect = nil end

