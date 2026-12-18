-- oink.industries
-- lua source: gamemodes/darkrp/gamemode/core/inventory/items/weapon_shield.lua
ITEM = {}
ITEM.Name = "Шит"
ITEM.Class = "weapon_shield"
ITEM.Description = ""
ITEM.Model = "models/custom/ballisticshield.mdl"
ITEM.Base = "base_darkrp"
ITEM.Stackable = true
ITEM.DropLimit = 5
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
	--PrintTable(ent1)
	return ent1.Class == ent2.Class and ent1.weaponclass == ent2.weaponclass
end 

function ITEM:GetDescription( )
	return ''
end


function ITEM:CanPickup( ply, ent  )
	return self:CheckClass(ent.weaponclass)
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
	tab.weaponclass = ent.weaponclass

	return tab
end

function ITEM:GetWorldModel( )


return self.Model
 
	
end 

function ITEM:LoadData( ent, tab, pl )
    pl.invlimit = pl.invlimit or {}
	ent:SetModel(weapons.Get(tab.weaponclass).WorldModel or self.Model)
	ent.weaponclass = tab.weaponclass
	pl.invlimit[ent:GetClass()] = pl.invlimit[ent:GetClass()] and pl.invlimit[ent:GetClass()] + 1 or 1
end

function ITEM:Use( pl, tab )
	if rp.ArrestedPlayers[pl:SteamID64()] == true then return false end

	pl:Give( tab.weaponclass )
end

ITEMS[ITEM.Class] = ITEM
