-- oink.industries
-- lua source: addons/roasts-tokens/lua/roasts-tokens/plugins/cases/sh_darkrp_cfg.lua
function Tokens.Cases.Load()
end

Tokens.Cases.Items = {
    Tokens.Cases.Create({
        id = "high_roller_case",
        name = "Wiltons Case",
        price = 35,
    	model = "models/mannco/manncrate.mdl"
    }),
    Tokens.Cases.Create({
        id = "poor_mans_case",
        name = "Poor Mans Case",
        price = 20,
    	model = "models/mannco/manncrate.mdl"
    }),
    Tokens.Cases.Create({
        id = "hats_case",
        name = "Hats Case",
        price = 30,
		type = "Cosmetics",
    	model = "models/mannco/manncrate.mdl"
    }),
    Tokens.Cases.Create({
        id = "mask_case",
        name = "Mask Case",
        price = 25,
		type = "Cosmetics",
    	model = "models/mannco/manncrate.mdl"
    }),
    Tokens.Cases.Create({
        id = "knife_case",
        name = "Knife Case",
        price = 50,
		type = "Weapons",
    	model = "models/mannco/manncrate.mdl"
    }),
    Tokens.Cases.Create({
        id = "weapon_case",
        name = "Weapons Case",
        price = 45,
		type = "Weapons",
    	model = "models/mannco/manncrate.mdl"
    }),
    Tokens.Cases.Create({
        id = "weapon_case2",
        name = "Weapons Case V2",
        price = 45,
		type = "Weapons",
    	model = "models/mannco/manncrate.mdl"
    }),
    Tokens.Cases.Create({
        id = "cosmetic_case",
        name = "Cosmetic Case",
        price = 20,
		type = "Cosmetics",
    	model = "models/mannco/manncrate.mdl"
    }),
    Tokens.Cases.Create({
        id = "cosmetic_2case",
        name = "Cosmetic Case V2",
		type = "Cosmetics",
        price = 20,
    	model = "models/mannco/manncrate.mdl"
    }),
    Tokens.Cases.Create({
        id = "halloween_2024_limited",
        name = "Halloween 2024 Limited",
		hidden = true,
        price = 25,
    	model = "models/halloween2015/pumbkin_n_f01.mdl"
    }),
    Tokens.Cases.Create({
        id = "halloween_2024",
        name = "Halloween 2024",
        price = 20,
    	model = "models/halloween2015/pumbkin_n_f01.mdl"
    }),
}

Tokens.Cases.Odds = {
    ["blue"] = 79.92,
    ["purple"] = 15.98,
    ["pink"] = 3.2,
    ["red"] = 0.64,
    ["yellow"] = 0.26
}

Tokens.Cases.QualityRanges = {
    blue   = { min = 1,  max = 60 },  -- Common
    purple = { min = 61, max = 80 },  -- Uncommon
    pink   = { min = 81, max = 90 },  -- Rare
    red    = { min = 91, max = 96 },  -- Epic
    yellow = { min = 97, max = 100 }, -- Legendary
}

