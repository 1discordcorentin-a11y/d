-- oink.industries
-- lua source: addons/roasts-tokens/lua/roasts-tokens/plugins/packages/sh_cfg.lua
Tokens.Packages.Included = {
    ["csgo_weapon_package"] = {
        ids = {"ak_vulcan", "glock_fade", "awp_dragonlore"},
        names = {"AK47 | Vulcan", "Glock | Fade", "AWP | Dragon Lore"},
        originalPrice = 540
    },
    ["swep_package"] = {
        ids = {"hack_phone", "camo_swep", "magic_sword"},
        names = {"Hack Phone", "Cloak SWEP", "Magic Sword"},
        originalPrice = 360
    },
    ["raid_package"] = {
        ids = {"hack_phone", "keypad_cracker", "lockpick"},
        names = {"Hack Phone", "Keypad Cracker", "Lockpick"},
        originalPrice = 240
    },
    ["swag_package"] = {
        ids = {"kingcap", "ginger_mask", "csgo_m9_marble"},
        names = {"Kings Crown", "Ginger Bread Mask", "M9 | Marble Fade"},
        originalPrice = 305
    },
    ["swat_package"] = {
        ids = {"g36", "ithaca"},
        names = {"G36", "Ithaca"},
        originalPrice = 350
    },
    ["pubg_package"] = {
        ids = {"pan_hat", "crossbow", "scar"},
        names = {"Pan Hat", "Crossbow", "SCAR"},
        originalPrice = 335
    },
    ["merc_package"] = {
        ids = {"mask_6_2", "g36", "glock"},
        names = {"Skeleton Mask", "G36", "Glock"},
        originalPrice = 300
    },
    ["builder_package"] = {
        ids = {"5props", "10props", "sims3props"},
        names = {"+5 Prop Limit", "+10 Prop Limit", "Sims 3 Prop Pack"},
        originalPrice = 125
    },
    ["money_package"] = {
        ids = {"gold_5", "gold_10", "extra_printer"},
        names = {"+5 Gold Limit", "+10 Gold Limit", "Extra Printer"},
        originalPrice = 155
    },
    --[[ ["bunny_package"] = {
        ids = {"magic_sword", "climb_swep"},
        names = {"Magic Sword", "Climb SWEP"},
        originalPrice = 300
    }, ]]
    ["gordon_package"] = {
        ids = {"357", "crossbow", "crab_hat"},
        names = {"357 Revolver", "Crossbow", "Head Crab"},
        originalPrice = 330
    },
    ["silver_package"] = {
        ids = {"csgo_gut", "glock_candyapple"},
        names = {"Gut Knife", "Glock | Candy Apple"},
        originalPrice = 180
    },
    ["fate_package"] = {
        ids = {"weapon_case", "knife_case", "high_roller_case"},
        names = {"Weapons Case", "Knife Case", "Wiltons Case"},
        originalPrice = 140
    },
    ["magican_package"] = {
        ids = {"magic_sword", "camo_swep", "high_hat"},
        names = {"Magic Sword", "Cloak SWEP", "High Hat"},
        originalPrice = 330
    }
}

Tokens.Packages.Items = {
    Tokens.Packages.Create({
        id = "csgo_weapon_package",
        name = "CSGO Weapons",
        category = "Packages",
        price = 450,
        func = SERVER and Tokens.Packages.GiveItems(Tokens.Packages.Included["csgo_weapon_package"].ids),
    	model = "models/weapons/w_clout_awp.mdl"
    }),
    Tokens.Packages.Create({
        id = "swep_package",
        name = "SWEP Pack",
        category = "Packages",
        price = 400,
        func = SERVER and Tokens.Packages.GiveItems(Tokens.Packages.Included["swep_package"].ids),
    	model = "models/weapons/w_camphon2.mdl"
    }),
    Tokens.Packages.Create({
        id = "raid_package",
        name = "Raiding Essentials",
        category = "Packages",
        price = 200,
        func = SERVER and Tokens.Packages.GiveItems(Tokens.Packages.Included["raid_package"].ids),
    	model = "models/weapons/w_crowbar.mdl"
    }),
    Tokens.Packages.Create({
        id = "swag_package",
        name = "Swag Pack",
        category = "Packages",
        price = 250,
        func = SERVER and Tokens.Packages.GiveItems(Tokens.Packages.Included["swag_package"].ids),
        scale = 0.65,
		model = "models/sinful/smo/kingcap.mdl"
    }),
    Tokens.Packages.Create({
        id = "swat_package",
        name = "SWAT Kit",
        category = "Packages",
        price = 300,
        func = SERVER and Tokens.Packages.GiveItems(Tokens.Packages.Included["swat_package"].ids),
	    model = "models/drover/w_shield.mdl"
    }),
    Tokens.Packages.Create({
        id = "pubg_package",
        name = "PUBG Pack",
        category = "Packages",
        price = 280,
        func = SERVER and Tokens.Packages.GiveItems(Tokens.Packages.Included["pubg_package"].ids),
        scale = 0.8,
		model = "models/props_c17/metalPot002a.mdl"
    }),
    Tokens.Packages.Create({
        id = "merc_package",
        name = "Mercenary Pack",
        category = "Packages",
        price = 250,
        func = SERVER and Tokens.Packages.GiveItems(Tokens.Packages.Included["merc_package"].ids),
        scale = 0.8,
		model = "models/modified/mask6.mdl",
		skin = 2
    }),
    Tokens.Packages.Create({
        id = "builder_package",
        name = "Builder Pack",
        category = "Packages",
        price = 110,
        func = SERVER and Tokens.Packages.GiveItems(Tokens.Packages.Included["builder_package"].ids),
        model = "models/hunter/blocks/cube025x025x025.mdl"
    }),
    Tokens.Packages.Create({
        id = "money_package",
        name = "Money Maker",
        category = "Packages",
        price = 120,
        func = SERVER and Tokens.Packages.GiveItems(Tokens.Packages.Included["money_package"].ids),
        model = "models/okxapack/valuables/valuable_bar.mdl"
    }),
    --[[ Tokens.Packages.Create({
        id = "bunny_package",
        name = "Speed Demon",
        category = "Packages",
        price = 260,
        func = SERVER and Tokens.Packages.GiveItems(Tokens.Packages.Included["bunny_package"].ids),
    	model = "models/weapons/w_damascus_sword.mdl"
    }), ]]
    Tokens.Packages.Create({
        id = "gordon_package",
        name = "Gordon Freeman",
        category = "Packages",
        price = 300,
        func = SERVER and Tokens.Packages.GiveItems(Tokens.Packages.Included["gordon_package"].ids),
    	model = "models/weapons/w_crossbow.mdl"
    }),
    Tokens.Packages.Create({
        id = "silver_package",
        name = "Silver 1",
        category = "Packages",
        price = 150,
        func = SERVER and Tokens.Packages.GiveItems(Tokens.Packages.Included["silver_package"].ids),
    	model = "models/weapons/w_glck18cdaclt.mdl"
    }),
    Tokens.Packages.Create({
        id = "magican_package",
        name = "Magican Pack",
        category = "Packages",
        price = 270,
        func = SERVER and Tokens.Packages.GiveItems(Tokens.Packages.Included["magican_package"].ids),
        scale = 1.1,
		model = "models/highhat/highhat.mdl"
    }),
    Tokens.Packages.Create({
        id = "fate_package",
        name = "Fate Pack",
        category = "Packages",
        price = 120,
        func = SERVER and Tokens.Packages.GiveItems(Tokens.Packages.Included["fate_package"].ids),
        onlyTokens = true,
		model = "models/highhat/highhat.mdl"
    })
}
