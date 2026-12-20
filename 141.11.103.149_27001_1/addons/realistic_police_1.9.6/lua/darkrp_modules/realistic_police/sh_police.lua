-- oink.industries
-- lua source: addons/realistic_police_1.9.6/lua/darkrp_modules/realistic_police/sh_police.lua
/*
    Addon id: e7709ac2-cc0b-41b1-845d-7528015000ee
    Version: 1.9.6 (stable)
*/


DarkRP.createCategory{
	name = "Sécurité",
	categorises = "entities",
	startExpanded = true,
	color = Color(252, 133, 0),
	canSee = function(ply) return true end,
	sortOrder = 100
}

DarkRP.createEntity("Camera", {
	ent = "realistic_police_camera",
	model = "models/wasted/wasted_kobralost_camera.mdl",
	price = 160,
	max = 10,
	cmd = "realistic_police_camera",
	--allowed = TEAM_CAMERAREPAIRER,
	category = "Sécurité"
})
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 0a0c4b63763c6e2371636b05178eeeea74bd9af5300d20527dfb3b5fb1057670
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 76561199062276740

DarkRP.createEntity("Ecran", {
	ent = "realistic_police_screen",
	model = "models/props/cs_office/tv_plasma.mdl",
	price = 120,
	max = 1,
	cmd = "realistic_police_screen",
	category = "Sécurité"
})
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 76561199062276765
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 76561199062276765

