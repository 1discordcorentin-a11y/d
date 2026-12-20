-- oink.industries
-- lua source: addons/roasts-tokens/lua/roasts-tokens/plugins/accessories/items/hats/custom.lua
local custom = {
    ["ushanka_hat"] = {
		name = "Ushanka",
        scale = 1,
        offpos = Vector(0, 0, 3),
        offang = Angle(0, 0, 90),
		model = "models/custom_prop/cloudgaming/soviet1/soviet1.mdl",
		price = 100,
        onlyTokens = true,
		category = "Hats",
		save = true,
		slot = "hat",
		model_adjustments = {
			['models/player/suits/male_04_open_waistcoat.mdl'] = {
offpos=Vector(0,1.32,5.7),
offang=Angle(0,7.89,93.16),
scale=1.1},
		}
    },
    ["soviet_hat"] = {
		name = "Soviet Officer",
        scale = 1,
        offpos = Vector(0, 0, 4),
        offang = Angle(0, 0, 90),
		model = "models/custom_prop/cloudgaming/soviet2/soviet2.mdl",
		price = 90,
        onlyTokens = true,
		category = "Hats",
		save = true,
		slot = "hat",
		model_adjustments = {
			['models/player/leet.mdl'] = {
			offpos=Vector(0,0.4,5.76),
			offang=Angle(0,10.36,97.5),
			scale=1}, 
			['models/player/guerilla.mdl'] = {
			offpos=Vector(-0.1,0,5),
			offang=Angle(2,10.36,93.24),
			scale=1.06}, 
			['models/player/police_fem.mdl'] = {
			offpos=Vector(-0.1,0,3.3),
			offang=Angle(0,10.36,101),
			scale=0.95}, 
			['models/player/group02/male_02.mdl'] = {
			offpos=Vector(0,0,4),
			offang=Angle(77.7,0,20.72),
			scale=0.94}, 
			['models/player/Group03/female_02.mdl'] = {
			offpos=Vector(0,0,3.8),
			offang=Angle(72.52,0,25.9),
			scale=0.94}, 
			['models/player/Group01/female_05.mdl'] = {
			offpos=Vector(-0.2,0,3),
			offang=Angle(72.52,0,25.9),
			scale=1}, 
			['models/player/Group01/male_03.mdl'] = {
			offpos=Vector(0,0,4),
			offang=Angle(72.52,0,25.9),
			scale=0.9}, 
			['models/player/Group02/male_04.mdl'] = {
			offpos=Vector(0,-0.5,4.8),
			offang=Angle(72.52,0,25.9),
			scale=0.9}, 
			['models/player/Group03/male_04.mdl'] = {
			offpos=Vector(-0.2,-0.5,4.8),
			offang=Angle(72.52,0,25.9),
			scale=1}, 
			['models/player/Group03m/female_02.mdl'] = {
			offpos=Vector(-0.2,0,4),
			offang=Angle(72.52,0,25.9),
			scale=0.9}, 
		}
    },
    ["bucket_hat"] = {
		name = "Bucket Hat",
        scale = 1,
        offpos = Vector(0, 0, 4),
        offang = Angle(0, 0, 90),
		model = "models/custom_prop/cloudgaming/bucket/bucket.mdl",
		price = 90,
        onlyTokens = true,
		category = "Hats",
		save = true,
		slot = "hat",
		model_adjustments = {
			['models/ghost/bz.mdl'] = {
offpos=Vector(0,0.61,5.5),
offang=Angle(0,-4.4,90.28),
scale=1},
		}
    },
    ["ralph_cap"] = {
		name = "Ralph Cap",
        scale = 1,
        offpos = Vector(0, 0, 2),
        offang = Angle(0, 0, 90),
		model = "models/custom_prop/cloudgaming/ralph/ralph.mdl",
		price = 90,
        onlyTokens = true,
		category = "Hats",
		save = true,
		slot = "hat"
    },
    ["twd_sheriff_hat"] = {
		name = "Sheriff Hat",
        scale = 1,
        offpos = Vector(0, 0, 5),
        offang = Angle(0, 0, 90),
		model = "models/custom_prop/cloudgaming/sheriff/sheriff.mdl",
		price = 110,
        onlyTokens = true,
		category = "Hats",
		save = true,
		model_adjustments = {
			['models/player/combine_super_soldier.mdl'] = {
offpos=Vector(-0.5,-2.25,5.76),
offang=Angle(0,0,90),
scale=1}, 
		},
		slot = "hat"
    },
    ["cg_birthday_hat"] = {
		name = "CG Birthday",
        scale = 0.9,
        offpos = Vector(0, 0, 3),
        offang = Angle(0, 0, 90),
		model = "models/custom_prop/cloudgaming/birthday/birthday.mdl",
		price = 110,
        onlyTokens = true,
		category = "Hats",
		save = true,
		slot = "hat"
    },
    ["crazy_hair"] = {
		name = "Crazy Hair",
        scale = 0.4,
        offpos = Vector(1, 0, 0),
        offang = Angle(0, -10, 0),
		model = "models/sinful/smo/scientisthair.mdl",
		price = 110,
        onlyTokens = true,
		category = "Hats",
		save = true,
		slot = "hat"
    }
}
table.Merge(Tokens.Accessories.Hats, custom)
