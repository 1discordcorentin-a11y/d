-- oink.industries
-- lua source: addons/ch_garbage_system/lua/ch_garbage_system/shared/ch_garbage_trash_config.lua
CH_GarbageSystem.Trash = CH_GarbageSystem.Trash or {}

CH_GarbageSystem.Trash[ "ch_garbage_trash" ] = { -- DO NOT MODIFY THIS ITEM!
	Sizes = { 
		["Small"] = true,
		["Medium"] = true,
		["Large"] = true,
		["Bin"] = true,
		["Dumpster"] = true,
	},
	Worth = { 10, 50 },
}

CH_GarbageSystem.Trash[ "ch_garbage_small_trashbag" ] = { -- DO NOT MODIFY THIS ITEM!
	Sizes = { 
		["Small"] = false,
		["Medium"] = false,
		["Large"] = false,
		["Bin"] = true,
		["Dumpster"] = true,
	},
	Worth = { 0, 0 },
}

CH_GarbageSystem.Trash[ "ch_garbage_medium_trashbag" ] = { -- DO NOT MODIFY THIS ITEM!
	Sizes = { 
		["Small"] = false,
		["Medium"] = false,
		["Large"] = false,
		["Bin"] = true,
		["Dumpster"] = true,
	},
	Worth = { 0, 0 },
}

CH_GarbageSystem.Trash[ "ch_garbage_large_trashbag" ] = { -- DO NOT MODIFY THIS ITEM!
	Sizes = { 
		["Small"] = false,
		["Medium"] = false,
		["Large"] = false,
		["Bin"] = true,
		["Dumpster"] = true,
	},
	Worth = { 0, 0 },
}

--[[
	START MODIFYING / ADDING ITEMS FROM BELOW THIS LINE!
--]]

--[[
	ITEM EXAMPLE
	CH_GarbageSystem.Trash[ "entity_name" ] = { -- The name of the entity goes here. You can find entities in addonname/lua/entities or by right-clicking the entity in the Q menu.
		Sizes = { -- What sizes do we allow this entity to be thrown into? Do not add other sizes, use the variables true/false for each of the existing ones.
			["Small"] = true, -- Can this entity be thrown into a small sized trash bag?
			["Medium"] = true, -- Can this entity be thrown into a medium sized trash bag?
			["Large"] = true, -- Can this entity be thrown into a large sized trash bag?
			["Bin"] = true, -- Can this entity be thrown into a trash bin?
			["Dumpster"] = true, -- Can this entity be thrown into a trash dumpster?
		},
		Worth = { 20, 50 }, -- The Worth defines minimum and maximum value. When you trash this entity, the worth is randomized between these two numbers.
	}
--]]

-- CH Farming
CH_GarbageSystem.Trash[ "ch_farming_crate" ] = {
	Sizes = { 
		["Small"] = true,
		["Medium"] = true,
		["Large"] = true,
		["Bin"] = true,
		["Dumpster"] = true,
	},
	Worth = { 20, 50 },
}

CH_GarbageSystem.Trash[ "ch_farming_plant_sack" ] = {
	Sizes = { 
		["Small"] = true,
		["Medium"] = true,
		["Large"] = true,
		["Bin"] = true,
		["Dumpster"] = true,
	},
	Worth = { 20, 50 },
}

CH_GarbageSystem.Trash[ "ch_farming_util_dirt" ] = {
	Sizes = { 
		["Small"] = true,
		["Medium"] = true,
		["Large"] = true,
		["Bin"] = true,
		["Dumpster"] = true,
	},
	Worth = { 20, 50 },
}

CH_GarbageSystem.Trash[ "ch_farming_util_battery" ] = {
	Sizes = { 
		["Small"] = true,
		["Medium"] = true,
		["Large"] = true,
		["Bin"] = true,
		["Dumpster"] = true,
	},
	Worth = { 20, 50 },
}

-- CH Bitminers
CH_GarbageSystem.Trash[ "ch_bitminer_upgrade_clean_dirt" ] = {
	Sizes = { 
		["Small"] = true,
		["Medium"] = true,
		["Large"] = true,
		["Bin"] = true,
		["Dumpster"] = true,
	},
	Worth = { 20, 50 },
}

CH_GarbageSystem.Trash[ "ch_bitminer_upgrade_cooling1" ] = {
	Sizes = { 
		["Small"] = true,
		["Medium"] = true,
		["Large"] = true,
		["Bin"] = true,
		["Dumpster"] = true,
	},
	Worth = { 20, 50 },
}