Tokens.Cases.Contents = {
    ["cosmetic_2case"] = {
        ["blue"] = {
            "lamp_mask",
			"bucket_mask"
        },
        ["purple"] = {
            "turtle_hat",
            "pan_hat",
            "pot_mask",
        },
        ["pink"] = {
            "cap5",
            "mask_3",
        },
        ["red"] = {
            "mask_2_11",
            "ponchocap",
            "fox_mask",
        },
        ["yellow"] = {
            "fedora5",
            "mask_2_4",
            "ninja9",
        }
    },
    ["cosmetic_case"] = {
        ["blue"] = {
            "lamp_mask",
			"bucket_mask"
        },
        ["purple"] = {
            "turtle_hat",
            "crab_hat",
        },
        ["pink"] = {
            "mask_2",
            "mask_3_4",
            "black_beanie3"
        },
        ["red"] = {
            "mask_2_7",
            "mask_2_13",
        },
        ["yellow"] = {
            "mask_2_9",
            "mask_3_2",
        }
    },
    ["high_roller_case"] = {
        ["blue"] = {
            "gold_5",
            "pan_hat",
            "gold_10"
        },
        ["purple"] = {
            "frog_beanie",
            "snapback",
            "keypad_cracker",
            "cap"
        },
        ["pink"] = {
            "magic_sword",
            "csgo_butterfly_fade",
            "dbarrel"
        },
        ["red"] = {
            "mp7",
            "kingcap",
        },
        ["yellow"] = {
            "ak_vulcan",
            "crossbow"
        }
    },
    ["poor_mans_case"] = {
        ["blue"] = {
            "lamp_mask",
            "fidget_spinner",
            "gold_5",
        },
        ["purple"] = {
            "turtle_hat",
            "pan_hat",
            "crab_hat"
        },
        ["pink"] = {
            "striped_beanie3",
            "tec9",
            "csgo_gut",
            "python",
        },
        ["red"] = {
            "vector",
            "csgo_flip_fade",
        },
        ["yellow"] = {
            "crossbow"
        }
    },
    ["hats_case"] = {
        ["blue"] = {
            "pan_hat",
            "turtle_hat",
            "crab_hat"
        },
        ["purple"] = {
            "party_hat",
            "beer_hat",
            "chef_hat",
            "cowboy_hat"
        },
        ["pink"] = {
            "santa_hat",
            "flat_cap",
            "fedora4",
            "pimp5000_2"
        },
        ["red"] = {
            "kingcap",
            "peachcap",
        },
        ["yellow"] = {
            "snowsuitcap",
            "spacesuitcap"
        }
    },
    ["mask_case"] = {
        ["blue"] = {
            "lamp_mask",
            "bucket_mask",
            "pot_mask"
        },
        ["purple"] = {
            "mask_3_4",
            "mask_3",
            "payday_biglips"
        },
        ["pink"] = {
            "mask_3_8",
            "mask_5",
            "payday_skull"
        },
        ["red"] = {
            "mask_3_7",
            "mask_3_3",
            "payday_hardskull",
            "mask_2_14"
        },
        ["yellow"] = {
            "snorkelcap"
        }
    },
    ["knife_case"] = {
        ["blue"] = {
            "csgo_gut",
            "csgo_gut_crimson",
            "csgo_falchion"
        },
        ["purple"] = {
            "csgo_gut_fade",
            "csgo_falchion_fade",
            "csgo_flip"
        },
        ["pink"] = {
            "csgo_butterfly",
            "csgo_bayonet",
            "csgo_huntsman"
        },
        ["red"] = {
            "csgo_huntsman_marblefade",
            "csgo_karambit_tiger",
            "csgo_bowie_marble",
            "csgo_m9_fade",
            "csgo_m9_tiger",
            "csgo_m9_marble",
            "csgo_butterfly_fade"
        },
        ["yellow"] = {
            "awp_dragonlore"
        }
    },
    ["weapon_case"] = {
        ["blue"] = {
            "hk45",
            "python",
            "tec9",
        },
        ["purple"] = {
            "contender",
            "remington",
            "357",
        },
        ["pink"] = {
            "pdr",
            "ak47",
			"mossberg"
        },
        ["red"] = {
            "psg",
            "aw50"
        },
        ["yellow"] = {
            "crossbow"
        }
    },
    ["weapon_case2"] = {
        ["blue"] = { // 20-60
            "hk45",
            "python",
            "glock"
        },
        ["purple"] = { // 100
            "remington",
            "contender",
            "deagle"
        },
        ["pink"] = { // 150
            "sten",
            "pkm",
            "dbarrel"
        },
        ["red"] = { // 170-200
            "dragunov",
            "aw50"
        },
        ["yellow"] = {
            "ithaca"
        }
    },
	["halloween_2024_limited"] = {
        ["blue"] = { // 20-60
			"bucket_mask"
        },
        ["purple"] = { // 100
            "pan_hat",
        },
        ["pink"] = { // 150
            "teeth_2024",
            "horns_2024",
        },
        ["red"] = { // 170-200
            "frankenstein_2024",
            "evil_pumpkin_2024",
			"infected_2024",
			"devil_2024"
        },
        ["yellow"] = {
            "m9k_machete"
        }
    },
	["halloween_2024"] = {
        ["blue"] = {
			"bucket_mask"
        },
        ["purple"] = {
            "pan_hat",
        },
        ["pink"] = {
            "vortex_2024",
			"nose_2024"
        },
        ["red"] = { 
            "lucifier_2024",
			"alien_2024"
        },
        ["yellow"] = {
			"eaten_alive_2024",
        }
    },
}
