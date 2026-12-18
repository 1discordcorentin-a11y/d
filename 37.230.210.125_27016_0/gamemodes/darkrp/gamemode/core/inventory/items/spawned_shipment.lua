-- oink.industries
-- lua source: gamemodes/darkrp/gamemode/core/inventory/items/spawned_shipment.lua
ITEM = {}
ITEM.Name = "Ящик"
ITEM.Class = "spawned_shipment"
ITEM.Description = ""
ITEM.Model = "models/Items/item_item_crate.mdl"
ITEM.Stackable = false
ITEM.DropStack = true
ITEM.DropLimit = 5
function ITEM:GetWeaponClass( wep )
	return wep.GetWeaponClass and wep:GetWeaponClass() or wep.weaponclass
end

function ITEM:GetName( )
	local str
	
	local shipment = rp.shipments[ self.contents ]

	if shipment then
		str = shipment.name
	end

	return str
end

function ITEM:GetDescription( )
	return ''
end

function ITEM:CanPickup( pl, ent )
	return true
end

function ITEM:LimitCheck( pl, class )
	pl.invlimit = pl.invlimit or {}
	
	if pl.invlimit[class] and pl.invlimit[class] >= self.DropLimit then 
		pl:ChatPrint("Вы достигли лимит!")
		return false
	else
		return true
	end 
end
function ITEM:GetWorldModel( )
	return self.Model
end 
function ITEM:SaveData( ent )
	local tab = {}
	tab.Class = ent:GetClass()
	tab.contents = ent.dt.contents
	tab.Count = ent.dt.Count

	return tab
end

function ITEM:LoadData( ent, tab, pl  )
    pl.invlimit = pl.invlimit or {}
	ent:SetContents(tab.contents, tab.Count)
	ent.contents = tab.contents
	ent.ItemOwner = pl
	ent:CPPISetOwner(pl)
	pl.invlimit[ent:GetClass()] = pl.invlimit[ent:GetClass()] and pl.invlimit[ent:GetClass()] + 1 or 1
end

function ITEM:Use( pl, tab, id )
	if rp.ArrestedPlayers[pl:SteamID64()] == true then return false end

	if pl:GetInv()[id].Count > 1 then 
		pl:GetInv()[id].Count = pl:GetInv()[id].Count - 1
	else
		pl:GetInv()[id] = nil
	end

	pl:Give( rp.shipments[ tab.contents ].entity )

end

ITEMS[ITEM.Class] = ITEM

