-- oink.industries
-- lua source: gamemodes/darkrp/entities/entities/copper_wire.lua
AddCSLuaFile()
ENT.Type = "anim"
ENT.PrintName = "Wire"
ENT.Author = "roast"
ENT.Base = "base_inventory_ent"
ENT.Spawnable = true
ENT.Category = "Roast"
ENT.SmallEnt = true
ENT.Model = "models/props/de_prodigy/spoolwire.mdl"
ENT.Scale = 0.5

Inventory.RegisterItem({
	Name = "Copper Wire",
	Description = "The market NPC in spawn pays top money for this!",
	Class = "copper_wire",
	Model = ENT.Model,
	Stackable = false,
	Entity = "copper_wire", 
	Tag = "resource",
	Rarity = Loot.UNCOMMON,
	CanUse = false,
	Base = "base_commodity",
	ShouldSave = true 
})

Crafting.RegisterRecipe("copper_wire", {
	["copper_ore"] = 1,
	["plastic"] = 2,
}, "Copper Wire", "The market NPC in spawn pays top money for this!", "copper_wire", "copper_wire", ENT.Model, "Resources")


