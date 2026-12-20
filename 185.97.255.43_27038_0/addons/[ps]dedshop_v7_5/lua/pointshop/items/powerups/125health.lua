-- oink.industries
-- lua source: addons/[ps]dedshop_v7_5/lua/pointshop/items/powerups/125health.lua
ITEM.Name = "125 Health"
ITEM.Enabled = true
ITEM.Price = 10000
ITEM.Model = "models/props_combine/health_charger001.mdl"

function ITEM:OnBuy(pl)
	pl:SetHealth( 125 )
	pl:SetMaxHealth( 125 )
end

function ITEM:OnEquip(pl)
	pl:SetHealth( 125 )
	pl:SetMaxHealth( 125 )
end

function ITEM:OnHolster(pl)
	pl:SetHealth( 100 )
	pl:SetMaxHealth( 100 )
end

function ITEM:OnSell(pl)
	pl:SetHealth( 100 )
	pl:SetMaxHealth( 100 )
end

