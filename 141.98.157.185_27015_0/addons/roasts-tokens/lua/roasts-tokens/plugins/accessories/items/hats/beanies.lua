-- oink.industries
-- lua source: addons/roasts-tokens/lua/roasts-tokens/plugins/accessories/items/hats/beanies.lua
local beanieOnePrice = 40
local beanieTwoPrice = 40

local twoPos, twoAng, twoScale = Vector(0, -0.5, 5), Angle(10, 25, -5), 1
local onePos, oneAng, oneScale = Vector(1.7, 0, 4), Angle(5, 30, 0), 1.05

local beanies = {
    ["frog_beanie"] = {
		name = "Frog Beanie",
        scale = 0.6,
        offpos = Vector(0, 0, 6),
        offang = Angle(0, 0, 0),
		model = "models/captainbigbutt/skeyler/hats/frog_hat.mdl",
		price = 60,
		category = "Hats",
		save = true,
		slot = "hat"
    },
    ["striped_beanie"] = {
		name = "Red Striped",
        scale = oneScale,
        offpos = onePos,
        offang = oneAng,
		model = "models/modified/hat03.mdl",
		price = beanieOnePrice,
		category = "Hats",
		save = true,
		slot = "hat"
    },
    ["striped_beanie2"] = {
		name = "Red",
        scale = oneScale,
        offpos = onePos,
        offang = oneAng,
		model = "models/modified/hat03.mdl",
		price = beanieOnePrice,
		category = "Hats",
		skin = 2,
		save = true,
		slot = "hat"
    },
    ["striped_beanie3"] = {
		name = "White",
        scale = oneScale,
        offpos = onePos,
        offang = oneAng,
		model = "models/modified/hat03.mdl",
		price = beanieOnePrice,
		category = "Hats",
		skin = 3,
		save = true,
		slot = "hat"
    },
    ["black_beanie"] = {
		name = "Black",
        scale = twoScale,
        offpos = twoPos,
        offang = twoAng,
		model = "models/modified/hat04.mdl",
		price = beanieTwoPrice,
		category = "Hats",
		save = true,
		slot = "hat",
		model_adjustments = {
			['models/ghost/bz.mdl'] = {
offpos=Vector(0,0,7.34),
offang=Angle(0,0,0),
scale=1},
['models/player/combine_super_soldier.mdl'] = {
offpos=Vector(-2.45,0,8.56),
offang=Angle(0,0,0),
scale=1},
		}
    },
    ["black_beanie2"] = {
		name = "Grey Striped",
        scale = twoScale,
        offpos = twoPos,
        offang = twoAng,
		model = "models/modified/hat04.mdl",
		price = beanieTwoPrice,
		category = "Hats",
		skin = 2,
		save = true,
		slot = "hat"
    },
    ["black_beanie3"] = {
		name = "Rasta",
        scale = twoScale,
        offpos = twoPos,
        offang = twoAng,
		model = "models/modified/hat04.mdl",
		price = 60,
		category = "Hats",
		skin = 3,
		save = true,
		slot = "hat"
    },
    ["black_beanie4"] = {
		name = "Light Blue",
        scale = twoScale,
        offpos = twoPos,
        offang = twoAng,
		model = "models/modified/hat04.mdl",
		price = beanieTwoPrice,
		category = "Hats",
		skin = 4,
		save = true,
		slot = "hat",
		model_adjustments = {
			['models/player/police.mdl'] = {
				offpos=Vector(0,-0.5,5.35),
				offang=Angle(0,0,0),
				scale=1.17
			},
			['models/player/group01/male_01.mdl'] = {
				offpos=Vector(0,-0.1,5.76),
				offang=Angle(0,0,0),
				scale=0.98
			},
			['models/player/hostage/hostage_04.mdl'] = {
				offpos=Vector(0,-0.1,5.76),
				offang=Angle(0,0,0),
				scale=0.93
			},
			['models/player/combine_soldier.mdl'] = {
offpos=Vector(-1.83,-0.5,6.12),
offang=Angle(10,25,-5),
scale=1},
		}
    },
	--- cases
    ["striped_beanie4"] = {
		name = "Grey Beanie",
        scale = twoScale,
        offpos = twoPos,
        offang = twoAng,
		model = "models/modified/hat03.mdl",
		price = 80,
		category = "Hats",
		caseItem = true,
		skin = 4,
		save = true,
		slot = "hat"
    },
}
table.Merge(Tokens.Accessories.Hats, beanies)
