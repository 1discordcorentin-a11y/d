-- oink.industries
-- lua source: gamemodes/darkrp/gamemode/config/entities.lua
DarkRP.createEntity("cashdesk", {
	noSell = true,
	ent = "deployable_shipment",
	model = "models/grinchfox/itemshop.mdl",
	price = 0,
	max = 5,
	cmd = "buycashdesk",
	allowed = {TEAM_TRADE, TEAM_GUN, TEAM_BARTENDER},
	deployable_box = "models/props_junk/wood_crate002a.mdl",
	deployable_class = "cashdesk",
	deployable_dist = 200,
	deployable_inityaw = -90,
})

DarkRP.createEntity("shop_warehouse", {
	title = DarkRP.getPhrase("shop_warehouse"),
	noSell = true,
	ent = "deployable_shipment",
	model = "models/props/cs_office/shelves_metal.mdl",
	price = 0,
	max = 0,
	cmd = "buyshopwarehouse",
	allowed = {TEAM_TRADE, TEAM_GUN},
	deployable_box = "models/props_junk/wood_crate002a.mdl",
	deployable_class = "shop_warehouse",
	deployable_dist = 200,
	deployable_withoutBox = true,
	deployable_check = function(pl, pos)
		return DarkRP.Shops.CanPlaceWarehouse(pl, pos)
	end,
	deployable_validate = function(pl, ent)
		return DarkRP.Shops.ValidateWarehousePlacement(pl, ent)
	end,
})

do -- printers
	DarkRP.createEntity("money_printer", {
		title = DarkRP.getPhrase("money_printer"),
		noSell = true,
		ent = "money_printer",
		model = "models/grinchfox/rp/printer2.mdl",
		price = GAMEMODE.Config.printercost,
		max = 0,
		cmd = "buymoneyprinter",
	})
end

