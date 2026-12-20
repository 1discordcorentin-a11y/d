-- oink.industries
-- lua source: addons/zeros-methlab_v1.6.5/lua/darkrp_modules/zmlab/sh_zmlab_darkrp.lua
/*
    Addon id: be62fefd-7d41-4d1b-93e3-68f56df7d547
    Version: v1.6.5 (stable)
*/

TEAM_ZMLAB_COOK = DarkRP.createJob("Fabricant de Meth", {
	color = Color(180, 70, 70),
	model = {""},
    description = "Un fabricant de produits illégaux.",
    weapons = {"pulse_inventory","weapon_pulse_phone","pulse_portefeuille"},
	command = "zmlab_MethCook",
	max = 8,
	salary = 5,
	admin = 0,
	vote = false,
	category = "Illégal",
	hasLicense = false
})                                                                                                                                                                                                                                                                                                                                                                                                                                        -- 7d0e679eb416257b201fd5716db621a352e314e9d80199ccad980b86e54397c6
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 29c271aa37a7dfd495e2f7c89dbdc8333cc6eacca473f2f481f8435cf971b839

DarkRP.createCategory{
	name = "MasterMethCook",
	categorises = "entities",
	startExpanded = true,
	color = Color(0, 107, 0, 255),
	canSee = function(ply) return true end,
	sortOrder = 103
}
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 76561199210590857
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 76561199210590857

DarkRP.createEntity("Combineur", {
	ent = "zmlab_combiner",
	model = "models/zerochain/zmlab/zmlab_combiner.mdl",
	price = 6000,
	max = 1,
	cmd = "buycombiner_zmlab",
	allowed = TEAM_ZMLAB_COOK,
	category = "MasterMethCook"
})

DarkRP.createEntity("Filtre a Gaz", {
	ent = "zmlab_filter",
	model = "models/zerochain/zmlab/zmlab_filter.mdl",
	price = 1000,
	max = 2,
	cmd = "buyfilter_zmlab",
	allowed = TEAM_ZMLAB_COOK,
	category = "MasterMethCook"
})

DarkRP.createEntity("Congelateur", {
	ent = "zmlab_frezzer",
	model = "models/zerochain/zmlab/zmlab_frezzer.mdl",
	price = 2000,
	max = 2,
	cmd = "buyfrezzer_zmlab",
	allowed = TEAM_ZMLAB_COOK,
	category = "MasterMethCook"
})
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 76561199210590857

DarkRP.createEntity("Boite de transport", {
	ent = "zmlab_collectcrate",
	model = "models/zerochain/zmlab/zmlab_transportcrate.mdl",
	price = 250,
	max = 5,
	cmd = "buycollectcrate_zmlab",
	allowed = TEAM_ZMLAB_COOK,
	category = "MasterMethCook"
})

DarkRP.createEntity("Méthylamine", {
	ent = "zmlab_methylamin",
	model = "models/zerochain/zmlab/zmlab_methylamin.mdl",
	price = 1000,
	max = 6,
	cmd = "buymethylamin_zmlab",
	allowed = TEAM_ZMLAB_COOK,
	category = "MasterMethCook"
})

DarkRP.createEntity("Aluminium", {
	ent = "zmlab_aluminium",
	model = "models/zerochain/zmlab/zmlab_aluminiumbox.mdl",
	price = 100,
	max = 6,
	cmd = "buyaluminium_zmlab",
	allowed = TEAM_ZMLAB_COOK,
	category = "MasterMethCook"
})

DarkRP.createEntity("Palette de Transport", {
	ent = "zmlab_palette",
	model = "models/props_junk/wood_pallet001a.mdl",
	price = 100,
	max = 3,
	cmd = "buypalette_zmlab",
	allowed = TEAM_ZMLAB_COOK,
	category = "MasterMethCook"
})

