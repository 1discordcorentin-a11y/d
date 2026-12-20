-- oink.industries
-- lua source: gamemodes/darkrp/gamemode/base/inventory/items/_junk.lua
ITEM.Name = "Junk"
ITEM.Description = "Ones man's junk is another man's treasure..."
ITEM.Model = "models/props_vehicles/carparts_axel01a.mdl"
ITEM.Stackable = true 
ITEM.MaxStack = 30
ITEM.Entity = "junk"
ITEM.Class = "junk"
ITEM.CanUse = false
ITEM.Tag = "junk"
ITEM.Base = "base_commodity"
ITEM.Rarity = Loot.COMMON
ITEM.ShouldSave = true 

function ITEM:ParseEntAmount(ent)
	return 1
end
