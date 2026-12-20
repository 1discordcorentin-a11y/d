-- oink.industries
-- lua source: addons/roasts-tokens/lua/roasts-tokens/plugins/accessories/items/hats/gucci.lua
local gucciPrice = 90
local gucci = {
    ["fedora"] = {
		name = "Grey Fedora ",
        scale = 1,
        offpos = Vector(0, 0, 5),
        offang = Angle(0, 0, 0),
		model = "models/modified/hat01_fix.mdl",
		price = gucciPrice,
		category = "Hats",
		save = true,
		slot = "hat"
    },
    ["fedora2"] = {
		name = "White Fedora",
        scale = 1,
        offpos = Vector(0, 0, 5),
        offang = Angle(0, 0, 0),
		model = "models/modified/hat01_fix.mdl",
		price = gucciPrice,
		category = "Hats",
		skin = 2,
		save = true,
		slot = "hat"
    },
    ["lightning_fedora"] = {
		name = "Stars Fedora",
        scale = 1,
        offpos = Vector(0, 0, 5),
        offang = Angle(0, 0, 0),
		model = "models/modified/hat01_fix.mdl",
		material = "models/props_lab/warp_sheet",
		price = 90,
		category = "Hats",
		skin = 2,
		save = true,
		slot = "hat"
    },
    ["fedora3"] = {
		name = "Baige Fedora",
        scale = 1,
        offpos = Vector(0, 0, 5),
        offang = Angle(0, 0, 0),
		model = "models/modified/hat01_fix.mdl",
		price = gucciPrice,
		category = "Hats",
		skin = 3,
		save = true,
		slot = "hat"
    },
    ["fedora4"] = {
		name = "Red Fedora",
        scale = 1,
        offpos = Vector(0, 0, 5),
        offang = Angle(0, 0, 0),
		model = "models/modified/hat01_fix.mdl",
		price = gucciPrice,
		category = "Hats",
		skin = 4,
		save = true,
		slot = "hat"
    },
    ["fedora6"] = {
		name = "Brown Fedora",
        scale = 1,
        offpos = Vector(0, 0, 5),
        offang = Angle(0, 0, 0),
		model = "models/modified/hat01_fix.mdl",
		price = gucciPrice,
		category = "Hats",
		skin = 6,
		save = true,
		slot = "hat"
    },
    ["fedora7"] = {
		name = "Blue Fedora",
        scale = 1,
        offpos = Vector(0, 0, 5),
        offang = Angle(0, 0, 0),
		model = "models/modified/hat01_fix.mdl",
		price = gucciPrice,
		category = "Hats",
		skin = 7,
		save = true,
		slot = "hat"
    },
	--- cases
    ["fedora5"] = {
		name = "Mafia",
        scale = 1,
        offpos = Vector(0, 0, 5),
        offang = Angle(0, 0, 0),
		model = "models/modified/hat01_fix.mdl",
		price = 150,
		category = "Hats",
		caseItem = true,
		skin = 5,
		save = true,
		slot = "hat"
    },
}
table.Merge(Tokens.Accessories.Hats, gucci)
