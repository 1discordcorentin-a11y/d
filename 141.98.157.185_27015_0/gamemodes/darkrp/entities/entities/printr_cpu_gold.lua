-- oink.industries
-- lua source: gamemodes/darkrp/entities/entities/printr_cpu_gold.lua
AddCSLuaFile()
ENT.Type = "anim"
ENT.PrintName = "printr cpu mod"
ENT.Author = "roast"
ENT.Base = "base_destroyable_ent"
ENT.Spawnable = true
ENT.Category = "Roast"
ENT.SmallEnt = true
ENT.Model = "models/props_lab/reciever01d.mdl"
ENT.Color = Color(255, 215, 0)
ENT.Material = "models/shiny"
ENT.IsCPU = true


Inventory.RegisterItem({
	Name = "Gold CPU",
	Description = "Shortens each print cycle (stacks with a normal CPU).",
	Class = "printr_cpu_gold",
	Material = ENT.Material,
	Rarity = Loot.UNCOMMON,
	Color = ENT.Color,
	Model = ENT.Model,
	Stackable = false,
	Entity = "printr_cpu_gold", 
	Tag = "printer",
	Base = "base_commodity",
	ShouldSave = true 
})

Crafting.RegisterRecipe("printr_gold_cpu", {
	["gold"] = 1,
	["microchip"] = 1,
}, "Gold CPU", "Shortens each print cycle (stacks with a normal CPU).", "printr_cpu_gold", "printr_cpu_gold", ENT.Model, "Entities")
