-- oink.industries
-- lua source: gamemodes/darkrp/gamemode/base/inventory/items/_carbon.lua
ITEM.Name = "Carbon"
ITEM.Description = "A strong material."
ITEM.Model = "models/props_wasteland/rockgranite03a.mdl"
ITEM.Material = "phoenix_storms/metalset_1-2"
ITEM.Stackable = false
ITEM.Entity = "carbon"
ITEM.Class = "carbon"
ITEM.CanUse = false
ITEM.Tag = "resource"
ITEM.Base = "base_commodity"
ITEM.BlockDrop = true
ITEM.ShouldSave = true 
ITEM.Rarity = Loot.UNCOMMON

function ITEM:ParseEntAmount(ent)
	return 1
end
