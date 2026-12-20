-- oink.industries
-- lua source: addons/roasts-tokens/lua/roasts-tokens/plugins/accessories/items/masks/other.lua
local other = {
    ["washington_mask"] = {
		name = "Washington Mask",
        scale = 1,
        offpos = Vector(0, 0, 0),
        offang = Angle(0, 0, 0),
		model = "models/workshop/player/items/soldier/bi_washington_mask/bi_washington_mask.mdl",
		price = 90,
		category = "Masks",
		save = true,
		slot = "mask"
    },
    ["scout_ninja_mask"] = {
		name = "Ninja Mask",
        scale = 1.12,
        offpos = Vector(1.75, 0, -82.71),
        offang = Angle(0, 14.18, 0),
		model = "models/workshop/player/items/scout/short2014_scout_ninja_mask/short2014_scout_ninja_mask.mdl",
		price = 100,
		category = "Masks",
		save = true,
		slot = "mask"
    },
    ["arctic_mask"] = {
		name = "Arctic Mask",
        scale = 1.14,
        offpos = Vector(-2.63, -0.44, -80.96),
        offang = Angle(0, 28.36, 3.15),
		model = "models/workshop/player/items/pyro/xms2013_pyro_arctic_mask/xms2013_pyro_arctic_mask.mdl",
		price = 120,
		category = "Masks",
		save = true,
		slot = "mask"
    },
    ["halloween_gasmask"] = {
		name = "Halloween Gas Mask",
        scale = 1.22,
        offpos = Vector(-3.94, 0, -88.4),
        offang = Angle(0, 18.91, 0),
		model = "models/workshop/player/items/pyro/pyro_halloween_gasmask/pyro_halloween_gasmask.mdl",
		price = 110,
		category = "Masks",
		save = true,
		slot = "mask"
    },
    ["firebug_mask"] = {
		name = "Firebug Mask",
        scale = 1.22,
        offpos = Vector(-3.94, 0, -88.84),
        offang = Angle(3.15, 23.63, 3.15),
		model = "models/workshop/player/items/pyro/hwn2015_firebug_mask/hwn2015_firebug_mask.mdl",
		price = 100,
		category = "Masks",
		save = true,
		slot = "mask"
    },
    ["mercenary_mask"] = {
		name = "Mercenary Mask",
        scale = 1.19,
        offpos = Vector(-0.44, 0, -88.84),
        offang = Angle(0, -1.58, 4.73),
		model = "models/workshop/player/items/all_class/short2014_all_mercs_mask_s2/short2014_all_mercs_mask_s2_medic.mdl",
		price = 90,
		category = "Masks",
		save = true,
		slot = "mask"
    },
    ["mau5_mask"] = {
		name = "Deadmau5 Mask",
        scale = 1,
        offpos = Vector(0, 0, 5),
        offang = Angle(0, 0, 0),
		model = "models/captainbigbutt/skeyler/hats/deadmau5.mdl",
		price = 80,
		category = "Masks",
		save = true,
		slot = "mask"
    },
    ["lamp_mask"] = {
		name = "Lamp Mask",
        scale = 1,
        offpos = Vector(0, 0, 5),
        offang = Angle(0, 0, 0),
		model = "models/props_c17/lampShade001a.mdl",
		price = 15,
		category = "Masks",
		save = true,
		slot = "mask"
    },
    ["ginger_mask"] = {
		name = "Gingerbread",
        scale = 1.1,
        offpos = Vector(0, 0, 2),
        offang = Angle(0, 0, 0),
		model = "models/sal/gingerbread.mdl",
		price = 80,
		category = "Masks",
		save = true,
		slot = "mask"
    },
    ["bandana"] = {
		name = "Bandana",
        scale = 1.1,
        offpos = Vector(0, 0, -1),
        offang = Angle(0, 0, 0),
		model = "models/modified/bandana.mdl",
		price = 80,
		category = "Masks",
		save = true,
		slot = "mask",
		model_adjustments = {
			['models/player/police.mdl'] = {
				offpos=Vector(4.32,-0.5,-1.44),
				offang=Angle(0,0,0),
				scale=1
			},
			['models/player/swat.mdl'] = {
				offpos=Vector(0,0,0),
				offang=Angle(0,0,0),
				scale=1.19
			},
			['models/player/suits/male_04_shirt_tie.mdl'] = {
offpos=Vector(1.2,0,-0.6),
offang=Angle(-2.2,8.81,2.2),
scale=0.93},
['models/player/suits/robber_tuckedtie.mdl'] = {
offpos=Vector(0.6,0,-0.6),
offang=Angle(0,0,0),
scale=1},
		}
    },
    ["payday_biglips"] = {
		name = "Big Lips",
        scale = 1,
        offpos = Vector(4.3, -0.2, 2.7),
        offang = Angle(0, 10, 0),
		model = "models/snowzgmod/payday2/masks/maskbiglips.mdl",
		price = 60,
		category = "Masks",
		save = true,
		slot = "mask"
    },
    ["payday_maskblackhearted"] = {
		name = "Black Hearted",
        scale = 1,
        offpos = Vector(4.3, -0.2, 2.7),
        offang = Angle(0, 10, 0),
		model = "models/snowzgmod/payday2/masks/maskblackhearted.mdl",
		price = 60,
		category = "Masks",
		save = true,
		slot = "mask"
    },
    ["payday_maskcrybaby"] = {
		name = "Cry Baby",
        scale = 1,
        offpos = Vector(4.3, -0.2, 2.7),
        offang = Angle(0, 10, 0),
		model = "models/snowzgmod/payday2/masks/maskcrybaby.mdl",
		price = 60,
		category = "Masks",
		save = true,
		slot = "mask",
		model_adjustments = {
			['models/player/alyx.mdl'] = {
			offpos=Vector(2.88,0,2.88),
			offang=Angle(0,0,0),
			scale=1}, 
		}
    },
    ["payday_skull"] = {
		name = "The Skull",
        scale = 1,
        offpos = Vector(4.3, -0.2, 2.7),
        offang = Angle(0, 10, 0),
		model = "models/snowzgmod/payday2/masks/masktheskull.mdl",
		price = 65,
		category = "Masks",
		save = true,
		slot = "mask"
    },
    ["payday_hardskull"] = {
		name = "Hard Skull",
        scale = 1,
        offpos = Vector(4.3, -0.2, 2.7),
        offang = Angle(0, 10, 0),
		model = "models/snowzgmod/payday2/masks/maskhardskull.mdl",
		price = 110,
		category = "Masks",
		save = true,
		slot = "mask"
    },
    ["payday_veryhardskull"] = {
		name = "Skull Horns",
        scale = 1,
        offpos = Vector(4.3, -0.2, 2.7),
        offang = Angle(0, 10, 0),
		model = "models/snowzgmod/payday2/masks/maskveryhardskull.mdl",
		price = 120,
		category = "Masks",
		save = true,
		slot = "mask",
		model_adjustments = {
			['models/player/hazmat/hazmat1980.mdl'] = {
offpos=Vector(4.7,-0.3,2.1),
offang=Angle(0,8.81,4.4),
scale=1},
['models/player/darky_m/rust/arctic_hazmat.mdl'] = {
offpos=Vector(4.89,0,2.45),
offang=Angle(0,0,4.4),
scale=0.8},
['models/player/mossman.mdl'] = {
offpos=Vector(4.28,0,1.83),
offang=Angle(0,8.81,0),
scale=0.9},
		}
    },
    ["snorkelcap"] = {
		name = "Snorkel",
        scale = 0.7,
        offpos = Vector(2.5, 0, 2),
        offang = Angle(10, 20, 0),
		model = "models/sinful/smo/swimcap.mdl",
		price = 180,
		limited = true,
		category = "Masks",
		save = true,
		slot = "mask"
    },
    ["payday_maskdeathwishskull"] = {
		name = "Death Wish",
        scale = 1,
        offpos = Vector(4.3, -0.2, 2.7),
        offang = Angle(0, 10, 0),
		model = "models/snowzgmod/payday2/masks/maskdeathwishskull.mdl",
		price = 200,
		category = "Masks",
		limited = true,
		save = true,
		slot = "mask"
    },
    ["payday_maskthestarved"] = {
		name = "Starved",
        scale = 1,
        offpos = Vector(4.3, -0.2, 2.7),
        offang = Angle(0, 10, 0),
		model = "models/snowzgmod/payday2/masks/maskthestarved.mdl",
		price = 60,
		category = "Masks",
		save = true,
		slot = "mask"
    },
    ["wrench_mask"] = {
		name = "Wrench",
        scale = .5,
        offpos = Vector(6, 0, -4),
        offang = Angle(0, 30, 0),
		model = "models/models/wrenchmask.mdl",
		price = 100,
		category = "Masks",
		save = true,
		slot = "mask"
    },
    ["cthulhu"] = {
		name = "Cthulhu",
        scale = 1,
        offpos = Vector(4.3, -0.2, 2.7),
        offang = Angle(0, 10, 0),
		model = "models/snowzgmod/payday2/masks/maskcthulhu.mdl",
		price = 100,
		category = "Masks",
		save = true,
		slot = "mask"
    },
    ["bucket_mask"] = {
		name = "Bucket",
        scale = 0.8,
        offpos = Vector(-1, 0, -2),
        offang = Angle(40, 180, 0),
		model = "models/props_junk/MetalBucket01a.mdl",
		price = 20,
		category = "Masks",
		save = true,
		slot = "mask",
		model_adjustments = {
			['models/player/combine_super_soldier.mdl'] = {
			offpos=Vector(-1.35,-1.44,-4.7),
			offang=Angle(0,180,0),
			scale=1.1}, 
		}
    },
    ["pot_mask"] = {
		name = "Plant Pot",
        scale = 0.8,
        offpos = Vector(0, 0, -8),
        offang = Angle(0, 180, 0),
		model = "models/props_junk/terracotta01.mdl",
		price = 25,
		category = "Masks",
		save = true,
		slot = "mask"
    },
    ["freddy_mask"] = {
		name = "Freddy Mask",
        scale = 0.75,
        offpos = Vector(0, 0, -1),
        offang = Angle(0, -5, 90),
		model = "models/freddy_fazbear_mask.mdl",
		price = 110,
		category = "Masks",
		save = true,
		slot = "mask"
    },
    ["oni"] = {
		name = "Oni",
        scale = 1.15,
        offpos = Vector(1.5, -.4, 1.3),
        offang = Angle(0, 15, 0),
		model = "models/custom_prop/cloudgaming/oni/oni.mdl",
		price = 120,
		category = "Masks",
		save = true,
		slot = "mask",
		model_adjustments = {
			['models/player/mossman.mdl'] = {
offpos=Vector(1.83,0,0.61),
offang=Angle(0,0,4.4),
scale=1},
		}
    },
    ["scorpion"] = {
		name = "Scorpion",
        scale = .95,
        offpos = Vector(1.55, 0, .55),
        offang = Angle(5, 5, 0),
		model = "models/custom_prop/cloudgaming/scorpion/scorpion.mdl",
		price = 95,
		category = "Masks",
		save = true,
		slot = "mask"
    },
    ["smoke"] = {
		name = "Smoke",
        scale = .9,
        offpos = Vector(1.6, 0, .4),
        offang = Angle(5, 10, 0),
		model = "models/custom_prop/cloudgaming/smoke/smoke.mdl",
		price = 95,
		category = "Masks",
		save = true,
		slot = "mask"
    },
    ["subzero"] = {
		name = "Sub Zero",
        scale = .95,
        offpos = Vector(2, -.1, -.2),
        offang = Angle(2, 12, 0),
		model = "models/custom_prop/cloudgaming/subzero/subzero.mdl",
		price = 95,
		category = "Masks",
		save = true,
		slot = "mask",
		model_adjustments = {
			['models/player/mossman.mdl'] = {
offpos=Vector(1.1,-0.09,0),
offang=Angle(0,0,0),
scale=1},
['models/player/group03/female_04.mdl'] = {
offpos=Vector(1.5,-0.25,-0.61),
offang=Angle(0,4.4,0),
scale=0.99},
['models/player/urban.mdl'] = {
offpos=Vector(1.85,-0.3,0.61),
offang=Angle(0,4.4,0),
scale=1.2},
['models/player/phoenix.mdl'] = {
offpos=Vector(2,-0.26,1.83),
offang=Angle(0,0,0),
scale=1.06},
['models/player/guerilla.mdl'] = {
offpos=Vector(1.9,-0.25,1),
offang=Angle(0,11.01,0),
scale=1.06},
		}
    },
	-- cases
    ["zombie"] = {
		name = "zombie",
        scale = 1.1,
        offpos = Vector(0, 0, 2),
        offang = Angle(0, 0, 0),
		model = "models/sal/halloween/zombie.mdl",
		price = 150,
		category = "Masks",
		canSell = false,
		hidden = true,
		save = true,
		slot = "mask"
    },
	-- halloween
    ["mexican_skull"] = {
		name = "Mexican Skull",
        scale = 0.6,
        offpos = Vector(1, 0, -4),
        offang = Angle(0, 0, 0),
		model = "models/zerochain/props_halloween/mexicanskull.mdl",
		price = 90,
		category = "Masks",
		canSell = false,
		hidden = false,
		save = true,
		slot = "mask"
    },
    ["multi_skull"] = {
		name = "Special Skull [2021]",
        scale = 0.6,
        offpos = Vector(1, 0, -4),
        offang = Angle(0, 0, 0),
		model = "models/zerochain/props_halloween/mexicanskull.mdl",
		price = 180,
		category = "Masks",
		canSell = false,
		hidden = true,
		skin = 1,
		save = true,
		slot = "mask"
    },
	["snowman"] = {
		name = "Snowman [2022]",
		scale = 1.1,
		offpos = Vector(0, -2, 3),
		offang = Angle(-90, 0, 0),
		model = "models/props/cs_office/snowman_face.mdl",
		price = 100,
		category = "Christmas",
		save = true,
		hidden = false,
		canSell = true,
		slot = "mask"
	},
	["rubber_ring"] = {
		name = "Fed Floatie",
		scale = 0.51,
		offpos = Vector(-2.33,-0.83,-9),
		offang = Angle(0,12.43,0),
		model = "models/sinful/smo/floatie.mdl",
		price = 100,
		bone = "ValveBiped.Bip01_Spine",
		category = "Masks",
		save = true,
		hidden = true,
		canSell = true,
		slot = "mask"
	},
	["mau5_mask_dark"] = {
		name = "Deadmau5 Mask Dark",
        scale = 1,
		skin = 6,
        offpos = Vector(0, 0, 5),
        offang = Angle(0, 0, 0),
		model = "models/captainbigbutt/skeyler/hats/deadmau5.mdl",
		price = 80,
		category = "Masks",
		hidden = true,
		save = true,
		slot = "mask"
    },
}
table.Merge(Tokens.Accessories.Masks, other)
