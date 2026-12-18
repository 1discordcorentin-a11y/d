-- oink.industries
-- lua source: gamemodes/darkrp/gamemode/core/inventory/items/ent_licence.lua
ITEM = {}
ITEM.Name = "Лицензия"
ITEM.Class = "ent_licence"
ITEM.Description = ""
ITEM.Model = "models/props_lab/clipboard.mdl"
ITEM.Base = "base_rp"
ITEM.Stackable = true
ITEM.DropLimit = 5
function ITEM:GetWeaponClass( )
	return wep.GetWeaponClass and wep:GetWeaponClass() or wep.weaponclass

end

function ITEM:StackCheck( ent1, ent2)
	return ent1.Class == ent2.Class and ent1.weaponclass == ent2.weaponclass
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

function ITEM:LimitCheck( pl, class )
	pl.invlimit = pl.invlimit or {}
	
	if pl.invlimit[class] and pl.invlimit[class] >= self.DropLimit then 
		pl:ChatPrint("Вы достигли лимит!")
		return false
	else
		return true
	end 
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

function ITEM:LoadData( ent, tab, pl  )
    pl.invlimit = pl.invlimit or {}
	ent.ItemOwner = pl
	ent:SetModel(self.Model)
	pl.invlimit[ent:GetClass()] = pl.invlimit[ent:GetClass()] and pl.invlimit[ent:GetClass()] + 1 or 1
end

function ITEM:Use( pl, tab, pl )
    if rp.ArrestedPlayers[pl:SteamID64()] == true then return false end
	if pl:IsBanned() then return false end
	pl:SetNetVar('HasGunlicense', true)
	
end

ITEMS[ITEM.Class] = ITEM
