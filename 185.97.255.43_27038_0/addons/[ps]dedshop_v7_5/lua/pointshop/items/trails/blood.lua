-- oink.industries
-- lua source: addons/[ps]dedshop_v7_5/lua/pointshop/items/trails/blood.lua
ITEM.Name = 'Blood Trail'
ITEM.Price = 1000
ITEM.Material = 'trails/blood.vmt'

function ITEM:OnEquip(ply, modifications)
	ply.blood = util.SpriteTrail(ply, 0, modifications.color, false, 15, 1, 4, 0.125, self.Material)
end

function ITEM:OnHolster(ply)
	SafeRemoveEntity(ply.blood)
end

function ITEM:Modify(modifications)
	PS:ShowColorChooser(self, modifications)
end

function ITEM:OnModify(ply, modifications)
	SafeRemoveEntity(ply.blood)
	self:OnEquip(ply, modifications)
end
