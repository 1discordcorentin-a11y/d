-- oink.industries
-- lua source: gamemodes/darkrp/gamemode/core/inventory/items/foods.lua
ITEM = {}
ITEM.Name = "Foods"
ITEM.Class = "foods"
ITEM.Description = ""
ITEM.Model = "models/props_junk/garbage_takeoutcarton001a.mdl"
ITEM.Base = "base_rp"
ITEM.Stackable = true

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

function ITEM:SaveData( ent )
	local tab = {}
	tab.Class = ent:GetClass()
	return tab
end

function ITEM:GetWorldModel( )
	return self.Model
end 

function ITEM:LoadData( ent, tab  )
	ent:SetModel(self.Model)
end


ITEMS[ITEM.Class] = ITEM
