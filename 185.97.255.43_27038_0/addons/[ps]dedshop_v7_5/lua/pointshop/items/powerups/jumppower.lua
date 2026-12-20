-- oink.industries
-- lua source: addons/[ps]dedshop_v7_5/lua/pointshop/items/powerups/jumppower.lua
ITEM.Name = "Super jump"
ITEM.Enabled = true
ITEM.Price = 100000
ITEM.Model = "models/props_junk/Shoe001a.mdl"

function ITEM:OnBuy(ply)
	 ply:SetJumpPower( 400 )
	 ply:SetJumpPower( 400 )
end

function ITEM:OnEquip(ply)
	 ply:SetJumpPower( 400 )
	 ply:SetJumpPower( 400 )
end

function ITEM:OnHolster(ply)
	 ply:SetJumpPower( 200 )
	 ply:SetJumpPower( 200 )
end

function ITEM:OnSell(ply)
	 ply:SetJumpPower( 200 )
	 ply:SetJumpPower( 200 )
end

