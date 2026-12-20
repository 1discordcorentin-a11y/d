-- oink.industries
-- lua source: gamemodes/darkrp/gamemode/base/inventory/items/_meth.lua
ITEM.Name = "Meth"
ITEM.Description = "Meth"
ITEM.Model = "models/props_junk/rock001a.mdl"
ITEM.Color = Color(1, 241, 249, 255)
ITEM.Material = "models/shiny"
ITEM.Stackable = true
ITEM.Entity = "eml_meth"
ITEM.Class = "meth"
ITEM.CanUse = false
ITEM.Tag = "drug"
ITEM.MaxStack = 20
ITEM.Base = "base_commodity"
ITEM.ShouldSave = false
ITEM.Rarity = Loot.UNCOMMON

function ITEM:PostSpawn(ent)
	ent:SetAmount(self:GetAmount())
end

function ITEM:ParseEntAmount(ent)
	return ent:GetAmount()
end

function ITEM:SetEntAmount(ent, num)
	return ent:SetAmount(num)
end
