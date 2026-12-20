-- oink.industries
-- lua source: addons/roasts-tokens/lua/roasts-tokens/plugins/accessories/items/masks/halloween_2026.lua
local other = {
	["halloween_mask_2026"] = {
		name = "Halloween Mask [2026]",
		offpos=Vector(3,0,1),
		offang=Angle(0,3,5),
		scale=1.1,
		model = "models/gtav_halloween_mask_pack/berd003/halloween_berd003_c.mdl",
		price = 0,
		category = "Halloween",
		save = true,
		hidden = true,
		noSale = true,
		canSell = false,
		slot = "mask"
	},
	["exclusive_mask_2026"] = {
		name = "Exclusive Halloween Mask [2026]",
		offpos=Vector(4.28,0,2.45),
		offang=Angle(0,8.81,4.4),
		scale=1,
		model = "models/gtav_halloween_mask_pack/berd012/halloween_berd012_c.mdl",
		price = 0,
		category = "Halloween",
		save = true,
		hidden = true,
		noSale = true,
		canSell = false,
		slot = "mask"
	},
}
table.Merge(Tokens.Accessories.Masks, other)

