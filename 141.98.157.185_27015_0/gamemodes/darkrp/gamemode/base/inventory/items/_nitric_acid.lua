-- oink.industries
-- lua source: gamemodes/darkrp/gamemode/base/inventory/items/_nitric_acid.lua
ITEM.Name = "Nitric Acid"
ITEM.Description = "Don't spill it!"
ITEM.Model = "models/props_junk/garbage_plasticbottle002a.mdl"
ITEM.Stackable = true 
ITEM.Entity = "nitric_acid"
ITEM.Class = "nitric_acid"
ITEM.CanUse = false
ITEM.Tag = "resource"
ITEM.Base = "base_commodity"
ITEM.BlockDrop = true
ITEM.ShouldSave = true 
ITEM.Rarity = Loot.UNCOMMON

function ITEM:ParseEntAmount(ent)
	return 1
end
