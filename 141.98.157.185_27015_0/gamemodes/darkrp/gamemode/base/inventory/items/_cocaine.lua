-- oink.industries
-- lua source: gamemodes/darkrp/gamemode/base/inventory/items/_cocaine.lua
ITEM.Name = "Cocaine"
ITEM.Description = "Cocaine fresh from Columbia"
ITEM.Model = "models/craphead_scripts/the_cocaine_factory/utility/cocaine_pack.mdl"
ITEM.Stackable = true
ITEM.Entity = "cocaine_pack"
ITEM.Class = "cocaine"
ITEM.CanUse = false
ITEM.Tag = "drug"
ITEM.Base = "base_commodity"
ITEM.ShouldSave = false
ITEM.Rarity = Loot.UNCOMMON
ITEM.MaxStack = 5

function ITEM:ParseEntAmount(ent)
	return ent:GetAmount()
end

function ITEM:SetEntAmount(ent, num)
	return ent:SetAmount(num)
end
