-- oink.industries
-- lua source: addons/roasts-tokens/lua/roasts-tokens/plugins/accessories/items/masks/animal.lua
local animal = {
    ["bear_mask"] = {
		name = "Bear",
        scale = 1.1,
        offpos = Vector(0, 0, 2),
        offang = Angle(0, 0, 0),
		model = "models/sal/bear.mdl",
		price = 70,
		category = "Masks",
		save = true,
		slot = "mask"
    },
    ["cat_mask"] = {
		name = "Cat Mask",
        scale = 1.1,
        offpos = Vector(0, 0, 2),
        offang = Angle(0, 0, 0),
		model = "models/sal/cat.mdl",
		price = 70,
		category = "Masks",
		save = true,
		slot = "mask"
    },
    ["hawk_mask"] = {
		name = "White Hawk",
        scale = 1.1,
        offpos = Vector(0, 0, 2),
        offang = Angle(0, 0, 0),
		model = "models/sal/hawk_1.mdl",
		price = 70,
		category = "Masks",
		save = true,
		slot = "mask"
    },
    ["owl_mask"] = {
		name = "Owl",
        scale = 1.1,
        offpos = Vector(0, 0, 2),
        offang = Angle(0, 0, 0),
		model = "models/sal/owl.mdl",
		price = 70,
		category = "Masks",
		save = true,
		slot = "mask"
    },
    ["penguin_mask"] = {
		name = "Penguin",
        scale = 1.1,
        offpos = Vector(0, 0, 2),
        offang = Angle(0, 0, 0),
		model = "models/sal/penguin.mdl",
		price = 75,
		category = "Masks",
		save = true,
		model_adjustments = {
			['models/player/group01/male_03.mdl'] = {
				offpos=Vector(0.4,-0.7,1.44),
				offang=Angle(0,5.18,0),
				scale=1
			}, 
			['models/player/Suits/male_05_open_tie.mdl'] = {
				offpos=Vector(0.4,-0.4,1.24),
				offang=Angle(0,5.18,0),
				scale=1
			},  
		},
		slot = "mask"
    },
    ["pig_mask"] = {
		name = "Pig",
        scale = 1.1,
        offpos = Vector(0, 0, 2),
        offang = Angle(0, 0, 0),
		model = "models/sal/pig.mdl",
		price = 80,
		category = "Masks",
		save = true,
		slot = "mask"
    },
    ["wolf_mask"] = {
		name = "Wolf",
        scale = 1.1,
        offpos = Vector(0, 0, 2),
        offang = Angle(0, 0, 0),
		model = "models/sal/wolf.mdl",
		price = 70,
		category = "Masks",
		save = true,
		slot = "mask",
		model_adjustments = {
			['models/player/mossman.mdl'] = {
offpos=Vector(1.83,0,-0.61),
offang=Angle(0,11.01,0),
scale=0.9},
		}
    },
    ["monkey"] = {
		name = "Monkey",
        scale = 1.1,
        offpos = Vector(0, 0, 2),
        offang = Angle(0, 0, 0),
		model = "models/sal/halloween/monkey.mdl",
		price = 80,
		category = "Masks",
		save = true,
		slot = "mask"
    },
	-- cases
    ["fox_mask"] = {
		name = "Fox Mask",
        scale = 1.1,
        offpos = Vector(0, 0, 2),
        offang = Angle(0, 0, 0),
		model = "models/sal/fox.mdl",
		price = 100,
		category = "Masks",
		caseItem = true,
		save = true,
		slot = "mask"
    },
    ["hawk2_mask"] = {
		name = "Brown Hawk",
        scale = 1.1,
        offpos = Vector(0, 0, 2),
        offang = Angle(0, 0, 0),
		model = "models/sal/hawk_2.mdl",
		price = 100,
		category = "Masks",
		caseItem = true,
		save = true,
		slot = "mask"
    },
}
table.Merge(Tokens.Accessories.Masks, animal)
