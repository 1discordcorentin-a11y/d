-- oink.industries
-- lua source: gamemodes/darkrp/gamemode/config/sh_ch_bitminers_2_entities.lua
--[[
	Add ents and categories here.
	Create a timer delay to make sure all the configs have loaded first
--]]
if DarkRP.EnableBitminers == false then return end

DarkRP.createCategory{
	name = "Bitminers - Operations",
	categorises = "entities",
	startExpanded = true,
	color = Color( 52, 152, 219, 255 ),
	canSee = function( ply ) return true end,
	sortOrder = 10,
}

DarkRP.createCategory{
	name = "Bitminers - Power Sources",
	categorises = "entities",
	startExpanded = true,
	color = Color( 52, 152, 219, 255 ),
	canSee = function( ply ) return true end,
	sortOrder = 11,
}

DarkRP.createCategory{
	name = "Bitminers - Upgrades",
	categorises = "entities",
	startExpanded = true,
	color = Color( 52, 152, 219, 255 ),
	canSee = function( ply ) return true end,
	sortOrder = 12,
}

DarkRP.createCategory{
	name = "Bitminers - Equipment",
	categorises = "entities",
	startExpanded = true,
	color = Color( 52, 152, 219, 255 ),
	canSee = function( ply ) return true end,
	sortOrder = 13,
}

DarkRP.createCategory{
	name = "Bitminers - Equipment",
	categorises = "weapons",
	startExpanded = true,
	color = Color( 52, 152, 219, 255 ),
	canSee = function( ply ) return true end,
	sortOrder = 13,
}

local function AddSeasonJobs(teams)
	if TEAM_HALLOWEEN then table.insert(teams, TEAM_HALLOWEEN) end
	if TEAM_GRINCH then table.insert(teams, TEAM_GRINCH) end
	if TEAM_SANTA then table.insert(teams, TEAM_SANTA) end
	return teams
end

