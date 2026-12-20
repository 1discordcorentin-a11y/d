-- oink.industries
-- lua source: gamemodes/darkrp/gamemode/base/inventory/items/_plastic.lua
ITEM.Name = "Plastic"
ITEM.Description = "A plastic bottle."
ITEM.Model = "models/props_junk/garbage_plasticbottle001a.mdl"
ITEM.Stackable = true 
ITEM.MaxStack = 30
ITEM.Entity = "plastic"
ITEM.Class = "plastic"
ITEM.CanUse = false
ITEM.Tag = "plastic"
ITEM.Base = "base_commodity"
ITEM.Rarity = Loot.COMMON
ITEM.ShouldSave = true 

function ITEM:ParseEntAmount(ent)
	return 1
end
