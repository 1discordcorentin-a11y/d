-- oink.industries
-- lua source: addons/[ps]dedshop_v7_5/lua/pointshop/items/followers/le_boat.lua
ITEM.Name = 'Le Boat'
ITEM.Price = 1000
ITEM.Model = 'models/props_canal/boat002b.mdl'
ITEM.Follower = 'boat'

function ITEM:OnEquip(ply, modifications)
	ply:Fo_CreateFollower( self.Follower )
end

function ITEM:OnHolster(ply)
	ply:Fo_RemoveFollower( self.Follower )
end
