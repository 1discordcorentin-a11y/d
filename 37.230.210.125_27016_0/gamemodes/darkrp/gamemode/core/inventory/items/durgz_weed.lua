-- oink.industries
-- lua source: gamemodes/darkrp/gamemode/core/inventory/items/durgz_weed.lua
ITEM = {}
ITEM.Name = "Марихуана"
ITEM.Class = "durgz_weed"
ITEM.Description = ""
ITEM.Model = "models/katharsmodels/contraband/zak_wiet/zak_wiet.mdl"
ITEM.Base = "drug_base"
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
	return ''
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
	return tab
end

function ITEM:GetWorldModel( )
	return self.Model
end 

function ITEM:LoadData( ent, tab, pl  )
    ent.ItemOwner = pl
    pl.invlimit = pl.invlimit or {}
	ent:SetModel(self.Model)
	pl.invlimit[ent:GetClass()] = pl.invlimit[ent:GetClass()] and pl.invlimit[ent:GetClass()] + 1 or 1
end

ITEMS[ITEM.Class] = ITEM