do -- trader stuff

	DarkRP.createEntity("game_table", {
		title = DarkRP.getPhrase("gametable_title"),
		ent = "deployable_shipment",
		model = "models/props/de_tides/restaurant_table.mdl",
		price = 2000,
		max = 10,
		cmd = "buygametable",
		allowed = {TEAM_TRADE},
		deployable_box = "models/props_junk/wood_crate002a.mdl",
		deployable_class = "game_table",
		deployable_dist = 200,
		deployable_inityaw = 180
	})

	DarkRP.createEntity("fireworks", {
		ent = "firework_container",
		model = "models/turtle/firework.mdl",
		price = 3000,
		max = 10,
		cmd = "buyfirework",
		allowed = {TEAM_TRADE},
		noSell = not server.newyear,
	})

	DarkRP.createEntity("soccer_ball", {
		ent = "sent_soccerball",
		model = "models/props_phx/misc/soccerball.mdl",
		price = 1500,
		max = 10,
		cmd = "buysoccerball",
		allowed = {TEAM_TRADE}
	})

	DarkRP.createEntity("piano", {
		ent = "deployable_shipment",
		model = "models/fishy/furniture/piano.mdl",
		price = 1000,
		max = 5,
		cmd = "buypiano",
		allowed = {TEAM_TRADE},
		deployable_box = "models/props_junk/wood_crate002a.mdl",
		deployable_class = "gmt_instrument_piano",
		deployable_dist = 200,
		deployable_inityaw = 180
	})

	DarkRP.createEntity("drums", {
		ent = "deployable_shipment",
		model = "models/yukitheater/drums.mdl",
		price = 1000,
		max = 5,
		cmd = "buydrums",
		allowed = {TEAM_TRADE},
		deployable_box = "models/props_junk/wood_crate002a.mdl",
		deployable_class = "instrument_drum",
		deployable_dist = 200,
		deployable_inityaw = 180
	})

	DarkRP.createEntity("trampoline", {
		ent = "deployable_shipment",
		model = "models/gmod_tower/trampoline.mdl",
		price = 1000,
		max = 5,
		cmd = "buytrampoline",
		allowed = {TEAM_TRADE},
		deployable_box = "models/props_junk/wood_crate002a.mdl",
		deployable_class = "trampoline",
		deployable_dist = 200,
		deployable_inityaw = 180
	})

	DarkRP.createEntity("itemshop", {
		noSell = true,
		ent = "deployable_shipment",
		model = "models/grinchfox/rp/itemshop.mdl",
		price = 3000,
		max = 5,
		cmd = "buyvending",
		allowed = {TEAM_TRADE},
		deployable_box = "models/props_junk/wood_crate002a.mdl",
		deployable_class = "nx_itemshop",
		deployable_dist = 200,
		deployable_inityaw = -90,
	})

	DarkRP.createEntity("wepdetector", {
		ent = "deployable_shipment",
		model = "models/grinchfox/rp/frame.mdl",
		price = 1000,
		max = 5,
		cmd = "buy-буква-п",
		allowed = {TEAM_TRADE},
		deployable_box = "models/props_junk/wood_crate002a.mdl",
		deployable_class = "wepdetector",
		deployable_dist = 200
	})

	DarkRP.createEntity("turret", {
		ent = "deployable_shipment",
		model = "models/grinchfox/turret.mdl",
		price = 20000,
		max = 5,
		cmd = "buyturret",
		allowed = {TEAM_TRADE},
		deployable_box = "models/Items/item_item_crate.mdl",
		deployable_class = "nx_turret",
		deployable_dist = 140,
		deployable_inityaw = 180
	})


	DarkRP.createEntity("mediaplayer_small", {
		ent = "deployable_shipment",
		model = "models/props_phx/rt_screen.mdl",
		price = 1500,
		max = 7,
		cmd = "buymediatv",
		allowed = {TEAM_TRADE},
		deployable_box = "models/props_junk/wood_crate002a.mdl",
		deployable_class = "restvideo_tv",
		deployable_dist = 200,
		deployable_inityaw = 180,
		deployable_moveable = true,
		noSell = not DarkRP.Config.mediaPlayerEnabled,
	})

	DarkRP.createEntity("mediaplayer_big", {
		ent = "deployable_shipment",
		model = "models/gmod_tower/suitetv_large.mdl",
		price = 3000,
		max = 7,
		cmd = "buymediabigtv",
		allowed = {TEAM_TRADE},
		deployable_box = "models/props_junk/wood_crate002a.mdl",
		deployable_class = "restvideo_tv",
		deployable_dist = 200,
		deployable_inityaw = 180,
		deployable_moveable = true,
		noSell = not DarkRP.Config.mediaPlayerEnabled,
	})

	DarkRP.createEntity("mediaplayer_billboard", {
		ent = "deployable_shipment",
		model = "models/hunter/plates/plate5x8.mdl",
		price = 4500,
		max = 7,
		cmd = "buymediabillboard",
		allowed = {TEAM_TRADE},
		deployable_box = "models/props_junk/wood_crate002a.mdl",
		deployable_class = "restvideo_tv",
		deployable_dist = 200,
		deployable_inityaw = 180,
		deployable_moveable = true,
		noSell = not DarkRP.Config.mediaPlayerEnabled,
	})

	DarkRP.createEntity("mediaplayer_crt", {
		ent = "deployable_shipment",
		model = "models/props/de_inferno/tv_monitor01.mdl",
		price = 2000,
		max = 7,
		cmd = "buymediacrttv",
		allowed = {},
		deployable_box = "models/items/item_item_crate.mdl",
		deployable_class = "restvideo_crt",
		deployable_pocketable = true,
		deployable_dist = 200,
		deployable_inityaw = 180,
		deployable_moveable = true,
		noSell = not DarkRP.Config.mediaPlayerEnabled,
	})

	--[[
	DarkRP.createEntity("charger_medkit", {
		ent = "charger_medkit",
		model = "models/props_combine/health_charger001.mdl",
		price = 4000,
		max = 8,
		cmd = "buychargermedkit",
		allowed = {TEAM_TRADE}
	})
	]]

	DarkRP.createEntity("charger_suit", {
		ent = "charger_suit",
		model = "models/props_combine/suit_charger001.mdl",
		price = 6000,
		max = 8,
		cmd = "buychargersuit",
		allowed = {TEAM_TRADE}
	})

	DarkRP.createEntity("charger_battery", {
		ent = "charger_battery",
		model = "models/Items/battery.mdl",
		price = 1500,
		max = 30,
		cmd = "buychargerbattery",
		allowed = {TEAM_TRADE}
	})

	DarkRP.createEntity("nx_medcenter_energy", {
		noSell = true,
		ent = "nx_medcenter_energy",
		model = "models/healthvial.mdl",
		price = 1500,
		max = 8,
		cmd = "buymedcenterammo",
		allowed = {TEAM_MEDIC}
	})

	DarkRP.createEntity("radar", {
		ent = "radar",
		model = "models/beer/wiremod/gps.mdl",
		price = 2000,
		max = 30,
		cmd = "buyradar",
		allowed = {TEAM_TRADE}
	})

	DarkRP.createEntity("heatmap", {
		ent = "heatmap",
		model = "models/beer/wiremod/gps.mdl",
		price = 10000,
		max = 30,
		cmd = "buyheatmap",
		allowed = {TEAM_TRADE}
	})

	--[[
	DarkRP.createEntity("microwave", {
		ent = "microwave",
		model = "models/props/cs_office/microwave.mdl",
		price = 400,
		max = 2,
		cmd = "buymicrowave",
		allowed = {TEAM_COOK, TEAM_TRADE}
	})
	]]

	DarkRP.createEntity("pot", {
		noSell = true,
		ent = "nx_pot",
		model = "models/grinchfox/rp/pot.mdl",
		price = 200,
		max = 30,
		cmd = "buypot",
		allowed = {TEAM_TRADE}
	})

	DarkRP.createEntity("fertilizer", {
		ent = "nx_fertilizer",
		stockStackable = true,
		model = "models/grinchfox/rp/fertbag.mdl",
		price = 200,
		max = 30,
		cmd = "buyfertilizer",
		allowed = {TEAM_TRADE}
	})

	DarkRP.createEntity("seedbag_orange", {
		ent = "nx_seedbag",
		model = "models/grinchfox/rp/orangetree.mdl",
		seedtype = "orange",
		stockStackable = true,
		skin = 1,
		price = 300,
		max = 30,
		cmd = "buyseed_orange",
		allowed = {TEAM_TRADE}
	})

	DarkRP.createEntity("seedbag_weed", {
		ent = "nx_seedbag",
		model = "models/grinchfox/rp/weed.mdl",
		seedtype = "weed",
		stockStackable = true,
		skin = 0,
		price = 350,
		max = 30,
		cmd = "buyseed_weed",
		allowed = {TEAM_TRADE}
	})
