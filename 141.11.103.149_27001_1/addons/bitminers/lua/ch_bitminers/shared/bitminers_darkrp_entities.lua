-- oink.industries
-- lua source: addons/bitminers/lua/ch_bitminers/shared/bitminers_darkrp_entities.lua
-- Add all categories and DarkRP entities here automatically.

function CH_BITMINERS_DarkRPEntities()
	-- Categories
	DarkRP.createCategory{
		name = "Bitcoin Equipement",
		categorises = "entities",
		startExpanded = true,
		color = Color(0, 107, 0, 255),
		canSee = function(ply) return true end,
		sortOrder = 50,
        
	}

	-- Entities
	DarkRP.createEntity("Cable d'alimentation", {
        ent = "ch_bitminer_power_cable",
        model = "models/craphead_scripts/bitminers/utility/plug.mdl",
        price = 150,
        max = 5,
		category = "Bitcoin Equipement",
        cmd = "buypowercable",
        allowed = { TEAM_CITOYEN },
    })

    DarkRP.createEntity("Generateur", {
        ent = "ch_bitminer_power_generator",
        model = "models/craphead_scripts/bitminers/power/generator.mdl",
        price = 1500,
        max = 4,
		category = "Bitcoin Equipement",
        cmd = "buypowergenerator",
        allowed = { TEAM_CITOYEN },
    })
	
	DarkRP.createEntity("Panneau Solaire", {
        ent = "ch_bitminer_power_solar",
        model = "models/craphead_scripts/bitminers/power/solar_panel.mdl",
        price = 3000,
        max = 2,
		category = "Bitcoin Equipement",
        cmd = "buysolarpanel",
        allowed = { TEAM_CITOYEN },
    })
	
	DarkRP.createEntity("Combineur de puissance", {
        ent = "ch_bitminer_power_combiner",
        model = "models/craphead_scripts/bitminers/power/power_combiner.mdl",
        price = 1000,
        max = 2,
		category = "Bitcoin Equipement",
        cmd = "buypowercombiner",
        allowed = { TEAM_CITOYEN },
    })
	
	DarkRP.createEntity("Generateur Radioactif", {
        ent = "ch_bitminer_power_rtg",
        model = "models/craphead_scripts/bitminers/power/rtg.mdl",
        price = 4500,
        max = 2,
		category = "Bitcoin Equipement",
        cmd = "buynucleargenerator",
        allowed = { TEAM_CITOYEN },
    })

    DarkRP.createEntity("Rac Bitcoin", {
        ent = "ch_bitminer_shelf",
        model = "models/craphead_scripts/bitminers/rack/rack.mdl",
        price = 5000,
        max = 1,
		category = "Bitcoin Equipement",
        cmd = "buyminingshelf",
        allowed = { TEAM_CITOYEN },
    })
	
	DarkRP.createEntity("Refroidissement 1", {
        ent = "ch_bitminer_upgrade_cooling1",
        model = "models/craphead_scripts/bitminers/utility/cooling_upgrade_1.mdl",
        price = 3000,
        max = 10,
		category = "Bitcoin Equipement",
        cmd = "buycooling1",
        allowed = { TEAM_CITOYEN },
    })

    DarkRP.createEntity("Refroidissement 2", {
        ent = "ch_bitminer_upgrade_cooling2",
        model = "models/craphead_scripts/bitminers/utility/cooling_upgrade_2.mdl",
        price = 4000,
        max = 10,
		category = "Bitcoin Equipement",
        cmd = "buycooling2",
        allowed = { TEAM_CITOYEN },
    })
	
	DarkRP.createEntity("Refroidissement 3", {
        ent = "ch_bitminer_upgrade_cooling3",
        model = "models/craphead_scripts/bitminers/utility/cooling_upgrade_3.mdl",
        price = 5000,
        max = 10,
		category = "Bitcoin Equipement",
        cmd = "buycooling3",
        allowed = { TEAM_CITOYEN },
    })

    DarkRP.createEntity("Carte Graphique", {
        ent = "ch_bitminer_upgrade_miner",
        model = "models/craphead_scripts/bitminers/utility/miner_solo.mdl",
        price = 350,
        max = 8,
		category = "Bitcoin Equipement",
        cmd = "buysingleminer",
        allowed = { TEAM_CITOYEN },
    })

    DarkRP.createEntity("KIT RGB", {
        ent = "ch_bitminer_upgrade_rgb",
        model = "models/craphead_scripts/bitminers/utility/rgb_kit.mdl",
        price = 300,
        max = 8,
		category = "Bitcoin Equipement",
        cmd = "buyrgbkit",
        allowed = { TEAM_CITOYEN },
    })
	
	DarkRP.createEntity("Alimentation", {
        ent = "ch_bitminer_upgrade_ups",
        model = "models/craphead_scripts/bitminers/utility/ups_solo.mdl",
        price = 500,
        max = 8,
		category = "Bitcoin Equipement",
        cmd = "buyupsupgrade",
        allowed = { TEAM_CITOYEN },
    })
	
	DarkRP.createEntity("Essence - Petit", {
        ent = "ch_bitminer_power_generator_fuel_small",
        model = "models/craphead_scripts/bitminers/utility/jerrycan.mdl",
        price = 500,
        max = 5,
		category = "Bitcoin Equipement",
        cmd = "buygeneratorfuelsmall",
        allowed = { TEAM_CITOYEN },
    })
	
	DarkRP.createEntity("Essence - Moyen", {
        ent = "ch_bitminer_power_generator_fuel_medium",
        model = "models/craphead_scripts/bitminers/utility/jerrycan.mdl",
        price = 1000,
        max = 5,
		category = "Bitcoin Equipement",
        cmd = "buygeneratorfuelmedium",
        allowed = { TEAM_CITOYEN },
    })
	
	DarkRP.createEntity("Essence - Grand", {
        ent = "ch_bitminer_power_generator_fuel_large",
        model = "models/craphead_scripts/bitminers/utility/jerrycan.mdl",
        price = 1500,
        max = 5,
		category = "Bitcoin Equipement",
        cmd = "buygeneratorfuellarge",
        allowed = { TEAM_CITOYEN },
    })
	
	DarkRP.createEntity("Nettoyant Panneau Solaire", {
        ent = "ch_bitminer_upgrade_clean_dirt",
        model = "models/craphead_scripts/bitminers/cleaning/spraybottle.mdl",
        price = 500,
        max = 5,
		category = "Bitcoin Equipement",
        cmd = "buydirtcleanfluid",
        allowed = { TEAM_CITOYEN },
    })
end
hook.Add( "loadCustomDarkRPItems", "CH_BITMINERS_DarkRPEntities", CH_BITMINERS_DarkRPEntities )
