-- oink.industries
-- lua source: addons/[ps]dedshop_v7_5/lua/pointshop/items/headshatsmasks/hit_metal.lua

ITEM.Name = "Эффект попадания: Искры"
ITEM.Price = 1200
ITEM.Model = "models/props_c17/oildrum001.mdl"
function ITEM:OnEquip(ply) ply.PointShop_HitEffect = "MetalSpark" end
function ITEM:OnHolster(ply) ply.PointShop_HitEffect = nil end

