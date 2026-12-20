-- oink.industries
-- lua source: gamemodes/darkrp/gamemode/base/inventory/items/_microchip.lua
ITEM.Name = "Micro Chip"
ITEM.Description = "Used for electronic devices."
ITEM.Model = "models/props/cs_office/computer_caseb_p2a.mdl"
ITEM.Stackable = false
ITEM.Entity = "microchip"
ITEM.Class = "microchip"
ITEM.CanUse = false
ITEM.Tag = "resource"
ITEM.Base = "base_commodity"
ITEM.BlockDrop = true
ITEM.ShouldSave = true 
ITEM.Rarity = Loot.UNCOMMON

function ITEM:ParseEntAmount(ent)
	return 1
end