end


do -- durgz

	DarkRP.createEntity("beer", {
		ent = "nx_drug",
		model = "models/drug_mod/alcohol_can.mdl",
		price = 200,
		max = 8,
		cmd = "buybeer",
		allowed = {TEAM_COOK, TEAM_TRADE},
		preSpawn = function(ent)
			ent:SetDrug("beer")
		end,
	})

	DarkRP.createEntity("cigarettes", {
		ent = "nx_drug",
		model = "models/boxopencigshib.mdl",
		price = 150,
		max = 8,
		cmd = "buyсиги",
		allowed = {TEAM_COOK, TEAM_TRADE},
		preSpawn = function(ent)
			ent:SetDrug("cigarettes")
		end,
	})

	DarkRP.createEntity("lsd", {
		ent = "nx_drug",
		model = "models/smile/smile.mdl",
		price = 200,
		max = 8,
		cmd = "buylsd",
		allowed = {TEAM_COOK, TEAM_TRADE},
		preSpawn = function(ent)
			ent:SetDrug("lsd")
		end,
	})

end

do -- attachments

	--[[DarkRP.createEntity("att_acog", {
		title = DarkRP.getPhrase("sights", "ACOG 4x"),
		ent = "fas2_att_acog",
		model = "models/items/boxmrounds.mdl",
		price = 350,
		max = 8,
		cmd = "buyacog",
		allowed = {TEAM_GUN},
	})]]

	DarkRP.createEntity("att_compm4", {
		title = DarkRP.getPhrase("sights", "CompM4"),
		ent = "fas2_att_compm4",
		model = "models/items/boxmrounds.mdl",
		icon = "vgui/fas2atts/compm4",
		price = 1500,
		max = 8,
		cmd = "buycompm4",
		allowed = {TEAM_GUN},
	})

	DarkRP.createEntity("att_c9", {
		title = DarkRP.getPhrase("sights", "ELCAN C79"),
		ent = "fas2_att_c79",
		model = "models/items/boxmrounds.mdl",
		icon = "vgui/fas2atts/c79",
		price = 1500,
		max = 8,
		cmd = "buyelcan",
		allowed = {TEAM_GUN},
	})

	DarkRP.createEntity("att_eotech", {
		title = DarkRP.getPhrase("sights", "EoTech 553"),
		ent = "fas2_att_eotech",
		model = "models/items/boxmrounds.mdl",
		icon = "vgui/fas2atts/eotech553",
		price = 1500,
		max = 8,
		cmd = "buyeotech",
		allowed = {TEAM_GUN},
	})

	DarkRP.createEntity("att_leupold", {
		title = DarkRP.getPhrase("sights", "Leupold MK4"),
		ent = "fas2_att_leupold",
		model = "models/items/boxmrounds.mdl",
		icon = "vgui/fas2atts/mk4",
		price = 2000,
		max = 8,
		cmd = "buymk4",
		allowed = {TEAM_GUN},
	})

	DarkRP.createEntity("att_pso1", {
		title = DarkRP.getPhrase("sights", "PSO-1"),
		ent = "fas2_att_pso1",
		model = "models/items/boxmrounds.mdl",
		icon = "vgui/fas2atts/pso1",
		price = 2000,
		max = 8,
		cmd = "buypso1",
		allowed = {TEAM_GUN},
	})

	DarkRP.createEntity("att_tritium", {
		title = DarkRP.getPhrase("tritium_sights"),
		ent = "fas2_att_tritiumsights",
		model = "models/items/boxmrounds.mdl",
		icon = "vgui/fas2atts/tritiumsights",
		price = 350,
		max = 8,
		cmd = "buytritiumsights",
		allowed = {TEAM_GUN},
	})

	--[[
	DarkRP.createEntity("att_foregrip", {
		title = DarkRP.getPhrase("foregrip"),
		ent = "fas2_att_foregrip",
		model = "models/items/boxmrounds.mdl",
		icon = "vgui/fas2atts/foregrip",
		price = 450,
		max = 8,
		cmd = "buyforegrip",
		allowed = {TEAM_GUN},
	})

	DarkRP.createEntity("att_bipod", {
		title = DarkRP.getPhrase("bipod"),
		ent = "fas2_att_harrisbipod",
		model = "models/items/boxmrounds.mdl",
		icon = "vgui/fas2atts/harrisbipod",
		price = 450,
		max = 8,
		cmd = "buybipod",
		allowed = {TEAM_GUN},
	})
	]]

	DarkRP.createEntity("att_silencer", {
		title = DarkRP.getPhrase("silencer"),
		ent = "fas2_att_suppressor",
		model = "models/items/boxmrounds.mdl",
		icon = "vgui/fas2atts/suppressor",
		price = 2500,
		max = 8,
		cmd = "buysuppressor",
		allowed = {TEAM_GUN},
	})

	--[[DarkRP.createEntity("att_m2120mag", {
		title = DarkRP.getPhrase("clip", "M21 20RND"),
		ent = "fas2_att_m2120mag",
		model = "models/items/boxmrounds.mdl",
		price = 450,
		max = 8,
		cmd = "buym21mag",
		allowed = {TEAM_GUN},
	})]]

	--[[DarkRP.createEntity("att_mp5k30mag", {
		title = DarkRP.getPhrase("clip", "MP5K 30RND"),
		ent = "fas2_att_mp5k30mag",
		model = "models/items/boxmrounds.mdl",
		price = 450,
		max = 8,
		cmd = "buymp5kmag",
		allowed = {TEAM_GUN},
	})]]

	DarkRP.createEntity("att_sg55x30mag", {
		title = DarkRP.getPhrase("clip", "SG55X 30RND"),
		ent = "fas2_att_sg55x30mag",
		model = "models/items/boxmrounds.mdl",
		icon = "vgui/fas2atts/sg55xmag",
		price = 1000,
		max = 8,
		cmd = "buysg55xmag",
		allowed = {TEAM_GUN},
	})

	DarkRP.createEntity("att_sks20mag", {
		title = DarkRP.getPhrase("clip", "SKS 20RND"),
		ent = "fas2_att_sks20mag",
		model = "models/items/boxmrounds.mdl",
		icon = "vgui/fas2atts/sks20mag",
		price = 2000,
		max = 8,
		cmd = "buysks20mag",
		allowed = {TEAM_GUN},
	})

	DarkRP.createEntity("att_sks30mag", {
		title = DarkRP.getPhrase("clip", "SKS 30RND"),
		ent = "fas2_att_sks30mag",
		model = "models/items/boxmrounds.mdl",
		icon = "vgui/fas2atts/sks30mag",
		price = 3000,
		max = 8,
		cmd = "buysks30mag",
		allowed = {TEAM_GUN},
	})

end

local function setPlanterItem(ent)
	ent.DarkRPItem = DarkRPEntities[ent.itemid]
end

for _, slots in ipairs({3, 9}) do
	local size = slots == 3 and "3x1" or "3x3"
	local class = "rp_planter_" .. size
	DarkRP.createEntity(class, {
		shopOrder = DarkRPEntitiesKeys.pot.id,
		ent = "deployable_shipment",
		deployable_class = class,
		deployable_create = setPlanterItem,
		deployable_keepPlaced = true,
		deployable_box = "models/props_junk/wood_crate002a.mdl",
		deployable_dist = 200,
		model = "models/asummonster/planters/planter_" .. size .. ".mdl",
		price = 200 * slots,
		max = 30,
		allowed = {TEAM_TRADE},
	})
end

DarkRP.createEntity("rp_power_strip", {
	ent = "rp_power_strip",
	model = "models/nxserv/power_strip_4.mdl",
	price = 500,
	max = 5,
	allowed = {TEAM_TRADE},
})

DarkRP.createEntity("rp_generator", {
	ent = "rp_generator",
	model = "models/nxserv/generator.mdl",
	price = 5000,
	max = 2,
	allowed = {TEAM_TRADE},
})

