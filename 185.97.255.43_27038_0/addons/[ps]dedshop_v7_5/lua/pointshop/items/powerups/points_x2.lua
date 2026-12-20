-- oink.industries
-- lua source: addons/[ps]dedshop_v7_5/lua/pointshop/items/powerups/points_x2.lua

ITEM.Name = "x2 поинты за убийство"
ITEM.Price = 25000
ITEM.Model = "models/props_lab/reciever01b.mdl"
function ITEM:OnEquip(ply) ply.PS_PointMultiplier = 2 end
function ITEM:OnHolster(ply) ply.PS_PointMultiplier = nil end

