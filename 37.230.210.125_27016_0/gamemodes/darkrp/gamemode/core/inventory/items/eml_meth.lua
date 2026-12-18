-- oink.industries
-- lua source: gamemodes/darkrp/gamemode/core/inventory/items/eml_meth.lua
ITEM = {}
ITEM.Name = "Кристальный мет"
ITEM.Class = "eml_meth"
ITEM.Description = ""
ITEM.Model = "models/props_junk/rock001a.mdl"
ITEM.Base = "base_darkrp"
ITEM.Stackable = true
ITEM.DropLimit = 5
function ITEM:GetWeaponClass( )
	return wep.GetWeaponClass and wep:GetWeaponClass() or wep.weaponclass
end
 
function ITEM:GetName( )
	local name = self.Name
	return name
end

function ITEM:GetDescription( )
	return self.Amount .. " кг"
end

function ITEM:CanPickup( pl, ent )
	return true
end

function ITEM:CanDrop( pl )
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

function ITEM:SaveData( ent )
	local tab = {}
	tab.Class = ent:GetClass()
	tab.Amount = ent:GetNWInt("amount")
	return tab
end

function ITEM:GetWorldModel( )
	return self.Model
end 

function ITEM:LoadData( ent, tab, pl  )
    pl.invlimit = pl.invlimit or {}
	ent:SetModel(self.Model)
	ent.ItemOwner = pl
	pl.invlimit[ent:GetClass()] = pl.invlimit[ent:GetClass()] and pl.invlimit[ent:GetClass()] + 1 or 1
	timer.Simple( 0, function() 
		ent:SetNWInt("amount",tab.Amount) 
	end )
	
end


ITEMS[ITEM.Class] = ITEM
