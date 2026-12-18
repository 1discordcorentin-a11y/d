-- oink.industries
-- lua source: gamemodes/darkrp/gamemode/core/inventory/items/base_food.lua
ITEM = {}
ITEM.Name = "Foods"
ITEM.Class = "base_food"
ITEM.Description = ""
ITEM.Model = "models/error.mdl"
ITEM.Base = "base_entity"
ITEM.Stackable = true
ITEM.CanSellPrilavok = true
ITEM.DropLimit = 10
function ITEM:StackCheck( ent1, ent2)
	return ent1.Class == ent2.Class and ent1.SubClass == ent2.SubClass
end

function ITEM:GetName( )
	local name = self.Name
	if HFM_Config.TableFoods[self.SubClass] then 
		name = HFM_Config.TableFoods[self.SubClass][1][1]
	end 
	return name
end

function ITEM:GetDescription()
	return ""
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
	tab.SubClass = ent:GetFoodBaseTabel()
	tab.Name = HFM_Config.TableFoods[ent:GetFoodBaseTabel()][1][1]
	tab.Model = HFM_Config.TableFoods[ent:GetFoodBaseTabel()][1][4]
	
	return tab
end

function ITEM:GetWorldModel( )
	local Model = self.Model
	if HFM_Config.TableFoods[self.SubClass] then 
		Model = HFM_Config.TableFoods[self.SubClass][1][4]
	end 
	return Model
end 

function ITEM:LoadData( ent, tab, pl  )
    pl.invlimit = pl.invlimit or {}
	ent.ItemOwner = pl
	ent:SetFoodBaseTabel( tab.SubClass )
	pl.invlimit[ent:GetClass()] = pl.invlimit[ent:GetClass()] and pl.invlimit[ent:GetClass()] + 1 or 1
	ent.wake = true
end


ITEMS[ITEM.Class] = ITEM
