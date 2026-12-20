-- oink.industries
-- lua source: addons/[ps]dedshop_v7_5/lua/pointshop/items/powerups/100armor.lua
ITEM.Name = "100 armor"
ITEM.Enabled = true
ITEM.Price = 10000
ITEM.Model = "models/items/battery.mdl"

function ITEM:OnBuy(pl)
	pl:SetArmor( 100 )
end

function ITEM:OnEquip(pl)
	pl:SetArmor( 100 )
end

function ITEM:OnHolster(pl)
	pl:SetArmor( 0 )
end

function ITEM:OnSell(pl)
	pl:SetArmor( 0 )
end

