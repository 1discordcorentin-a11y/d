-- oink.industries
-- lua source: gamemodes/darkrp/gamemode/core/inventory/items/base_seed.lua
ITEM = {}
ITEM.Name = "Seed"
ITEM.Class = "base_seed"
ITEM.Description = ""
ITEM.Model = "models/props_lab/box01a.mdl"
ITEM.Base = "base_entity"
ITEM.Stackable = true
ITEM.CanSellPrilavok = true
ITEM.DropLimit = 9

function ITEM:StackCheck( ent1, ent2)
	return ent1.Class == ent2.Class and ent1.SubClass == ent2.SubClass
end

function ITEM:GetName( )
	local name = self.Name
	if HFM_Config.TableSeeds[self.SubClass] then 
		name = HFM_Config.TableSeeds[self.SubClass][1]
	end 
	return name
end

function ITEM:GetDescription()
	return ""
end

function ITEM:CanPickup( pl, ent )
	return ent:GetDTInt(1) == 0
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
	tab.SubClass = ent:GetSeedBaseClass()
	tab.Name = HFM_Config.TableSeeds[ent:GetSeedBaseClass()][1]
	
	return tab
end

function ITEM:GetWorldModel( )
	local Model = self.Model
	if HFM_Config.TableSeeds[self.SubClass] then 
		Model = HFM_Config.TableSeeds[self.SubClass][3]
	end 
	return Model
end

function ITEM:LoadData( ent, tab, pl  )
	pl.invlimit = pl.invlimit or {}
	ent.ItemOwner = pl
	pl.invlimit[ent:GetClass()] = pl.invlimit[ent:GetClass()] and pl.invlimit[ent:GetClass()] + 1 or 1
	ent:SetSeedBaseTabel( tab.SubClass )
end


ITEMS[ITEM.Class] = ITEM
