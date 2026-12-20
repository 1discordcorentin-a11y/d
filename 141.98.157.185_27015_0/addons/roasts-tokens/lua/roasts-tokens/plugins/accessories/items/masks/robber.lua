-- oink.industries
-- lua source: addons/roasts-tokens/lua/roasts-tokens/plugins/accessories/items/masks/robber.lua
local priceOne = 90
local priceTwo = 90
local priceThree = 90

local twoPos, twoAng, twoScale = Vector(0.5, 0, 0.5), Angle(0, 15, 0), 1.1
local fourPos, fourAng, fourScale = Vector(0.7, 0, 0.4), Angle(0, 10, 5), 1
local fivePos, fiveAng, fiveScale = Vector(1.8, 0, 0), Angle(0, 20, 0), 0.95
local sixPos, sixAng, sixScale = Vector(1, 0, 0), Angle(0, 10, 0), 0.95

local robber = {
    ["mask_2_2"] = {
		name = "Wolf",
        scale = twoScale,
        offpos = twoPos,
        offang = twoAng,
		model = "models/sal/acc/fix/mask_2.mdl",
		price = priceOne,
		category = "Masks",
		skin = 2,
		save = true,
		slot = "mask"
    },
    ["mask_2_3"] = {
		name = "Bear",
        scale = twoScale,
        offpos = twoPos,
        offang = twoAng,
		model = "models/sal/acc/fix/mask_2.mdl",
		price = priceOne,
		category = "Masks",
		skin = 3,
		save = true,
		slot = "mask"
    },
    ["mask_2_6"] = {
		name = "Zombie",
        scale = twoScale,
        offpos = twoPos,
        offang = twoAng,
		model = "models/sal/acc/fix/mask_2.mdl",
		price = priceOne,
		category = "Masks",
		skin = 6,
		save = true,
		slot = "mask"
    },
    ["mask_2_8"] = {
		name = "Fire",
        scale = twoScale,
        offpos = twoPos,
        offang = twoAng,
		model = "models/sal/acc/fix/mask_2.mdl",
		price = priceOne,
		category = "Masks",
		skin = 8,
		save = true,
		slot = "mask"
    },
    ["mask_2_10"] = {
		name = "Blue Fire",
        scale = twoScale,
        offpos = twoPos,
        offang = twoAng,
		model = "models/sal/acc/fix/mask_2.mdl",
		price = priceOne,
		category = "Masks",
		skin = 10,
		save = true,
		slot = "mask"
    },
    ["mask_2_11"] = {
		name = "Ghost",
        scale = twoScale,
        offpos = twoPos,
        offang = twoAng,
		model = "models/sal/acc/fix/mask_2.mdl",
		price = priceOne,
		category = "Masks",
		skin = 11,
		save = true,
		slot = "mask"
    },
    ["mask_2_12"] = {
		name = "Freddy Kruger",
        scale = twoScale,
        offpos = twoPos,
        offang = twoAng,
		model = "models/sal/acc/fix/mask_2.mdl",
		price = 80,
		category = "Masks",
		skin = 12,
		save = true,
		slot = "mask"
    },
    ["mask_2_14"] = {
		name = "Ninja",
        scale = twoScale,
        offpos = twoPos,
        offang = twoAng,
		model = "models/sal/acc/fix/mask_2.mdl",
		price = 110,
		category = "Masks",
		skin = 14,
		save = true,
		slot = "mask"
    },
    ["mask_3"] = {
		name = "Grey",
        scale = fourScale,
        offpos = fourPos,
        offang = fourAng,
		model = "models/sal/acc/fix/mask_4.mdl",
		price = 50,
		category = "Masks",
		save = true,
		model_adjustments = {
			['models/player/eft/tagilla/eft_tagilla/models/eft_tagilla_pm.mdl'] = {
offpos=Vector(2.88,0,0),
offang=Angle(0,0,0),
scale=1},
		},
		slot = "mask"
    },
    ["mask_3_3"] = {
		name = "Laser",
        scale = fourScale,
        offpos = fourPos,
        offang = fourAng,
		model = "models/sal/acc/fix/mask_4.mdl",
		price = 110,
		category = "Masks",
		skin = 3,
		save = true,
		slot = "mask",
		model_adjustments = {
			['models/player/mossman.mdl'] = {
offpos=Vector(1.22,0,0.61),
offang=Angle(0,4.4,2.2),
scale=0.83},
		}
    },
    ["mask_3_4"] = {
		name = "Black",
        scale = fourScale,
        offpos = fourPos,
        offang = fourAng,
		model = "models/sal/acc/fix/mask_4.mdl",
		price = 50,
		category = "Masks",
		skin = 4,
		save = true,
		slot = "mask",
		model_adjustments = {
			['models/ghost/bz.mdl'] = {
offpos=Vector(0.61,-0.61,2.45),
offang=Angle(0,0,0),
scale=1},
		}
    },
    ["mask_3_5"] = {
		name = "Devil",
        scale = fourScale,
        offpos = fourPos,
        offang = fourAng,
		model = "models/sal/acc/fix/mask_4.mdl",
		price = 100,
		category = "Masks",
		skin = 5,
		save = true,
		slot = "mask",
		model_adjustments = {
			['models/ghost/bz.mdl'] = {
offpos=Vector(1.83,0,1.83),
offang=Angle(0,2.2,2.2),
scale=1},
['models/player/Suits/male_04_open_waistcoat.mdl'] = {
offpos=Vector(0,-0.44,1.75),
offang=Angle(0,-1.58,0),
scale=1},
		}
    },
    ["mask_3_7"] = {
		name = "Electric",
        scale = fourScale,
        offpos = fourPos,
        offang = fourAng,
		model = "models/sal/acc/fix/mask_4.mdl",
		price = 100,
		category = "Masks",
		skin = 7,
		save = true,
		slot = "mask"
    },
    ["mask_5"] = {
		name = "Evil",
        scale = fiveScale,
        offpos = fivePos,
        offang = fiveAng,
		model = "models/modified/mask5.mdl",
		price = 75,
		category = "Masks",
		save = true,
		slot = "mask"
    },
    ["mask_6_2"] = {
		name = "Skeleton",
        scale = sixScale,
        offpos = sixPos,
        offang = sixAng,
		model = "models/modified/mask6.mdl",
		price = priceThree,
		category = "Masks",
		skin = 2,
		save = true,
		slot = "mask"
    },
    ["mask_6_3"] = {
		name = "Misty",
        scale = sixScale,
        offpos = sixPos,
        offang = sixAng,
		model = "models/modified/mask6.mdl",
		price = priceThree,
		category = "Masks",
		skin = 3,
		save = true,
		slot = "mask"
    },
	---------- FOR CASES --------------
    ["mask_2_13"] = {
		name = "Freddy Kruger",
        scale = twoScale,
        offpos = twoPos,
        offang = twoAng,
		model = "models/sal/acc/fix/mask_2.mdl",
		price = 100,
		category = "Masks",
		skin = 13,
		save = true,
		caseItem = true,
		slot = "mask"
    },
    ["mask_6"] = {
		name = "Skull",
        scale = sixScale,
        offpos = sixPos,
        offang = sixAng,
		model = "models/modified/mask6.mdl",
		price = 100,
		category = "Masks",
		save = true,
		caseItem = true,
		slot = "mask"
    },
    ["mask_2_7"] = {
		name = "Blue Zombie",
        scale = twoScale,
        offpos = twoPos,
        offang = twoAng,
		model = "models/sal/acc/fix/mask_2.mdl",
		price = 100,
		category = "Masks",
		skin = 7,
		save = true,
		caseItem = true,
		slot = "mask"
    },
    ["mask_2_4"] = {
		name = "Dark Bear",
        scale = twoScale,
        offpos = twoPos,
        offang = twoAng,
		model = "models/sal/acc/fix/mask_2.mdl",
		price = 150,
		category = "Masks",
		skin = 4,
		save = true,
		caseItem = true,
		slot = "mask"
    },
    ["mask_2_9"] = {
		name = "Green Fire",
        scale = twoScale,
        offpos = twoPos,
        offang = twoAng,
		model = "models/sal/acc/fix/mask_2.mdl",
		price = 150,
		category = "Masks",
		skin = 9,
		caseItem = true,
		save = true,
		slot = "mask"
    },
    ["mask_3_6"] = {
		name = "Grey Mask",
        scale = fourScale,
        offpos = fourPos,
        offang = fourAng,
		model = "models/sal/acc/fix/mask_4.mdl",
		price = 80,
		category = "Masks",
		skin = 6,
		save = true,
		caseItem = true,
		slot = "mask"
    },
    ["mask_2"] = {
		name = "Blue Mask",
        scale = twoScale,
        offpos = twoPos,
        offang = twoAng,
		model = "models/sal/acc/fix/mask_2.mdl",
		price = 80,
		category = "Masks",
		save = true,
		caseItem = true,
		slot = "mask"
    },
    ["mask_3_2"] = {
		name = "Inferno",
        scale = fourScale,
        offpos = fourPos,
        offang = fourAng,
		model = "models/sal/acc/fix/mask_4.mdl",
		price = 150,
		category = "Masks",
		caseItem = true,
		skin = 2,
		save = true,
		slot = "mask"
    },
    ["mask_3_8"] = {
		name = "Wooden Mask",
        scale = fourScale,
        offpos = fourPos,
        offang = fourAng,
		model = "models/sal/acc/fix/mask_4.mdl",
		price = 80,
		category = "Masks",
		skin = 8,
		caseItem = true,
		save = true,
		slot = "mask"
    },
    ["mask_2_5"] = {
		name = "Gold Mask",
        scale = twoScale,
        offpos = twoPos,
        offang = twoAng,
		model = "models/sal/acc/fix/mask_2.mdl",
		price = 100,
		category = "Masks",
		caseItem = true,
		skin = 5,
		save = true,
		slot = "mask"
    },
}
table.Merge(Tokens.Accessories.Masks, robber)
