-- oink.industries
-- lua source: gamemodes/darkrp/gamemode/modules/police/sh_item.lua
local jail_pass = {
	Name = "Get Out Of Jail",
	Description = "Use this when in jail to free yourself.",
	Class = "jail_pass",
	Model = "models/props_c17/paper01.mdl",
	Stackable = false,
	Entity = "jail_pass", 
	Tag = "jail",
	Rarity = Loot.UNCOMMON,
	BlockDrop = true,
	CanUse = true,
	Base = "base_commodity",
	CanUse = function(self, ply)
		return ply:isArrested()
	end,
	Use = function(self, ply)  
		if ply:isArrested() then
			ply:unArrest(ply)
		end
	end,
	ShouldSave = true 
}
Inventory.RegisterItem(jail_pass)

local pd_keys = {
	Name = "PD Keys",
	Description = "Keys to the PD (use to grant keys).",
	Class = "pd_keys",
	Model = "models/props_junk/meathook001a.mdl",
	Stackable = false,
	Entity = "pd_keys", 
	Tag = "keys",
	Rarity = Loot.RARE,
	BlockDrop = true,
	CanUse = true,
	Base = "base_commodity",
	Use = function(self, ply)  
		ply.PDKeys = true
	end,
	ShouldSave = true 
}
Inventory.RegisterItem(pd_keys)

Crafting.RegisterRecipe("jail_pass", {
    ["plastic"] = 2,
    ["parrot_fish"] = 1,
    ["silver_ore"] = 2,
}, "Jail Pass", "Use this when in jail to free yourself.", "jail_pass", "jail_pass", jail_pass.Model, "Misc")

Crafting.RegisterRecipe("pd_keys", {
    ["junk"] = 2,
    ["carbon"] = 1,
    ["bronze_ore"] = 3,
}, "PD Keys", "Keys to the PD.", "pd_keys", "pd_keys", pd_keys.Model, "Misc")
