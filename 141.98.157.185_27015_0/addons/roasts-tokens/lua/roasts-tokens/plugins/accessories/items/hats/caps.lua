-- oink.industries
-- lua source: addons/roasts-tokens/lua/roasts-tokens/plugins/accessories/items/hats/caps.lua
local snapbackPrice = 45
local capPrice = 50
local capAng, capPos, capScale = Angle(0, 12, 0), Vector(1, 0, 3.6), 1.05
local snapbackAng, snapbackPos, snapbackScale = Angle(0, 15, 0), Vector(1, 0, 4.5), 1.05

local caps = {
    ["gangsta_hat"] = {
		name = "Gangsta Cap",
        scale = 0.8,
        offpos = capPos,
        offang = capAng,
		model = "models/captainbigbutt/skeyler/hats/zhat.mdl",
		price = 60,
		category = "Hats",
		save = true,
		slot = "hat"
    },
    ["snapback"] = {
		name = "Black",
        scale = snapbackScale,
        offpos = snapbackPos,
        offang = snapbackAng,
		model = "models/modified/hat07.mdl",
		price = snapbackPrice,
		category = "Hats",
		save = true,
		slot = "hat",
		model_adjustments = {
			['models/player/swat.mdl'] = {
			offpos=Vector(1.44,0,7.19),
			offang=Angle(0,10.36,0),
			scale=1.26},
		}
    },
    ["snapback2"] = {
		name = "Grey",
        scale = snapbackScale,
        offpos = snapbackPos,
        offang = snapbackAng,
		model = "models/modified/hat07.mdl",
		price = snapbackPrice,
		category = "Hats",
		skin = 2,
		save = true,
		slot = "hat"
    },
    ["snapback3"] = {
		name = "White",
        scale = snapbackScale,
        offpos = snapbackPos,
        offang = snapbackAng,
		model = "models/modified/hat07.mdl",
		price = snapbackPrice,
		category = "Hats",
		skin = 3,
		save = true,
		slot = "hat"
    },
    ["snapback4"] = {
		name = "Green",
        scale = snapbackScale,
        offpos = snapbackPos,
        offang = snapbackAng,
		model = "models/modified/hat07.mdl",
		price = snapbackPrice,
		category = "Hats",
		skin = 4,
		save = true,
		slot = "hat"
    },
    ["snapback5"] = {
		name = "Olive",
        scale = snapbackScale,
        offpos = snapbackPos,
        offang = snapbackAng,
		model = "models/modified/hat07.mdl",
		price = snapbackPrice,
		category = "Hats",
		skin = 5,
		save = true,
		slot = "hat"
    },
    ["snapback7"] = {
		name = "Blue",
        scale = snapbackScale,
        offpos = snapbackPos,
        offang = snapbackAng,
		model = "models/modified/hat07.mdl",
		price = snapbackPrice,
		category = "Hats",
		skin = 7,
		save = true,
		slot = "hat"
    },
    ["snapback8"] = {
		name = "Brown",
        scale = snapbackScale,
        offpos = snapbackPos,
        offang = snapbackAng,
		model = "models/modified/hat07.mdl",
		price = snapbackPrice,
		category = "Hats",
		skin = 8,
		save = true,
		slot = "hat"
    },
    ["snapback9"] = {
		name = "Turquoise",
        scale = snapbackScale,
        offpos = snapbackPos,
        offang = snapbackAng,
		model = "models/modified/hat07.mdl",
		price = snapbackPrice,
		category = "Hats",
		skin = 9,
		save = true,
		slot = "hat"
    },
    ["snapback10"] = {
		name = "Dark Brown",
        scale = snapbackScale,
        offpos = snapbackPos,
        offang = snapbackAng,
		model = "models/modified/hat07.mdl",
		price = snapbackPrice,
		category = "Hats",
		skin = 10,
		save = true,
		slot = "hat"
    },
    ["cap"] = {
		name = "Orange Cap",
        scale = capScale,
        offpos = capPos,
        offang = capAng,
		model = "models/modified/hat08.mdl",
		price = capPrice,
		category = "Hats", 
		save = true,
		slot = "hat"
    },
    ["cap2"] = {
		name = "Nut",
        scale = capScale,
        offpos = capPos,
        offang = capAng,
		model = "models/modified/hat08.mdl",
		price = capPrice,
		category = "Hats",
		skin = 2,
		save = true,
		model_adjustments = {
			['models/player/group03m/male_03.mdl'] = {
offpos=Vector(0.9,-0.2,3.5),
offang=Angle(0,10,5.18),
scale=0.9}, 
		},
		slot = "hat"
    },
    ["cap4"] = {
		name = "Red",
        scale = capScale,
        offpos = capPos,
        offang = capAng,
		model = "models/modified/hat08.mdl",
		price = capPrice,
		category = "Hats",
		skin = 4,
		save = true,
		slot = "hat"
    },
    ["cap6"] = {
		name = "Black",
        scale = capScale,
        offpos = capPos,
        offang = capAng,
		model = "models/modified/hat08.mdl",
		price = capPrice,
		category = "Hats",
		skin = 6,
		save = true,
		slot = "hat"
    },
    ["cap7"] = {
		name = "Rom",
        scale = capScale,
        offpos = capPos,
        offang = capAng,
		model = "models/modified/hat08.mdl",
		price = capPrice,
		category = "Hats",
		skin = 7,
		save = true,
		slot = "hat"
    },
    ["cap8"] = {
		name = "Tescos Finest",
        scale = capScale,
        offpos = capPos,
        offang = capAng,
		model = "models/modified/hat08.mdl",
		price = capPrice,
		category = "Hats",
		skin = 8,
		save = true,
		slot = "hat"
    },
    ["cap9"] = {
		name = "Trucker",
        scale = capScale,
        offpos = capPos,
        offang = capAng,
		model = "models/modified/hat08.mdl",
		price = capPrice,
		category = "Hats",
		skin = 9,
		save = true,
		slot = "hat"
    },
    ["cap10"] = {
		name = "Multi",
        scale = capScale,
        offpos = capPos,
        offang = capAng,
		model = "models/modified/hat08.mdl",
		price = capPrice,
		category = "Hats",
		skin = 10,
		save = true,
		slot = "hat"
    },
	--- cases
    ["cap5"] = {
		name = "Green Cap",
        scale = capScale,
        offpos = capPos,
        offang = capAng,
		model = "models/modified/hat08.mdl",
		price = 80,
		category = "Hats",
		caseItem = true,
		skin = 5,
		save = true,
		slot = "hat",
		model_adjustments = {
			['models/player/group01/male_01.mdl'] = {
				offpos=Vector(0,-0.1,4.8),
				offang=Angle(0,0,0),
				scale=0.93
			},
		}
    },
    ["snapback6"] = {
		name = "Burgandy Snapback",
        scale = capScale,
        offpos = capPos,
        offang = capAng,
		model = "models/modified/hat07.mdl",
		price = 80,
		category = "Hats",
		skin = 6,
		caseItem = true,
		save = true,
		slot = "hat",
		model_adjustments = {
			['models/player/group01/male_01.mdl'] = {
				offpos=Vector(0.3,0,5.8),
				offang=Angle(0,0,0),
				scale=1
			},
		}
    },
}
table.Merge(Tokens.Accessories.Hats, caps)
