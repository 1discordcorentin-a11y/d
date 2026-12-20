-- oink.industries
-- lua source: addons/roasts-tokens/lua/roasts-tokens/plugins/permawep/sh_cfg.lua
function Tokens.Permaweps.Load()
    Tokens.CFG.AddCategory("Weapons")
    Tokens.CFG.AddCategory("Sweps")
    Tokens.CFG.AddCategory("CS:GO")
    Tokens.CFG.AddCategory("CS:S")
    Tokens.CFG.AddCategory("Vapes")
end

Tokens.Permaweps.Items = {
    Tokens.Permaweps.Create({
        id = "tec9",
        name = "Tec9",
        category = "Weapons",
        price = 60,
    	model = "models/weapons/w_intratec_tec9.mdl",
		swep = "m9k_tec9"
    }),
    Tokens.Permaweps.Create({
        id = "css_duelies",
        name = "Duel Elites",
        category = "CS:S",
        price = 80,
    	model = "models/weapons/w_pist_elite.mdl",
		swep = "bb_dualelites"
    }),
    Tokens.Permaweps.Create({
        id = "css_deagle",
        name = "Deagle",
        category = "CS:S",
        price = 100,
    	model = "models/weapons/w_pist_deagle.mdl",
		swep = "bb_deagle"
    }),
    Tokens.Permaweps.Create({
        id = "css_xm014",
        name = "XM014",
        category = "CS:S",
        price = 120,
    	model = "models/weapons/w_shot_xm1014.mdl",
		swep = "bb_xm1014"
    }),
    Tokens.Permaweps.Create({
        id = "css_m3",
        name = "M3 Super 90",
        category = "CS:S",
        price = 120,
    	model = "models/weapons/w_shot_m3super90.mdl",
		swep = "bb_m3"
    }),
    Tokens.Permaweps.Create({
        id = "css_awp",
        name = "AWP",
        category = "CS:S",
        price = 150,
    	model = "models/weapons/w_snip_awp.mdl",
		swep = "bb_awp"
    }),
    Tokens.Permaweps.Create({
        id = "css_sg550",
        name = "SG550",
        category = "CS:S",
        price = 120,
    	model = "models/weapons/w_snip_sg550.mdl",
		swep = "bb_sg550"
    }),
    Tokens.Permaweps.Create({
        id = "css_m249",
        name = "M249",
        category = "CS:S",
        price = 140,
    	model = "models/weapons/w_mach_m249para.mdl",
		swep = "bb_m249"
    }),
    Tokens.Permaweps.Create({
        id = "hk45",
        name = "HK45 Pistol",
        category = "Weapons",
        price = 20,
	    model = "models/weapons/w_hk45c.mdl",
		swep = "m9k_hk45"
    }),
    Tokens.Permaweps.Create({
        id = "glock",
        name = "Glock 18",
        category = "Weapons",
        price = 60,
	    model = "models/weapons/w_dmg_glock.mdl",
		swep = "m9k_glock"
    }),
    Tokens.Permaweps.Create({
        id = "ak47",
        name = "AK47",
        category = "Weapons",
        price = 120,
        rp_cash_price = 15000000,
	    model = "models/weapons/w_ak47_m9k.mdl",
		swep = "m9k_ak47"
    }),
    Tokens.Permaweps.Create({
        id = "hksl8",
        name = "HK SL8",
        category = "Weapons",
        price = 130,
	    model = "models/weapons/w_hk_sl8.mdl",
		swep = "m9k_sl8"
    }),
    Tokens.Permaweps.Create({
        id = "sten",
        name = "Sten",
        category = "Weapons",
        price = 120,
    	model = "models/weapons/w_sten.mdl",
		swep = "m9k_sten"
    }),
    Tokens.Permaweps.Create({
        id = "ryry_m9k_remington",
        name = "R5RGP",
        category = "Weapons",
        price = 120,
	    model = "models/weapons/w_kac_pdw.mdl",
		hidden = true,
		swep = "ryry_m9k_remington"
    }),
	Tokens.Permaweps.Create({
        id = "m9k_bo1_spc",
        name = "Spectre",
        category = "Weapons",
        price = 120,
	    model = "models/weapons/w_bo1_spectre.mdl",
		hidden = true,
		swep = "m9k_bo1_spc"
    }),
    Tokens.Permaweps.Create({
        id = "pdw",
        name = "PDW Rifle",
        category = "Weapons",
        price = 120,
	    model = "models/weapons/w_kac_pdw.mdl",
		hidden = true,
		swep = "m9k_kac_pdw"
    }),
    Tokens.Permaweps.Create({
        id = "mac_bo2_xpr50",
        name = "XPR",
        category = "Weapons",
        price = 120,
	    model = "models/weapons/w_bo2_xpr50.mdl",
		hidden = true,
		swep = "mac_bo2_xpr50"
    }),
    Tokens.Permaweps.Create({
        id = "gold_fishing_rod",
        name = "Gold Fishing Rod",
        category = "Weapons",
        price = 100,
	    model = "models/oldprops/fishing_rod.mdl",
		hidden = true,
		swep = "gold_fishing_rod"
    }),
    Tokens.Permaweps.Create({
        id = "m9k_amr11",
        name = "MP5SD",
        category = "Weapons",
        price = 100,
		hidden = true,
    	model = "models/weapons/w_hk_mp5sd.mdl",
		swep = "m9k_mp5sd"
    }),
    Tokens.Permaweps.Create({
        id = "blast_jdj",
        name = "M4A1 Beast",
        category = "Weapons",
        price = 120,
	    model = "models/cf/w_m4a1_beast.mdl",
		hidden = true,
		swep = "weapon_m4a1_beast"
    }),
	Tokens.Permaweps.Create({
        id = "m9k_sledge_hammer",
        name = "Sledge Hammer",
        category = "Sweps",
        price = 100,
	    model = "models/cf/w_m4a1_beast.mdl",
		hidden = true,
		swep = "m9k_sledge_hammer"
    }),
    Tokens.Permaweps.Create({
        id = "weapon_bugbait",
        name = "HL2 Bugbait",
        category = "Sweps",
        price = 100,
	    model = "models/weapons/w_bugbait.mdl",
		hidden = true,
		swep = "weapon_bugbait"
    }),
    Tokens.Permaweps.Create({
        id = "m9k_browningauto5",
        name = "Browning Auto 5",
        category = "Weapons",
        price = 100,
	    model = "models/cf/w_m4a1_beast.mdl",
		hidden = true,
		swep = "m9k_browningauto5"
    }),
    Tokens.Permaweps.Create({
        id = "mac_bo2_peacekpr",
        name = "Peace Keeper",
        category = "Weapons",
        price = 120,
	    model = "models/weapons/w_bo2_peacekeeper.mdl",
		hidden = true,
		swep = "mac_bo2_peacekpr"
    }),
    Tokens.Permaweps.Create({
        id = "m9k_svu",
        name = "SVU",
        category = "Weapons",
        price = 120,
	    model = "models/weapons/w_dragunov_svu.mdl",
		hidden = true,
		swep = "m9k_svu"
    }),
    Tokens.Permaweps.Create({
        id = "mac_bo2_svu",
        name = "BO2 MK48",
        category = "Weapons",
        price = 120,
	    model = "models/weapons/w_bo2_svu.mdl",
		hidden = true,
		swep = "mac_bo2_mk48"
    }),
    Tokens.Permaweps.Create({
        id = "mac_bo2_svu_real",
        name = "BO2 SVU",
        category = "Weapons",
        price = 120,
	    model = "models/weapons/w_bo2_svu.mdl",
		hidden = true,
		swep = "mac_bo2_svu"
    }),
    Tokens.Permaweps.Create({
        id = "mac_bo2_scorp",
        name = "BO2 Scropian",
        category = "Weapons",
        price = 120,
	    model = "models/weapons/w_bo2_scorpion.mdl",
		hidden = true,
		swep = "mac_bo2_scorp"
    }),
    Tokens.Permaweps.Create({
        id = "unclen8_sr25",
        name = "SR25",
        category = "Weapons",
        price = 120,
	    model = "models/weapons/arc9/darsu_eft/w_melee_rebel_axe.mdl",
		hidden = true,
		swep = "weapon_rebel_axe"
    }),
	Tokens.Permaweps.Create({
        id = "m9k_bo1_l96",
        name = "L96A1",
        category = "Weapons",
        price = 120,
	    model = "models/weapons/w_bo1_l96a1.mdl",
		hidden = true,
		swep = "m9k_bo1_l96"
    }),
    Tokens.Permaweps.Create({
        id = "m9k_m14sp",
        name = "M14",
        category = "Weapons",
        price = 130,
	    model = "models/weapons/w_snip_m14sp.mdl",
		swep = "m9k_m14sp"
    }),
    Tokens.Permaweps.Create({
        id = "m9k_m29satan",
        name = "M29 Satan",
        category = "Weapons",
        price = 80,
	    model = "models/weapons/w_m29_satan.mdl",
		swep = "m9k_m29satan"
    }),
    Tokens.Permaweps.Create({
        id = "mac_bo2_hk416",
        name = "M27",
        category = "Weapons",
        price = 120,
	    model = "models/weapons/w_bo2_hk416.mdl",
		swep = "mac_bo2_hk416"
    }),
    Tokens.Permaweps.Create({
        id = "m9k_m4a1",
        name = "M4A1 Iron",
        category = "Weapons",
        price = 100,
	    model = "models/weapons/w_m4a1_iron.mdl",
		swep = "m9k_m4a1"
    }),
    Tokens.Permaweps.Create({
        id = "mac_bo2_ballista",
        name = "Ballista",
        category = "Weapons",
        price = 130,
	    model = "models/weapons/w_bo2_ballista.mdl",
		swep = "mac_bo2_ballista"
    }),
    Tokens.Permaweps.Create({
        id = "mac_bo2_vector",
        name = "Vector K10",
        category = "Weapons",
        price = 130,
	    model = "models/weapons/w_bo2_vector.mdl",
		swep = "mac_bo2_vector"
    }),
    Tokens.Permaweps.Create({
        id = "m9k_m416",
        name = "HK 416",
        category = "Weapons",
        price = 110,
	    model = "models/weapons/w_hk_416.mdl",
		swep = "m9k_m416"
    }),
    Tokens.Permaweps.Create({
        id = "doi_stg44",
        name = "STG",
        category = "Weapons",
        price = 120,
	    model = "models/weapons/w_rif_stg44.mdl",
		hidden = true,
		swep = "doi_stg44"
    }),
    Tokens.Permaweps.Create({
        id = "mac_bo2_mtar",
        name = "MTAR",
        category = "Weapons",
        price = 120,
	    model = "models/weapons/w_bo2_mtar.mdl",
		hidden = true,
		swep = "mac_bo2_mtar"
    }),
    Tokens.Permaweps.Create({
        id = "weapon_cat",
        name = "Maxwell The Cat",
        category = "Sweps",
        price = 80,
	    model = "models/dingus/dingus.mdl",
		swep = "weapon_cat"
    }),
    Tokens.Permaweps.Create({
        id = "explosive_fists",
        name = "Explosive Fists",
        category = "Sweps",
        price = 150,
	    model = "models/weapons/c_arms.mdl",
		swep = "explosive_fists"
    }),
    Tokens.Permaweps.Create({
        id = "m9k_an94",
        name = "AN94",
        category = "Weapons",
        price = 120,
	    model = "models/weapons/w_kac_pdw.mdl",
		hidden = true,
		swep = "m9k_an94"
    }),
    Tokens.Permaweps.Create({
        id = "mk14",
        name = "MK14",
        category = "Weapons",
        price = 100,
	    model = "models/weapons/w_kac_pdw.mdl",
		hidden = true,
		swep = "unclen8_mk14"
    }),
    Tokens.Permaweps.Create({
        id = "python",
        name = "Colt Python",
        category = "Weapons",
        price = 40,
    	model = "models/weapons/w_colt_python.mdl",
		swep = "m9k_coltpython"
    }),
    Tokens.Permaweps.Create({
        id = "deagle",
        name = "Desert Eagle",
        category = "Weapons",
        price = 80,
    	model = "models/weapons/w_tcom_deagle.mdl",
		swep = "m9k_deagle"
    }),
    Tokens.Permaweps.Create({
        id = "weapon_deagle_bornbeast",
        name = "Born Beast Deagle",
        category = "Weapons",
        price = 100,
    	model = "models/weapons/w_tcom_deagle.mdl",
		hidden = true,
		swep = "weapon_deagle_bornbeast"
    }),
    Tokens.Permaweps.Create({
        id = "bino_tracker",
        name = "Bino Tracker",
        category = "Weapons",
        price = 100,
    	model = "models/weapons/w_binos.mdl",
		hidden = true,
		swep = "bino_tracker"
    }),
    Tokens.Permaweps.Create({
        id = "m9k_davy_crowbar",
        name = "Davy Crowbar",
        category = "Weapons",
        price = 80,
    	model = "models/weapons/w_RL7.mdl",
		swep = "m9k_davy_crowbar"
    }),
    Tokens.Permaweps.Create({
        id = "psg",
        name = "PSG Sniper",
        category = "Weapons",
        price = 130,
    	model = "models/weapons/w_hk_psg1.mdl",
		swep = "m9k_psg1"
    }),
    Tokens.Permaweps.Create({
        id = "remington",
        name = "Remington Sniper",
        category = "Weapons",
        price = 80,
    	model = "models/weapons/w_remington_7615p.mdl",
		swep = "m9k_remington7615p"
    }),
    Tokens.Permaweps.Create({
        id = "dbarrel",
        name = "Double Barrel",
        category = "Weapons",
        price = 110,
    	model = "models/weapons/w_double_barrel_shotgun.mdl",
		swep = "m9k_dbarrel"
    }),
    Tokens.Permaweps.Create({
        id = "spas12",
        name = "SPAS 12",
        category = "Weapons",
        price = 110,
    	model = "models/weapons/w_spas_12.mdl",
		swep = "m9k_spas12"
    }),
    Tokens.Permaweps.Create({
        id = "fal",
        name = "Fal",
        category = "Weapons",
        price = 200,
    	model = "models/weapons/w_fn_fal.mdl",
        hidden = true,
		swep = "m9k_fal"
    }),
	Tokens.Permaweps.Create({
        id = "mac_bo2_an94",
        name = "AN94",
        category = "Weapons",
        price = 200,
    	model = "models/weapons/w_fn_fal.mdl",
        hidden = true,
		swep = "mac_bo2_an94"
    }),
    Tokens.Permaweps.Create({
        id = "m9k_tar21",
        name = "Tar 21",
        category = "Weapons",
        price = 200,
    	model = "models/weapons/w_imi_tar21.mdl",
        hidden = true,
		swep = "m9k_tar21"
    }),
    -- Tokens.Permaweps.Create({
    --     id = "bhop",
    --     name = "Bhop SWEP",
    --     category = "Sweps",
    --     price = 80,
	--     model = "models/props_junk/cardboard_box001a.mdl",
	-- 	swep = "bhop_swep"
    -- }),
    Tokens.Permaweps.Create({
        id = "camera",
        name = "Camera SWEP",
        category = "Sweps",
        price = 80,
	    model = "models/MaxOfS2D/camera.mdl",
		swep = "gmod_camera"
    }),
    Tokens.Permaweps.Create({
        id = "medkit",
        name = "Medkit",
        category = "Sweps",
        price = 200,
	    model = "models/weapons/w_medkit.mdl",
		swep = "weapon_medkit"
    }),
    Tokens.Permaweps.Create({
        id = "m9k_poo",
        name = "Poo Gun",
        category = "Sweps",
        price = 100,
	    model = "models/weapons/w_remington_1858.mdl",
		swep = "m9k_poo"
    }),
    -- Tokens.Permaweps.Create({
    --     id = "climb_swep",
    --     name = "Climb SWEP",
    --     category = "Sweps",
    --     price = 100,
	--     model = "models/props_junk/cardboard_box001a.mdl",
	-- 	swep = "climb_swep2"
    -- }),
    Tokens.Permaweps.Create({
        id = "hack_phone",
        name = "Hack Phone",
        category = "Sweps",
        price = 120,
        onlyTokens = true,
	    model = "models/weapons/w_camphon2.mdl",
		swep = "weapon_hack_phone"
    }),
    Tokens.Permaweps.Create({
        id = "camo_swep",
        name = "Cloak SWEP",
        category = "Sweps",
        price = 120,
	    model = "models/props_lab/reciever01b.mdl",
		swep = "weapon_camo"
    }),
    Tokens.Permaweps.Create({
        id = "disguise_kit",
        name = "Disguise Kit",
        category = "Sweps",
        price = 300,
        onlyTokens = true,
        canSell = false,
        hidden = true,
	    model = "models/props_lab/reciever01b.mdl",
		swep = "diguisekit"
    }),
    Tokens.Permaweps.Create({
        id = "keypad_cracker",
        name = "Permanent Cracker",
        category = "Sweps",
        price = 80,
        onlyTokens = true,
	    model = "models/weapons/w_c4.mdl",
		swep = "3d2dcracker_weapon"
    }),
    Tokens.Permaweps.Create({
        id = "lockpick",
        name = "Permanent Lockpick",
        category = "Sweps",
        price = 40,
	    model = "models/weapons/w_crowbar.mdl",
		swep = "pro_lockpick_update"
    }),
    Tokens.Permaweps.Create({
        id = "fidget_spinner",
        name = "Fidget Spinner",
        category = "Sweps",
        price = 20,
	    model = "models/props_workshop/fidget_spinner.mdl",
		swep = "weapon_fidget"
    }),
    Tokens.Permaweps.Create({
        id = "candy_cane",
        name = "Candy Cane",
        category = "Christmas",
        price = 80,
	    model = "models/griim/foodpack/candycane.mdl",
		swep = "candycane",
        hidden = true,
        canSell = false
    }),
    Tokens.Permaweps.Create({
        id = "snowball",
        name = "Snowball",
        category = "Christmas",
        price = 100,
	    model = "models/weapons/w_snowball.mdl",
		swep = "snowball_thrower_nodamage",
        hidden = true,
        canSell = false
    }),
    Tokens.Permaweps.Create({
        id = "snowball_2026",
        name = "Snowball Thrower",
        category = "Christmas",
        price = 200,
	    model = "models/cg/snowball/snowball.mdl",
		swep = "weapon_cg_snowball",
        canSell = false
    }),
    Tokens.Permaweps.Create({
        id = "snowball_blaster_2026",
        name = "Snowball Blaster",
        category = "Christmas",
        price = 350,
	    model = "models/cg/snowball_blaster/w_snowball_blaster.mdl",
		swep = "weapon_cg_snowball_blaster",
        canSell = false
    }),
    Tokens.Permaweps.Create({
        id = "candy_cane_2026",
        name = "Candy Cane Sword",
        category = "Christmas",
        price = 350,
	    model = "models/cg/candy_cane/candy_cane.mdl",
		swep = "weapon_candy_cane",
        canSell = false
    }),
    Tokens.Permaweps.Create({
        id = "csgo_karambit_tree",
        name = "Karambit Tree",
        category = "Christmas",
        price = 250,
	    model = "models/weapons/w_csgo_karambit.mdl",
		swep = "karambit_tree",
        material = "models/csgo_knife/karam_tree",
        canSell = false
    }),
    Tokens.Permaweps.Create({
        id = "csgo_karambit_st_nicks",
        name = "Karambit St Nick's",
        category = "Christmas",
        price = 250,
	    model = "models/weapons/w_csgo_karambit.mdl",
		swep = "karambit_st_nicks",
        material = "models/csgo_knife/karam_stnicks",
        canSell = false
    }),
    Tokens.Permaweps.Create({
        id = "csgo_karambit_presents",
        name = "Karambit Presents",
        category = "Christmas",
        price = 250,
	    model = "models/weapons/w_csgo_karambit.mdl",
		swep = "karambit_presents",
        material = "models/csgo_knife/karam_presents",
        canSell = false
    }),
    Tokens.Permaweps.Create({
        id = "csgo_karambit_snowflakes",
        name = "Karambit Snowflakes",
        category = "Christmas",
        price = 250,
	    model = "models/weapons/w_csgo_karambit.mdl",
		swep = "karambit_snowflakes",
        material = "models/csgo_knife/karam_snowflake",
        canSell = false
    }),
    Tokens.Permaweps.Create({
        id = "csgo_karambit_icey",
        name = "Karambit Icey",
        category = "Christmas",
        price = 250,
	    model = "models/weapons/w_csgo_karambit.mdl",
		swep = "karambit_icey",
        material = "models/csgo_knife/karam_icey",
        canSell = false
    }),
    Tokens.Permaweps.Create({
        id = "ucas",
        name = "USAS",
        category = "Weapons",
        price = 110,
    	model = "models/weapons/w_usas_12.mdl",
		swep = "m9k_usas"
    }),
    Tokens.Permaweps.Create({
        id = "mp40",
        name = "MP40",
        category = "Weapons",
        price = 120,
    	model = "models/weapons/w_mp40smg.mdl",
        onlyTokens = true,
		swep = "m9k_mp40"
    }),
    Tokens.Permaweps.Create({
        id = "scar",
        name = "Scar",
        category = "Weapons",
        price = 120,
    	model = "models/weapons/w_fn_scar_h.mdl",
		swep = "m9k_scar"
    }),
    Tokens.Permaweps.Create({
        id = "mac_bo2_kard",
        name = "BO2 KAP-40",
        category = "Weapons",
        price = 50,
		only_rp_cash = true,
    	model = "models/weapons/w_bo2_kard.mdl",
		swep = "mac_bo2_kard"
    }),
	    Tokens.Permaweps.Create({
        id = "blast_jdj2",
        name = "JDJ Sniper",
        category = "Weapons",
        price = 120,
    	model = "models/weapons/w_snip_awp.mdl",
		swep = "blast_jdj"
    }),
    Tokens.Permaweps.Create({
        id = "robotnik_bo1_hk",
        name = "BO1 HK21",
        category = "Weapons",
        price = 130,
    	model = "models/weapons/w_bo1_hk21.mdl",
		swep = "robotnik_bo1_hk"
    }),
    Tokens.Permaweps.Create({
        id = "robotnik_bo1_ki",
        name = "BO1 Kiparis",
        category = "Weapons",
        price = 130,
    	model = "models/weapons/w_bo1_kiparis.mdl",
		swep = "robotnik_bo1_ki"
    }),
    Tokens.Permaweps.Create({
        id = "robotnik_bo1_h10",
        name = "BO1 HS-10",
        category = "Weapons",
        price = 130,
    	model = "models/weapons/w_bo1_hs10.mdl",
        hidden = true,
		swep = "robotnik_bo1_h10"
    }),
    Tokens.Permaweps.Create({
        id = "mac_bo2_m8a1",
        name = "BO2 M8A1",
        category = "Weapons",
        price = 140,
    	model = "models/weapons/w_bo2_m8a1.mdl",
		swep = "mac_bo2_m8a1"
    }),
    Tokens.Permaweps.Create({
        id = "mac_bo2_type25",
        name = "BO2 Type 25",
        category = "Weapons",
        price = 140,
    	model = "models/weapons/w_bo2_type25.mdl",
        hidden = true,
		swep = "mac_bo2_type25",
    }),
	Tokens.Permaweps.Create({
        id = "honeybadger",
        name = "Honey Badger",
        category = "Weapons",
        price = 120,
    	model = "models/weapons/w_aac_honeybadger.mdl",
		swep = "m9k_honeybadger"
    }),
    Tokens.Permaweps.Create({
        id = "g36",
        name = "G36",
        category = "Weapons",
        price = 120,
    	model = "models/weapons/w_hk_g36c.mdl",
		swep = "m9k_g36"
    }),
    Tokens.Permaweps.Create({
        id = "val",
        name = "Val",
        category = "Weapons",
        price = 120,
    	model = "models/weapons/w_dmg_vally.mdl",
		swep = "m9k_val"
    }),
    Tokens.Permaweps.Create({
        id = "ithaca",
        name = "Ithaca M37",
        category = "Weapons",
        price = 150,
    	model = "models/weapons/w_ithaca_m37.mdl",
		swep = "m9k_ithacam37"
    }),
    Tokens.Permaweps.Create({
        id = "mac_bo2_870",
        name = "BO2 870",
        category = "Weapons",
        price = 100,
    	model = "models/weapons/w_mossberg_590.mdl",
        hidden = true,
		swep = "mac_bo2_870"
    }),
    Tokens.Permaweps.Create({
        id = "mossberg",
        name = "Mossberg",
        category = "Weapons",
        price = 110,
    	model = "models/weapons/w_mossberg_590.mdl",
        onlyTokens = true,
		swep = "m9k_mossberg590"
    }),
    Tokens.Permaweps.Create({
        id = "winchester73",
        name = "Winchester 73",
        category = "Weapons",
        price = 100,
    	model = "models/weapons/w_winchester_1873.mdl",
		swep = "m9k_winchester73"
    }),
    Tokens.Permaweps.Create({
        id = "winchester87",
        name = "Winchester 87",
        category = "Weapons",
        price = 110,
    	model = "models/weapons/w_winchester_1887.mdl",
		swep = "m9k_1887winchester"
    }),
    Tokens.Permaweps.Create({
        id = "svt",
        name = "SVT",
        category = "Weapons",
        price = 130,
    	model = "models/weapons/w_svt_40.mdl",
		swep = "m9k_svt40"
    }),
    Tokens.Permaweps.Create({
        id = "magic_sword",
        name = "Magic Sword",
        category = "Sweps",
        price = 120,
    	model = "models/weapons/w_damascus_sword.mdl",
		swep = "weapon_lightsaber"
    }),
    Tokens.Permaweps.Create({
        id = "weapon_fed",
        name = "Fed",
		hidden = true,
        category = "Sweps",
        price = 120,
    	model = "models/weapons/w_damascus_sword.mdl",
		swep = "weapon_fed"
    }),
    Tokens.Permaweps.Create({
        id = "grappling_hook",
        name = "Grappling Hook",
        category = "Sweps",
        price = 120,
    	model = "models/cg/grapple/w_grapple.mdl",
		swep = "grappling_hook"
    }),
    Tokens.Permaweps.Create({
        id = "rocket_jumper",
        name = "Rocket Jumper",
        category = "Sweps",
        price = 350,
    	model = "models/cg/rocket_jumper/w_rocket_jumper.mdl",
		swep = "weapon_rocket_jumper"
    }),
    Tokens.Permaweps.Create({
        id = "weapon_shield_breakable",
        name = "Breakable Shield",
        category = "Sweps",
        price = 80,
    	model = "models/drover/2w_shield.mdl",
		swep = "weapon_shield_breakable"
    }),
    Tokens.Permaweps.Create({
        id = "m9k_damascus",
        name = "Damascus Sword",
        category = "Weapons",
        price = 80,
    	model = "models/weapons/w_damascus_sword.mdl",
		swep = "m9k_damascus"
    }),
    Tokens.Permaweps.Create({
        id = "m9k_machete",
        name = "Magic Machete [2024]",
        category = "Halloween",
        price = 180,
    	model = "models/weapons/w_fc2_machete.mdl",
		swep = "m9k_machete",
		hidden = true
    }),
    Tokens.Permaweps.Create({
        id = "pkm",
        name = "PKM",
        category = "Weapons",
        price = 120,
    	model = "models/weapons/w_mach_russ_pkm.mdl",
		swep = "m9k_pkm"
    }),
    Tokens.Permaweps.Create({
        id = "m60",
        name = "M60",
        category = "Weapons",
        price = 120,
    	model = "models/weapons/w_m60_machine_gun.mdl",
		swep = "m9k_m60"
    }),
    Tokens.Permaweps.Create({
        id = "357",
        name = "Revolver",
        category = "Weapons",
        price = 100,
    	model = "models/weapons/w_357.mdl",
		swep = "weapon_357"
    }),
    Tokens.Permaweps.Create({
        id = "pickaxe",
        name = "Pickaxe",
        category = "Sweps",
        price = 50,
    	model = "models/weapons/v_pickaxe.mdl",
		swep = "better_pickaxe"
    }),
    Tokens.Permaweps.Create({
        id = "minigun",
        name = "Minigun",
        category = "Weapons",
        price = 130,
    	model = "models/weapons/w_m134_minigun.mdl",
		swep = "m9k_minigun"
    }),
    Tokens.Permaweps.Create({
        id = "pdr",
        name = "PDR",
        category = "Weapons",
        price = 120,
    	model = "models/weapons/w_magpul_pdr.mdl",
		swep = "m9k_magpulpdr"
    }),
    Tokens.Permaweps.Create({
        id = "vector",
        name = "Vector",
        category = "Weapons",
        price = 120,
    	model = "models/weapons/w_kriss_vector.mdl",
		swep = "m9k_vector"
    }),
    Tokens.Permaweps.Create({
        id = "contender",
        name = "Contender",
        category = "Weapons",
        price = 100,
    	model = "models/weapons/w_g2_contender.mdl",
		swep = "m9k_contender"
    }),
    Tokens.Permaweps.Create({
        id = "mp7",
        name = "MP7",
        category = "Weapons",
        price = 120,
    	model = "models/weapons/w_mp7_silenced.mdl",
		swep = "m9k_mp7"
    }),
    Tokens.Permaweps.Create({
        id = "aw50",
        name = "AW50",
        category = "Weapons",
        price = 130,
        onlyTokens = true,
    	model = "models/weapons/w_acc_int_aw50.mdl",
		swep = "m9k_aw50"
    }),
    Tokens.Permaweps.Create({
        id = "m9k_m40a3",
        name = "M40A3",
        category = "Weapons",
        price = 150,
        onlyTokens = true,
    	model = "models/cod4/weapons/w_m40a3.mdl",
		swep = "m9k_m40a3"
    }),
    Tokens.Permaweps.Create({
        id = "dragunov",
        name = "Dragunov",
        category = "Weapons",
        price = 130,
    	model = "models/weapons/w_svd_dragunov.mdl",
		swep = "m9k_dragunov"
    }),
    Tokens.Permaweps.Create({
        id = "bar",
        name = "M1918 Bar",
        category = "Weapons",
        price = 120,
    	model = "models/weapons/w_m1918_bar.mdl",
		swep = "m9k_m1918bar"
    }),
    Tokens.Permaweps.Create({
        id = "m9k_famas",
        name = "FAMAS",
        category = "Weapons",
        price = 120,
    	model = "models/weapons/w_tct_famas.mdl",
		swep = "m9k_famas"
    }),
    Tokens.Permaweps.Create({
        id = "crossbow",
        name = "Crossbow",
        category = "Weapons",
        price = 150,
    	model = "models/weapons/w_crossbow.mdl",
		swep = "weapon_crossbow"
    }),
    Tokens.Permaweps.Create({
        id = "csgo_gut",
        name = "Gut",
        category = "CS:GO",
        price = 50,
    	model = "models/weapons/w_csgo_gut.mdl",
		swep = "csgo_gut"
    }),
    Tokens.Permaweps.Create({
        id = "csgo_gut_fade",
        name = "Gut Fade",
        category = "CS:GO",
        price = 60,
    	model = "models/weapons/w_csgo_gut.mdl",
		swep = "csgo_gut_fade",
        skin = 6
    }),
    Tokens.Permaweps.Create({
        id = "csgo_gut_crimson",
        name = "Gut Crimson",
        category = "CS:GO",
        price = 50,
    	model = "models/weapons/w_csgo_gut.mdl",
		swep = "csgo_gut_crimsonwebs",
        skin = 3
    }),
    Tokens.Permaweps.Create({
        id = "csgo_falchion",
        name = "Falchion",
        category = "CS:GO",
        price = 50,
    	model = "models/weapons/w_csgo_falchion.mdl",
		swep = "csgo_falchion"
    }),
    Tokens.Permaweps.Create({
        id = "csgo_falchion_fade",
        name = "Falchion Fade",
        category = "CS:GO",
        price = 60,
    	model = "models/weapons/w_csgo_falchion.mdl",
		swep = "csgo_falchion_fade",
        skin = 6
    }),
    Tokens.Permaweps.Create({
        id = "csgo_falchion_crimson",
        name = "Falchion Crimson",
        category = "CS:GO",
        price = 50,
    	model = "models/weapons/w_csgo_falchion.mdl",
		swep = "csgo_falchion_crimsonwebs",
        skin = 3
    }),
    Tokens.Permaweps.Create({
        id = "csgo_butterfly",
        name = "Butterfly",
        category = "CS:GO",
        price = 80,
    	model = "models/weapons/w_csgo_butterfly.mdl",
		swep = "csgo_butterfly"
    }),
    Tokens.Permaweps.Create({
        id = "csgo_butterfly_fade",
        name = "Butterfly Fade",
        category = "CS:GO",
        price = 110,
    	model = "models/weapons/w_csgo_butterfly.mdl",
		swep = "csgo_butterfly_fade",
        skin = 6
    }),
    Tokens.Permaweps.Create({
        id = "csgo_flip",
        name = "Flip",
        category = "CS:GO",
        price = 60,
    	model = "models/weapons/w_csgo_flip.mdl",
		swep = "csgo_flip"
    }),
    Tokens.Permaweps.Create({
        id = "csgo_flip_fade",
        name = "Flip Fade",
        category = "CS:GO",
        price = 100,
    	model = "models/weapons/w_csgo_flip.mdl",
		swep = "csgo_flip_fade",
        skin = 6
    }),
    Tokens.Permaweps.Create({
        id = "csgo_flip_crimson",
        name = "Flip Crimson",
        category = "CS:GO",
        price = 75,
    	model = "models/weapons/w_csgo_flip.mdl",
		swep = "csgo_flip_crimsonwebs",
        skin = 3
    }),
    Tokens.Permaweps.Create({
        id = "csgo_flip_boreal",
        name = "Flip Boreal",
        category = "CS:GO",
        price = 70,
    	model = "models/weapons/w_csgo_flip.mdl",
		swep = "csgo_flip_boreal",
        skin = 1
    }),
    Tokens.Permaweps.Create({
        id = "csgo_bayonet",
        name = "Bayonet",
        category = "CS:GO",
        price = 80,
    	model = "models/weapons/w_csgo_bayonet.mdl",
        onlyTokens = true,
		swep = "csgo_bayonet"
    }),
    Tokens.Permaweps.Create({
        id = "csgo_bayonet_ultra",
        name = "Bayonet Ultraviolet",
        category = "CS:GO",
        price = 80,
    	model = "models/weapons/w_csgo_bayonet.mdl",
		swep = "csgo_bayonet_ultraviolet",
        skin = 10
    }),
    Tokens.Permaweps.Create({
        id = "csgo_bayonet_tiger",
        name = "Bayonet Tiger",
        category = "CS:GO",
        price = 100,
    	model = "models/weapons/w_csgo_bayonet.mdl",
		swep = "csgo_bayonet_tiger",
        skin = 9
    }),
    Tokens.Permaweps.Create({
        id = "csgo_bayonet_marble",
        name = "Bayonet Marble",
        category = "CS:GO",
        price = 110,
    	model = "models/weapons/w_csgo_bayonet.mdl",
		swep = "csgo_bayonet_marblefade",
        skin = 13
    }),
    Tokens.Permaweps.Create({
        id = "csgo_bayonet_fade",
        name = "Bayonet Fade",
        category = "CS:GO",
        price = 110,
    	model = "models/weapons/w_csgo_bayonet.mdl",
		swep = "csgo_bayonet_fade",
        skin = 6
    }),
    Tokens.Permaweps.Create({
        id = "csgo_bayonet_crimson",
        name = "Bayonet Crimson",
        category = "CS:GO",
        price = 90,
    	model = "models/weapons/w_csgo_bayonet.mdl",
		swep = "csgo_bayonet_crimsonwebs",
        skin = 3
    }),
    Tokens.Permaweps.Create({
        id = "csgo_huntsman",
        name = "Huntsman",
        category = "CS:GO",
        price = 70,
    	model = "models/weapons/w_csgo_tactical.mdl",
		swep = "csgo_huntsman"
    }),
    Tokens.Permaweps.Create({
        id = "csgo_huntsman_marblefade",
        name = "Huntsman Marble",
        category = "CS:GO",
        price = 100,
    	model = "models/weapons/w_csgo_tactical.mdl",
		swep = "csgo_huntsman_marblefade",
        skin = 13
    }),
    Tokens.Permaweps.Create({
        id = "csgo_huntsman_boreal",
        name = "Huntsman Boreal",
        category = "CS:GO",
        price = 80,
    	model = "models/weapons/w_csgo_tactical.mdl",
		swep = "csgo_huntsman_boreal",
        skin = 1
    }),
    Tokens.Permaweps.Create({
        id = "csgo_karambit",
        name = "Karambit",
        category = "CS:GO",
        price = 90,
    	model = "models/weapons/w_csgo_karambit.mdl",
		swep = "csgo_karambit"
    }),
    Tokens.Permaweps.Create({
        id = "csgo_karambit_ultra",
        name = "Karambit Ultraviolet",
        category = "CS:GO",
        price = 90,
    	model = "models/weapons/w_csgo_karambit.mdl",
		swep = "csgo_karambit_ultraviolet",
        skin = 10
    }),
    Tokens.Permaweps.Create({
        id = "csgo_karambit_tiger",
        name = "Karambit Tiger",
        category = "CS:GO",
        price = 100,
    	model = "models/weapons/w_csgo_karambit.mdl",
		swep = "csgo_karambit_tiger",
        skin = 9
    }),
    Tokens.Permaweps.Create({
        id = "csgo_karambit_marble",
        name = "Karambit Marble",
        category = "CS:GO",
        price = 100,
    	model = "models/weapons/w_csgo_karambit.mdl",
		swep = "csgo_karambit_marblefade",
        skin = 13
    }),
    Tokens.Permaweps.Create({
        id = "csgo_karambit_fade",
        name = "Karambit Fade",
        category = "CS:GO",
        price = 100,
    	model = "models/weapons/w_csgo_karambit.mdl",
		swep = "csgo_karambit_fade",
        skin = 6
    }),
    Tokens.Permaweps.Create({
        id = "csgo_m9",
        name = "M9",
        category = "CS:GO",
        price = 80,
    	model = "models/weapons/w_csgo_m9.mdl",
		swep = "csgo_m9"
    }),
    Tokens.Permaweps.Create({
        id = "csgo_m9_boreal",
        name = "M9 Boreal",
        category = "CS:GO",
        price = 80,
    	model = "models/weapons/w_csgo_m9.mdl",
		swep = "csgo_m9_boreal",
        skin = 1
    }),
    Tokens.Permaweps.Create({
        id = "csgo_m9_marble",
        name = "M9 Marble",
        category = "CS:GO",
        price = 100,
        onlyTokens = true,
    	model = "models/weapons/w_csgo_m9.mdl",
		swep = "csgo_m9_marblefade",
        skin = 13
    }),
    Tokens.Permaweps.Create({
        id = "csgo_m9_crimson",
        name = "M9 Crimson Web",
        category = "CS:GO",
        price = 100,
    	model = "models/weapons/w_csgo_m9.mdl",
		swep = "csgo_m9_crimsonwebs",
        skin = 3
    }),
    Tokens.Permaweps.Create({
        id = "csgo_m9_tiger",
        name = "M9 Tiger",
        category = "CS:GO",
        price = 100,
    	model = "models/weapons/w_csgo_m9.mdl",
		swep = "csgo_m9_tiger",
        skin = 9
    }),
    Tokens.Permaweps.Create({
        id = "csgo_m9_fade",
        name = "M9 Fade",
        category = "CS:GO",
        price = 100,
    	model = "models/weapons/w_csgo_m9.mdl",
		swep = "csgo_m9_fade",
        skin = 6
    }),
    Tokens.Permaweps.Create({
        id = "csgo_bowie",
        name = "Bowie",
        category = "CS:GO",
        price = 80,
    	model = "models/weapons/w_csgo_bowie.mdl",
		swep = "csgo_bowie",
    }),
    Tokens.Permaweps.Create({
        id = "csgo_bowie_fade",
        name = "Bowie Fade",
        category = "CS:GO",
        price = 100,
    	model = "models/weapons/w_csgo_bowie.mdl",
		swep = "csgo_bowie_fade",
        skin = 10
    }),
    Tokens.Permaweps.Create({
        id = "csgo_bowie_marble",
        name = "Bowie Marble",
        category = "CS:GO",
        price = 100,
    	model = "models/weapons/w_csgo_bowie.mdl",
		swep = "csgo_bowie_marblefade",
        skin = 13
    }),
    Tokens.Permaweps.Create({
        id = "csgo_bowie_ultra",
        name = "Bowie Ultraviolet",
        category = "CS:GO",
        price = 100,
    	model = "models/weapons/w_csgo_bowie.mdl",
		swep = "csgo_bowie_ultraviolet",
        skin = 8
    }),
    Tokens.Permaweps.Create({
        id = "awp_dragonlore",
        name = "AWP | Dragon Lore",
        category = "CS:GO",
        price = 185,
    	model = "models/weapons/w_clout_awp.mdl",
		swep = "awpdragon"
    }),
    Tokens.Permaweps.Create({
        id = "ak_vulcan",
        name = "AK47 | Vulcan",
        category = "CS:GO",
        onlyTokens = true,
        price = 160,
    	model = "models/weapons/w_vulakclt.mdl",
		swep = "clt_akvlcn"
    }),
    Tokens.Permaweps.Create({
        id = "glock_candyapple",
        name = "Glock | Candy Apple",
        category = "CS:GO",
        price = 110,
    	model = "models/weapons/w_glck18cdaclt.mdl",
		swep = "clt_glck18_cda"
    }),
    Tokens.Permaweps.Create({
        id = "glock_fade",
        name = "Glock | Fade",
        category = "CS:GO",
        onlyTokens = true,
        price = 125,
    	model = "models/weapons/w_glck18fdeclt.mdl",
		swep = "clt_glck18_fde"
    }),
    Tokens.Permaweps.Create({
        id = "vape_american",
        name = "Vape | American",
        category = "Vapes",
        onlyTokens = true,
        price = 95,
    	model = "models/swamponions/vape.mdl",
		swep = "weapon_vape_american"
    }),
    Tokens.Permaweps.Create({
        id = "vape",
        name = "Vape",
        category = "Vapes",
        price = 80,
    	model = "models/swamponions/vape.mdl",
		swep = "weapon_vape"
    }),
    Tokens.Permaweps.Create({
        id = "vape_golden",
        name = "Vape | Golden",
        category = "Vapes",
        price = 90,
    	model = "models/swamponions/vape.mdl",
		swep = "weapon_vape_golden"
    }),
    Tokens.Permaweps.Create({
        id = "vape_ganja",
        name = "Vape | Ganja",
        category = "Vapes",
        price = 90,
    	model = "models/swamponions/vape.mdl",
		swep = "weapon_vape_medicinal"
    }),
    Tokens.Permaweps.Create({
        id = "vape_cheetos",
        name = "Vape | Cheetos",
        category = "Vapes",
        price = 90,
    	model = "models/swamponions/vape.mdl",
		swep = "weapon_vape_cheetos"
    }),
    Tokens.Permaweps.Create({
        id = "vape_juicy",
        name = "Vape | Juicy",
        category = "Vapes",
        price = 95,
        onlyTokens = true,
    	model = "models/swamponions/vape.mdl",
		swep = "weapon_vape_juicy"
    }),
}
