-- oink.industries
-- lua source: gamemodes/darkrp/gamemode/base/inventory/items/_weed_pack.lua
local WEED_PACK_MODEL = "models/cg/weed_baggie/weed_baggie.mdl"

ITEM.Name = "Packed weed"
ITEM.Description = "Sealed pharmacy bag"
ITEM.Class = "weed_pack"
ITEM.Model = WEED_PACK_MODEL
ITEM.Stackable = true
ITEM.MaxStack = 10
ITEM.Entity = "weed_pack_ent"
ITEM.CanUse = false
ITEM.Tag = "drug"
ITEM.Base = "base_commodity"
ITEM.ShouldSave = false
ITEM.Rarity = Loot.UNCOMMON
ITEM.Variations = Pharmacy and Pharmacy.StrainVariations

function ITEM:GetName()
	if self.Variations and self.Class and self.Variations[self.Class] then
		return "Packed " .. self.Variations[self.Class].name
	end
	return self.Name
end

-- Strains share unpackaged bush models in StrainVariations; bags always use the sealed pack model + strain tint.
function ITEM:ParseData(data)
	self.Data = data
	if data.amount then
		self.Amount = data.amount
	end
	if data.class then
		self.Class = data.class
	end
	if self.Variations && data.class && self.Variations[data.class] then
		local v = self.Variations[data.class]
		self.Model = WEED_PACK_MODEL
		self.Name = v.name
		self.Rarity = v.rarity
	elseif data.model then
		self.Model = data.model
	end
	if Inventory.Rarities && Inventory.Rarities[data.class] then
		self.Rarity = Loot.StringToID[Inventory.Rarities[data.class]]
	end
end

function ITEM:Spawn(ply)
	local wep = ents.Create(self.Entity)
	local trace = {}
	trace.start = ply:EyePos()
	trace.endpos = trace.start + ply:GetAimVector() * 85
	trace.filter = ply
	local tr = util.TraceLine(trace)
	wep:SetPos(tr.HitPos + Vector(0, 0, 10))
	if self.Variations && self.Variations[self.Class] then
		local v = self.Variations[self.Class]
		if v.color then
			wep:SetColor(v.color)
		end
		if v.material then
			wep:SetMaterial(v.material)
		end
	end
	wep:Spawn()
	if self.Stackable then
		wep:SetAmount(self:GetAmount())
	end
	wep.ItemClass = self.Class
	wep.CountClass = self.CountClass
	return wep
end

function ITEM:ParseEntAmount(ent)
	return ent:GetAmount()
end

function ITEM:SetEntAmount(ent, num)
	return ent:SetAmount(num)
end

