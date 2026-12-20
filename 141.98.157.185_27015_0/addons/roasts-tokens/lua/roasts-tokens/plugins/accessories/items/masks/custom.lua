-- oink.industries
-- lua source: addons/roasts-tokens/lua/roasts-tokens/plugins/accessories/items/masks/custom.lua
local custom = {
    ["crusadar_mask"] = {
		name = "Crusader Helm",
        scale = 0.9,
        offpos = Vector(0, 1, -3),
        offang = Angle(0, 0, 90),
		model = "models/custom_prop/cloudgaming/crussader/crussader.mdl",
		price = 110,
		category = "Masks",
		save = true,
		slot = "mask"
    },
    ["batman_mask"] = {
		name = "Batman",
        scale = 1,
        offpos = Vector(0, 0.1, 3.2),
        offang = Angle(0, 10, 98),
		model = "models/custom_prop/cloudgaming/batman/batman.mdl",
		price = 120,
		category = "Masks",
		save = true,
        onlyTokens = true,
		slot = "mask",
		model_adjustments = {
			['models/player/suits/male_07_shirt_tie.mdl'] = {
offpos=Vector(0,-0.37,2.93),
offang=Angle(1,1,93.46),
scale=1},
		}
    },
    ["football_mask"] = {
		name = "American Football",
        scale = 0.7,
        offpos = Vector(1, 0, 2),
        offang = Angle(0, 0, 0),
		model = "models/sinful/smo/footballcap.mdl",
		price = 100,
		category = "Masks",
		save = true,
		slot = "mask"
    },
}
table.Merge(Tokens.Accessories.Masks, custom)
