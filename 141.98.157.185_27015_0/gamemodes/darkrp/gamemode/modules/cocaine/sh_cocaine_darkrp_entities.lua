-- oink.industries
-- lua source: gamemodes/darkrp/gamemode/modules/cocaine/sh_cocaine_darkrp_entities.lua
-- Add all categories and DarkRP entities here automatically.

function SH_COCAINE_DarkRPAdds()
	local allowed = {TEAM_COCAINE, TEAM_INSURGENT, TEAM_GANG_COOK}
	-- Entities
    DarkRP.createEntity("Stove", {
        ent = "cocaine_stove",
        model = "models/craphead_scripts/the_cocaine_factory/stove/gas_stove.mdl",
        price = 5000,
        max = 1,
		category = "Cocaine Factory",
        cmd = "buycokestove",
		allowed = allowed
    })

    DarkRP.createEntity("Cooking Pot", {
        ent = "cocaine_cooking_pot",
        model = "models/craphead_scripts/the_cocaine_factory/utility/pot.mdl",
        price = 250,
        max = 4,
		category = "Cocaine Factory",
        cmd = "buycokepot",
		allowed = allowed
    })

    DarkRP.createEntity("Drying Rack", {
        ent = "cocaine_drying_rack",
        model = "models/craphead_scripts/the_cocaine_factory/drying_rack/drying_rack.mdl",
        price = 5000,
        max = 1,
		category = "Cocaine Factory",
        cmd = "buydryingrack",
		allowed = allowed
    })

    DarkRP.createEntity("Cocaine Extractor", {
        ent = "cocaine_extractor",
        model = "models/craphead_scripts/the_cocaine_factory/extractor/extractor.mdl",
        price = 7500,
        max = 1,
		category = "Cocaine Factory",
        cmd = "buycokeextractor",
		allowed = allowed
    })

	DarkRP.createShipment("Repair Wench Cocaine", {
		model = "models/craphead_scripts/the_cocaine_factory/wrench/w_wrench.mdl",
		entity = "cocaine_repair_wrench",
		price = 5000,
		amount = 10,
		separate = true,
		pricesep = 600,
		noship = false,
		allowed = allowed,
		self_supply = true,
		category = "Weapons"
	})
end
hook.Add( "loadCustomDarkRPItems", "SH_COCAINE_DarkRPAdds", SH_COCAINE_DarkRPAdds )
