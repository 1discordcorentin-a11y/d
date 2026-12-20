-- oink.industries
-- lua source: addons/ch_atm/lua/ch_atm/shared/ch_atm_darkrpadds.lua
function CH_ATM.DarkRPAdds()
	DarkRP.createEntity("TPE", {
		ent = "ch_atm_card_scanner",
		model = "models/craphead_scripts/ch_atm/terminal.mdl",
		price = 250,
		max = 2,
		cmd = "buycreditcardterminal"
	})
end
hook.Add( "loadCustomDarkRPItems", "CH_ATM.DarkRPAdds", CH_ATM.DarkRPAdds )
