-- oink.industries
-- lua source: gamemodes/darkrp/gamemode/core/inventory/items/bp_pill_bottle.lua
ITEM = {}
ITEM.Name = "Таблетки"
ITEM.Class = "bp_pill_bottle"
ITEM.Description = ""
ITEM.Model = "models/blues_pharm/pill_bottle.mdl"
ITEM.Base = "base_darkrp"
ITEM.Stackable = true
ITEM.DropLimit = 5
function ITEM:GetWeaponClass( )
	return wep.GetWeaponClass and wep:GetWeaponClass() or wep.weaponclass
end

function ITEM:GetName( )

	local name = self.Name
	if self.Inv_RecipeID then 
		name = BLUES_PHARMA.Medicines[self.Inv_RecipeID].name .. "(x" .. self.Inv_UsesLeft .. ")"
	end 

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
	tab.Inv_RecipeID = ent:GetRecipeID()
	tab.Inv_UsesLeft = ent:GetUsesLeft()
	return tab
end

function ITEM:GetWorldModel( )
	return self.Model
end 

function ITEM:LoadData( ent, tab, pl  )
    ent.ItemOwner = pl
    pl.invlimit = pl.invlimit or {}
	ent:SetModel(self.Model)
	ent:SetRecipeID(tab.Inv_RecipeID)
	ent:SetUsesLeft(tab.Inv_UsesLeft)
	pl.invlimit[ent:GetClass()] = pl.invlimit[ent:GetClass()] and pl.invlimit[ent:GetClass()] + 1 or 1
end

-- [fastrp] Таблетки медика можно принять прямо из инвентаря: одна доза за раз,
-- как ENT:Use у баночки bp_pill_bottle. Возвращает 'sync' — invuse пересылает
-- инвентарь целиком (меняется счётчик «(xN)», а не количество баночек).
function ITEM:Use( pl, tab, id )
	if not BLUES_PHARMA or not BLUES_PHARMA.CONFIG.CanConsumePills then return false end
	if rp.ArrestedPlayers and rp.ArrestedPlayers[pl:SteamID64()] == true then return false end
	if pl:IsBanned() then return false end
	if not pl:Alive() then return false end

	local med = BLUES_PHARMA.Medicines[tab.Inv_RecipeID]
	if not med then return false end

	local inv = pl:GetInv()
	local item = inv[id]
	if not item then return false end

	med.onConsumed(med, pl)
	pl:BPAddOverdose(med.overdoseRate)

	item.Inv_UsesLeft = (tonumber(item.Inv_UsesLeft) or 1) - 1
	if item.Inv_UsesLeft <= 0 then
		if item.Count and item.Count > 1 then
			item.Count = item.Count - 1
			item.Inv_UsesLeft = med.pillCount or 5
		else
			inv[id] = nil
		end
	end

	return 'sync'
end

ITEMS[ITEM.Class] = ITEM

