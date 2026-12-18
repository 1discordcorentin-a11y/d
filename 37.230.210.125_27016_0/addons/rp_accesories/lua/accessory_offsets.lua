-- oink.industries
-- lua source: addons/rp_accesories/lua/accessory_offsets.lua
local B_HEAD = "ValveBiped.Bip01_Head1"
local B_SPINE2 = "ValveBiped.Bip01_Spine2"

local V = Vector
local A = Angle

function SH_ACC:GetOffset(mdl, ply)
	if (!self.Offsets[mdl]) then
		return false
	end

	return self.Offsets[mdl][ply:GetModel():lower()] or self.Offsets[mdl].default or false
end

function SH_ACC:GetModelOffset(bone, ply)
	local mdl = self.ModelOffsets[ply:GetModel():lower()]
	if (!mdl or !mdl[bone]) then
		return false
	end

	return mdl[bone]
end

function SH_ACC:DefineOffsetEasy(mdl, bone, pos, ang)
	if (string.EndsWith(bone, "_Foot")) then
		local mdl = string.sub(mdl, 1, #mdl - 5)
		bone = string.sub(bone, 1, #bone - 6)
		self.Offsets[mdl .. "r.mdl"] = {
			default = {
				bone = bone .. "R_Foot",
				pos = pos,
				ang = ang,
			}
		}
		self.Offsets[mdl .. "l.mdl"] = {
			default = {
				bone = bone .. "L_Foot",
				pos = Vector(pos.x,pos.y, -pos.z),
				ang = ang,
			}
		}
	else
		self.Offsets[mdl] = {
			default = {
				bone = bone,
				pos = pos,
				ang = ang,
			}
		}
	end
end

local function Offset(...)
	SH_ACC:DefineOffsetEasy(...)
end

SH_ACC.Offsets = {}

-- ADDON: [GTA V] Giant Accessories Pack
--Offset("models/modified/hat07.mdl", B_HEAD, V(4.8, -0.5, 0.2), A(0, -70, -90))
Offset("models/modified/hat07.mdl", B_HEAD, Vector(4.8, -0, 0.2), Angle(0, -63, -90))
--Offset("models/modified/hat08.mdl", B_HEAD, V(4.2, 0, 0.2), A(0, -80, -90))
Offset("models/modified/hat08.mdl", B_HEAD, Vector(4.2, 0.5, 0.05), Angle(0, -80, -90))
--Offset("models/sal/acc/fix/beerhat.mdl", B_HEAD, V(3, 0, 0.2), A(0, -75, -90))
Offset("models/sal/acc/fix/beerhat.mdl", B_HEAD, Vector(3.5, 0.7, 0.2), Angle(0, -75, -90))
--Offset("models/modified/glasses01.mdl", B_HEAD, V(2, -0.1, 0.05), A(180, 110, 90))
Offset("models/modified/glasses01.mdl", B_HEAD, Vector(3.5, -0.5, 0.05), Angle(180, 95, 90))
--Offset("models/modified/bandana.mdl", B_HEAD, V(-1.9, 1.5, 0), A(180, 110, 90))
Offset("models/modified/bandana.mdl", B_HEAD, Vector(-2, 2.26, 0), Angle(180, 110, 90))
Offset("models/modified/backpack_1.mdl", B_SPINE2, V(1.5, -4.2, 0), A(0, 80, 90))
Offset("models/modified/backpack_2.mdl", B_SPINE2, V(2, -4, 0), A(0, 80, 90))
Offset("models/modified/backpack_3.mdl", B_SPINE2, V(1.5, -4.2, 0), A(0, 80, 90))
--Offset("models/sal/cat.mdl", B_HEAD, V(2, 0.5, 0), A(180, 110, 90))
Offset("models/sal/cat.mdl", B_HEAD, Vector(2, 1, 0), Angle(180, 110, 90))
Offset("models/sal/bear.mdl", B_HEAD, Vector(1.5, -0, 0), Angle(180, 110, 90))
--Offset("models/sal/fox.mdl", B_HEAD, V(1.1, 0.5, 0), A(180, 110, 90))
Offset("models/sal/fox.mdl", B_HEAD, Vector(1.7, 1, 0), Angle(180, 110, 90))
Offset("models/sal/penguin.mdl", B_HEAD, Vector(1.7, 0.6, 0), Angle(180, 110, 90))
Offset("models/sal/owl.mdl", B_HEAD, Vector(1.7, 1, 0), Angle(180, 110, 90))
--Offset("models/sal/gingerbread.mdl", B_HEAD, V(0.5, 1, 0), A(180, 110, 90))
Offset("models/sal/gingerbread.mdl", B_HEAD, Vector(1.6, 0.8, 0), Angle(180, 100, 90))
Offset("models/sal/acc/fix/scarf01.mdl", "ValveBiped.Bip01_Neck1", V(-18, 14, 0), A(180, 120, 90))
--Offset("models/modified/headphones.mdl", B_HEAD, V(2.3, 0.8, 0), A(180, 110, 90))
Offset("models/modified/headphones.mdl", B_HEAD, Vector(2.9, 1, 0.05), Angle(180, 110, 90))
--Offset("models/sal/acc/fix/cheafhat.mdl", B_HEAD, V(7, 0, 0.4), A(180, 90, 90))
Offset("models/sal/acc/fix/cheafhat.mdl", B_HEAD, Vector(8, 0.4, 0.2), Angle(180, 90, 90))
Offset("models/sal/halloween/bag.mdl", B_HEAD, V(0.9, 1.5, 0), A(180, 110, 90))
Offset("models/sal/halloween/doctor.mdl", B_HEAD, V(0, 1, 0.05), A(180, 110, 90))
Offset("models/sal/halloween/headwrap1.mdl", B_HEAD, Vector(0.5, 1.6, 0), Angle(180, 110, 90))
Offset("models/modified/hat01_fix.mdl", B_HEAD, V(4.4, 0.2, 0.2), A(0, -70, -90))
--Offset("models/modified/hat03.mdl", B_HEAD, V(4.4, -0.7, 0), A(0, -60, -90))
Offset("models/modified/hat03.mdl", B_HEAD, Vector(4.4, -0, 0), Angle(0, -60, -90))
--Offset("models/modified/hat04.mdl", B_HEAD, V(4.2, -2.1, 0), A(0, -60, -90))
Offset("models/modified/hat04.mdl", B_HEAD, Vector(4.2, -1.5, 0), Angle(0, -60, -90))
--Offset("models/modified/hat06.mdl", B_HEAD, V(5.3, -1, 0), A(0, -80, -90))
Offset("models/modified/hat06.mdl", B_HEAD, Vector(5.3, 0, 0.3), Angle(0, -80, -90))
Offset("models/modified/mask5.mdl", B_HEAD, Vector(0.3, 1.6, 0.05), Angle(180, 110, 90))
Offset("models/modified/mask6.mdl", B_HEAD, Vector(0.5, 2, 0.05), Angle(180, 110, 90))
Offset("models/modified/mask2.mdl", B_HEAD, V(0.5, 1.2, 0.05), A(180, 110, 90))
Offset("models/sal/acc/fix/mask_2.mdl", B_HEAD, Vector(0.8, 1.2, 0.05), Angle(180, 110, 90))

Offset("models/vindictus/wings/angel_wings.mdl", B_SPINE2, Vector(-17.9, 9.36, 0), Angle(-90, 6.11, 0))

--Offset("models/sal/hawk_1.mdl", B_HEAD, V(-1.5, 1, 0.2), A(180, 110, 90))
Offset("models/sal/hawk_1.mdl", B_HEAD, Vector(-1, 1.7, 0.2), Angle(180, 110, 90))
--Offset("models/sal/pig.mdl", B_HEAD, V(0.1, 0.5, 0), A(180, 105, 90))
Offset("models/sal/pig.mdl", B_HEAD, Vector(0.1, 1, 0), Angle(180, 105, 90))
--Offset("models/sal/wolf.mdl", B_HEAD, V(-1, 1, 0), A(180, 105, 90))
Offset("models/sal/wolf.mdl", B_HEAD, Vector(0, 1, 0), Angle(180, 105, 90))
--Offset("models/sal/acc/fix/mask_1.mdl", B_HEAD, V(-62.5, 17.7, 0), A(180, 105, 90))
Offset("models/sal/acc/fix/mask_1.mdl", B_HEAD, Vector(-66.2, 19, 0), Angle(180, 105, 90))
--Offset("models/sal/acc/fix/mask_4.mdl", B_HEAD, V(0.2, 1, 0.05), A(180, 110, 90))
Offset("models/sal/acc/fix/mask_4.mdl", B_HEAD, Vector(0, 1.2, 0.05), Angle(180, 110, 90))
--Offset("models/sal/halloween/monkey.mdl", B_HEAD, V(0.2, 0.8, 0), A(180, 110, 90))
Offset("models/sal/halloween/monkey.mdl", B_HEAD, Vector(-0.2, 0.8, 0), Angle(180, 110, 90))
--Offset("models/sal/halloween/ninja.mdl", B_HEAD, V(0.09, 0.8, 0.1), A(180, 110, 90))
Offset("models/sal/halloween/ninja.mdl", B_HEAD, Vector(0, 1.1, 0.1), Angle(180, 110, 90))

-- ADDON: GMod Tower: Accessories Pack
--Offset("models/captainbigbutt/skeyler/accessories/glasses04.mdl", B_HEAD, V(2.5, 2.8, 0.05), A(180, 110, 90))
Offset("models/captainbigbutt/skeyler/accessories/glasses04.mdl", B_HEAD, Vector(2.8, 3.9, 0.05), Angle(180, 110, 90))
--Offset("models/captainbigbutt/skeyler/hats/strawhat.mdl", B_HEAD, V(5.08, -0.37, 0), A(0, 108, 90))
Offset("models/captainbigbutt/skeyler/hats/strawhat.mdl", B_HEAD, Vector(6, 0.5, 0), Angle(0, 108, 90))
--Offset("models/gmod_tower/aviators.mdl", B_HEAD, V(3.26, 1.73, 0), A(180, 98.26, 90))
Offset("models/gmod_tower/aviators.mdl", B_HEAD, Vector(3.26, 2.73, 0), Angle(180, 98.3, 90))
Offset("models/captainbigbutt/skeyler/hats/sunhat.mdl", B_HEAD, V(5.02, 2.44, 1.50), A(-40.60, 129.64, 90))
Offset("models/captainbigbutt/skeyler/accessories/glasses03.mdl", B_HEAD, V(2.68, 3.56, 0), A(180, 114.32, 90))
Offset("models/captainbigbutt/skeyler/hats/cowboyhat.mdl", B_HEAD, V(6.07, 0, 0), A(180, 113.41, 90))
--Offset("models/gmod_tower/starglasses.mdl", B_HEAD, V(3.23, 2.50, 0), A(180, 100.50, 90))
Offset("models/gmod_tower/starglasses.mdl", B_HEAD, Vector(3.23, 2.8, 0), Angle(180, 101, 90))
Offset("models/gmod_tower/fairywings.mdl", B_SPINE2, V(0, -0.67, 0), A(-91.86, 0, 0))
Offset("models/captainbigbutt/skeyler/hats/cat_ears.mdl", B_HEAD, V(2.53, 0, 0), A(180, 90, 90))
Offset("models/captainbigbutt/skeyler/hats/afro.mdl", B_HEAD, Vector(3, 0, 0), Angle(180, 90, 90))
--Offset("models/captainbigbutt/skeyler/hats/cat_hat.mdl", B_HEAD, Vector(5.43, 0.36, 0), Angle(180, 90, 90))
Offset("models/captainbigbutt/skeyler/hats/cat_hat.mdl", B_HEAD, Vector(6.79, 0.36, 0), Angle(180, 90, 90))
--Offset("models/captainbigbutt/skeyler/hats/deadmau5.mdl", B_HEAD, Vector(3.87, 0.705, 0), Angle(180, 90, 90))
Offset("models/captainbigbutt/skeyler/hats/deadmau5.mdl", B_HEAD, Vector(3.87, 2, 0), Angle(180, 90, 90))
--Offset("models/captainbigbutt/skeyler/hats/bear_hat.mdl", B_HEAD, Vector(5.79, -0.189, 0), Angle(180, 99.9, 90))
Offset("models/captainbigbutt/skeyler/hats/bear_hat.mdl", B_HEAD, Vector(6.79, 0.9, 0), Angle(180, 90, 90))
Offset("models/captainbigbutt/skeyler/hats/frog_hat.mdl", B_HEAD, Vector(5.83, 0.66, 0), Angle(180, 90, 90))
--Offset("models/captainbigbutt/skeyler/hats/maid_headband.mdl", B_HEAD, Vector(3.25, 0, 0), Angle(-180, 90, 90))
Offset("models/captainbigbutt/skeyler/hats/maid_headband.mdl", B_HEAD, Vector(4.1, 1, 0), Angle(-180, 90, 90))
Offset("models/captainbigbutt/skeyler/hats/zhat.mdl", B_HEAD, Vector(3.97, -0.36, 0), Angle(161, 101, 101))
--Offset("models/gmod_tower/3dglasses.mdl", B_HEAD, Vector(2.89, 1.8, 0), Angle(180, 103, 90))
Offset("models/gmod_tower/3dglasses.mdl", B_HEAD, Vector(3.7, 2.6, 0), Angle(180, 93, 90))
--Offset("models/gmod_tower/partyhat.mdl", B_HEAD, Vector(6.78, 0, 0.72), Angle(180, 101, 76.8))
Offset("models/gmod_tower/partyhat.mdl", B_HEAD, Vector(7.5, 0, 0.5), Angle(180, 101, 76.8))

-- ADDON: Horse Mask Prop
Offset("models/horsie/horsiemask.mdl", B_HEAD, Vector(4.1, 3.37, 0), Angle(-90, 0, -26.9))

-- ADDON: Alienware mask from PAYDAY 2
Offset("models/snowzgmod/payday2/masks/maskalienware.mdl", B_HEAD, Vector(2.66, 4.33, 0), Angle(0, -90, -90))

-- ADDON: Freddy Mask SWEP
Offset("models/errolliamp/five_nights_at_freddys/freddy_mask.mdl", B_HEAD, Vector(-2.19, 1.05, 0), Angle(-180, 77.7, 90))

-- ADDON: MGS V TPP Venom's Respirator
Offset("models/mgsv/gear/venom_respirator.mdl", B_HEAD, Vector(0.36, 2.88, 0), Angle(180, 116, 90))

-- ADDON: Pirate Hat Model
Offset("models/piratehat/piratehat.mdl", B_HEAD, Vector(3.59, 0.746, 0), Angle(0, 109, 90))

-- ADDON: Detective Hat Model
Offset("models/ttt/deerstalker.mdl", B_HEAD, Vector(-1.84, 0.364, 0), Angle(0, 3.62, 0))

-- ADDON: MGS V TPP Chicken Hat
Offset("models/chicken_hat/chicken_hat.mdl", B_HEAD, Vector(0, 0.72, 0), Angle(0, -71.8, -90))

-- ADDON: Polished Military Beret- FO3 HAT
Offset("models/fallout 3/polish_beret.mdl", B_HEAD, Vector(6.13, 1.77, 1.49), Angle(0, -90, -90))

-- ADDON: Animal masks from PAYDAY 2
Offset("models/snowzgmod/payday2/masks/maskarnold.mdl", B_HEAD, Vector(2.52, 3.97, 0), Angle(0, -90, -90))

-- ADDON: Wrench Mask
Offset("models/models/wrenchmask.mdl", B_HEAD, Vector(-1.37, 6.3, 0), Angle(0, -70.6, -90))

-- ADDON: Russian hat/Ushanka prop
Offset("models/russianhat1.mdl", B_HEAD, Vector(-6.12, -0.2, 0), Angle(180, -92.9, -90))

-- ADDON: GTA IV Bike Helmets
Offset("models/dean/gtaiv/helmet.mdl", B_HEAD, Vector(2.88, 0, 0), Angle(0, -90, -90))

-- ADDON: Halloween_Pumpkin
--Offset("models/props/pumpkin_z.mdl", B_HEAD, Vector(3.98, 0, 0), Angle(0, -90, -90))
Offset("models/props/pumpkin_z.mdl", B_HEAD, Vector(3.5, 0, 0), Angle(0, -90, -90))

Offset("models/cathat/cathat.mdl", B_HEAD, Vector(4.71, 1.02, 0), Angle(0, -90, -90))

-- Offset copies
--SH_ACC.Offsets["models/sal/bear.mdl"] = SH_ACC.Offsets["models/sal/cat.mdl"]
--SH_ACC.Offsets["models/sal/owl.mdl"] = SH_ACC.Offsets["models/sal/fox.mdl"]
--SH_ACC.Offsets["models/sal/penguin.mdl"] = SH_ACC.Offsets["models/sal/fox.mdl"]
SH_ACC.Offsets["models/sal/halloween/headwrap2.mdl"] = SH_ACC.Offsets["models/sal/halloween/headwrap1.mdl"]
--SH_ACC.Offsets["models/modified/mask6.mdl"] = SH_ACC.Offsets["models/modified/mask5.mdl"]
SH_ACC.Offsets["models/sal/hawk_2.mdl"] = SH_ACC.Offsets["models/sal/hawk_1.mdl"]
--SH_ACC.Offsets["models/sal/acc/fix/mask_2.mdl"] = SH_ACC.Offsets["models/modified/mask5.mdl"]
--SH_ACC.Offsets["models/captainbigbutt/skeyler/hats/bunny_ears.mdl"] = SH_ACC.Offsets["models/captainbigbutt/skeyler/hats/cat_ears.mdl"]
SH_ACC.Offsets["models/captainbigbutt/skeyler/hats/heartband.mdl"] = SH_ACC.Offsets["models/captainbigbutt/skeyler/hats/maid_headband.mdl"]
SH_ACC.Offsets["models/captainbigbutt/skeyler/hats/starband.mdl"] = SH_ACC.Offsets["models/captainbigbutt/skeyler/hats/maid_headband.mdl"]
SH_ACC.Offsets["models/snowzgmod/payday2/masks/maskbabyrhino.mdl"] = SH_ACC.Offsets["models/snowzgmod/payday2/masks/maskarnold.mdl"]
SH_ACC.Offsets["models/snowzgmod/payday2/masks/maskchuck.mdl"] = SH_ACC.Offsets["models/snowzgmod/payday2/masks/maskarnold.mdl"]
SH_ACC.Offsets["models/snowzgmod/payday2/masks/maskdolph.mdl"] = SH_ACC.Offsets["models/snowzgmod/payday2/masks/maskarnold.mdl"]
SH_ACC.Offsets["models/snowzgmod/payday2/masks/maskjeanclaude.mdl"] = SH_ACC.Offsets["models/snowzgmod/payday2/masks/maskarnold.mdl"]
SH_ACC.Offsets["models/snowzgmod/payday2/masks/maskmark.mdl"] = SH_ACC.Offsets["models/snowzgmod/payday2/masks/maskarnold.mdl"]
SH_ACC.Offsets["models/snowzgmod/payday2/masks/maskmonkeybusiness.mdl"] = SH_ACC.Offsets["models/snowzgmod/payday2/masks/maskarnold.mdl"]
SH_ACC.Offsets["models/snowzgmod/payday2/masks/maskthehog.mdl"] = SH_ACC.Offsets["models/snowzgmod/payday2/masks/maskarnold.mdl"]

SH_ACC.ModelOffsets = {
	["models/player/breen.mdl"] = {
		[B_HEAD] = {
			pos = V(-1, 0.2, 0)
		},
	},
	["models/player/alyx.mdl"] = {
		[B_HEAD] = {
			pos = V(-0.8, -0.4, 0)
		},
	},
	["models/player/p2_chell.mdl"] = {
		[B_HEAD] = {
			pos = V(-0.8, -0.3, 0)
		},
	},
	["models/player/barney.mdl"] = {
		[B_HEAD] = {
			pos = V(-0.25, 0.2, 0)
		},
	},
	["models/player/monk.mdl"] = {
		[B_HEAD] = {
			pos = V(0.5, -0.5, 0)
		},
	},
	["models/player/gman_high.mdl"] = {
		[B_HEAD] = {
			pos = V(0.8, 0, 0)
		},
	},
	["models/player/odessa.mdl"] = {
		[B_HEAD] = {
			pos = V(-0.1, 0.65, 0)
		},
	},
	["models/player/mossman.mdl"] = {
		[B_HEAD] = {
			pos = V(-0.8, -0.2, 0)
		},
	},
	["models/player/eli.mdl"] = {
		[B_HEAD] = {
			pos = V(0, -0.5, 0)
		},
	},
	["models/player/charple.mdl"] = {
		[B_HEAD] = {
			pos = V(0, -1.5, 0)
		},
	},
	["models/player/soldier_stripped.mdl"] = {
		[B_HEAD] = {
			pos = V(-1.2, -1.2, 0)
		},
	},

	["models/player/group01/male_01.mdl"] = {
		[B_HEAD] = {
			pos = V(0, 0.85, 0)
		},
	},
	["models/player/group01/male_03.mdl"] = {
		[B_HEAD] = {
			pos = V(0.25, 0, 0)
		},
	},
	["models/player/group01/male_06.mdl"] = {
		[B_HEAD] = {
			pos = V(0.35, 1, 0)
		},
	},
	["models/player/group01/female_01.mdl"] = {
		[B_HEAD] = {
			pos = V(-1, 0.33, 0)
		},
		[B_SPINE2] = {
			pos = V(-2, 1, 0)
		},
	},
	["models/player/group01/female_02.mdl"] = {
		[B_HEAD] = {
			pos = V(-1, 0.5, 0)
		},
		[B_SPINE2] = {
			pos = V(-2, 1, 0)
		},
	},
	["models/player/group01/female_03.mdl"] = {
		[B_HEAD] = {
			pos = V(-1.1, 0.0, 0)
		},
		[B_SPINE2] = {
			pos = V(-2, 1, 0)
		},
	},
	["models/player/group01/female_04.mdl"] = {
		[B_HEAD] = {
			pos = V(-0.8, 0.5, 0)
		},
		[B_SPINE2] = {
			pos = V(-2, 1, 0)
		},
	},
}
SH_ACC.ModelOffsets["models/player/group01/male_04.mdl"] = SH_ACC.ModelOffsets["models/player/group01/male_03.mdl"]
SH_ACC.ModelOffsets["models/player/group01/female_05.mdl"] = SH_ACC.ModelOffsets["models/player/group01/female_03.mdl"]
SH_ACC.ModelOffsets["models/player/group01/female_06.mdl"] = SH_ACC.ModelOffsets["models/player/group01/female_01.mdl"]
SH_ACC.ModelOffsets["models/player/mossman_arctic.mdl"] = SH_ACC.ModelOffsets["models/player/mossman.mdl"]


Offset("models/player/items/humans/top_hat.mdl", B_HEAD, V(0, 1.43, 0), A(0, 113.47, 90))

--Offset("models/props_phx/misc/t_light_head.mdl", B_HEAD, Vector(-3, 0, 0), Angle(-92.5, 0, 0))
Offset("models/props_phx/misc/t_light_head.mdl", "ValveBiped.Bip01_Head1", Vector(-2.8, 3.5, 0), Angle(-90, 9, 0))

--Offset("models/lordvipes/servbothead/servbothead.mdl", B_HEAD, Vector(4.2, 0, 0), Angle(0, -87.5, -92.5))
Offset("models/lordvipes/servbothead/servbothead.mdl", B_HEAD, Vector(3.8, 0.6, 0), Angle(0, -87.5, -92.5))

--Offset("models/dav0r/camera.mdl", B_HEAD, Vector(12.5, 0, 0), Angle(0, -82.5, 265))
Offset("models/dav0r/camera.mdl", B_HEAD, Vector(12, -0, 1), Angle(0, -82.5, 270))

Offset("models/weapons/w_clout_awp.mdl", B_SPINE2, Vector(-5.67, 5.67, 0), Angle(17, 0, 180))

Offset("models/weapons/w_asii_awp.mdl", B_SPINE2, Vector(-5.67, 5.67, 0), Angle(17, 0, 180))

Offset("models/weapons/w_vin_howl.mdl", B_SPINE2, Vector(-3.67, 5.67, 0), Angle(17, 0, 180))

Offset("models/weapons/w_cloutak1.mdl", B_SPINE2, Vector(-3.67, 5.67, 0), Angle(17, 0, 180))

--Offset("models/barneyhelmet_faceplate.mdl", B_HEAD, Vector(2.5, 1.1, -0.25), Angle(-2.5, -67.5, 270))
Offset("models/barneyhelmet_faceplate.mdl", B_HEAD, Vector(2.7, 2.5, -0.25), Angle(-2.5, -80, 270))

Offset("models/stahilman/ncr_veteran_helmet/ncr_veteran_helmet.mdl", B_HEAD, Vector(-3.26, 1.52, 0), Angle(180, 105, 90))

Offset("models/mcmodelpack/entities/arrow.mdl", B_HEAD, Vector(2.5, 2, 0), Angle(97.5, 97.5, 12.5))

Offset("models/mcmodelpack/blocks/glass.mdl", B_HEAD, Vector(5.5, 5.5, 0), Angle(0, 17.5, -82.5))

Offset("models/mcmodelpack/blocks/lava.mdl", B_HEAD, Vector(5, 1.5, -5.5), Angle(0, 0, 0))

Offset("models/mcmodelpack/blocks/obsidian.mdl", B_HEAD, Vector(2.5, 1.5, -6.2), Angle(0, 0, 0))

Offset("models/mcmodelpack/blocks/spawner.mdl", B_HEAD, Vector(2.5, 1.5, -6.2), Angle(0, 0, 0))

Offset("models/mcmodelpack/blocks/furnace.mdl", B_HEAD, Vector(-2, 0.5, 0), Angle(0, -82.5, 273))

Offset("models/mcmodelpack/blocks/chest.mdl", B_HEAD, Vector(-2, 2.5, 0), Angle(0, -72.5, 268))

Offset("models/mcmodelpack/blocks/bedrock.mdl", B_HEAD, Vector(-2.5, 1.5, 0), Angle(0, 103, 92.5))

Offset("models/food/hotdog.mdl", "ValveBiped.Bip01_Pelvis", Vector(-13, 0, -69), Angle(0, -90, -10.5))

--Offset("models/apple.mdl", B_HEAD, Vector(-3, 1.5, 0), Angle(360, 100, 82.5))
Offset("models/apple.mdl", B_HEAD, Vector(-2.5, 2.9, 0), Angle(360, 100, 82.5))

Offset("models/steamvr/htcvive_headsetv3.mdl", B_HEAD, Vector(2, 4.67, -0.5), Angle(0, 22.7, -90))

--Offset("models/eternalrealm/marshmello_helmet.mdl", B_HEAD, Vector(-1.25, 2, 0), Angle(0, -73.7, -90.7))
Offset("models/eternalrealm/marshmello_helmet.mdl", B_HEAD, Vector(-1.7, 2, 0), Angle(0, -83, -90.7))

Offset("models/asapgaming/scoreboard/scoreboard.mdl", B_HEAD, Vector(0, 0, 0), Angle(0, -73.7, -90.7))

Offset("models/konnie/asapgaming/fortnite/backpacks/vampire.mdl", B_SPINE2, Vector(-18, 5.67, 0), Angle(0, 75, 90))

Offset("models/konnie/asapgaming/fortnite/backpacks/raven.mdl", B_SPINE2, Vector(-11, 0, 0), Angle(0, 75, 90))

Offset("models/konnie/asapgaming/fortnite/backpacks/winterghoul.mdl", B_SPINE2, Vector(0, 6, 0), Angle(0, 75, 90))

Offset("models/konnie/asapgaming/fortnite/backpacks/darkviking.mdl", B_SPINE2, Vector(-12, 6, 0), Angle(0, 75, 90))

Offset("models/konnie/asapgaming/fortnite/backpacks/samuraiultra.mdl", B_SPINE2, Vector(-12, 6, 0), Angle(0, 75, 90))

Offset("models/konnie/asapgaming/fortnite/backpacks/moth.mdl", B_SPINE2, Vector(-28.4, 2, 0), Angle(0, 85, 90))

Offset("models/konnie/asapgaming/fortnite/backpacks/winterholiday.mdl", B_SPINE2, Vector(-15.7, 5.67, 0), Angle(0, 85, 90))

Offset("models/konnie/asapgaming/fortnite/backpacks/exercisemale.mdl", B_SPINE2, Vector(-5.67, 5.67, 0), Angle(0, 85, 90))

Offset("models/konnie/asapgaming/fortnite/backpacks/tacticalsanta.mdl", B_SPINE2, Vector(-5.67, 5.67, 0), Angle(0, 85, 90))

Offset("models/konnie/asapgaming/fortnite/backpacks/burger.mdl", B_SPINE2, Vector(-5.67, 5.67, 0), Angle(0, 85, 90))

Offset("models/konnie/asapgaming/fortnite/backpacks/jetpack.mdl", B_SPINE2, Vector(-9.67, 5.67, 0), Angle(0, 85, 90))

Offset("models/konnie/asapgaming/fortnite/backpacks/animaljackets.mdl", B_SPINE2, Vector(-9.34, 5.8, 0), Angle(0, 85, 90))

Offset("models/konnie/asapgaming/fortnite/backpacks/summerunicorn.mdl", B_SPINE2, Vector(-11.3, 8.67, 0), Angle(0, 85, 90))

Offset("models/konnie/asapgaming/fortnite/backpacks/darkpaintballer.mdl", B_SPINE2, Vector(-17, 4, 0), Angle(0, 85, 90))

Offset("models/konnie/asapgaming/fortnite/backpacks/garagebandmale.mdl", B_SPINE2, Vector(-10, 11.3, 0), Angle(0, 85, 90))

Offset("models/konnie/asapgaming/fortnite/backpacks/hippieguitar.mdl", B_SPINE2, Vector(-10, 5.67, 0), Angle(0, 85, 90))

Offset("models/konnie/asapgaming/fortnite/backpacks/hazmat.mdl", B_SPINE2, Vector(-10, 5.67, 0), Angle(0, 85, 90))

Offset("models/konnie/asapgaming/fortnite/backpacks/yellowzip.mdl", B_SPINE2, Vector(-5.67, 5.67, 0), Angle(0, 85, 90))

Offset("models/mcmodelpack/mobs/slime.mdl", B_HEAD, Vector(-4.2, 3.5, -0), Angle(1, -75, -92))

Offset("models/konnie/asapgaming/fortnite/backpacks/heist.mdl", B_SPINE2, Vector(-10, 7, 2), Angle(0, 90, 103))

Offset("models/konnie/asapgaming/fortnite/backpacks/hardboiled.mdl", B_HEAD, Vector(-3, 3.5, -1), Angle(277, 3.33, -16.7))

Offset("models/konnie/asapgaming/fortnite/backpacks/blackwidow.mdl", B_SPINE2, Vector(-18, 7, 0), Angle(0, 90, 90))

Offset("models/konnie/asapgaming/fortnite/backpacks/pizzapit.mdl", B_SPINE2, Vector(-5, 5, 0), Angle(0, 90, 90))

Offset("models/konnie/asapgaming/fortnite/backpacks/nerdmale.mdl", B_SPINE2, Vector(-5, 4, 0), Angle(0, 90, 90))

Offset("models/konnie/asapgaming/fortnite/backpacks/summermale.mdl", B_SPINE2, Vector(-9, 5, 0), Angle(0, 90, 90))

Offset("models/konnie/asapgaming/fortnite/backpacks/snowman.mdl", B_SPINE2, Vector(-10, 7.5, 0), Angle(0, 90, 90))

Offset("models/konnie/asapgaming/fortnite/backpacks/gingerbreadmale.mdl", B_SPINE2, Vector(-8, 4, 0), Angle(0, 90, 90))

Offset("models/konnie/asapgaming/fortnite/backpacks/bearhalloween.mdl", B_SPINE2, Vector(-4, 7, 0), Angle(0, 90, 90))

Offset("models/konnie/asapgaming/fortnite/backpacks/streetracercobra.mdl", B_SPINE2, Vector(-12, 4.2, 3), Angle(0, 90, 90))

Offset("models/konnie/asapgaming/fortnite/backpacks/jailbirds.mdl", B_SPINE2, Vector(-10, 7, 0), Angle(0, 90, 90))

Offset("models/konnie/asapgaming/fortnite/backpacks/sushichefmale.mdl", B_SPINE2, Vector(-5, 6, 0), Angle(0, 90, 90))

Offset("models/konnie/asapgaming/fortnite/backpacks/penguin.mdl", B_SPINE2, Vector(-2, 6, 0), Angle(180, 90, 90))

Offset("models/konnie/asapgaming/fortnite/backpacks/scubamale.mdl", B_SPINE2, Vector(-8, 6, 0), Angle(0, 90, 90))

Offset("models/konnie/asapgaming/fortnite/backpacks/wukong.mdl", B_SPINE2, Vector(-2, 6, 0), Angle(0, 90, 90))

Offset("models/konnie/asapgaming/fortnite/backpacks/ultrararemale.mdl", B_SPINE2, Vector(-10, 6, -2), Angle(0, 90, 90))

Offset("models/lordvipes/blackmage/blackmage_cape.mdl", B_HEAD, Vector(-36.7, 7, 0), Angle(0, 280, -90))

Offset("models/lordvipes/viewtifuljoehelmet/viewtifuljoehelmet.mdl", B_HEAD, Vector(3.33, 0, 0), Angle(0, -90, -90))

Offset("models/mcmodelpack/items/biscuit.mdl", B_SPINE2, Vector(2, 5, 0), Angle(0, 90, 90))

--Offset("models/gmod_tower/halloween_nightmarehat.mdl", B_HEAD, Vector(4.5, 0.8, -1.5), Angle(90, 90, 90))
Offset("models/gmod_tower/halloween_nightmarehat.mdl", B_HEAD, Vector(6.2, 0.6, -1), Angle(90, 90, 120))

Offset("models/gmod_tower/balloonicorn_nojiggle.mdl", B_HEAD, Vector(16, 0, 0), Angle(-90, 7, 90))

--Offset("models/prop/llenn_hat.mdl", B_HEAD, Vector(2, 0, 0), Angle(0, -90, -90))

Offset("models/asapgaming/jackhammer/w_jackhammer.mdl", B_SPINE2, Vector(-2, 5, 2), Angle(45, 15, 90))

Offset("models/bms/weapons/w_egon_pickup.mdl", B_SPINE2, Vector(-1, 2, 0), Angle(-270, 180, 0))

Offset("models/asapgaming/pickaxe/w_pickaxe.mdl", B_SPINE2, Vector(1, 3, 0), Angle(-45, 0, 90))

Offset("models/asapgaming/arcstar/w_arcstar_black.mdl", B_SPINE2, Vector(5, 3, 0), Angle(0, 0, 90))

Offset("models/mcmodelpack/other_blocks/heads.mdl", B_HEAD, Vector(-3, 1, 0), Angle(0, -75, -90))

Offset("models/mcmodelpack/mobs/cape.mdl", B_SPINE2, Vector(-18, 10, 0), Angle(0, -75, -90))

--Offset("models/lordvipes/generalpepperhat/generalpepperhat.mdl", B_HEAD, Vector(3, 0.5, 0), Angle(0, -75, -90))
Offset("models/lordvipes/generalpepperhat/generalpepperhat.mdl", B_HEAD, Vector(4, 0.5, 0.5), Angle(0, -75, -90))

Offset("models/lordvipes/toadhat/toadhat.mdl", B_HEAD, Vector(0, 2, 0), Angle(0, -80, -90))

Offset("models/lordvipes/billyhatcherhat/billyhatcherhat.mdl", B_HEAD, Vector(3, 0.8, 0.5), Angle(0, -90, -90))

--Offset("models/lordvipes/cuboneskull/cuboneskull.mdl", B_HEAD, Vector(2, 2, 0), Angle(0, -80, -90))
Offset("models/lordvipes/cuboneskull/cuboneskull.mdl", B_HEAD, Vector(1.8, 1, 0), Angle(0, -80, -90))

Offset("models/konnie/asapgaming/fortnite/backpacks/streetracer.mdl", B_SPINE2, Vector(-12, 5, 0.5), Angle(0, 90, 89))

Offset("models/konnie/asapgaming/fortnite/backpacks/shark.mdl", B_SPINE2, Vector(0, 0, 0), Angle(179, 2, 90))

Offset("models/konnie/asapgaming/fortnite/backpacks/sushichef.mdl", B_SPINE2, Vector(-12, 7, 0), Angle(0, 90, 90))

Offset("models/konnie/asapgaming/fortnite/backpacks/bearpanda.mdl", B_SPINE2, Vector(-8, 6, 0), Angle(0, 90, 90))

Offset("models/konnie/asapgaming/fortnite/backpacks/bearindependence.mdl", B_SPINE2, Vector(-5, 7, 0), Angle(0, 90, 90))

Offset("models/konnie/asapgaming/fortnite/backpacks/hippieguitar.mdl", B_SPINE2, Vector(-11, 5, 0), Angle(0, 90, 90))

Offset("models/konnie/asapgaming/fortnite/backpacks/garageband.mdl", B_SPINE2, Vector(-8, 5, 0), Angle(0, 90, 90))

Offset("models/konnie/asapgaming/fortnite/backpacks/bluesamurai.mdl", B_SPINE2, Vector(-8, 5, 0), Angle(0, 90, 90))

Offset("models/konnie/asapgaming/fortnite/backpacks/medic.mdl", B_SPINE2, Vector(-10, 6, 0), Angle(0, 90, 89))

Offset("models/gmod_tower/catears.mdl", B_HEAD, Vector(5, 1, 0), Angle(180, 90, 90))

--Offset("models/player/items/humans/graduation_cap.mdl", B_HEAD, Vector(-1, 5, -0.5), Angle(-90, 40, 5))
Offset("models/player/items/humans/graduation_cap.mdl", B_HEAD, Vector(-0.9, 3.6, 0.3), Angle(2.5, 122, 92.5))

Offset("models/gmod_tower/witchhat.mdl", B_HEAD, Vector(5.8, 1, 0), Angle(90, 90, 90))

--Offset("models/lordvipes/daftpunk/thomas.mdl", B_HEAD, Vector(4, 1, 0), Angle(180, 90, 90))
Offset("models/lordvipes/daftpunk/thomas.mdl", B_HEAD, Vector(4, 1.6, 0), Angle(180, 90, 90))

--Offset("models/lordvipes/blackmage/blackmage_hat.mdl", B_HEAD, Vector(-18, 3.5, -1), Angle(170, 100, 92))
Offset("models/lordvipes/blackmage/blackmage_hat.mdl", B_HEAD, Vector(-11.3, 3.5, -1), Angle(170, 100, 92))

Offset("models/lordvipes/mariohat/mariohat.mdl", B_HEAD, Vector(1, 0, 0), Angle(180, 90, 90))

Offset("models/lordvipes/luigihat/luigihat.mdl", B_HEAD, Vector(-1, 1, 0), Angle(180, 90, 90))

Offset("models/konnie/asapgaming/fortnite/backpacks/detectivedarkmale.mdl", B_SPINE2, Vector(-8, 5, -1), Angle(0, 90, 90))

Offset("models/konnie/asapgaming/fortnite/backpacks/speedy.mdl", B_SPINE2, Vector(-8, 5, 0), Angle(0, 90, 90))

Offset("models/konnie/asapgaming/fortnite/backpacks/dino.mdl", B_SPINE2, Vector(-17, 5, 0), Angle(0, 90, 90))

Offset("models/konnie/asapgaming/fortnite/backpacks/madcommander.mdl", B_SPINE2, Vector(-8, 5, 0), Angle(0, 90, 90))

Offset("models/konnie/asapgaming/fortnite/backpacks/militaryfashion.mdl", B_SPINE2, Vector(-7, 6, -3), Angle(0, 95, 80))

Offset("models/konnie/asapgaming/fortnite/backpacks/modernmilitary.mdl", B_SPINE2, Vector(-9, 5, 0), Angle(0, 90, 90))

Offset("models/gmod_tower/headphones.mdl", B_HEAD, Vector(4, 1, 0), Angle(180, 90, 90))

Offset("models/konnie/asapgaming/fortnite/backpacks/robot.mdl", B_SPINE2, Vector(-10, 5, 0), Angle(0, 90, 90))

Offset("models/captainbigbutt/skeyler/accessories/mustache.mdl", B_HEAD, Vector(1.5, 6, 0), Angle(180, 90, 90))

Offset("models/props/dorito.mdl", B_SPINE2, Vector(5, 3, 0), Angle(0, 0, 90))

Offset("models/player/dewobedil/christine/props/quiver.mdl", B_SPINE2, Vector(-3, 4, 5), Angle(0, 90, 120))

Offset("models/asapgaming/shoes/arrows/arrows_l.mdl", "ValveBiped.Bip01_L_Foot", Vector(3.2, -4.5, -4), Angle(-4, -30, 90))

Offset("models/asapgaming/shoes/arrows/arrows_r.mdl", "ValveBiped.Bip01_R_Foot", Vector(4.2, -4.5, 4), Angle(-4, -30, 90))

Offset("models/asapgaming/shoes/octovalley/octoling_boots/octoling_boots_l.mdl", "ValveBiped.Bip01_L_Foot", Vector(3.2, -4.5, -4), Angle(-4, -30, 90))

Offset("models/asapgaming/shoes/octovalley/octoling_boots/octoling_boots_r.mdl", "ValveBiped.Bip01_R_Foot", Vector(4.2, -4.5, 4), Angle(-4, -30, 90))

Offset("models/asapgaming/shoes/trainers/trainers_l.mdl", "ValveBiped.Bip01_L_Foot", Vector(3.2, -4.5, -4), Angle(-4, -30, 90))

Offset("models/asapgaming/shoes/trainers/trainers_r.mdl", "ValveBiped.Bip01_R_Foot", Vector(4.2, -4.5, 4), Angle(-4, -30, 90))

Offset("models/asapgaming/shoes/seahorses/seahorses_l.mdl", "ValveBiped.Bip01_L_Foot", Vector(3.2, -4.5, -4), Angle(-4, -30, 90))

Offset("models/asapgaming/shoes/seahorses/seahorses_r.mdl", "ValveBiped.Bip01_R_Foot", Vector(4.2, -4.5, 4), Angle(-4, -30, 90))

Offset("models/asapgaming/shoes/trail_boots/trail_boots_l.mdl", "ValveBiped.Bip01_L_Foot", Vector(3.2, -4.5, -4), Angle(-4, -30, 90))

Offset("models/asapgaming/shoes/trail_boots/trail_boots_r.mdl", "ValveBiped.Bip01_R_Foot", Vector(4.2, -4.5, 4), Angle(-4, -30, 90))

Offset("models/asapgaming/shoes/hi_horses/hi_horses_l.mdl", "ValveBiped.Bip01_L_Foot", Vector(3.2, -4.5, -4), Angle(-4, -30, 90))

Offset("models/asapgaming/shoes/hi_horses/hi_horses_r.mdl", "ValveBiped.Bip01_R_Foot", Vector(4.2, -4.5, 4), Angle(-4, -30, 90))

Offset("models/asapgaming/shoes/brogues/brogues_l.mdl", "ValveBiped.Bip01_L_Foot", Vector(3.2, -4.5, -4), Angle(-4, -30, 90))

Offset("models/asapgaming/shoes/casuals/casuals_l.mdl", "ValveBiped.Bip01_L_Foot", Vector(3.2, -4.5, -4), Angle(-4, -30, 90))

Offset("models/asapgaming/shoes/down_boots/down_boots_l.mdl", "ValveBiped.Bip01_L_Foot", Vector(3.2, -4.5, -4), Angle(-4, -30, 90))

Offset("models/asapgaming/shoes/hi_tops/hi_tops_l.mdl", "ValveBiped.Bip01_L_Foot", Vector(3.2, -4.5, -4), Angle(-4, -30, 90))

Offset("models/asapgaming/shoes/kicks/kicks_l.mdl", "ValveBiped.Bip01_L_Foot", Vector(3.2, -4.5, -4), Angle(-4, -30, 90))

Offset("models/asapgaming/shoes/moccasins/moccasins_l.mdl", "ValveBiped.Bip01_L_Foot", Vector(3.2, -4.5, -4), Angle(-4, -30, 90))

Offset("models/asapgaming/shoes/moto_boots/moto_boots_l.mdl", "ValveBiped.Bip01_L_Foot", Vector(3.2, -4.5, -4), Angle(-4, -30, 90))

Offset("models/asapgaming/shoes/octovalley/armor_boots/armor_boots_l.mdl", "ValveBiped.Bip01_L_Foot", Vector(3.2, -4.5, -4), Angle(-4, -30, 90))

Offset("models/asapgaming/shoes/octovalley/hero_runners/hero_runners_l.mdl", "ValveBiped.Bip01_L_Foot", Vector(3.2, -4.5, -4), Angle(-4, -30, 90))

Offset("models/asapgaming/shoes/punks/punks_l.mdl", "ValveBiped.Bip01_L_Foot", Vector(3.2, -4.5, -4), Angle(-4, -30, 90))

Offset("models/asapgaming/shoes/rain_boots/rain_boots_l.mdl", "ValveBiped.Bip01_L_Foot", Vector(3.2, -4.5, -4), Angle(-4, -30, 90))

Offset("models/asapgaming/shoes/rain_boots/small_rain_boots_l.mdl", "ValveBiped.Bip01_L_Foot", Vector(3.2, -4.5, -4), Angle(-4, -30, 90))

Offset("models/asapgaming/shoes/sea_slugs/sea_slugs_l.mdl", "ValveBiped.Bip01_L_Foot", Vector(3.2, -4.5, -4), Angle(-4, -30, 90))

Offset("models/asapgaming/shoes/sea_slugs/sea_slugs_r.mdl", "ValveBiped.Bip01_R_Foot", Vector(4.2, -4.5, 4), Angle(-4, -30, 90))

Offset("models/asapgaming/shoes/slip_ons/slip_ons_l.mdl", "ValveBiped.Bip01_L_Foot", Vector(3.2, -4.5, -4), Angle(-4, -30, 90))

Offset("models/asapgaming/shoes/unique/power_boots/power_boots_l.mdl", "ValveBiped.Bip01_L_Foot", Vector(3.2, -4.5, -4), Angle(-4, -30, 90))

Offset("models/asapgaming/shoes/unique/school_shoes/school_shoes_male_l.mdl", "ValveBiped.Bip01_L_Foot", Vector(3.2, -4.5, -4), Angle(-4, -30, 90))

Offset("models/asapgaming/shoes/work_boots/work_boots_l.mdl", "ValveBiped.Bip01_L_Foot", Vector(3.2, -4.5, -4), Angle(-4, -30, 90))

Offset("models/asapgaming/shoes/unique/squid_girl_shoes/squid_girl_shoes_l.mdl", "ValveBiped.Bip01_L_Foot", Vector(3.2, -4.5, -4), Angle(-4, -30, 90))

Offset("models/asapgaming/shoes/brogues/brogues_r.mdl", "ValveBiped.Bip01_R_Foot", Vector(4.2, -4.5, 4), Angle(-4, -30, 90))

Offset("models/asapgaming/shoes/casuals/casuals_r.mdl", "ValveBiped.Bip01_R_Foot", Vector(4.2, -4.5, 4), Angle(-4, -30, 90))

Offset("models/asapgaming/shoes/down_boots/down_boots_r.mdl", "ValveBiped.Bip01_R_Foot", Vector(4.2, -4.5, 4), Angle(-4, -30, 90))

Offset("models/asapgaming/shoes/hi_tops/hi_tops_r.mdl", "ValveBiped.Bip01_R_Foot", Vector(4.2, -4.5, 4), Angle(-4, -30, 90))

Offset("models/asapgaming/shoes/kicks/kicks_r.mdl", "ValveBiped.Bip01_R_Foot", Vector(4.2, -4.5, 4), Angle(-4, -30, 90))

Offset("models/asapgaming/shoes/moccasins/moccasins_r.mdl", "ValveBiped.Bip01_R_Foot", Vector(4.2, -4.5, 4), Angle(-4, -30, 90))

Offset("models/asapgaming/shoes/moto_boots/moto_boots_r.mdl", "ValveBiped.Bip01_R_Foot", Vector(4.2, -4.5, 4), Angle(-4, -30, 90))

Offset("models/asapgaming/shoes/octovalley/armor_boots/armor_boots_r.mdl", "ValveBiped.Bip01_R_Foot", Vector(4.2, -4.5, 4), Angle(-4, -30, 90))

Offset("models/asapgaming/shoes/octovalley/hero_runners/hero_runners_r.mdl", "ValveBiped.Bip01_R_Foot", Vector(4.2, -4.5, 4), Angle(-4, -30, 90))

Offset("models/asapgaming/shoes/punks/punks_r.mdl", "ValveBiped.Bip01_R_Foot", Vector(4.2, -4.5, 4), Angle(-4, -30, 90))

Offset("models/asapgaming/shoes/rain_boots/rain_boots_r.mdl", "ValveBiped.Bip01_R_Foot", Vector(4.2, -4.5, 4), Angle(-4, -30, 90))

Offset("models/asapgaming/shoes/rain_boots/small_rain_boots_r.mdl", "ValveBiped.Bip01_R_Foot", Vector(4.2, -4.5, 4), Angle(-4, -30, 90))

Offset("models/asapgaming/shoes/slip_ons/slip_ons_r.mdl", "ValveBiped.Bip01_R_Foot", Vector(4.2, -4.5, 4), Angle(-4, -30, 90))

Offset("models/asapgaming/shoes/unique/power_boots/power_boots_r.mdl", "ValveBiped.Bip01_R_Foot", Vector(4.2, -4.5, 4), Angle(-4, -30, 90))

Offset("models/asapgaming/shoes/unique/school_shoes/school_shoes_male_r.mdl", "ValveBiped.Bip01_R_Foot", Vector(4.2, -4.5, 4), Angle(-4, -30, 90))

Offset("models/asapgaming/shoes/work_boots/work_boots_r.mdl", "ValveBiped.Bip01_R_Foot", Vector(4.2, -4.5, 4), Angle(-4, -30, 90))

Offset("models/asapgaming/shoes/unique/squid_girl_shoes/squid_girl_shoes_r.mdl", "ValveBiped.Bip01_R_Foot", Vector(4.2, -4.5, 4), Angle(-4, -30, 90))

--Offset("models/nova/w_headcrab.mdl", B_HEAD, Vector(2, 0, 0), Angle(90, 0, -90))
Offset("models/nova/w_headcrab.mdl", B_HEAD, Vector(3, 0.5, 0), Angle(90, 0, -90))

Offset("models/maxofs2d/balloon_gman.mdl", B_HEAD, Vector(-7, 0, 0), Angle(0, -90, -90))

Offset("models/maxofs2d/balloon_mossman.mdl", B_HEAD, Vector(-6, 0, 0), Angle(0, -90, -90))

Offset("models/captainbigbutt/skeyler/accessories/duck_tube.mdl", "ValveBiped.Bip01_Pelvis", Vector(0, 1, 0), Angle(90, 0, -90))

Offset("models/captainbigbutt/skeyler/accessories/glasses02.mdl", B_HEAD, Vector(2.5, 2.8, 0.05), Angle(180, 110, 90))

Offset("models/captainbigbutt/skeyler/accessories/glasses01.mdl", B_HEAD, Vector(3, 2.8, 0.05), Angle(180, 110, 90))

Offset("models/captainbigbutt/skeyler/accessories/monocle.mdl", B_HEAD, Vector(2.6, 3.7, -0.2), Angle(0, -60, 0))

--Offset("models/gmod_tower/klienerglasses.mdl", B_HEAD, Vector(3, 2.6, 0), Angle(180, 110, 90))
Offset("models/gmod_tower/klienerglasses.mdl", B_HEAD, Vector(2.9, 3, 0), Angle(180, 110, 90))

Offset("models/gmod_tower/midnahat.mdl", B_HEAD, Vector(2.65, 0, 0), Angle(0, -90, -90))

Offset("models/gmod_tower/metaknight_mask.mdl", B_HEAD, Vector(0, 6, 0), Angle(0, -75, -90))

Offset("models/gmod_tower/snowboardgoggles.mdl", B_HEAD, Vector(2.1, 0.5, 0), Angle(180, 110, 90))

--Offset("models/gmod_tower/king_boos_crown.mdl", B_HEAD, Vector(7, 0, 0), Angle(0, -85, -90))
Offset("models/gmod_tower/king_boos_crown.mdl", B_HEAD, Vector(8, 1, 0), Angle(0, -85, -90))

--Offset("models/workshop/player/wmong/soldier/soldier_garrison/soldier_garrison.mdl", B_HEAD, Vector(-74.3, 0.6, 0), Angle(180, 90, 90))
Offset("models/workshop/player/wmong/soldier/soldier_garrison/soldier_garrison.mdl", B_HEAD, Vector(-74.3, 1.2, 0), Angle(180, 90, 90))

--Offset("models/workshop/player/caged/scout/spr18_punks_pomp/spr18_punks_pomp.mdl", B_HEAD, Vector(-71, 14.3, 0), Angle(180, 100, 90))
Offset("models/workshop/player/caged/scout/spr18_punks_pomp/spr18_punks_pomp.mdl", B_HEAD, Vector(-85.5, 17.8, 0), Angle(180, 100, 90))

--Offset("models/workshop/player/voodu/demo/hwn2016_spirit_of_the_bombing_past/hwn2016_spirit_of_the_bombing_past.mdl", B_HEAD, Vector(-72, 13.5, -1.5), Angle(180, 100, 90))
Offset("models/workshop/player/voodu/demo/hwn2016_spirit_of_the_bombing_past/hwn2016_spirit_of_the_bombing_past.mdl", B_HEAD, Vector(-75.8, 14.1, -1.5), Angle(180, 100, 90))

--Offset("models/workshop/player/items/sniper/lone_wolf/lone_wolf.mdl", B_HEAD, Vector(-59, 15, 0), Angle(180, 10, 90))
Offset("models/workshop/player/items/sniper/lone_wolf/lone_wolf.mdl", B_HEAD, Vector(-57, 15, 0), Angle(180, 10, 90))

Offset("models/workshop/player/items/engineer/joy_of_engineering/joy_of_engineering.mdl", B_HEAD, Vector(-6.5, -0.8, 0), Angle(0, 10, -90))

--Offset("models/workshop/player/bewlo/demo/dec2014_viking_helmet/dec2014_viking_helmet.mdl", B_HEAD, Vector(5, -0.3, 0), Angle(0, -80, -90))
Offset("models/workshop/player/bewlo/demo/dec2014_viking_helmet/dec2014_viking_helmet.mdl", B_HEAD, Vector(5, -0, 0), Angle(0, -80, -90))

Offset("models/workshop/player/enoth/soldier/hwn2018_vampire_vanquisher/hwn2018_vampire_vanquisher.mdl", B_HEAD, Vector(-71, 20.8, 0), Angle(180, 15, 90))

--Offset("models/workshop/player/items/spy/spy_civilian_mask/spy_civilian_mask.mdl", B_HEAD, Vector(-80.8, 17, 0), Angle(180, 100, 90))
Offset("models/workshop/player/items/spy/spy_civilian_mask/spy_civilian_mask.mdl", B_HEAD, Vector(-85.3, 18.3, 0), Angle(180, 100, 90))

--Offset("models/player/hypos/spy/derby_hat.mdl", B_HEAD, Vector(-73.8, 15.7, 0), Angle(180, 100, 90))
Offset("models/player/hypos/spy/derby_hat.mdl", B_HEAD, Vector(-73.8, 16.2, 0), Angle(180, 100, 90))

--Offset("models/player/eyers/spy/spy_eyeera_beard.mdl", B_HEAD, Vector(-73.8, 15.7, 0), Angle(180, 100, 90))
Offset("models/player/eyers/spy/spy_eyeera_beard.mdl", B_HEAD, Vector(-77.5, 16.7, 0), Angle(180, 100, 90))

Offset("models/workshop/player/items/all_class/riothelm/riothelm_demo.mdl", B_HEAD, Vector(-75, 0, 0), Angle(180, 0, 90))

--Offset("models/workshop/player/riswa/all_class/fall17_bananades/fall17_bananades_demo.mdl", B_HEAD, Vector(-74.5, 9, 0), Angle(180, 7, 90))
Offset("models/workshop/player/riswa/all_class/fall17_bananades/fall17_bananades_demo.mdl", B_HEAD, Vector(-80.5, 10, 0), Angle(180, 7, 90))

Offset("models/workshop/player/nbear/all_class/jul13_macho_mann_glasses/jul13_macho_mann_glasses_demo.mdl", B_HEAD, Vector(-74, 1, 0), Angle(0, 0, -90))

Offset("models/workshop/player/wizet/all_class/fall2013_the_cuban_coverup/fall2013_the_cuban_coverup_heavy.mdl", B_HEAD, Vector(-78.2, 17, 0), Angle(180, 100, 90))

--Offset("models/workshop/player/wizet/all_class/hwn2016_pestering_jester/hwn2016_pestering_jester_heavy.mdl", B_HEAD, Vector(-78, 16, 0), Angle(180, 100, 90))
Offset("models/workshop/player/wizet/all_class/hwn2016_pestering_jester/hwn2016_pestering_jester_heavy.mdl", B_HEAD, Vector(-84.3, 18, 0), Angle(180, 100, 90))

--Offset("models/workshop/player/sanvi/heavy/hw2013_horned_honcho/hw2013_horned_honcho.mdl", B_HEAD, Vector(-100, 20, 0), Angle(180, 100, 90))
Offset("models/workshop/player/sanvi/heavy/hw2013_horned_honcho/hw2013_horned_honcho.mdl", B_HEAD, Vector(-77, 17, 0), Angle(180, 100, 90))

Offset("models/workshop/player/knuko/scout/dec2014_marauders_mask/dec2014_marauders_mask.mdl", B_HEAD, Vector(-71, 15, 0), Angle(180, 100, 90))

Offset("models/workshop/player/kmars/demo/bak_hood_of_sorrows/bak_hood_of_sorrows.mdl", B_HEAD, Vector(-82, 15, 0), Angle(180, 100, 90))

--Offset("models/workshop/player/hdhut/all_class/dec16_readers_choice/dec16_readers_choice_engineer.mdl", B_HEAD, Vector(-67, 19.5, 0), Angle(180, 15, 90))
Offset("models/workshop/player/hdhut/all_class/dec16_readers_choice/dec16_readers_choice_engineer.mdl", B_HEAD, Vector(-70.5, 21.5, 0), Angle(180, 15, 90))

--Offset("models/workshop/player/firag/all_class/bak_teufort_knight/bak_teufort_knight_engineer.mdl", B_HEAD, Vector(-68.3, 12.9, 0), Angle(0, -80, -90))
Offset("models/workshop/player/firag/all_class/bak_teufort_knight/bak_teufort_knight_engineer.mdl", B_HEAD, Vector(-71.5, 14.2, 0), Angle(0, -80, -90))

Offset("models/player/dreys/demo/demo_afro.mdl", B_HEAD, Vector(-74, 14.2, 0), Angle(-90, -170, -90))

--Offset("models/workshop/player/bukot/engineer/sf14_tiny_texan/sf14_tiny_texan.mdl", B_HEAD, Vector(-67, 19.2, 0), Angle(0, -75, -90))
Offset("models/workshop/player/bukot/engineer/sf14_tiny_texan/sf14_tiny_texan.mdl", B_HEAD, Vector(-69, 19.6, 0), Angle(0, -75, -90))

--Offset("models/workshop/player/airbu/all_class/dec15_a_well_wrapped_hat/dec15_a_well_wrapped_hat_demo.mdl", B_HEAD, Vector(-68, 1.2, 0), Angle(0, -90, -90))
Offset("models/workshop/player/airbu/all_class/dec15_a_well_wrapped_hat/dec15_a_well_wrapped_hat_demo.mdl", B_HEAD, Vector(-75.5, 1.5, 0), Angle(0, -90, -90))

--Offset("models/workshop/player/capta/soldier/sf14_the_battle_bird/sf14_the_battle_bird.mdl", B_HEAD, Vector(3.9, 1, 0), Angle(0, -90, -90))
Offset("models/workshop/player/capta/soldier/sf14_the_battle_bird/sf14_the_battle_bird.mdl", B_HEAD, Vector(3.9, 1.5, 0), Angle(0, -90, -90))

Offset("models/workshop/player/hogas/soldier/jul13_the_caribbean_conqueror.mdl", B_HEAD, Vector(-73, 14, 0), Angle(0, 10, -90))

--Offset("models/player/duncy/heavy/heavy_bill.mdl", B_HEAD, Vector(3.33, 2.2, 0), Angle(180, 20, 90))
Offset("models/player/duncy/heavy/heavy_bill.mdl", B_HEAD, Vector(4.8, 2.2, 0.2), Angle(180, 20, 90))

Offset("models/workshop/player/cotra/spy/skullmask/skullmask.mdl", B_HEAD, Vector(2, 4, 0), Angle(0, 10, -90))

Offset("models/workshop/player/cotra/spy/sf14_spy_facepeeler/sf14_spy_facepeeler.mdl", B_HEAD, Vector(2, 4, 0), Angle(0, 10, -90))

--Offset("models/workshop/player/items/all_class/beat_blasters/beat_blasters_pyro.mdl", B_HEAD, Vector(-72, 4, 0), Angle(0, 90, 90))
Offset("models/workshop/player/items/all_class/beat_blasters/beat_blasters_pyro.mdl", B_HEAD, Vector(-66, 16.7, 0), Angle(0, 100, 90))

Offset("models/workshop/player/woodi/all_class/hw2013_leather_face/hw2013_leather_face_engineer.mdl", B_HEAD, Vector(-68, 13, 0), Angle(0, -80, -90))

Offset("models/workshop/player/fuvis/engineer/hwn2015_mechanical_engineer/hwn2015_mechanical_engineer.mdl", B_HEAD, Vector(-69, 27, 0), Angle(0, -70, -90))

Offset("models/workshop/player/coala/sniper/sf14_marsupial_man/sf14_marsupial_man.mdl", B_HEAD, Vector(-81, 27, 0), Angle(0, -75, -90))

Offset("models/player/spaceboys_visor/scout/fwk_scout_3d.mdl", B_HEAD, Vector(-71.5, 15, 0), Angle(0, -80, -90))

Offset("models/player/chcmg/scout/xms_scout_elf_hat.mdl", B_HEAD, Vector(-74, 30, 0), Angle(0, -70, -90))

--Offset("models/workshop/player/swums/sniper/fall2013_brimfull_of_bullets/fall2013_brimfull_of_bullets.mdl", B_HEAD, Vector(-76, 3.7, 0), Angle(0, -90, -90))
Offset("models/workshop/player/swums/sniper/fall2013_brimfull_of_bullets/fall2013_brimfull_of_bullets.mdl", B_HEAD, Vector(-80, 4.7, 0), Angle(0, -90, -90))

--Offset("models/player/hrtbl/demo/drinking_hat.mdl", B_HEAD, Vector(-71, 26, 0), Angle(180, 20, 90))

Offset("models/workshop/player/hoges/spy/fall2013_superthief.mdl", B_HEAD, Vector(-77, 32, 0), Angle(0, 200, -90))

--Offset("models/workshop/player/zciso/all_class/fwk_cowboyhat/fwk_cowboyhat_engineer.mdl", B_HEAD, Vector(-64, 25.3, 0), Angle(-180, 110, 90))

Offset("models/workshop/player/zciso/all_class/fwk_cowboyhat/fwk_cowboyhat_engineer.mdl", B_HEAD, Vector(-63, 25.3, 0), Angle(-180, 110, 90))

--Offset("models/workshop/player/popel/all_class/horace_demoman.mdl", B_HEAD, Vector(-74, 13.5, 0), Angle(0, -80, -90))
Offset("models/workshop/player/popel/all_class/horace_demoman.mdl", B_HEAD, Vector(-73, 13.7, 0), Angle(0, -80, -90))

Offset("models/workshop/player/hyhem/all_class/horace/horace_heavy.mdl", B_HEAD, Vector(-78, 17, 0), Angle(180, 10, 90))

Offset("models/workshop/player/waahs/engineer/hwn2015_western_beard/hwn2015_western_beard.mdl", B_HEAD, Vector(-68, 13.1, 0), Angle(0, -80, -90))

Offset("models/workshop/player/aeyer/all_class/hwn2016_spooktacles/hwn2016_spooktacles_demo.mdl", B_HEAD, Vector(-74.5, 15, 0), Angle(0, -80, -90))

Offset("models/player/vespa/spy/derby_hat.mdl", B_HEAD, Vector(0.5, 0, 0), Angle(-90, 10, 90))

--Offset("models/workshop/player/canop/all_class/spr17_legendary_lid/spr17_legendary_lid_scout.mdl", B_HEAD, Vector(-72, 14.5, 0), Angle(0, -80, -90))
Offset("models/workshop/player/canop/all_class/spr17_legendary_lid/spr17_legendary_lid_scout.mdl", B_HEAD, Vector(-71, 14.8, 0), Angle(0, -80, -90))

--Offset("models/workshop/player/bussy/all_class/eotl_furcap/eotl_furcap_demo.mdl", B_HEAD, Vector(-74, 13.5, 0), Angle(0, -80, -90))
Offset("models/workshop/player/bussy/all_class/eotl_furcap/eotl_furcap_demo.mdl", B_HEAD, Vector(-78, 14.3, 0.1), Angle(0, -80, -90))

--Offset("models/player/arows/spy/spy_spamara_beard.mdl", B_HEAD, Vector(-73.5, 15, 0), Angle(0, -80, -90))
Offset("models/player/arows/spy/spy_spamara_beard.mdl", B_HEAD, Vector(-76.8, 16.5, 0), Angle(0, -80, -90))

--Offset("models/workshop/player/spiff/scout/invasion_cadet_visor/invasion_cadet_visor.mdl", B_HEAD, Vector(-70, 20.9, 0), Angle(0, -75, -90))
Offset("models/workshop/player/spiff/scout/invasion_cadet_visor/invasion_cadet_visor.mdl", B_HEAD, Vector(-70, 22, 0), Angle(0, -75, -90))

Offset("models/workshop/player/potom/medic/dec2014_surgeons_shako/dec2014_surgeons_shako.mdl", B_HEAD, Vector(-55, 52, 0), Angle(0, 130, 90))

Offset("models/workshop/player/comie/heavy/jul13_katyusha.mdl", B_HEAD, Vector(-79, 2.1, 0), Angle(0, -90, -90))

--Offset("models/workshop_partner/player/browl/all_class/tomb_readers/tomb_readers_demo.mdl", B_HEAD, Vector(-69.1, 33.7, 0), Angle(0, -65, -90))
Offset("models/workshop_partner/player/browl/all_class/tomb_readers/tomb_readers_demo.mdl", B_HEAD, Vector(-73.9, 14.6, 0), Angle(0, -80, -90))

--Offset("models/workshop_partner/player/camoz/sniper/thief_sniper_hood/thief_sniper_hood.mdl", B_HEAD, Vector(-83, 19.6, 0), Angle(0, -80, -90))

Offset("models/workshop/player/fbagg/pyro/fall17_firemanns_essentials/fall17_firemanns_essentials.mdl", B_SPINE2, Vector(-58, -5, 0), Angle(180, 0, -90))

--Offset("models/player/resto/heavy/heavy_ushanka.mdl", B_HEAD, Vector(-1, -0.5, 0), Angle(0, -80, -90))
Offset("models/player/resto/heavy/heavy_ushanka.mdl", B_HEAD, Vector(0.5, -0.1, 0.1), Angle(0, -80, -90))

--Offset("models/workshop/player/hellr/all_class/dec2014_copilot_2014/dec2014_copilot_2014_demo.mdl", B_HEAD, Vector(-73, 21, 0), Angle(0, -75, -90))
Offset("models/workshop/player/hellr/all_class/dec2014_copilot_2014/dec2014_copilot_2014_demo.mdl", B_HEAD, Vector(-72, 21, 0), Angle(0, -75, -90))

Offset("models/workshop/player/hhorn/all_class/hw2013_all_skull_necklace/hw2013_all_skull_necklace_demo.mdl", B_HEAD, Vector(-68, -0, 0), Angle(0, -90, -90))

Offset("models/workshop/player/hhorn/all_class/hw2013_all_skull_necklace/hw2013_all_skull_necklace_engineer.mdl", B_HEAD, Vector(-61, 0, 0), Angle(0, -90, -90))

Offset("models/workshop/player/hhorn/all_class/hw2013_all_skull_necklace/hw2013_all_skull_necklace_heavy.mdl", B_HEAD, Vector(-72, 3, 0), Angle(0, -90, -90))

Offset("models/workshop/player/hhorn/all_class/hw2013_all_skull_necklace/hw2013_all_skull_necklace_medic.mdl", B_HEAD, Vector(-67, -1, 0), Angle(0, -90, -90))

Offset("models/workshop/player/hhorn/all_class/hw2013_all_skull_necklace/hw2013_all_skull_necklace_pyro.mdl", B_HEAD, Vector(-72, -4, 0), Angle(0, -90, -90))

Offset("models/workshop/player/hhorn/all_class/hw2013_all_skull_necklace/hw2013_all_skull_necklace_scout.mdl", B_HEAD, Vector(-64, 1, 0), Angle(0, -90, -90))

Offset("models/workshop/player/hhorn/all_class/hw2013_all_skull_necklace/hw2013_all_skull_necklace_sniper.mdl", B_HEAD, Vector(-72, 2, 0), Angle(0, -90, -90))

Offset("models/workshop/player/hhorn/all_class/hw2013_all_skull_necklace/hw2013_all_skull_necklace_soldier.mdl", B_HEAD, Vector(-75, 0, 0), Angle(0, -90, -90))

Offset("models/workshop/player/hhorn/all_class/hw2013_all_skull_necklace/hw2013_all_skull_necklace_spy.mdl", B_HEAD, Vector(-74.5, 1, 0), Angle(0, -90, -90))

Offset("models/workshop/player/mcgin/demo/robo_demo_chest/robo_demo_chest.mdl", B_SPINE2, Vector(-48, 4, 0), Angle(180, 10, 90))

Offset("models/workshop/player/warm5/all_class/dec16_woolen_warmer/dec16_woolen_warmer_demo.mdl", B_HEAD, Vector(-73, 13.5, 0), Angle(0, -170, -90))

Offset("models/workshop/player/scais/spy/sf14_spy_facepeeler.mdl", "ValveBiped.Bip01_Neck1", Vector(-63, 50, 0), Angle(0, 35, -90))

Offset("models/stahilman/joskiy_solar_system/joskiy_solar_system.mdl", "ValveBiped.Bip01_Neck1", Vector(2.41, 0, 0), Angle(90, 0, 0))

--Offset("models/workshop/player/funty/pyro/invasion_a_head_full_of_hot_air/invasion_a_head_full_of_hot_air.mdl", B_HEAD, Vector(-72, -4, 0), Angle(0, -90, -90))
Offset("models/workshop/player/funty/pyro/invasion_a_head_full_of_hot_air/invasion_a_head_full_of_hot_air.mdl", B_HEAD, Vector(-72, -3.4, 0), Angle(0, -90, -90))

Offset("models/workshop/player/debre/all_class/bak_teufort_knight/bak_teufort_knight_heavy.mdl", B_HEAD, Vector(0, 3, 0), Angle(0, -90, -90))

Offset("models/workshop/player/kyora/all_class/spr17_legendary_lid/spr17_legendary_lid_demo.mdl", B_HEAD, Vector(-71, 26.7, 0), Angle(0, -70, -90))

--Offset("models/player/minat/demo/demo_cap.mdl", B_HEAD, Vector(-75, 0, 0), Angle(0, 180, -90))
Offset("models/player/minat/demo/demo_cap.mdl", B_HEAD, Vector(-73.8, -0.3, -0), Angle(0, 180, -90))

Offset("models/workshop/player/powat/scout/jul13_skater_boy/jul13_skater_boy.mdl", B_SPINE2, Vector(-2, -15, 68), Angle(90, -90, 5))

Offset("models/workshop/player/swatc/all_class/hwn2016_pestering_jester/hwn2016_pestering_jester_heavy.mdl", B_HEAD, Vector(-87, 18.6, 0), Angle(0, -80, -90))

Offset("models/workshop/player/tropi/all_class/fall17_scholar/fall17_scholar_demo.mdl", B_HEAD, Vector(-73, -13.8, 0), Angle(0, -100, -90))

Offset("models/workshop/player/witan/all_class/dec16_woolen_warmer/dec16_woolen_warmer_demo.mdl", B_HEAD, Vector(-75, 0, 0), Angle(0, -90, -90))

Offset("models/tomato/splatoon/gear/headgear/helmet/mtb_helmet.mdl", B_HEAD, Vector(-0.5, 2, 0), Angle(0, -90, -90))

Offset("models/tomato/splatoon/gear/headgear/mecha_head-htr.mdl", B_HEAD, Vector(-0.5, 2, 0), Angle(0, -75, -90))

--Offset("models/tomato/splatoon/gear/headgear/amiibo/enchanted_hat.mdl", B_HEAD, Vector(-1, 1.5, 0), Angle(0, -90, -90))
Offset("models/tomato/splatoon/gear/headgear/amiibo/enchanted_hat.mdl", B_HEAD, Vector(1, 2, 0), Angle(0, -90, -90))

Offset("models/tomato/splatoon/gear/headgear/amiibo/fresh_fish_head.mdl", B_HEAD, Vector(-0.9, 2, 0), Angle(0, -70, -90))

--Offset("models/tomato/splatoon/gear/headgear/amiibo/pearlescent_crown.mdl", B_HEAD, Vector(-0.2, 2, 0), Angle(0, -80, -100))
Offset("models/tomato/splatoon/gear/headgear/amiibo/pearlescent_crown.mdl", B_HEAD, Vector(2.5, 2.5, 0.7), Angle(0, -80, -105))

--Offset("models/tomato/splatoon/gear/headgear/amiibo/power_mask.mdl", B_HEAD, Vector(-2.2, 2.5, 0), Angle(0, -80, -90))
Offset("models/tomato/splatoon/gear/headgear/amiibo/power_mask.mdl", B_HEAD, Vector(-0, 2.5, 0), Angle(0, -80, -90))

--Offset("models/tomato/splatoon/gear/headgear/amiibo/power_mask_mki.mdl", B_HEAD, Vector(-1, 2, 0), Angle(0, -90, -90))
Offset("models/tomato/splatoon/gear/headgear/amiibo/power_mask_mki.mdl", B_HEAD, Vector(0, 2.2, 0), Angle(0, -90, -90))

Offset("models/tomato/splatoon/gear/headgear/amiibo/samurai_helmet.mdl", B_HEAD, Vector(-2.4, 2.2, 0), Angle(0, -80, -90))

Offset("models/tomato/splatoon/gear/headgear/amiibo/squinja_mask.mdl", B_HEAD, Vector(0, 2.6, 0), Angle(0, -70, -90))

--Offset("models/tomato/splatoon/gear/headgear/amiibo/steel_helm.mdl", B_HEAD, Vector(-0.9, 3, 0), Angle(0, -75, -90))
Offset("models/tomato/splatoon/gear/headgear/amiibo/steel_helm.mdl", B_HEAD, Vector(-0.2, 3.5, 0), Angle(0, -75, -90))

Offset("models/tomato/splatoon/gear/headgear/cap/baseball_cap.mdl", B_HEAD, Vector(0, 1.4, 0), Angle(0, -90, -90))

Offset("models/tomato/splatoon/gear/headgear/cap/blowfish_newsie.mdl", B_HEAD, Vector(1.7, 1.2, 0), Angle(0, -80, -90))

Offset("models/tomato/splatoon/gear/headgear/cap/pilot_hat.mdl", B_HEAD, Vector(0, 2.2, 0), Angle(0, -80, -90))

--Offset("models/tomato/splatoon/gear/headgear/festival/anglerfish_mask.mdl", B_HEAD, Vector(-0.5, 2, 0), Angle(0, -80, -90))

--Offset("models/tomato/splatoon/gear/headgear/helmet/moist_ghillie_helmet.mdl", B_HEAD, Vector(-1.6, 3.2, 0), Angle(0, -75, -90))

Offset("models/tomato/splatoon/gear/headgear/festival/eye_of_justice.mdl", B_HEAD, Vector(-2, 2, 0), Angle(0, -90, -90))

--Offset("models/tomato/splatoon/gear/headgear/festival/fierce_fishskull.mdl", B_HEAD, Vector(-2, 0.3, -0.5), Angle(-30, -90, -90))
Offset("models/tomato/splatoon/gear/headgear/festival/fierce_fishskull.mdl", B_HEAD, Vector(-2, 1, -0.5), Angle(-30, -90, -90))

--Offset("models/tomato/splatoon/gear/headgear/salmon_run/welding_mask.mdl", B_HEAD, Vector(0, 1.45, 0), Angle(0, -90, -90))
Offset("models/tomato/splatoon/gear/headgear/salmon_run/welding_mask.mdl", B_HEAD, Vector(0, 1.7, 0), Angle(0, -90, -90))

--Offset("models/tomato/splatoon/gear/headgear/festival/new_years_glasses_dx.mdl", B_HEAD, Vector(0.35, 2.45, 0), Angle(0, -80, -90))
Offset("models/tomato/splatoon/gear/headgear/festival/new_years_glasses_dx.mdl", B_HEAD, Vector(0.35, 2.9, 0), Angle(0, -80, -90))

--Offset("models/tomato/splatoon/gear/headgear/helmet/stealth_goggles.mdl", B_HEAD, Vector(-0.5, 2.8, 0), Angle(0, -80, -90))

Offset("models/tomato/splatoon/gear/headgear/festival/lil_devil_horns_female.mdl", B_HEAD, Vector(2.52, 2.5, 0), Angle(0, -60, -90))

--Offset("models/tomato/splatoon/gear/headgear/salmon_run/beekeeper_hat.mdl", B_HEAD, Vector(0.1, 1, 0), Angle(0, -90, -90))

Offset("models/tomato/splatoon/gear/headgear/hero_mode/hero_headphones.mdl", "ValveBiped.Bip01_Neck1", Vector(-1, 3, 0), Angle(0, -90, -90))

--Offset("models/tomato/splatoon/gear/headgear/festival/festive_party_cone.mdl", B_HEAD, Vector(-2, 2.5, 0), Angle(0, -90, -90))

--Offset("models/tomato/splatoon/gear/headgear/mask/painter_mask.mdl", B_HEAD, Vector(0, 1.8, 0), Angle(0, -80, -90))
Offset("models/tomato/splatoon/gear/headgear/mask/painter_mask.mdl", B_HEAD, Vector(-0.5, 2.8, 0), Angle(0, -80, -90))

--Offset("models/tomato/splatoon/gear/headgear/knit/special_forces_beret.mdl", B_HEAD, Vector(0, 2.8, 0), Angle(0, -70, -90))
Offset("models/tomato/splatoon/gear/headgear/knit/special_forces_beret.mdl", B_HEAD, Vector(2.4, 2.8, 0), Angle(0, -70, -90))

Offset("models/tomato/splatoon/gear/headgear/mask/bandana.mdl", B_HEAD, Vector(-0.5, 3.8, 0), Angle(0, -70, -90))

--Offset("models/tomato/splatoon/gear/headgear/mask/gas_mask.mdl", B_HEAD, Vector(-0.2, 1, 0), Angle(0, -90, -90))

--Offset("models/tomato/splatoon/gear/headgear/eyewear/snorkel_splash_goggles.mdl", B_HEAD, Vector(-0.5, 3.2, 0), Angle(0, -65, -90))

--Offset("models/tomato/splatoon/gear/headgear/hat/patched_hat.mdl", B_HEAD, Vector(1, 0.7, 0), Angle(0, -90, -90))
Offset("models/tomato/splatoon/gear/headgear/hat/patched_hat.mdl", B_HEAD, Vector(1, 1, 0), Angle(0, -90, -90))

Offset("models/tomato/splatoon/gear/headgear/helmet/hockey_helmet.mdl", B_HEAD, Vector(-1.5, 3.4, 0), Angle(0, -70, -90))

--Offset("models/tomato/splatoon/gear/headgear/helmet/sports_helmet.mdl", B_HEAD, Vector(0.3, 1.5, 0), Angle(0, -90, -90))
Offset("models/tomato/splatoon/gear/headgear/helmet/sports_helmet.mdl", B_HEAD, Vector(1.5, 1.2, 0), Angle(0, -90, -90))

--Offset("models/tomato/splatoon/gear/headgear/festival/jetflame_crest.mdl", B_HEAD, Vector(0.8, 2.5, 0), Angle(0, -70, -90))
Offset("models/tomato/splatoon/gear/headgear/festival/jetflame_crest.mdl", B_HEAD, Vector(1.1, 3.1, 0), Angle(0, -70, -90))

--Offset("models/tomato/splatoon/gear/headgear/festival/hivemind_antenna.mdl", B_HEAD, Vector(0.35, 2.25, 0), Angle(0, -80, -90))
Offset("models/tomato/splatoon/gear/headgear/festival/hivemind_antenna.mdl", B_HEAD, Vector(0.8, 2.3, 0), Angle(0, -90, -90))

--Offset("models/tomato/splatoon/gear/headgear/eyewear/octoglasses.mdl", B_HEAD, Vector(-0.4, 0, 0), Angle(0, -120, -90))
Offset("models/tomato/splatoon/gear/headgear/eyewear/octoglasses.mdl", B_HEAD, Vector(0.6, -0.5, 0), Angle(0, -130, -90))

Offset("models/tomato/splatoon/gear/headgear/festival/pumpkin_mask.mdl", B_HEAD, Vector(-0.8, 1.8, 0), Angle(0, -80, -90))

--Offset("models/tomato/splatoon/gear/headgear/helmet/tackle_helmet.mdl", B_HEAD, Vector(-1.5, 2.6, 0), Angle(0, -80, -90))
Offset("models/tomato/splatoon/gear/headgear/helmet/tackle_helmet.mdl", B_HEAD, Vector(0, 3.5, 0), Angle(0, -80, -90))

Offset("models/tomato/splatoon/gear/headgear/knit/bobble_hat.mdl", B_HEAD, Vector(1, 1, 0), Angle(0, -90, -90))

--Offset("models/tomato/splatoon/gear/headgear/eyewear/pilot_goggles.mdl", B_HEAD, Vector(0.2, 0.6, 0), Angle(0, -120, -90))

--Offset("models/tomato/splatoon/gear/headgear/eyewear/retro_specs.mdl", B_HEAD, Vector(0.3, 2.33, 0), Angle(0, -80, -90))

Offset("models/tomato/splatoon/gear/headgear/eyewear/sv925_circle_shades.mdl", B_HEAD, Vector(0.3, 3, 0), Angle(0, -80, -90))

--Offset("models/tomato/splatoon/gear/headgear/eyewear/swim_goggles.mdl", B_HEAD, Vector(0.3, 3, 0), Angle(0, -80, -90))

--Offset("models/tomato/splatoon/gear/headgear/eyewear/tinted_shades.mdl", B_HEAD, Vector(0.3, 2.33, 0), Angle(0, -80, -90))
Offset("models/tomato/splatoon/gear/headgear/eyewear/tinted_shades.mdl", B_HEAD, Vector(0.3, 3, 0), Angle(0, -80, -90))

--Offset("models/tomato/splatoon/gear/headgear/eyewear/double_egg_shades.mdl", B_HEAD, Vector(0.3, 2.33, 0), Angle(0, -80, -90))
Offset("models/tomato/splatoon/gear/headgear/eyewear/double_egg_shades.mdl", B_HEAD, Vector(0.3, 2, 0), Angle(0, -90, -90))

--Offset("models/tomato/splatoon/gear/headgear/eyewear/full_moon_glasses.mdl", B_HEAD, Vector(0.45, 2.5, 0), Angle(0, -80, -90))

--Offset("models/tomato/splatoon/gear/headgear/eyewear/half_rim_glasses.mdl", B_HEAD, Vector(0.3, 2.33, 0), Angle(0, -80, -90))
Offset("models/tomato/splatoon/gear/headgear/eyewear/half_rim_glasses.mdl", B_HEAD, Vector(0.6, 2, 0), Angle(0, -90, -90))

--Offset("models/tomato/splatoon/gear/headgear/eyewear/18k_aviators.mdl", B_HEAD, Vector(0.3, 2.33, 0), Angle(0, -80, -90))
Offset("models/tomato/splatoon/gear/headgear/eyewear/18k_aviators.mdl", B_HEAD, Vector(0.6, 2, 0), Angle(0, -90, -90))

Offset("models/tomato/splatoon/gear/headgear/hero_mode/octoling_shades.mdl", B_HEAD, Vector(0.3, 2.33, 0), Angle(0, -80, -90))

--Offset("models/tomato/splatoon/gear/headgear/hat/hothouse_hat.mdl", B_HEAD, Vector(1, 1.2, 0), Angle(0, -90, -90))
Offset("models/tomato/splatoon/gear/headgear/hat/hothouse_hat.mdl", B_HEAD, Vector(1.8, 1.8, 0), Angle(0, -87, -90))

--Offset("models/tomato/splatoon/gear/headgear/hat/jungle_hat.mdl", B_HEAD, Vector(0.5, 2, 0), Angle(0, -75, -90))
Offset("models/tomato/splatoon/gear/headgear/hat/jungle_hat.mdl", B_HEAD, Vector(1, 3, 0), Angle(0, -75, -90))

--Offset("models/tomato/splatoon/gear/headgear/hat/mountie_hat.mdl", B_HEAD, Vector(0.4, 2.4, 0), Angle(0, -75, -90))
Offset("models/tomato/splatoon/gear/headgear/hat/mountie_hat.mdl", B_HEAD, Vector(0.85, 2.6, 0), Angle(0, -75, -90))

Offset("models/tomato/splatoon/gear/headgear/hat/camping_hat.mdl", B_HEAD, Vector(1.8, 2, 0), Angle(0, -75, -90))

--Offset("models/tomato/splatoon/gear/headgear/hat/bucket_hat.mdl", B_HEAD, Vector(0.8, 1.2, 0), Angle(0, -80, -90))
Offset("models/tomato/splatoon/gear/headgear/hat/bucket_hat.mdl", B_HEAD, Vector(2, 1, 0), Angle(0, -80, -90))

--Offset("models/tomato/splatoon/gear/headgear/hat/bell_hat.mdl", B_HEAD, Vector(1, 1.8, 0), Angle(0, -80, -90))
Offset("models/tomato/splatoon/gear/headgear/hat/bell_hat.mdl", B_HEAD, Vector(2, 1.7, 0), Angle(0, -80, -90))

--Offset("models/tomato/splatoon/gear/headgear/hat/safari_hat.mdl", B_HEAD, Vector(1, 2, 0), Angle(0, -80, -90))
Offset("models/tomato/splatoon/gear/headgear/hat/safari_hat.mdl", B_HEAD, Vector(0.5, 2.5, 0), Angle(0, -80, -90))

--Offset("models/tomato/splatoon/gear/headgear/hat/splash_mob_fedora.mdl", B_HEAD, Vector(1, 1.5, 0), Angle(0, -80, -90))
Offset("models/tomato/splatoon/gear/headgear/hat/splash_mob_fedora.mdl", B_HEAD, Vector(2, 1.5, 0), Angle(0, -80, -90))

--Offset("models/tomato/splatoon/gear/headgear/hat/straw_boater.mdl", B_HEAD, Vector(1, 1.5, 0), Angle(0, -80, -90))
Offset("models/tomato/splatoon/gear/headgear/hat/straw_boater.mdl", B_HEAD, Vector(2, 1.7, 0), Angle(0, -80, -90))

--Offset("models/tomato/splatoon/gear/headgear/hat/treasure_hunter.mdl", B_HEAD, Vector(0, 2, 0), Angle(0, -80, -90))
Offset("models/tomato/splatoon/gear/headgear/hat/treasure_hunter.mdl", B_HEAD, Vector(1, 2.4, 0), Angle(0, -80, -90))

--Offset("models/tomato/splatoon/gear/headgear/hat/tulip_parasol.mdl", B_HEAD, Vector(0.9, 1.8, 0), Angle(0, -80, -90))
Offset("models/tomato/splatoon/gear/headgear/hat/tulip_parasol.mdl", B_HEAD, Vector(1.8, 1.8, 0), Angle(0, -87, -90))

--Offset("models/tomato/splatoon/gear/headgear/salmon_run/workers_head_towel.mdl", B_HEAD, Vector(0.5, 1.95, 0), Angle(0, -80, -90))
Offset("models/tomato/splatoon/gear/headgear/salmon_run/workers_head_towel.mdl", B_HEAD, Vector(1.5, 2.3, 0), Angle(0, -80, -90))

--Offset("models/tomato/splatoon/gear/npcs/jellyfish/drawing_hat.mdl", B_HEAD, Vector(1.5, 2, 0.4), Angle(0, -80, -90))
Offset("models/tomato/splatoon/gear/npcs/jellyfish/drawing_hat.mdl", B_HEAD, Vector(2.2, 2, 0.4), Angle(0, -80, -90))

--Offset("models/tomato/splatoon/gear/headgear/mask/facemask.mdl", B_HEAD, Vector(-1.7, 3.9, 0), Angle(0, -60, -90))

--Offset("models/tomato/splatoon/gear/npcs/jellyfish/work_helmet.mdl", B_HEAD, Vector(0.65, 1.8, 0), Angle(0, -80, -90))
Offset("models/tomato/splatoon/gear/npcs/jellyfish/work_helmet.mdl", B_HEAD, Vector(2, 1.9, 0), Angle(0, -80, -90))

--Offset("models/mcmodelpack/entities/anvil.mdl", B_HEAD, Vector(4.1, 0.5, 0), Angle(0, 100, 90))
Offset("models/mcmodelpack/entities/anvil.mdl", B_HEAD, Vector(6.7, 0.5, 0), Angle(0, 100, 90))

Offset("models/tomato/splatoon/gear/npcs/squid_sisters/callie_earrings.mdl", B_HEAD, Vector(0, 1, 0), Angle(0, -70, -90))

Offset("models/tomato/splatoon/gear/headgear/amiibo/octo_clip_ons.mdl", B_HEAD, Vector(0, 1.5, 0), Angle(0, -70, -90))

--Offset("models/gmod_tower/legohead.mdl", B_HEAD, Vector(5, 2.1, 0), Angle(0, -90, -90))
Offset("models/gmod_tower/legohead.mdl", B_HEAD, Vector(3.5, 1, 0), Angle(0, -90, -90))

--Offset("models/food/burger.mdl", B_HEAD, Vector(-31.6, 8, 0), Angle(0, -80, -90))
Offset("models/food/burger.mdl", B_HEAD, Vector(-32, 7, 0), Angle(0, -80, -90))

Offset("models/props_junk/TrafficCone001a.mdl", B_HEAD, Vector(15, -2.5, 0), Angle(0, -75, -90))

Offset("models/noesis/donut.mdl", "ValveBiped.Bip01_Pelvis", Vector(0, -1, 0), Angle(0, 0, -90))

Offset("models/dynamite/dynamite.mdl", B_HEAD, Vector(-5, 2, 0), Angle(-90, 10, -0))

--Offset("models/props_junk/watermelon01.mdl", B_HEAD, Vector(3, 0, 0), Angle(0, 0, -90))
Offset("models/props_junk/watermelon01.mdl", B_HEAD, Vector(3, 0.9, 0), Angle(0, 0, -90))

Offset("models/pissedmeoff.mdl", B_HEAD, Vector(1, 7, -0.7), Angle(-10, -90, 0))

Offset("models/stahilman/televisioner/televisioner.mdl", "ValveBiped.Bip01_Head1", Vector(-1.73, 2.71, 0), Angle(0, -90, -90)) 

Offset("models/stahilman/black_angel_wings/black_angel_wings.mdl", "ValveBiped.Bip01_Spine2", Vector(-11.5, 6, 0), Angle(-90, 0.746, 0))
--ng
Offset("models/stahilman/noviy_god/ng_shapka.mdl", "ValveBiped.Bip01_Head1", Vector(7.79, -1.08, 0.217), Angle(90, 185, 14.5))
Offset("models/stahilman/noviy_god/girlyanda.mdl", "ValveBiped.Bip01_Neck1", Vector(0, 4.53, 0), Angle(-90, 25, 0))
Offset("models/stahilman/noviy_god/snegovik.mdl", "ValveBiped.Bip01_Spine2", Vector(-9.04, 6.14, 2.64), Angle(0, -90, -109))

---

Offset("models/stahilman/set1/laurel/set1_laurel.mdl", "ValveBiped.Bip01_Head1", Vector(9.22, -1.41, 0), Angle(-90, 10, 0))

Offset("models/stahilman/set1/wings/set1_wings.mdl", "ValveBiped.Bip01_Spine2", Vector(-16, 9.36, 0), Angle(-90, 6.11, 0))

Offset("models/stahilman/stadmin/malacopter.mdl", "ValveBiped.Bip01_Spine2", Vector(16.6, 2.78, 13.3), Angle(0, 90, 90))

if (_FIRST_OFFSETS) then
	for _, v in ipairs (player.GetAll()) do
		if (v.SH_Accessories) then
			for id, cs in pairs (v.SH_Accessories) do
				if (istable(cs)) then
					local offset = SH_ACC:GetOffset(cs[1].m_sModel, v)
					cs[1].m_Offset = offset
					offset = SH_ACC:GetOffset(cs[2].m_sModel, v)
					cs[2].m_Offset = offset
				else
					local offset = SH_ACC:GetOffset(cs.m_sModel, v)
					cs.m_Offset = offset
				end
			end
		end
	end
else
	_FIRST_OFFSETS = true
end