CH_GarbageSystem.Trash[ "ch_bitminer_upgrade_cooling2" ] = {
	Sizes = { 
		["Small"] = true,
		["Medium"] = true,
		["Large"] = true,
		["Bin"] = true,
		["Dumpster"] = true,
	},
	Worth = { 20, 50 },
}

CH_GarbageSystem.Trash[ "ch_bitminer_upgrade_cooling3" ] = {
	Sizes = { 
		["Small"] = true,
		["Medium"] = true,
		["Large"] = true,
		["Bin"] = true,
		["Dumpster"] = true,
	},
	Worth = { 20, 50 },
}

CH_GarbageSystem.Trash[ "ch_bitminer_power_cable" ] = {
	Sizes = { 
		["Small"] = true,
		["Medium"] = true,
		["Large"] = true,
		["Bin"] = true,
		["Dumpster"] = true,
	},
	Worth = { 20, 50 },
}

CH_GarbageSystem.Trash[ "ch_bitminer_power_cable_end" ] = {
	Sizes = { 
		["Small"] = true,
		["Medium"] = true,
		["Large"] = true,
		["Bin"] = true,
		["Dumpster"] = true,
	},
	Worth = { 20, 50 },
}

CH_GarbageSystem.Trash[ "ch_bitminer_power_combiner" ] = {
	Sizes = { 
		["Small"] = true,
		["Medium"] = true,
		["Large"] = true,
		["Bin"] = true,
		["Dumpster"] = true,
	},
	Worth = { 20, 50 },
}

CH_GarbageSystem.Trash[ "ch_bitminer_power_generator_fuel_small" ] = {
	Sizes = { 
		["Small"] = true,
		["Medium"] = true,
		["Large"] = true,
		["Bin"] = true,
		["Dumpster"] = true,
	},
	Worth = { 20, 50 },
}

CH_GarbageSystem.Trash[ "ch_bitminer_power_generator_fuel_medium" ] = {
	Sizes = { 
		["Small"] = true,
		["Medium"] = true,
		["Large"] = true,
		["Bin"] = true,
		["Dumpster"] = true,
	},
	Worth = { 20, 50 },
}

CH_GarbageSystem.Trash[ "ch_bitminer_power_generator_fuel_large" ] = {
	Sizes = { 
		["Small"] = true,
		["Medium"] = true,
		["Large"] = true,
		["Bin"] = true,
		["Dumpster"] = true,
	},
	Worth = { 20, 50 },
}

CH_GarbageSystem.Trash[ "ch_bitminer_upgrade_miner" ] = {
	Sizes = { 
		["Small"] = true,
		["Medium"] = true,
		["Large"] = true,
		["Bin"] = true,
		["Dumpster"] = true,
	},
	Worth = { 20, 50 },
}

CH_GarbageSystem.Trash[ "ch_bitminer_upgrade_rgb" ] = {
	Sizes = { 
		["Small"] = true,
		["Medium"] = true,
		["Large"] = true,
		["Bin"] = true,
		["Dumpster"] = true,
	},
	Worth = { 20, 50 },
}

CH_GarbageSystem.Trash[ "ch_bitminer_upgrade_ups" ] = {
	Sizes = { 
		["Small"] = true,
		["Medium"] = true,
		["Large"] = true,
		["Bin"] = true,
		["Dumpster"] = true,
	},
	Worth = { 20, 50 },
}

-- Cocaine Factory
CH_GarbageSystem.Trash[ "cocaine_baking_soda" ] = {
	Sizes = { 
		["Small"] = true,
		["Medium"] = true,
		["Large"] = true,
		["Bin"] = true,
		["Dumpster"] = true,
	},
	Worth = { 20, 50 },
}

CH_GarbageSystem.Trash[ "cocaine_box" ] = {
	Sizes = { 
		["Small"] = true,
		["Medium"] = true,
		["Large"] = true,
		["Bin"] = true,
		["Dumpster"] = true,
	},
	Worth = { 20, 50 },
}

CH_GarbageSystem.Trash[ "cocaine_battery" ] = {
	Sizes = { 
		["Small"] = true,
		["Medium"] = true,
		["Large"] = true,
		["Bin"] = true,
		["Dumpster"] = true,
	},
	Worth = { 20, 50 },
}

