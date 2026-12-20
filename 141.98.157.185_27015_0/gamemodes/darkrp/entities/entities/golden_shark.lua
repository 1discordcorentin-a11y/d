-- oink.industries
-- lua source: gamemodes/darkrp/entities/entities/golden_shark.lua
AddCSLuaFile()
ENT.Type = "anim"
ENT.PrintName = "Golden Shark"
ENT.Author = "roast"
ENT.Base = "base_inventory_ent"
ENT.Spawnable = true
ENT.Category = "Roast"
ENT.SmallEnt = true
ENT.Model = "models/tsbb/fishes/great_white_shark.mdl"
ENT.Color = Color(255, 215, 0)
ENT.Material = "models/shiny"
ENT.IsCPU = true

Inventory.RegisterItem({
	Name = "Golden Shark",
	Description = "A trophy item. Can be sold to the market NPC.",
	Class = "golden_shark",
	Model = "models/tsbb/fishes/great_white_shark.mdl",
	Stackable = false,
	Entity = "golden_shark", 
	Color = Color(255, 215, 0),
	Material = "models/shiny",
	Tag = "trophy",
	Rarity = Loot.EPIC,
	CanUse = false, 
	Base = "base_commodity",
	ShouldSave = true 
})

Crafting.RegisterRecipe("golden_shark", {
	["gold"] = 1,
	["great_white"] = 1,
}, "Golden Shark", "A trophy item. Can be sold to the market NPC.", "golden_shark", "golden_shark", ENT.Model, "Trophies")
