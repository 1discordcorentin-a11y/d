-- oink.industries
-- lua source: gamemodes/darkrp/gamemode/modules/gangs/turfs/sh_item.lua
Inventory.RegisterItem({
	Name = "Start Turf",
	Description = "Starts a turf war on your location (must be a valid turf spot).",
	Class = "start_turf",
	Model = "models/props_lab/bewaredog.mdl",
	Stackable = false,
	Entity = "start_turf", 
	Tag = "turf",
	Rarity = Loot.EPIC,
	BlockDrop = true,
	CanUse = function(self, ply)
		if Turfs.HasActive() then return false end
		local zone = Gangs.GetTurfZone(ply)
		return zone 
	end,
	Base = "base_commodity",
	Use = function(self, ply)  
		local zone = Gangs.GetTurfZone(ply)
		Gangs.Turfs.StartBattle(zone)
	end,
	ShouldSave = true 
})

Crafting.RegisterRecipe("start_turf", {
    ["junk"] = 20,
    ["plastic"] = 20,
    ["gold"] = 2,
    ["gold_ore"] = 10,
    ["marlin_fish"] = 1,
    ["mythril_ore"] = 10,
    ["emerald_ore"] = 10,
    ["platinum_ore"] = 15,
    ["arapaima_fish"] = 1,
}, "Start Turf War", "Starts a turf war on your location (must be a valid turf spot).", "start_turf", "start_turf", "models/props_lab/bewaredog.mdl", "Misc")
