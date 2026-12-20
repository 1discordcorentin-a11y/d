-- oink.industries
-- lua source: addons/[ps]dedshop_v7_5/lua/pointshop/items/trails/present.lua
ITEM.Name = 'Wrapped Present'
ITEM.Price = 1500
ITEM.Material = 'trails/present.vmt'

function ITEM:OnEquip(ply, modifications)
	ply.WPTrail = util.SpriteTrail(ply, 0, modifications.color, false, 15, 1, 4, 0.125, self.Material)
end

function ITEM:OnHolster(ply)
	SafeRemoveEntity(ply.WPTrail)
end

function ITEM:Modify(modifications)
	PS:ShowColorChooser(self, modifications)
end

function ITEM:OnModify(ply, modifications)
	SafeRemoveEntity(ply.WPTrail)
	self:OnEquip(ply, modifications)
end
