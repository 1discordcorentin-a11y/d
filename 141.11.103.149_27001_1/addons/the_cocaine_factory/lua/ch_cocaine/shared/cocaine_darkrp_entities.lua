-- oink.industries
-- lua source: addons/the_cocaine_factory/lua/ch_cocaine/shared/cocaine_darkrp_entities.lua
-- Add all categories and DarkRP entities here automatically.

function SH_COCAINE_DarkRPAdds()
	-- Categories
	DarkRP.createCategory{
		name = "Cocaine Factory",
		categorises = "entities",
		startExpanded = true,
		color = Color(0, 107, 0, 255),
		canSee = function(ply) return true end,
		sortOrder = 80,
	}
	
	DarkRP.createCategory{
		name = "Cocaine Factory",
		categorises = "weapons",
		startExpanded = true,
		color = Color(0, 107, 0, 255),
		canSee = function(ply) return true end,
		sortOrder = 80,
	}
	
	DarkRP.createCategory{
		name = "Cocaine Factory",
		categorises = "shipments",
		startExpanded = true,
		color = Color(0, 107, 0, 255),
		canSee = function(ply) return true end,
		sortOrder = 80,
	}

	-- Entities
	DarkRP.createEntity("Bouteille d’eau", {
        ent = "cocaine_water",
        model = "models/craphead_scripts/the_cocaine_factory/utility/water.mdl",
        price = 75,
        max = 5,
        allowed = { TEAM_COCAINE },
		category = "Cocaine Factory",
        cmd = "buywater",
    })

    DarkRP.createEntity("Gazinière", {
        ent = "cocaine_stove",
        model = "models/craphead_scripts/the_cocaine_factory/stove/gas_stove.mdl",
        price = 1500,
        max = 2,
        allowed = { TEAM_COCAINE },
		category = "Cocaine Factory",
        cmd = "buystove",
    })

    DarkRP.createEntity("Marmite", {
        ent = "cocaine_cooking_pot",
        model = "models/craphead_scripts/the_cocaine_factory/utility/pot.mdl",
        price = 50,
        max = 10,
        allowed = { TEAM_COCAINE },
		category = "Cocaine Factory",
        cmd = "buypot",
    })
	
	DarkRP.createEntity("Seau", {
        ent = "cocaine_bucket",
        model = "models/craphead_scripts/the_cocaine_factory/utility/bucket.mdl",
        price = 75,
        max = 10,
        allowed = { TEAM_COCAINE },
		category = "Cocaine Factory",
        cmd = "buybucket",
    })

    DarkRP.createEntity("Feuilles", {
        ent = "cocaine_leaves",
        model = "models/craphead_scripts/the_cocaine_factory/utility/leaves.mdl",
        price = 50,
        max = 10,
        allowed = { TEAM_COCAINE },
		category = "Cocaine Factory",
        cmd = "buyleaves",
    })
	
	DarkRP.createEntity("Batterie", {
        ent = "cocaine_battery",
        model = "models/craphead_scripts/the_cocaine_factory/utility/battery.mdl",
        price = 150,
        max = 10,
        allowed = { TEAM_COCAINE },
		category = "Cocaine Factory",
        cmd = "buybattery",
    })

    DarkRP.createEntity("Cartouche de gaz", {
        ent = "cocaine_gas",
        model = "models/craphead_scripts/the_cocaine_factory/utility/gas_tank.mdl",
        price = 350,
        max = 8,
        allowed = { TEAM_COCAINE },
		category = "Cocaine Factory",
        cmd = "buygas",
    })

    DarkRP.createEntity("Égouttoir", {
        ent = "cocaine_drying_rack",
        model = "models/craphead_scripts/the_cocaine_factory/drying_rack/drying_rack.mdl",
        price = 1500,
        max = 2,
        allowed = { TEAM_COCAINE },
		category = "Cocaine Factory",
        cmd = "buydryingrack",
    })

    DarkRP.createEntity("Boîte à cocaïne", {
        ent = "cocaine_box",
        model = "models/craphead_scripts/the_cocaine_factory/utility/cocaine_box.mdl",
        price = 100,
        max = 4,
        allowed = { TEAM_COCAINE },
		category = "Cocaine Factory",
		cmd = "buycocainebox",
	})
	
	if not TCF.Config.InstallPlatesDefault then
		DarkRP.createEntity("Plaque de cuisson", {
			ent = "cocaine_cooking_plate",
			model = "models/craphead_scripts/the_cocaine_factory/utility/stove_upgrade.mdl",
			price = 250,
			max = 4,
        	allowed = { TEAM_COCAINE },
			category = "Cocaine Factory",
			cmd = "buyplateupgrade",
		})
	end
	
    DarkRP.createEntity("Extracteur de cocaïne", {
        ent = "cocaine_extractor",
        model = "models/craphead_scripts/the_cocaine_factory/extractor/extractor.mdl",
        price = 1750,
        max = 2,
        allowed = { TEAM_COCAINE },
		category = "Cocaine Factory",
        cmd = "buyextractor",
    })

    DarkRP.createEntity("Bicarbonate de soude", {
        ent = "cocaine_baking_soda",
        model = "models/craphead_scripts/the_cocaine_factory/utility/soda.mdl",
        price = 50,
        max = 5,
        allowed = { TEAM_COCAINE },
		category = "Cocaine Factory",
        cmd = "buybakingsoda",
    })
	
	-- Repair Wrench
--	DarkRP.createShipment("Repair Wrench (Cocaine Factory)", {
--		model = "models/craphead_scripts/the_cocaine_factory/wrench/w_wrench.mdl",
--		entity = "cocaine_repair_wrench",
--		price = 5000,
	--	amount = 10,
	--	separate = true,
	----	pricesep = 600,
	---	noship = false,
	--	allowed = { TEAM_ADMIN },
	--	category = "Cocaine Factory",
	--})
end
hook.Add( "loadCustomDarkRPItems", "SH_COCAINE_DarkRPAdds", SH_COCAINE_DarkRPAdds )
