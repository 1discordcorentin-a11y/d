-- oink.industries
-- lua source: gamemodes/darkrp/gamemode/config/sh_cigarette_factory_entities.lua
--[[
	Cigarette Factory (addon: cigarette_factory) - F4 entities for TEAM_CIGARETTE only.
	Entity classes and models match the addon entities under lua/entities/.
--]]

DarkRP.createCategory{
	name = "Cigarette Factory",
	categorises = "entities",
	startExpanded = true,
	color = Color(120, 100, 80, 255),
	canSee = function(ply) return true end,
	sortOrder = 14,
}

local cf_allowed = { TEAM_CIGARETTE }

DarkRP.createEntity("AUTO-CIG 2000", {
	ent = "cf_cigarette_machine",
	model = "models/cigarette_factory/cf_machine.mdl",
	price = 12500,
	max = 1,
	category = "Cigarette Factory",
	cmd = "buycfmachine",
	allowed = cf_allowed,
})

DarkRP.createEntity("Tobacco Pack", {
	ent = "cf_tobacco_pack",
	model = "models/cigarette_factory/cf_tobacco_pack.mdl",
	price = 900,
	max = 8,
	category = "Cigarette Factory",
	cmd = "buycftobacco",
	hide = true,
	noDirectPurchase = true,
	allowed = cf_allowed,
})

DarkRP.createEntity("Cigarette Paper Roll", {
	ent = "cf_roll_paper",
	model = "models/cigarette_factory/cf_rollpaper.mdl",
	price = 450,
	max = 8,
	category = "Cigarette Factory",
	cmd = "buycfpaper",
	hide = true,
	noDirectPurchase = true,
	allowed = cf_allowed,
})

DarkRP.createEntity("AUTO-CIG Storage Upgrade", {
	ent = "cf_storage_upgrade",
	model = "models/thrusters/jetpack.mdl",
	price = 6500,
	max = 2,
	category = "Cigarette Factory",
	cmd = "buycfstorageupgrade",
	hide = true,
	noDirectPurchase = true,
	allowed = cf_allowed,
})

DarkRP.createEntity("AUTO-CIG Engine Upgrade", {
	ent = "cf_engine_upgrade",
	model = "models/maxofs2d/thruster_propeller.mdl",
	price = 6000,
	max = 2,
	category = "Cigarette Factory",
	cmd = "buycfengineupgrade",
	hide = true,
	noDirectPurchase = true,
	allowed = cf_allowed,
})

DarkRP.createEntity("Cigarette Export Box", {
	ent = "cf_delievery_box",
	model = "models/props_junk/cardboard_box003a.mdl",
	price = 350,
	max = 4,
	category = "Cigarette Factory",
	cmd = "buycfexportbox",
	allowed = cf_allowed,
})

