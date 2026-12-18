-- oink.industries
-- lua source: gamemodes/darkrp/gamemode/core/inventory/items/zmlab_meth.lua
ITEM = {}
ITEM.Name = "Кристальный мет"
ITEM.Class = "zmlab_meth"
ITEM.Description = "22"
ITEM.Model = "models/zerochain/zmlab/zmlab_methbag.mdl"
ITEM.Base = "base_entity"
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
		if self.Ammount1 then
	desk = "Вес: "..self.Ammount1
        
		end
	 

	return desk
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
	--print(ent:GetMethAmount())
	tab.Ammount1 = ent:GetMethAmount()
	return tab
end

function ITEM:GetWorldModel( )
	return self.Model
end 

function ITEM:LoadData( ent, tab, pl )
  pl.invlimit = pl.invlimit or {}
  ent.ItemOwner = pl
  pl.invlimit[ent:GetClass()] = pl.invlimit[ent:GetClass()] and pl.invlimit[ent:GetClass()] + 1 or 1
  ent:SetModel(self.Model)
  ent:SetMethAmount(tab.Ammount1)	
end


ITEMS[ITEM.Class] = ITEM
