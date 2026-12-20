-- oink.industries
-- lua source: gamemodes/darkrp/gamemode/base/inventory/items/_cigarette_box.lua
ITEM.Name = "Cigarette export box"
ITEM.Description = "Box of cigarette packs ready for export"
ITEM.Model = "models/props_junk/cardboard_box003a.mdl"
ITEM.Stackable = true
ITEM.MaxStack = 128
ITEM.Entity = "cf_delievery_box"
ITEM.Class = "cf_delievery_box"
ITEM.CountClass = "cf_delievery_box"
ITEM.CanUse = false
ITEM.Base = "base_commodity"
ITEM.ShouldSave = false
ITEM.Rarity = Loot.UNCOMMON

function ITEM:GetMaxStack(ply)
	if CLIENT then
		local skill = Cloud.Skills.All.cig_box_size
		local tier = Cloud.Skills.HasSkill("cig_box_size")
		return skill and skill.tiers[tier] or cf.maxCigsBox
	end
	return hook.Run("Cloud.CigaretteBoxSize", ply) or cf.maxCigsBox
end

function ITEM:GetDropLimit(ply)
	for _, entity in ipairs(DarkRPEntities) do
		if entity.ent == self.Entity then
			return hook.Run("DarkRP.EntLimit", entity.ent, entity.max, ply) or tonumber(entity.max or 3)
		end
	end
end

function ITEM:ParseEntAmount(ent)
	return ent:GetCigsStored()
end

function ITEM:SetEntAmount(ent, num)
	return ent:SetCigsStored(num)
end

