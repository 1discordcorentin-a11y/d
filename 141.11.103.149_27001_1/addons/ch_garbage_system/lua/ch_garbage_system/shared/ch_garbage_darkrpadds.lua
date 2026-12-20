-- oink.industries
-- lua source: addons/ch_garbage_system/lua/ch_garbage_system/shared/ch_garbage_darkrpadds.lua
function CH_GarbageSystem.DarkRPAdds()
	TEAM_GARBAGECOLLECTOR = DarkRP.createJob( "Eboueur", {
		color = Color( 70, 70, 70, 255 ),
		model = "",
		description = [[Récupérez des bennes et des poubelles dans les rues pour gagner de l'argent..]],
		weapons = {"weapon_ch_atm_card","pulse_inventory","weapon_pulse_phone","pulse_portefeuille"},
		command = "garbagecollector",
		max = 6,
		salary = 5,
		admin = 0,
		vote = false,
    	category = "Civil",
		hasLicense = false
	} )
	
	--[[
		Add garbage entities
	--]]
	-- Categories
	DarkRP.createCategory{
		name = "Eboueur",
		categorises = "entities",
		startExpanded = true,
		color = Color( 70, 70, 70, 255 ),
		canSee = function( ply ) return true end,
		sortOrder = 70,
	}
	
	DarkRP.createCategory{
		name = "Eboueur",
		categorises = "shipments",
		startExpanded = true,
		color = Color( 70, 70, 70, 255 ),
		canSee = function( ply ) return true end,
		sortOrder = 70,
	}
	
	-- Entities
	DarkRP.createEntity("Sac Poubelles (Petit)", {
        ent = "ch_garbage_small_trashbag",
        model = "models/craphead_scripts/trash/utility/trashbag_scale_0p9.mdl",
        price = 250,
        max = 5,
		category = "Garbage",
        cmd = "buysmalltrashbag",
        allowed = { TEAM_GARBAGECOLLECTOR },
    })
	
	DarkRP.createEntity("Sac Poubelles (Moyen)", {
        ent = "ch_garbage_medium_trashbag",
        model = "models/craphead_scripts/trash/utility/trashbag_scale_1p2.mdl",
        price = 350,
        max = 5,
		category = "Garbage",
        cmd = "buymediumtrashbag",
        allowed = { TEAM_GARBAGECOLLECTOR },
    })
	
	DarkRP.createEntity("Sac Poubelles (Large)", {
        ent = "ch_garbage_large_trashbag",
        model = "models/craphead_scripts/trash/utility/trashbag_scale_1p5.mdl",
        price = 500,
        max = 5,
		category = "Garbage",
        cmd = "buylargetrashbag",
        allowed = { TEAM_GARBAGECOLLECTOR },
    })
	
	-- Shipments
	DarkRP.createShipment("Sac Poubelles", {
		model = "models/craphead_scripts/trash/weapons/w_trashbag.mdl",
		entity = "ch_garbage_trash_bag",
		category = "Garbage",
		price = 5000,
		amount = 10,
		seperate = true,
		pricesep = 500,
		noship = false,
        allowed = { TEAM_GARBAGECOLLECTOR },
	})
end
hook.Add( "loadCustomDarkRPItems", "CH_GarbageSystem.DarkRPAdds", CH_GarbageSystem.DarkRPAdds )
