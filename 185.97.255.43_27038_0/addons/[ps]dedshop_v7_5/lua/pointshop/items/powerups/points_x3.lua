-- oink.industries
-- lua source: addons/[ps]dedshop_v7_5/lua/pointshop/items/powerups/points_x3.lua

ITEM.Name = "x3 поинты за убийство"
ITEM.Price = 50000
ITEM.Model = "models/props_lab/reciever01b.mdl"
function ITEM:OnEquip(ply) ply.PS_PointMultiplier = 3 end
function ITEM:OnHolster(ply) ply.PS_PointMultiplier = nil end

