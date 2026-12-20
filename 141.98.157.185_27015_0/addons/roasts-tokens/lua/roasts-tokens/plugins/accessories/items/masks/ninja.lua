-- oink.industries
-- lua source: addons/roasts-tokens/lua/roasts-tokens/plugins/accessories/items/masks/ninja.lua
local ninja = {
    ["ninja"] = {
		name = "Black",
        scale = 1.1,
        offpos = Vector(0, 0, 1),
        offang = Angle(0, 0, 0),
		model = "models/sal/halloween/ninja.mdl",
		price = 85,
		category ="Masks",
		save = true,
		slot = "mask"
    },
    ["ninja2"] = {
		name = "Sand",
        scale = 1.1,
        offpos = Vector(0, 0, 1),
        offang = Angle(0, 0, 0),
		model = "models/sal/halloween/ninja.mdl",
		price = 90,
		category ="Masks",
		skin = 2,
		save = true,
		slot = "mask"
    },
    ["ninja3"] = {
		name = "Burgandy",
        scale = 1.1,
        offpos = Vector(0, 0, 1),
        offang = Angle(0, 0, 0),
		model = "models/sal/halloween/ninja.mdl",
		price = 85,
		category ="Masks",
		skin = 3,
		save = true,
		slot = "mask"
    },
    ["ninja4"] = {
		name = "Dark Grey",
        scale = 1.1,
        offpos = Vector(0, 0, 1),
        offang = Angle(0, 0, 0),
		model = "models/sal/halloween/ninja.mdl",
		price = 85,
		category ="Masks",
		skin = 4,
		save = true,
		slot = "mask"
    },
    ["ninja5"] = {
		name = "Camo",
        scale = 1.1,
        offpos = Vector(0, 0, 1),
        offang = Angle(0, 0, 0),
		model = "models/sal/halloween/ninja.mdl",
		price = 90,
		category ="Masks",
		skin = 5,
		save = true,
		slot = "mask"
    },
    ["ninja6"] = {
		name = "Japan",
        scale = 1.1,
        offpos = Vector(0, 0, 1),
        offang = Angle(0, 0, 0),
		model = "models/sal/halloween/ninja.mdl",
		price = 110,
		category ="Masks",
		skin = 6,
		save = true,
		slot = "mask"
    },
    ["ninja8"] = {
		name = "Light Grey",
        scale = 1.1,
        offpos = Vector(0, 0, 1),
        offang = Angle(0, 0, 0),
		model = "models/sal/halloween/ninja.mdl",
		price = 85,
		category ="Masks",
		skin = 8,
		save = true,
		slot = "mask"
    },
    ["ninja10"] = {
		name = "Gambler",
        scale = 1.1,
        offpos = Vector(0, 0, 1),
        offang = Angle(0, 0, 0),
		model = "models/sal/halloween/ninja.mdl",
		price = 90,
		category ="Masks",
		skin = 10,
		save = true,
		slot = "mask"
    },
	-- cases
    ["ninja9"] = {
		name = "Pink Camo",
        scale = 1.1,
        offpos = Vector(0, 0, 1),
        offang = Angle(0, 0, 0),
		model = "models/sal/halloween/ninja.mdl",
		price = 150,
		category ="Masks",
		caseItem = true,
		skin = 9,
		save = true,
		slot = "mask"
    },
}
table.Merge(Tokens.Accessories.Masks, ninja)
