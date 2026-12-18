-- oink.industries
-- lua source: gamemodes/darkrp/gamemode/core/inventory/items/spawned_weapon.lua
ITEM = {}
ITEM.Name = "Оружие"
ITEM.Class = "spawned_weapon"
ITEM.Description = ""
ITEM.Model = "models/weapons/w_pistol.mdl"
ITEM.Base = "base_darkrp"
ITEM.Stackable = true
ITEM.CanSellPrilavok = true
ITEM.DropLimit = 10

function ITEM:GetWeaponClass( )
	return wep.GetWeaponClass and wep:GetWeaponClass() or wep.weaponclass
end

function ITEM:GetName( )

	local name = self.Name
	local wep_class = weapons.Get( self.weaponclass )

	if wep_class and wep_class.PrintName then
		name = wep_class.PrintName
	end

	return name
end

function ITEM:StackCheck( ent1, ent2)
	return ent1.Class == ent2.Class and ent1.weaponclass == ent2.weaponclass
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

function ITEM:GetDescription( )
	return ''
end
function ITEM:CheckClass( class )
	return string.find( class, "m9k_" ) or string.find( class, "swb_" ) or string.find( class, "weapon_" ) or class == "lockpick" or class == "stun_baton" or class == "keypad_cracker"
	--return true
end
function ITEM:CanPickup( ply, ent  )
	return self:CheckClass(ent.weaponclass)
end

function ITEM:CanDrop( pl )
	return true
end

function ITEM:SaveData( ent )
	local tab = {}
	tab.Class = ent:GetClass()
	tab.weaponclass = ent.weaponclass

	return tab
end

function ITEM:GetWorldModel( )

	if weapons.Get(self.weaponclass) then 
		return weapons.Get(self.weaponclass).WorldModel 
	else
		return self.Model
	end 
	
end 

function ITEM:LoadData( ent, tab, pl  )
	ent:SetModel(weapons.Get(tab.weaponclass).WorldModel or self.Model)
	ent.weaponclass = tab.weaponclass
	ent.ItemOwner = pl
	pl.invlimit[ent:GetClass()] = pl.invlimit[ent:GetClass()] and pl.invlimit[ent:GetClass()] + 1 or 1
end

function ITEM:Use( pl, tab, id )
	if rp.ArrestedPlayers[pl:SteamID64()] == true then return false end
	if pl:GetInv()[id].Count > 1 then 
		pl:GetInv()[id].Count = pl:GetInv()[id].Count - 1
	else
		pl:GetInv()[id] = nil
	end

	pl:Give( tab.weaponclass )
end

ITEMS[ITEM.Class] = ITEM

