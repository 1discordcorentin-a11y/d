-- oink.industries
-- lua source: gamemodes/darkrp/entities/entities/weed_plant_automated/shared.lua
ENT.Type = 'anim'
 
ENT.PrintName = "Weed Plant Automated"
ENT.Author = ""
ENT.Category = "Roast"
ENT.Purpose = ""
ENT.Instructions = "N/A"
ENT.Base = "weed_plant"
ENT.Spawnable = true
ENT.Automated = true
ENT.CountClass = "weed_plant"

Inventory.RegisterItem({
	Name = "Automated Weed Plant",
	Description = "Holds seeds and auto plants them.",
	Class = "weed_plant_automated",
	Model = "models/nater/weedplant_pot_growing2.mdl",
	Stackable = false,
	Entity = "weed_plant_automated", 
	Rarity = Loot.UNCOMMON,
	Tag = "weed_plant",
	BlockCP = true,
	CountClass = "weed_plant",
	BlockRemove = true,
	Base = "base_commodity",
	CanDrop = function(self, ply)
		if ply:isCP() then return false end
		if SERVER then
			return ply:GetCount("weed_plant") <= 0
		else
			for k, v in ipairs(ents.GetAll()) do
				if v.IsWeedPot && v:Getowning_ent() == ply then
					return false
				end
			end
			return true
		end
	end,
	ShouldSave = true 
})

Crafting.RegisterRecipe("weed_plant_automated", {
    ["microchip"] = 1,
    ["copper_ore"] = 10,
    ["gold_ore"] = 1,
    ["junk"] = 5,
    ["plastic"] = 5,
}, "Automated Weed Plant", "Holds seeds and auto plants them.", "weed_plant_automated", "weed_plant_automated", "models/nater/weedplant_pot_growing2.mdl", "Entities")

