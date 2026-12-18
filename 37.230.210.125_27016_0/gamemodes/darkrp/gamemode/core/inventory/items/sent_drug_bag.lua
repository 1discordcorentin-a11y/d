-- oink.industries
-- lua source: gamemodes/darkrp/gamemode/core/inventory/items/sent_drug_bag.lua
ITEM = {}
ITEM.Name = "Наркотики"
ITEM.Class = "sent_drug_bag"
ITEM.Description = ""
ITEM.Model = "models/gonzo/weedb/bag/bag.mdl"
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
	
	local desk = self.Description
		if self.Inv_qualitylevev then
		desk = "Качество: "..self.Inv_qualitylevev
        
		end
	 

	return desk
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
	tab.Consumable = ent:GetNWInt("Consumable") 
	tab.Inv_qualitylevev = ent:GetNWInt("Quality") 
	tab.Level = ent:GetLevel() 
	return tab
end

function ITEM:GetWorldModel( )
local model = self.Model
if self.Level == 1 then 
		model = "models/gonzo/weedb/bag/bag.mdl"
	end
	if self.Level == 2 then 
		model = "models/gonzo/weedb/bag/jar.mdl"
	end
	if self.Level == 3 then 
		model = "models/gonzo/weedb/bag/brick.mdl"
	end

	
	return model
end 

function ITEM:LoadData( ent, tab, pl  )
   ent.ItemOwner = pl
    pl.invlimit = pl.invlimit or {}
	ent:SetLevel( tab.Level ) 
	ent:SetNWInt("Level", tab.Level)
	ent:SetNWInt("Quality", tab.Inv_qualitylevev)
	ent:SetNWInt("Consumable",  tab.Consumable )
	ent:SetNWString("PrintName","Weed - "..ent:GetNWInt("Quality",0).."%")
	pl.invlimit[ent:GetClass()] = pl.invlimit[ent:GetClass()] and pl.invlimit[ent:GetClass()] + 1 or 1
	
end

ITEMS[ITEM.Class] = ITEM