local function CH_Bitminers_DarkRPEntities()
	-- If the table isn't loaded then wait 1 second and retry
	if not CH_Bitminers then
		timer.Simple( 1, function()
			CH_Bitminers_DarkRPEntities()
		end )
		
		return
	end
	
	-- Bitminers - Operations
    DarkRP.createEntity( "Bitmining Shelf", {
        ent = "ch_bitminer_shelf",
        model = "models/craphead_scripts/bitminers/rack/rack.mdl",
        price = 100000,
        max = 2,
		category = "Bitminers - Operations",
        cmd = "buyminingshelf",
		allowed = AddSeasonJobs({ TEAM_CRYPTO }),
    } )
	
	DarkRP.createEntity( "Bitmining Laptop", {
        ent = "ch_bitminer_laptop",
        model = "models/craphead_scripts/ch_bitminers_2/dannio/laptop.mdl",
        price = 5000,
        max = 2,
		category = "Bitminers - Operations",
        cmd = "buybitmininglaptop",
		allowed = AddSeasonJobs({ TEAM_CRYPTO }),
    } )
	
	DarkRP.createEntity( "Single Miner", {
        ent = "ch_bitminer_upgrade_miner",
        model = "models/craphead_scripts/bitminers/utility/miner_solo.mdl",
        price = 25000,
        max = 8,
		category = "Bitminers - Operations",
        cmd = "buysingleminer",
		hide = true,
		noDirectPurchase = true,
		allowed = AddSeasonJobs({ TEAM_CRYPTO }),
    } )
	
	-- Power Sources
	DarkRP.createEntity( "Power Cable", {
        ent = "ch_bitminer_power_cable",
        model = "models/craphead_scripts/bitminers/utility/plug.mdl",
        price = 500,
        max = 5,
		category = "Bitminers - Power Sources",
        cmd = "buypowercable",
		hide = true,
		noDirectPurchase = true,
		allowed = AddSeasonJobs({ TEAM_CRYPTO }),
    } )

    DarkRP.createEntity( "Generator", {
        ent = "ch_bitminer_power_generator",
        model = "models/craphead_scripts/bitminers/power/generator.mdl",
        price = 6000,
        max = 4,
		category = "Bitminers - Power Sources",
        cmd = "buypowergenerator",
		allowed = AddSeasonJobs({ TEAM_CRYPTO }),
    } )
	
	DarkRP.createEntity( "Solar Panel", {
        ent = "ch_bitminer_power_solar",
        model = "models/craphead_scripts/bitminers/power/solar_panel.mdl",
        price = 12000,
        max = 2,
		category = "Bitminers - Power Sources",
        cmd = "buysolarpanel",
		allowed = AddSeasonJobs({ TEAM_CRYPTO }),
    } )
	
	DarkRP.createEntity( "Power Combiner", {
        ent = "ch_bitminer_power_combiner",
        model = "models/craphead_scripts/bitminers/power/power_combiner.mdl",
        price = 1000,
        max = 2,
		category = "Bitminers - Power Sources",
        cmd = "buypowercombiner",
		allowed = AddSeasonJobs({ TEAM_CRYPTO }),
    } )
	
	DarkRP.createEntity( "Radioisotope Thermoelectric Generator", {
        ent = "ch_bitminer_power_rtg",
        model = "models/craphead_scripts/bitminers/power/rtg.mdl",
        price = 18000,
        max = 2,
		category = "Bitminers - Power Sources",
        cmd = "buynucleargenerator",
		allowed = AddSeasonJobs({ TEAM_CRYPTO }),
    } )
	
	DarkRP.createEntity( "Wind Turbine", {
        ent = "ch_bitminer_power_windturbine",
        model = "models/craphead_scripts/ch_bitminers_2/dannio/windturbine.mdl",
        price = 15000,
        max = 2,
		category = "Bitminers - Power Sources",
        cmd = "buywindturbine",
		allowed = AddSeasonJobs({ TEAM_CRYPTO }),
    } )
	
	DarkRP.createEntity( "Power Connector", {
        ent = "ch_bitminer_power_wireless_cable",
        model = "models/craphead_scripts/ch_bitminers_2/dannio/antenna.mdl",
        price = 2750,
        max = 3,
		category = "Bitminers - Power Sources",
        cmd = "buypowerconnector",
		hide = true,
		noDirectPurchase = true,
		allowed = AddSeasonJobs({ TEAM_CRYPTO }),
    } )
	
	-- Upgrades
	DarkRP.createEntity( "Cooling Upgrade 1", {
        ent = "ch_bitminer_upgrade_cooling1",
        model = "models/craphead_scripts/bitminers/utility/cooling_upgrade_1.mdl",
        price = 3000,
        max = 10,
		category = "Bitminers - Upgrades",
        cmd = "buycooling1",
		hide = true,
		noDirectPurchase = true,
		allowed = AddSeasonJobs({ TEAM_CRYPTO }),
    } )

    DarkRP.createEntity( "Cooling Upgrade 2", {
        ent = "ch_bitminer_upgrade_cooling2",
        model = "models/craphead_scripts/bitminers/utility/cooling_upgrade_2.mdl",
        price = 4000,
        max = 10,
		category = "Bitminers - Upgrades",
        cmd = "buycooling2",
		hide = true,
		noDirectPurchase = true,
		allowed = AddSeasonJobs({ TEAM_CRYPTO }),
    } )
	
	DarkRP.createEntity( "Cooling Upgrade 3", {
        ent = "ch_bitminer_upgrade_cooling3",
        model = "models/craphead_scripts/bitminers/utility/cooling_upgrade_3.mdl",
        price = 5000,
        max = 10,
		category = "Bitminers - Upgrades",
        cmd = "buycooling3",
		hide = true,
		noDirectPurchase = true,
		allowed = AddSeasonJobs({ TEAM_CRYPTO }),
    } )

    DarkRP.createEntity( "RGB Kit Upgrade", {
        ent = "ch_bitminer_upgrade_rgb",
        model = "models/craphead_scripts/bitminers/utility/rgb_kit.mdl",
        price = 1000,
        max = 8,
		category = "Bitminers - Upgrades",
        cmd = "buyrgbkit",
		hide = true,
		noDirectPurchase = true,
		allowed = AddSeasonJobs({ TEAM_CRYPTO }),
    } )
	
	DarkRP.createEntity( "Power Supply Upgrade", {
        ent = "ch_bitminer_upgrade_ups",
        model = "models/craphead_scripts/bitminers/utility/ups_solo.mdl",
        price = 500,
        max = 8,
		category = "Bitminers - Upgrades",
        cmd = "buyupsupgrade",
		hide = true,
		noDirectPurchase = true,
		allowed = AddSeasonJobs({ TEAM_CRYPTO }),
    } )
	
	DarkRP.createEntity( "Fuel - Small", {
        ent = "ch_bitminer_power_generator_fuel_small",
        model = "models/craphead_scripts/bitminers/utility/jerrycan.mdl",
        price = 500,
        max = 5,
		category = "Bitminers - Upgrades",
        cmd = "buygeneratorfuelsmall",
		hide = true,
		noDirectPurchase = true,
		allowed = AddSeasonJobs({ TEAM_CRYPTO }),
    } )
	
	DarkRP.createEntity( "Fuel - Medium", {
        ent = "ch_bitminer_power_generator_fuel_medium",
        model = "models/craphead_scripts/bitminers/utility/jerrycan.mdl",
        price = 1000,
        max = 5,
		category = "Bitminers - Upgrades",
        cmd = "buygeneratorfuelmedium",
		hide = true,
		noDirectPurchase = true,
		allowed = AddSeasonJobs({ TEAM_CRYPTO }),
    } )
	
	DarkRP.createEntity( "Fuel - Large", {
        ent = "ch_bitminer_power_generator_fuel_large",
        model = "models/craphead_scripts/bitminers/utility/jerrycan.mdl",
        price = 1500,
        max = 5,
		category = "Bitminers - Upgrades",
        cmd = "buygeneratorfuellarge",
		hide = true,
		noDirectPurchase = true,
		allowed = AddSeasonJobs({ TEAM_CRYPTO }),
    } )
	
	DarkRP.createEntity( "Cleaning Fluid", {
        ent = "ch_bitminer_upgrade_clean_dirt",
        model = "models/craphead_scripts/bitminers/cleaning/spraybottle.mdl",
        price = 500,
        max = 5,
		category = "Bitminers - Upgrades",
        cmd = "buydirtcleanfluid",
		hide = true,
		noDirectPurchase = true,
		allowed = AddSeasonJobs({ TEAM_CRYPTO }),
    } )
	
	DarkRP.createEntity( "Alarm Upgrade", {
        ent = "ch_bitminer_upgrade_alarm",
        model = "models/craphead_scripts/adv_keys_2/alarm_module.mdl",
        price = 750,
        max = 2,
		category = "Bitminers - Upgrades",
        cmd = "buyalarmupgrade",
		hide = true,
		noDirectPurchase = true,
		allowed = AddSeasonJobs({ TEAM_CRYPTO }),
    } )
	
    DarkRP.createEntity( "Mute Upgrade", {
        ent = "ch_bitminer_upgrade_mute",
        model = "models/craphead_scripts/ch_printers/mute_upgrade.mdl",
        price = 600,
        max = 4,
		category = "Bitminers - Upgrades",
        cmd = "buymuteupgrade",
		hide = true,
		noDirectPurchase = true,
		allowed = AddSeasonJobs({ TEAM_CRYPTO }),
    } )

	DarkRP.createEntity( "Hacking USB", {
        ent = "ch_bitminer_hacking_usb",
        model = "models/craphead_scripts/bitminers/dlc/usb.mdl",
        price = 1500,
        max = 2,
		category = "Bitminers - Equipment",
        cmd = "buyhackingusb",
		allowed = AddSeasonJobs({ TEAM_CRYPTO, TEAM_HACKER }),
    } )

	DarkRP.createEntity( "Antivirus USB", {
        ent = "ch_bitminer_antivirus_usb",
        model = "models/craphead_scripts/bitminers/dlc/usb_second.mdl",
        price = 1500,
        max = 2,
		category = "Bitminers - Equipment",
        cmd = "buyantivirususb",
		allowed = AddSeasonJobs({ TEAM_CRYPTO }),
    } )

	DarkRP.createShipment( "Bitminers Remote Tablet", {
		model = "models/craphead_scripts/bitminers/dlc/mediapad.mdl",
		entity = "ch_bitminers_tablet",
		price = 5000,
		amount = 1,
		separate = true,
		pricesep = 2500,
		noship = true,
		self_supply = true,
		category = "Bitminers - Equipment",
		allowed = AddSeasonJobs({ TEAM_CRYPTO }),
	} )

	DarkRP.createEntity( "Bitminers Repair Wrench", {
        ent = "ch_bitminers_repair_wrench",
        model = "models/craphead_scripts/the_cocaine_factory/wrench/w_wrench.mdl",
        price = 1750,
        max = 1,
		category = "Bitminers - Equipment",
        cmd = "buyrepairwrench",
		allowed = AddSeasonJobs({ TEAM_CRYPTO }),
    } )

	if SERVER then
		hook.Run("CH_Bitminers.DarkRPEntitiesRegistered")
	end
end

timer.Simple( 5, function()
	CH_Bitminers_DarkRPEntities()
end )

-- 76561197970789347