CH_GarbageSystem.Trash[ "cocaine_bucket" ] = {
	Sizes = { 
		["Small"] = true,
		["Medium"] = true,
		["Large"] = true,
		["Bin"] = true,
		["Dumpster"] = true,
	},
	Worth = { 20, 50 },
}

CH_GarbageSystem.Trash[ "cocaine_cooking_plate" ] = {
	Sizes = { 
		["Small"] = true,
		["Medium"] = true,
		["Large"] = true,
		["Bin"] = true,
		["Dumpster"] = true,
	},
	Worth = { 20, 50 },
}

CH_GarbageSystem.Trash[ "cocaine_cooking_pot" ] = {
	Sizes = { 
		["Small"] = true,
		["Medium"] = true,
		["Large"] = true,
		["Bin"] = true,
		["Dumpster"] = true,
	},
	Worth = { 20, 50 },
}

CH_GarbageSystem.Trash[ "cocaine_water" ] = {
	Sizes = { 
		["Small"] = true,
		["Medium"] = true,
		["Large"] = true,
		["Bin"] = true,
		["Dumpster"] = true,
	},
	Worth = { 20, 50 },
}

-- VCMod
CH_GarbageSystem.Trash[ "vc_pickup_fuel_electricity" ] = {
	Sizes = { 
		["Small"] = true,
		["Medium"] = true,
		["Large"] = true,
		["Bin"] = true,
		["Dumpster"] = true,
	},
	Worth = { 20, 50 },
}

CH_GarbageSystem.Trash[ "vc_pickup_fuel_diesel" ] = {
	Sizes = { 
		["Small"] = true,
		["Medium"] = true,
		["Large"] = true,
		["Bin"] = true,
		["Dumpster"] = true,
	},
	Worth = { 20, 50 },
}

CH_GarbageSystem.Trash[ "vc_pickup_fuel_petrol" ] = {
	Sizes = { 
		["Small"] = true,
		["Medium"] = true,
		["Large"] = true,
		["Bin"] = true,
		["Dumpster"] = true,
	},
	Worth = { 20, 50 },
}

CH_GarbageSystem.Trash[ "vc_pickup_healthkit_10" ] = {
	Sizes = { 
		["Small"] = true,
		["Medium"] = true,
		["Large"] = true,
		["Bin"] = true,
		["Dumpster"] = true,
	},
	Worth = { 20, 50 },
}

CH_GarbageSystem.Trash[ "vc_pickup_healthkit_25" ] = {
	Sizes = { 
		["Small"] = true,
		["Medium"] = true,
		["Large"] = true,
		["Bin"] = true,
		["Dumpster"] = true,
	},
	Worth = { 20, 50 },
}

CH_GarbageSystem.Trash[ "vc_pickup_healthkit_100" ] = {
	Sizes = { 
		["Small"] = true,
		["Medium"] = true,
		["Large"] = true,
		["Bin"] = true,
		["Dumpster"] = true,
	},
	Worth = { 20, 50 },
}

CH_GarbageSystem.Trash[ "vc_pickup_engine" ] = {
	Sizes = { 
		["Small"] = true,
		["Medium"] = true,
		["Large"] = true,
		["Bin"] = true,
		["Dumpster"] = true,
	},
	Worth = { 20, 50 },
}

CH_GarbageSystem.Trash[ "vc_pickup_exhaust" ] = {
	Sizes = { 
		["Small"] = true,
		["Medium"] = true,
		["Large"] = true,
		["Bin"] = true,
		["Dumpster"] = true,
	},
	Worth = { 20, 50 },
}

CH_GarbageSystem.Trash[ "vc_pickup_light" ] = {
	Sizes = { 
		["Small"] = true,
		["Medium"] = true,
		["Large"] = true,
		["Bin"] = true,
		["Dumpster"] = true,
	},
	Worth = { 20, 50 },
}

CH_GarbageSystem.Trash[ "vc_pickup_tire" ] = {
	Sizes = { 
		["Small"] = true,
		["Medium"] = true,
		["Large"] = true,
		["Bin"] = true,
		["Dumpster"] = true,
	},
	Worth = { 20, 50 },
}

CH_GarbageSystem.Trash[ "sent_ball" ] = {
	Sizes = { 
		["Small"] = true,
		["Medium"] = true,
		["Large"] = true,
		["Bin"] = true,
		["Dumpster"] = true,
	},
	Worth = { 5000, 10000 },
}
