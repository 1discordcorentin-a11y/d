-- oink.industries
-- lua source: addons/roasts-tokens/lua/roasts-tokens/plugins/events/sh_darkrp_cfg.lua
function Tokens.Events.Load()
    Tokens.CFG.AddCategory("Events")
    Tokens.Events.OnGoing = {}
end

Tokens.Events.Items = {
    Tokens.Events.Create({
        id = "pickaxe_30min_25",
        name = "+25% Pickaxe DMG 30 min",
        category = "Events",
        price = 30,
        func = SERVER and Tokens.Events.Pickaxe(0.25, 1800),
		description = 'Gives everyones pickaxe +25% damage for 30 mins.',
        model = "models/weapons/w_pickaxe.mdl",
        event = "pickaxe"
    }),
    Tokens.Events.Create({
        id = "pickaxe_1hour_25",
        name = "+25% Pickaxe DMG 1 hour",
        category = "Events",
        price = 50,
        func = SERVER and Tokens.Events.Pickaxe(0.25, 3600),
		description = 'Gives everyones pickaxe +25% damage for 1 hour.',
        model = "models/weapons/w_pickaxe.mdl",
        event = "pickaxe"
    }),
    Tokens.Events.Create({
        id = "printer_boost_30min_50",
        name = "+50% Printer 30 min",
        category = "Events",
        price = 30,
        func = SERVER and Tokens.Events.Printer(0.5, 1800),
		description = 'Boosts everyones printers by 50% for 30 mins.',
        model = "models/props_c17/consolebox01a.mdl",
        event = "printer"
    }),
    Tokens.Events.Create({
        id = "printer_boost_1hour_50",
        name = "+50% Printer 1 hour",
        category = "Events",
        price = 50,
        func = SERVER and Tokens.Events.Printer(0.5, 3600),
		description = 'Boosts everyones printers by 50% for 1 hour.',
        model = "models/props_c17/consolebox01a.mdl",
        event = "printer"
    }),
    Tokens.Events.Create({
        id = "printer_boost_30min_75",
        name = "+75% Printer 30 mins",
        category = "Events",
        price = 40,
        func = SERVER and Tokens.Events.Printer(0.75, 1800),
		description = 'Boosts everyones printers by 75% for 30 mins.',
        model = "models/props_c17/consolebox01a.mdl",
        event = "printer"
    }),
    Tokens.Events.Create({
        id = "printer_boost_1hour_75",
        name = "+75% Printer 1 hour",
        category = "Events",
        price = 70,
        func = SERVER and Tokens.Events.Printer(0.75, 3600),
		description = 'Boosts everyones printers by 75% for 1 hour.',
        model = "models/props_c17/consolebox01a.mdl",
        event = "printer"
    }),
    --[[ Tokens.Events.Create({
        id = "bhop_swep_30min",
        name = "BHOP Swep 30 mins",
        category = "Events",
        price = 20,
        func = SERVER and Tokens.Events.SWEP("bhop_swep", 1800),
		description = 'Gives everyone bhop swep for 30 mins.',
        model = "models/props_junk/cardboard_box001b.mdl",
        event = "bhop_swep"
    }), ]]
    --[[ Tokens.Events.Create({
        id = "climb_swep_30min",
        name = "Climb Swep 30 mins",
        category = "Events",
        price = 20,
        func = SERVER and Tokens.Events.SWEP("climb_swep2", 1800),
		description = 'Gives everyone climb swep for 30 mins.',
        model = "models/props_junk/cardboard_box001b.mdl",
        event = "climb_swep2"
    }), ]]
	/*

    Tokens.Events.Create({
        id = "infected_event",
        name = "Infected",
        category = "Events",
        price = 30,
        canBuy = Cloud.Events.IsNotRunning,
        func = SERVER and Tokens.Events.CGEvent("infected"),
        model = "models/player/zombie_fast.mdl",
        boneNumber = 4
    }),
    Tokens.Events.Create({
        id = "gun_game_event",
        name = "Gun Game",
        category = "Events",
        price = 30,
        canBuy = Cloud.Events.IsNotRunning,
        func = SERVER and Tokens.Events.CGEvent("gun_game"),
        model = "models/weapons/w_ak47_m9k.mdl"
    }),
    Tokens.Events.Create({
        id = "one_chamber_event",
        name = "One In The Chamber",
        category = "Events",
        price = 30,
        canBuy = Cloud.Events.IsNotRunning,
        func = SERVER and Tokens.Events.CGEvent("one_in_chamber"),
        model = "models/weapons/w_hk45c.mdl"
    })
*/
}
