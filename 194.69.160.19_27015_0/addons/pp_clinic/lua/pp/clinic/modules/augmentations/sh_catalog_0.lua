-- oink.industries
-- lua source: addons/pp_clinic/lua/pp/clinic/modules/augmentations/sh_catalog.lua
local chip_png = "chip"
local eye_png = "eye"

PP_Augmentations.Items = PP_Augmentations.Items or {
	[1] = {},
	[2] = {},
	[3] = {},
	[4] = {},
	[5] = {},
	[6] = {},
}

local Items = PP_Augmentations.Items
Items[1] = {
	[1] = {
		Name = "Bras hydraulique",
		Model = "models/geralts_augmentations/hydraulic/hydraulic_hand_right.mdl",
		Prop = "models/geralts_augmentations/props/arm_hydraulic_r.mdl",
		Parameters = {
			Protection = {[DMG_BULLET] = 45, [DMG_BUCKSHOT] = 45, [DMG_BLAST] = 25},
		},
		Money = 81000,
	},
	[2] = {
		Name = "Bras myomère",
		Model = "models/geralts_augmentations/myomere/myomere_right.mdl",
		Prop = "models/geralts_augmentations/props/arm_mym_r.mdl",
		Parameters = {
			Protection = {[DMG_BULLET] = 35, [DMG_BUCKSHOT] = 35, [DMG_BLAST] = 35},
		},
		Money = 105000,
	},
}

Items[2] = {
	[1] = {
		Name = "Bras hydraulique",
		Model = "models/geralts_augmentations/hydraulic/hydraulic_hand_left.mdl",
		Prop = "models/geralts_augmentations/props/arm_hydraulic_l.mdl",
		Parameters = {
			Protection = {[DMG_BULLET] = 45, [DMG_BUCKSHOT] = 45, [DMG_BLAST] = 25},
		},
		Money = 81000,
	},
	[2] = {
		Name = "Bras myomère",
		Model = "models/geralts_augmentations/myomere/myomere_left.mdl",
		Prop = "models/geralts_augmentations/props/arm_mym_l.mdl",
		Parameters = {
			Protection = {[DMG_BULLET] = 35, [DMG_BUCKSHOT] = 35, [DMG_BLAST] = 35},
		},
		Money = 105000,
	},
}

Items[3] = {
	[1] = {
		Name = "Jambe hydraulique",
		Model = "models/geralts_augmentations/hydraulic/hydraulic_leg_right.mdl",
		Prop = "models/geralts_augmentations/props/leg_hydraulic_r.mdl",
		Parameters = {
			RunSpeed = 25,
			JumpPower = 15,
			Protection = {[DMG_BULLET] = 45, [DMG_BUCKSHOT] = 45, [DMG_BLAST] = 25, [DMG_FALL] = 75},
		},
		Money = 135000,
	},
	[2] = {
		Name = "Jambe myomère",
		Model = "models/geralts_augmentations/myomere/myomere_leg_r.mdl",
		Prop = "models/geralts_augmentations/props/leg_mym_r.mdl",
		Parameters = {
			RunSpeed = 55,
			JumpPower = 45,
			Protection = {[DMG_BULLET] = 15, [DMG_BUCKSHOT] = 15, [DMG_BLAST] = 5, [DMG_FALL] = 35},
		},
		Money = 165000,
	},
}

Items[4] = {
	[1] = {
		Name = "Jambe hydraulique",
		Model = "models/geralts_augmentations/hydraulic/hydraulic_leg_left.mdl",
		Prop = "models/geralts_augmentations/props/leg_hydraulic_l.mdl",
		Parameters = {
			RunSpeed = 25,
			JumpPower = 15,
			Protection = {[DMG_BULLET] = 45, [DMG_BUCKSHOT] = 45, [DMG_BLAST] = 25, [DMG_FALL] = 75},
		},
		Money = 135000,
	},
	[2] = {
		Name = "Jambe myomère",
		Model = "models/geralts_augmentations/myomere/myomere_leg_l.mdl",
		Prop = "models/geralts_augmentations/props/leg_mym_l.mdl",
		Parameters = {
			RunSpeed = 55,
			JumpPower = 45,
			Protection = {[DMG_BULLET] = 15, [DMG_BUCKSHOT] = 15, [DMG_BLAST] = 5, [DMG_FALL] = 35},
		},
		Money = 165000,
	},
}

Items[5] = {
	[1] = {
		Name = "Module de régénération",
		Icon = chip_png,
		Parameters = {
			Regen = 1,
		},
		Money = 210000,

	},
	[2] = {
		Name = "Peau blindée",
		Icon = chip_png,
		Parameters = {
			Protection = {[DMG_BULLET] = 25, [DMG_BUCKSHOT] = 45, [DMG_BLAST] = 35, [DMG_GENERIC] = 20},
		},
		Money = 180000,
	},
	[3] = {
		Name = "Module de furtivité",
		NotForSale = true,
		Icon = chip_png,
		Parameters = {
			Cloak = true,
		},
		Money = 200000,
	},
	[4] = {
		Name = "Module de régénération d'armure",
		Icon = chip_png,
		Parameters = {ArmorRegen = 1},
		Money = 225000,
	},
}

Items[6] = {
	[1] = {
		Name = "Yeux cybernétiques",
		NotForSale = true,
		Icon = eye_png,
		EyeMaterial = {"geralts_augmentations/eyes/blue_robot_eye", "geralts_augmentations/eyes/green_robot_eye", "geralts_augmentations/eyes/orange_robot_eye", "geralts_augmentations/eyes/purple_robot_eye","geralts_augmentations/eyes/red_robot_eye"},
		Parameters = {
			Thermalvision = true,
			Echolocation = true,
			Nightvision = true,
		},
		Money = 200000,
	},
	[2] = {
		Name = "Yeux félins",
		NotForSale = true,
		Icon = eye_png,
		EyeMaterial = "geralts_augmentations/eyes/witcher_eye",
		Parameters = {
			Nightvision = true,
		},
		Money = 50000,
	},
	[3] = {
		Name = "Yeux sonar",
		Icon = eye_png,
		EyeMaterial = "geralts_augmentations/eyes/black_eye",
		Parameters = {
			Echolocation = true,
		},
		Money = 90000,
	},
	[4] = {
		Name = "Yeux thermiques",
		Icon = eye_png,
		EyeMaterial = "geralts_augmentations/eyes/reptile_eye",
		Parameters = {
			Thermalvision = true,
		},
		Money = 112500,
	},
}

