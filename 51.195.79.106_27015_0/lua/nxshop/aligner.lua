-- oink.industries
-- lua source: lua/nxshop/aligner.lua
local css_guys = {
	["models/player/arctic.mdl"] = true,
	["models/player/guerilla.mdl"] = true,
	["models/player/leet.mdl"] = true,
	["models/player/phoenix.mdl"] = true
}

local pretty_bones_for_css_models = {
	["ValveBiped.Bip01_L_Clavicle"] = {
		scale = 1.3
	},
	["ValveBiped.Bip01_R_Clavicle"] = {
		scale = 1.3
	},
	["ValveBiped.Bip01_L_UpperArm"] = {
		scale = 1.3
	},
	["ValveBiped.Bip01_R_UpperArm"] = {
		scale = 1.3
	},
	["ValveBiped.Bip01_Spine4"] = {
		scale = 1.4,
	},
	["scarf_1"] = {
		scale = 1.4,
		pos = Vector(-2,2,1)
	},
	["scarf_2"] = {
		scale = 1.4,
		pos = Vector(-2,2,-1)
	},
	["scarf_1t"] = {
		scale = 1.4,
		pos = Vector(-2,2,1)
	},
	["scarf_2t"] = {
		scale = 1.4,
		pos = Vector(-2,2,-1)
	},
}

local pretty_bones_for_wear = {
	["ValveBiped.Bip01_L_Clavicle"] = {
		scale = 1.1
	},
	["ValveBiped.Bip01_R_Clavicle"] = {
		scale = 1.1
	},
	["ValveBiped.Bip01_L_UpperArm"] = {
		scale = 1.1
	},
	["ValveBiped.Bip01_R_UpperArm"] = {
		scale = 1.1
	},
	["ValveBiped.Bip01_Spine4"] = {
		scale = Vector(1,1.1,1.4),
	},
	["scarf_1"] = {
		scale = 1.1,
		pos = Vector(-1,2,0)
	},
	["scarf_2"] = {
		scale = 1.1,
		pos = Vector(-1,2,0)
	},
	["scarf_1t"] = {
		scale = 1.1,
		pos = Vector(-1,2,0)
	},
	["scarf_2t"] = {
		scale = 1.1,
		pos = Vector(-1,2,0)
	},
}

local pretty_bones_for_women_neck_boobies = {
	["ValveBiped.Bip01_L_Clavicle"] = {
		scale = 0.5
	},
	["ValveBiped.Bip01_R_Clavicle"] = {
		scale = 0.5
	},
	["ValveBiped.Bip01_L_UpperArm"] = {
		scale = 0.5
	},
	["ValveBiped.Bip01_R_UpperArm"] = {
		scale = 0.5
	},
	["ValveBiped.Bip01_Spine4"] = {
		scale = Vector(0.8,0.8,0.8),
	},
	["scarf_1"] = {
		scale = 0.7,
		pos = Vector(0,0,-1),
		ang = Angle(0,0,5)
	},
	["scarf_2"] = {
		scale = 0.7,
		pos = Vector(0,0,1),
		ang = Angle(0,0,5)
	},
	["scarf_1t"] = {
		scale = 0.7,
		pos = Vector(0,0,-1),
		ang = Angle(0,0,5)
	},
	["scarf_2t"] = {
		scale = 0.7,
		pos = Vector(0,0,1),
		ang = Angle(0,0,5)
	},
	["cloak1"] = {
		scale = Vector(1,1,1),
		pos = Vector(0,-4,0)
	},
	["cloak2"] = {
		scale = Vector(1,1,1),
		pos = Vector(0,0,0)
	},
	["cloak3"] = {
		scale = Vector(1,1,1),
		pos = Vector(0,0,0)
	},
	["cloak4"] = {
		scale = Vector(1,1,1),
		pos = Vector(0,0,0)
	}
}
local pretty_bones_for_women_neck = {
	["ValveBiped.Bip01_L_Clavicle"] = {
		scale = 0.5
	},
	["ValveBiped.Bip01_R_Clavicle"] = {
		scale = 0.5
	},
	["ValveBiped.Bip01_L_UpperArm"] = {
		scale = 0.5
	},
	["ValveBiped.Bip01_R_UpperArm"] = {
		scale = 0.5
	},
	["ValveBiped.Bip01_Spine4"] = {
		scale = Vector(0.8,0.8,0.8),
	},
	["scarf_1"] = {
		scale = 0.7,
		pos = Vector(0,-2,-1)
	},
	["scarf_2"] = {
		scale = 0.7,
		pos = Vector(0,-2,1)
	},
	["scarf_1t"] = {
		scale = 0.7,
		pos = Vector(0,-2,-1)
	},
	["scarf_2t"] = {
		scale = 0.7,
		pos = Vector(0,-2,1)
	},
	["cloak1"] = {
		scale = Vector(1,1,1),
		pos = Vector(0,-4,0)
	},
	["cloak2"] = {
		scale = Vector(1,1,1),
		pos = Vector(0,0,0)
	},
	["cloak3"] = {
		scale = Vector(1,1,1),
		pos = Vector(0,0,0)
	},
	["cloak4"] = {
		scale = Vector(1,1,1),
		pos = Vector(0,0,0)
	}
}

--[[
 Coords: X - forward
         Y - Left
         Z - Up

 Fixup template:
	["models/player/group01/male_01.mdl"] = {
		eyes = {
			pos = Vector(0,0,0),
			ang = Angle(0,0,0),
			scale = Vector(1,1,1)
		}
	},
]]
local fixup = {
	-- Hatsune Miku
	["models/player/miku.mdl"] = {
		eyes = {
			pos = Vector(-4, 0, -2),
			ang = Angle(),
			scale = Vector(1.5, 1.5, 1.5)
		},
		["models/grinchfox/head_wear/gangwrap.mdl"] = {
			pos = Vector(1,0,2),
			ang =  Angle(20,0,1),
			scale = Vector(0.7, 1, 1),
		},
		["models/grinchfox/head_wear/baseballhat.mdl"] = {
			pos = Vector(1.5, 0, 3),
			ang =  Angle(0, 0, 0),
			scale = Vector(1.1, 1.1, 1.1)
		},
		["models/grinchfox/head_wear/caphat.mdl"] = {
			pos = Vector(1.5, 0, 3),
			ang =  Angle(0, 0, 0),
			scale = Vector(1.1, 1.1, 1.1)
		},
		["models/grinchfox/head_wear/christmas_hat.mdl"] = {
			pos = Vector(0, 0, 3),
			ang =  Angle(0, 0, 0),
			scale = Vector(1.1, 1.1, 1.1)
		},
		["models/grinchfox/head_wear/witchhat.mdl"] = {
			pos = Vector(0, 0, 2),
			ang =  Angle(0, 0, 0),
			scale = Vector(1.1, 1.1, 1.1)
		},
		["models/grinchfox/head_wear/tophat.mdl"] = {
			pos = Vector(0, 0, 4),
			ang =  Angle(0, 0, 0),
			scale = Vector(1.1, 1.1, 1.1)
		},
	},

	--Citizens
	["models/player/group01/male_01.mdl"] = {
		eyes = {
			pos = Vector(0.15,0,-0.3),
			ang = Angle(-7,0,0),
			scale = Vector(1.08,1.1,1.05)
		},
		["models/grinchfox/head_wear/eyecover.mdl"] = {
			scale = Vector(0.95,0.95,1),
			pos = Vector(0.1,0.2,-0.3)
		},
		["models/tallmancor/hatnx/boroda.mdl"] = {
			pos = Vector(0.2,0,0.2)
		},
		["models/donial/head_wear/colorglasses.mdl"] = {
			pos = Vector(-0.44186544418334961, 0.0621337890625, 0.23142218589782715),
			ang = Angle(5.8160886764526367, -0.17134857177734375, 2.3985035419464111),
			scale = Vector(1, 1, 1),
		},
		["models/donial/head_wear/snowglasses.mdl"] = {
			pos = Vector(-0.44186544418334961, 0.0621337890625, 0.23142218589782715),
			ang = Angle(5.8160886764526367, -0.17134857177734375, 2.3985035419464111),
			scale = Vector(1, 1, 1),
		},
	},

	["models/player/group01/male_02.mdl"] = {
		eyes = {
			pos = Vector(0.3,-0.18,-0.3),
			ang = Angle(-5,3,0),
			scale = Vector(1,1.04,1)
		},
		["models/grinchfox/head_wear/eyecover.mdl"] = {
			scale = Vector(0.98,1,1),
			pos = Vector(0,0,0)
		},
		["models/donial/head_wear/colorglasses.mdl"] = {
			pos = Vector(-0.64215850830078125, 0.19403809309005737, 0.40772223472595215),
			ang = Angle(3.4567112922668457, -2.1346969604492188, 1.6354508399963379),
			scale = Vector(1.0499999523162842, 1, 1),
		},
		["models/donial/head_wear/snowglasses.mdl"] = {
			pos = Vector(-0.64215850830078125, 0.19403809309005737, 0.40772223472595215),
			ang = Angle(3.4567112922668457, -2.1346969604492188, 1.6354508399963379),
			scale = Vector(1.0499999523162842, 1, 1),
		},
	},

	["models/player/group01/male_03.mdl"] = {
		eyes = {
			pos = Vector(0.5,-0.2,-0.5),
			ang = Angle(-7,2.5,0),
			scale = Vector(1,1,1)
		},
		["models/grinchfox/head_wear/eyecover.mdl"] = {
			scale = Vector(0.93,1,1),
			pos = Vector(0,0.15,0)
		},
		["models/tallmancor/hatnx/boroda.mdl"] = {
			pos = Vector(0.2,0,0.2)
		},
		["models/donial/head_wear/colorglasses.mdl"] = {
			pos = Vector(-0.66759777069091797, 0.024462893605232239, 0.82733440399169922),
			ang = Angle(6.4999170303344727, -0.1975555419921875, 3.015495777130127),
			scale = Vector(1, 1, 1),
		},
		["models/donial/head_wear/snowglasses.mdl"] = {
			pos = Vector(-0.66759777069091797, 0.024462893605232239, 0.82733440399169922),
			ang = Angle(6.4999170303344727, -0.1975555419921875, 3.015495777130127),
			scale = Vector(1, 1, 1),
		},
	},

	["models/player/group01/male_04.mdl"] = {
		eyes = {
			pos = Vector(0.25,0,-0.3),
			ang = Angle(-5,0,0),
			scale = Vector(1.02,1.05,1)
		},
		["models/grinchfox/head_wear/eyecover.mdl"] = {
			scale = Vector(0.95,0.98,1),
			pos = Vector(0.15,0.1,0)
		},
		["models/donial/head_wear/colorglasses.mdl"] = {
			pos = Vector(-0.39171886444091797, 0.073486328125, 0.6319882869720459),
			ang = Angle(4.1526203155517578, -0.0850067138671875, 1.701647162437439),
			scale = Vector(1.0199999809265137, 1, 1),
		},
		["models/donial/head_wear/snowglasses.mdl"] = {
			pos = Vector(-0.39171886444091797, 0.073486328125, 0.6319882869720459),
			ang = Angle(4.1526203155517578, -0.0850067138671875, 1.701647162437439),
			scale = Vector(1.0199999809265137, 1, 1),
		},
	},

	["models/player/group01/male_05.mdl"] = {
		eyes = {
			pos = Vector(0.1,-0.1,0),
			ang = Angle(0,1,0),
			scale = Vector(1.05,1.03,1)
		},
		["models/grinchfox/head_wear/eyecover.mdl"] = {
			scale = Vector(0.9,1,1),
			pos = Vector(0,0.1,0)
		}
	},

	["models/player/group01/male_06.mdl"] = {
		eyes = {
			pos = Vector(0.2,-0.2,0),
			ang = Angle(0,3,0),
			scale = Vector(1,1.115,1.1)
		},
		["models/grinchfox/head_wear/eyecover.mdl"] = {
			scale = Vector(0.98,1,1),
			pos = Vector(-0.15,0,0)
		},
		["models/grinchfox/head_wear/gangwrap.mdl"] = {
			pos = Vector(-0.5,0,0),
			ang =  Angle(0,-2,0),
			scale = Vector(1.1,1.05,1)
		},
		["models/donial/head_wear/colorglasses.mdl"] = {
			pos = Vector(-0.56291007995605469, -0.14948730170726776, -0.27556324005126953),
			ang = Angle(-0.44829589128494263, 0.00061798095703125, -0.21195901930332184),
			scale = Vector(1.0900000333786011, 1, 1),
		},
		["models/donial/head_wear/snowglasses.mdl"] = {
			pos = Vector(-0.56291007995605469, -0.14948730170726776, -0.27556324005126953),
			ang = Angle(-0.44829589128494263, 0.00061798095703125, -0.21195901930332184),
			scale = Vector(1.0900000333786011, 1, 1),
		},
	},

	["models/player/group01/male_07.mdl"] = {
		eyes = {
			pos = Vector(0.3,0,0.1),
			ang = Angle(0,1,0),
			scale = Vector(1.05,0.99,1.01)
		},
		["models/grinchfox/head_wear/eyecover.mdl"] = {
			scale = Vector(0.95,1,1),
			pos = Vector(-0.2,0.1,0)
		},
		["models/donial/head_wear/colorglasses.mdl"] = {
			pos = Vector(0.07268524169921875, -0.09521484375, -0.00031900405883789062),
			ang = Angle(0, 0, 0),
			scale = Vector(0.97000002861022949, 1, 1),
		},
		["models/donial/head_wear/snowglasses.mdl"] = {
			pos = Vector(0.07268524169921875, -0.09521484375, -0.00031900405883789062),
			ang = Angle(0, 0, 0),
			scale = Vector(0.97000002861022949, 1, 1),
		},
	},

	["models/player/group01/male_08.mdl"] = {
		eyes = {
			pos = Vector(-0.1,-0.1,0.05),
			ang = Angle(1,2,0),
			scale = Vector(1.03,1.05,1.03)
		},
		["models/grinchfox/head_wear/eyecover.mdl"] = {
			scale = Vector(0.98,0.98,1),
			pos = Vector(-0.2,0,0)
		},
		["models/donial/head_wear/colorglasses.mdl"] = {
			pos = Vector(-0.029756069183349609, -0.13815918564796448, -0.34263777732849121),
			ang = Angle(-0.7178955078125, 9.918212890625e-05, -0.92755234241485596),
			scale = Vector(1.0299999713897705, 1, 1),
		},
		["models/donial/head_wear/snowglasses.mdl"] = {
			pos = Vector(-0.029756069183349609, -0.13815918564796448, -0.34263777732849121),
			ang = Angle(-0.7178955078125, 9.918212890625e-05, -0.92755234241485596),
			scale = Vector(1.0299999713897705, 1, 1),
		},
	},

	["models/player/group01/male_09.mdl"] = {
		eyes = {
			pos = Vector(0.16,-0.15,0),
			ang = Angle(-2,2,0),
			scale = Vector(1.06,1.05,1)
		},
		["models/grinchfox/head_wear/eyecover.mdl"] = {
			scale = Vector(0.95,1,1),
			pos = Vector(-0.1,0.08,0)
		},
		["models/donial/head_wear/colorglasses.mdl"] = {
			pos = Vector(-0.38716793060302734, 0.073461920022964478, 0.011420249938964844),
			ang = Angle(0.60192537307739258, -0.86014556884765625, 0.26210513710975647),
			scale = Vector(1, 1, 1),
		},
		["models/donial/head_wear/snowglasses.mdl"] = {
			pos = Vector(-0.38716793060302734, 0.073461920022964478, 0.011420249938964844),
			ang = Angle(0.60192537307739258, -0.86014556884765625, 0.26210513710975647),
			scale = Vector(1, 1, 1),
		},
	},

	["models/player/group01/female_01.mdl"] = {
		bones = pretty_bones_for_women_neck,
		eyes = {
			pos = Vector(0.2,0,0),
			ang = Angle(0,0,0),
			scale = Vector(1,1.05,1)
		},
		["models/grinchfox/head_wear/baseballhat.mdl"] = {
			pos = Vector(1.7,0,-1.2),
			ang =  Angle(-24,0,0),
			scale = Vector(1,1.03,1.2)
		},
		["models/grinchfox/head_wear/caphat.mdl"] = {
			pos = Vector(1.7,0,-1.2),
			ang =  Angle(-24,0,0),
			scale = Vector(1,1.03,1.2)
		},
		["models/grinchfox/head_wear/eyecover.mdl"] = {
			scale = Vector(0.95,0.95,1),
			pos = Vector(-0.2,0.1,0)
		}
	},

	["models/player/group01/female_02.mdl"] = {
		bones = pretty_bones_for_women_neck,
		eyes = {
			pos = Vector(0.2,0,0),
			ang = Angle(0,0,0),
			scale = Vector(1,1.02,1)
		},
		["models/grinchfox/head_wear/baseballhat.mdl"] = {
			pos = Vector(1.5,-0.1,-0.5),
			ang =  Angle(-20,0,0),
			scale = Vector(1,1.02,1.1)
		},
		["models/grinchfox/head_wear/caphat.mdl"] = {
			pos = Vector(1.5,-0.1,-0.5),
			ang =  Angle(-20,0,0),
			scale = Vector(1,1.02,1.1)
		},
		["models/grinchfox/head_wear/eyecover.mdl"] = {
			scale = Vector(0.95,1,1),
			pos = Vector(-0.2,0.1,0)
		},
		["models/grinchfox/head_wear/smokingpipe_monkey.mdl"] = {
			pos = Vector(0,0,-0.1)
		}
	},

	["models/player/group01/female_03.mdl"] = {
		bones = pretty_bones_for_women_neck,
		eyes = {
			pos = Vector(-0.5,-0.1,0.1),
			ang = Angle(0,1,0),
			scale = Vector(1.1,1.1,1)
		},
		["models/grinchfox/head_wear/sunglasses.mdl"] = {
			pos = Vector(0,0,0),
			ang =  Angle(0,0,0),
			scale = Vector(1,0.91,1)
		},
		["models/grinchfox/head_wear/fancyglasses2.mdl"] = {
			pos = Vector(0.4,0,0),
			ang =  Angle(0,1,0),
			scale = Vector(0.9,0.82,1)
		},
		["models/grinchfox/head_wear/fancyglasses3.mdl"] = {
			pos = Vector(0.7,0,0),
			ang =  Angle(0,1,0),
			scale = Vector(0.9,0.82,1)
		},
		["models/grinchfox/head_wear/hat1.mdl"] = {
			pos = Vector(0,0,0),
			ang =  Angle(0,1,0),
			scale = Vector(0.9,0.82,1)
		},
		["models/grinchfox/head_wear/eyecover.mdl"] = {
			scale = Vector(0.98,0.85,1),
			pos = Vector(0.2,0,0)
		},
		["models/grinchfox/head_wear/smokingpipe_monkey.mdl"] = {
			pos = Vector(0,0,-0.6)
		},
		["models/tallmancor/hatnx/boroda.mdl"] = {
			pos = Vector(0,0,-0.6)
		},
	},

	["models/player/group01/female_04.mdl"] = {
		bones = pretty_bones_for_women_neck,
		eyes = {
			pos = Vector(0,0,0),
			ang = Angle(0,0,0),
			scale = Vector(1,1.02,1)
		},
		["models/grinchfox/head_wear/baseballhat.mdl"] = {
			pos = Vector(1.5,-0.1,-0.5),
			ang =  Angle(-20,0,0),
			scale = Vector(1,1.02,1.1)
		},
		["models/grinchfox/head_wear/caphat.mdl"] = {
			pos = Vector(1.5,-0.1,-0.5),
			ang =  Angle(-20,0,0),
			scale = Vector(1,1.02,1.1)
		},
		["models/grinchfox/head_wear/eyecover.mdl"] = {
			scale = Vector(0.93,1.05,1),
			pos = Vector(0.08,0.1,0)
		}
	},

	["models/player/group01/female_05.mdl"] = {
		bones = pretty_bones_for_women_neck,
		eyes = {
			pos = Vector(-0.5,-0.1,0.1),
			ang = Angle(0,1,0),
			scale = Vector(1.1,1.15,1)
		},
		["models/grinchfox/head_wear/sunglasses.mdl"] = {
			pos = Vector(0,0,0),
			ang =  Angle(0,0,0),
			scale = Vector(1,0.91,1)
		},
		["models/grinchfox/head_wear/fancyglasses2.mdl"] = {
			pos = Vector(0.4,0,0),
			ang =  Angle(0,1,0),
			scale = Vector(0.9,0.82,1)
		},
		["models/grinchfox/head_wear/fancyglasses3.mdl"] = {
			pos = Vector(0.7,0,0),
			ang =  Angle(0,1,0),
			scale = Vector(0.9,0.82,1)
		},
		["models/grinchfox/head_wear/hat1.mdl"] = {
			pos = Vector(0,0,0),
			ang =  Angle(0,1,0),
			scale = Vector(0.9,0.82,1)
		},
		["models/grinchfox/head_wear/eyecover.mdl"] = {
			scale = Vector(0.9,0.8,1),
			pos = Vector(0.15,0,0)
		},
		["models/grinchfox/head_wear/smokingpipe_monkey.mdl"] = {
			pos = Vector(0,0,0.2)
		}
	},

	-- Fisherman
	["models/player/p2_chell.mdl"] = {
		bones = pretty_bones_for_women_neck,
		eyes = {
			pos = Vector(0,0.07,0),
			ang = Angle(0,0,0),
			scale = Vector(1,1.05,1)
		},
		["models/grinchfox/head_wear/baseballhat.mdl"] = {
			pos = Vector(0,-0.07,0),
			ang =  Angle(-2,0,0),
			scale = Vector(0.95,1.05,1.02)
		},
		["models/grinchfox/head_wear/caphat.mdl"] = {
			pos = Vector(0,-0.07,0),
			ang =  Angle(-2,0,0),
			scale = Vector(0.95,1.05,1.02)
		},
		["models/grinchfox/head_wear/eyecover.mdl"] = {
			scale = Vector(0.9,0.98,1),
			pos = Vector(0.13,-0.1,0)
		},
		["models/tallmancor/hatnx/boroda.mdl"] = {
			pos = Vector(0,0,0.4)
		},
	},

	["models/player/eli.mdl"] = {
		bones = pretty_bones_for_wear,
		eyes = {
			pos = Vector(0.4,-0.1,0),
			ang = Angle(0,0,0),
			scale = Vector(0.93,1,1)
		},
		["models/grinchfox/head_wear/paperbaghat.mdl"] = {
			pos = Vector(0.6,0,0),
			ang =  Angle(0,0,0),
			scale = Vector(1,1,1)
		},
		["models/grinchfox/head_wear/gangwrap.mdl"] = {
			pos = Vector(-0.1,0,-0.2),
			ang =  Angle(0,0,0),
			scale = Vector(1.1,1,1.1)
		},
		["models/tallmancor/hatnx/boroda.mdl"] = {
			pos = Vector(-0.5,-0.3,0)
		},
		["models/donial/head_wear/colorglasses.mdl"] = {
			pos = Vector(-0.23629903793334961, 0.045068360865116119, -0.18240833282470703),
			ang = Angle(-2.1372873106884072e-06, 0.47782135009765625, -1.4098026213105186e-06),
			scale = Vector(1.0499999523162842, 1, 1),
		},
		["models/donial/head_wear/snowglasses.mdl"] = {
			pos = Vector(-0.23629903793334961, 0.045068360865116119, -0.18240833282470703),
			ang = Angle(-2.1372873106884072e-06, 0.47782135009765625, -1.4098026213105186e-06),
			scale = Vector(1.0499999523162842, 1, 1),
		},
	},

	-- Mayor
	["models/player/female_02_suit_fix.mdl"] = {
		bones = pretty_bones_for_women_neck,
		eyes = {
			pos = Vector(0.2,0,0),
			ang = Angle(0,0,0),
			scale = Vector(1,1.02,1)
		},
		["models/grinchfox/head_wear/baseballhat.mdl"] = {
			pos = Vector(1.5,-0.1,-0.5),
			ang =  Angle(-20,0,0),
			scale = Vector(1,1.02,1.1)
		},
		["models/grinchfox/head_wear/caphat.mdl"] = {
			pos = Vector(1.5,-0.1,-0.5),
			ang =  Angle(-20,0,0),
			scale = Vector(1,1.02,1.1)
		},
		["models/grinchfox/head_wear/eyecover.mdl"] = {
			scale = Vector(0.95,1,1),
			pos = Vector(-0.2,0.1,0)
		}
	},

	["models/player/breen.mdl"] = {
		eyes = {
			pos = Vector(0.4,0,0),
			ang = Angle(-4,0,0),
			scale = Vector(1,1.04,1)
		},
		["models/grinchfox/head_wear/paperbaghat.mdl"] = {
			pos = Vector(0.6,0,0),
			ang =  Angle(0,0,0),
			scale = Vector(1,1,1)
		},
		["models/grinchfox/head_wear/baseballhat.mdl"] = {
			pos = Vector(0,-0.07,0),
			ang =  Angle(0,0,0),
			scale = Vector(0.95,0.98,1.05)
		},
		["models/grinchfox/head_wear/caphat.mdl"] = {
			pos = Vector(0,-0.07,0),
			ang =  Angle(0,0,0),
			scale = Vector(0.95,0.98,1.05)
		},
		["models/grinchfox/head_wear/eyecover.mdl"] = {
			scale = Vector(0.95,1,1),
			pos = Vector(0.1,0,0)
		},
		["models/tallmancor/hatnx/boroda.mdl"] = {
			pos = Vector(-0.5,-0.2,-0.1)
		},
		["models/grinchfox/head_wear/sunglasses.mdl"] = {
			pos = Vector(0, 0, 0),
			scale = Vector(1, 1.1, 1),
		},
		["models/donial/head_wear/colorglasses.mdl"] = {
			pos = Vector(-0.37960958480834961, 0.015869140625, -0.28981876373291016),
			ang = Angle(3.2334141731262207, 0.08325958251953125, -2.0009393692016602),
			scale = Vector(1.0499999523162842, 1, 1),
		},
		["models/donial/head_wear/snowglasses.mdl"] = {
			pos = Vector(-0.37960958480834961, 0.015869140625, -0.28981876373291016),
			ang = Angle(3.2334141731262207, 0.08325958251953125, -2.0009393692016602),
			scale = Vector(1.0499999523162842, 1, 1),
		},
	},

	-- Gangsters
	-- actually a copy of citizen
	["models/player/group03/male_01.mdl"] = {
		eyes = {
			pos = Vector(0.15,0,-0.3),
			ang = Angle(-7,0,0),
			scale = Vector(1.08,1.1,1.05)
		},
		["models/grinchfox/head_wear/eyecover.mdl"] = {
			scale = Vector(0.95,0.95,1),
			pos = Vector(0.1,0.2,-0.3)
		}
	},

	["models/player/group03/male_02.mdl"] = {
		eyes = {
			pos = Vector(0.3,-0.18,-0.3),
			ang = Angle(-5,3,0),
			scale = Vector(1,1.04,1)
		},
		["models/grinchfox/head_wear/eyecover.mdl"] = {
			scale = Vector(0.95,1,1),
			pos = Vector(0.1,0,0)
		}
	},

	["models/player/group03/male_03.mdl"] = {
		eyes = {
			pos = Vector(0.5,-0.2,-0.5),
			ang = Angle(-7,2.5,0),
			scale = Vector(1,1,1)
		},
		["models/grinchfox/head_wear/eyecover.mdl"] = {
			scale = Vector(0.93,1,1),
			pos = Vector(0,0.15,0)
		}
	},

	["models/player/group03/male_04.mdl"] = {
		eyes = {
			pos = Vector(0.25,0,-0.3),
			ang = Angle(-5,0,0),
			scale = Vector(1.02,1.05,1)
		},
		["models/grinchfox/head_wear/eyecover.mdl"] = {
			scale = Vector(0.95,0.98,1),
			pos = Vector(0.15,0.1,0)
		}
	},

	["models/player/group03/male_05.mdl"] = {
		eyes = {
			pos = Vector(0.1,-0.1,0),
			ang = Angle(0,1,0),
			scale = Vector(1.05,1.03,1)
		},
		["models/grinchfox/head_wear/eyecover.mdl"] = {
			scale = Vector(0.8,1,1),
			pos = Vector(0.6,0.1,0)
		}
	},

	["models/player/group03/male_06.mdl"] = {
		eyes = {
			pos = Vector(0.2,-0.2,0),
			ang = Angle(0,3,0),
			scale = Vector(1,1.115,1.1)
		},
		["models/grinchfox/head_wear/eyecover.mdl"] = {
			scale = Vector(0.98,1,1),
			pos = Vector(-0.15,0,0)
		}
	},

	["models/player/group03/male_07.mdl"] = {
		eyes = {
			pos = Vector(0.3,0,0.1),
			ang = Angle(0,1,0),
			scale = Vector(1.05,0.99,1.01)
		},
		["models/grinchfox/head_wear/eyecover.mdl"] = {
			scale = Vector(0.95,1,1),
			pos = Vector(-0.2,0.05,0)
		}
	},

	["models/player/group03/male_08.mdl"] = {
		eyes = {
			pos = Vector(-0.1,-0.1,0.05),
			ang = Angle(1,2,0),
			scale = Vector(1.03,1.05,1.03)
		},
		["models/grinchfox/head_wear/eyecover.mdl"] = {
			scale = Vector(0.98,0.98,1),
			pos = Vector(-0.2,0,0)
		}
	},

	["models/player/group03/male_09.mdl"] = {
		eyes = {
			pos = Vector(0.16,-0.15,0),
			ang = Angle(-2,2,0),
			scale = Vector(1.06,1.05,1)
		},
		["models/grinchfox/head_wear/eyecover.mdl"] = {
			scale = Vector(0.95,1,1),
			pos = Vector(-0.15,0.08,0)
		}
	},

	["models/player/group03/female_01.mdl"] = {
		bones = pretty_bones_for_women_neck,
		eyes = {
			pos = Vector(0.2,0,0),
			ang = Angle(0,0,0),
			scale = Vector(1,1.05,1)
		},
		["models/grinchfox/head_wear/baseballhat.mdl"] = {
			pos = Vector(1.7,0,-1.2),
			ang =  Angle(-24,0,0),
			scale = Vector(1,1.03,1.2)
		},
		["models/grinchfox/head_wear/caphat.mdl"] = {
			pos = Vector(1.7,0,-1.2),
			ang =  Angle(-24,0,0),
			scale = Vector(1,1.03,1.2)
		},
		["models/grinchfox/head_wear/eyecover.mdl"] = {
			scale = Vector(0.95,0.95,1),
			pos = Vector(-0.2,0.1,0)
		}
	},

	["models/player/group03/female_02.mdl"] = {
		bones = pretty_bones_for_women_neck,
		eyes = {
			pos = Vector(0.2,0,0),
			ang = Angle(0,0,0),
			scale = Vector(1,1.02,1)
		},
		["models/grinchfox/head_wear/baseballhat.mdl"] = {
			pos = Vector(1.5,-0.1,-0.5),
			ang =  Angle(-20,0,0),
			scale = Vector(1,1.02,1.1)
		},
		["models/grinchfox/head_wear/caphat.mdl"] = {
			pos = Vector(1.5,-0.1,-0.5),
			ang =  Angle(-20,0,0),
			scale = Vector(1,1.02,1.1)
		},
		["models/grinchfox/head_wear/eyecover.mdl"] = {
			scale = Vector(0.95,1,1),
			pos = Vector(-0.2,0.1,0)
		},
		["models/grinchfox/head_wear/smokingpipe_monkey.mdl"] = {
			pos = Vector(0,0,-0.1)
		}
	},

	["models/player/group03/female_03.mdl"] = {
		bones = pretty_bones_for_women_neck,
		eyes = {
			pos = Vector(-0.5,-0.1,0.1),
			ang = Angle(0,1,0),
			scale = Vector(1.1,1.1,1)
		},
		["models/grinchfox/head_wear/sunglasses.mdl"] = {
			pos = Vector(0,0,0),
			ang =  Angle(0,0,0),
			scale = Vector(1,0.91,1)
		},
		["models/grinchfox/head_wear/fancyglasses2.mdl"] = {
			pos = Vector(0.4,0,0),
			ang =  Angle(0,1,0),
			scale = Vector(0.9,0.82,1)
		},
		["models/grinchfox/head_wear/fancyglasses3.mdl"] = {
			pos = Vector(0.7,0,0),
			ang =  Angle(0,1,0),
			scale = Vector(0.9,0.82,1)
		},
		["models/grinchfox/head_wear/hat1.mdl"] = {
			pos = Vector(0,0,0),
			ang =  Angle(0,1,0),
			scale = Vector(0.9,0.82,1)
		},
		["models/grinchfox/head_wear/eyecover.mdl"] = {
			scale = Vector(0.9,0.85,1),
			pos = Vector(0.5,0,0)
		},
		["models/grinchfox/head_wear/smokingpipe_monkey.mdl"] = {
			pos = Vector(0,0,-0.6)
		}
	},

	["models/player/group03/female_04.mdl"] = {
		bones = pretty_bones_for_women_neck,
		eyes = {
			pos = Vector(0,0,0),
			ang = Angle(0,0,0),
			scale = Vector(1,1.02,1)
		},
		["models/grinchfox/head_wear/baseballhat.mdl"] = {
			pos = Vector(1.5,-0.1,-0.5),
			ang =  Angle(-20,0,0),
			scale = Vector(1,1.02,1.1)
		},
		["models/grinchfox/head_wear/caphat.mdl"] = {
			pos = Vector(1.5,-0.1,-0.5),
			ang =  Angle(-20,0,0),
			scale = Vector(1,1.02,1.1)
		},
		["models/grinchfox/head_wear/eyecover.mdl"] = {
			scale = Vector(0.93,1.05,1),
			pos = Vector(0.08,0.1,0)
		}
	},

	["models/player/group03/female_05.mdl"] = {
		bones = pretty_bones_for_women_neck,
		eyes = {
			pos = Vector(-0.5,-0.1,0.1),
			ang = Angle(0,1,0),
			scale = Vector(1.1,1.15,1)
		},
		["models/grinchfox/head_wear/sunglasses.mdl"] = {
			pos = Vector(0,0,0),
			ang =  Angle(0,0,0),
			scale = Vector(1,0.91,1)
		},
		["models/grinchfox/head_wear/fancyglasses2.mdl"] = {
			pos = Vector(0.4,0,0),
			ang =  Angle(0,1,0),
			scale = Vector(0.9,0.82,1)
		},
		["models/grinchfox/head_wear/fancyglasses3.mdl"] = {
			pos = Vector(0.7,0,0),
			ang =  Angle(0,1,0),
			scale = Vector(0.9,0.82,1)
		},
		["models/grinchfox/head_wear/hat1.mdl"] = {
			pos = Vector(0,0,0),
			ang =  Angle(0,1,0),
			scale = Vector(0.9,0.82,1)
		},
		["models/grinchfox/head_wear/eyecover.mdl"] = {
			scale = Vector(0.9,0.8,1),
			pos = Vector(0.15,0,0)
		},
		["models/grinchfox/head_wear/smokingpipe_monkey.mdl"] = {
			pos = Vector(0,0,0.2)
		}
	},

	-- Mob Boss
	["models/player/gman_high.mdl"] = {
		eyes = {
			pos = Vector(0.2,-0.2,0.05),
			ang = Angle(0,2,0),
			scale = Vector(1,1,1.05)
		},
		["models/grinchfox/head_wear/baseballhat.mdl"] = {
			pos = Vector(1.5,-0.1,-0.5),
			ang =  Angle(-20,0,0),
			scale = Vector(1,1.02,1.1)
		},
		["models/grinchfox/head_wear/caphat.mdl"] = {
			pos = Vector(1.5,-0.1,-0.5),
			ang =  Angle(-20,0,0),
			scale = Vector(1,1.02,1.1)
		},
		["models/grinchfox/head_wear/eyecover.mdl"] = {
			scale = Vector(0.95,0.93,1),
			pos = Vector(0.13,0.05,-0.2)
		},
		["models/tallmancor/hatnx/boroda.mdl"] = {
			pos = Vector(0.5,0,0.5)
		},
		["models/donial/head_wear/colorglasses.mdl"] = {
			pos = Vector(-0.20817375183105469, -0.023388668894767761, 0.30009293556213379),
			ang = Angle(0.49203905463218689, -0.4443511962890625, 4.6252102851867676),
			scale = Vector(1, 1, 1),
		},
		["models/donial/head_wear/snowglasses.mdl"] = {
			pos = Vector(-0.20817375183105469, -0.023388668894767761, 0.30009293556213379),
			ang = Angle(0.49203905463218689, -0.4443511962890625, 4.6252102851867676),
			scale = Vector(1, 1, 1),
		},
	},

	-- Mercenary / TTT
	["models/player/mossman_arctic.mdl"] = {
		bones = pretty_bones_for_women_neck_boobies,
		eyes = {
			pos = Vector(0,0,0),
			ang = Angle(0,0,0),
			scale = Vector(1.05,1,1.02)
		},
		["models/grinchfox/head_wear/baseballhat.mdl"] = {
			pos = Vector(1.5,-0.1,-0.5),
			ang =  Angle(-20,0,0),
			scale = Vector(1,1.02,1.1)
		},
		["models/grinchfox/head_wear/caphat.mdl"] = {
			pos = Vector(1.5,-0.1,-0.5),
			ang =  Angle(-20,0,0),
			scale = Vector(1,1.02,1.1)
		},
		["models/grinchfox/head_wear/headwrap.mdl"] = {
			pos = Vector(0.1,0.1,0),
			ang =  Angle(0,0,0),
			scale = Vector(1.05,1.05,1.1)
		},
		["models/grinchfox/head_wear/eyecover.mdl"] = {
			scale = Vector(0.9,0.95,1),
			pos = Vector(0.15,-0.1,0)
		}
	},

	["models/player/leet.mdl"] = {
		bones = pretty_bones_for_css_models,
		eyes = {
			pos = Vector(0,0,0),
			ang = Angle(0,0,0),
			scale = Vector(1.05,1,1.02)
		},
		["models/grinchfox/head_wear/baseballhat.mdl"] = {
			pos = Vector(1.5,-0.1,-0.5),
			ang =  Angle(-20,0,0),
			scale = Vector(1,1.02,1.1)
		},
		["models/grinchfox/head_wear/caphat.mdl"] = {
			pos = Vector(1.5,-0.1,-0.5),
			ang =  Angle(-20,0,0),
			scale = Vector(1,1.02,1.1)
		},
		["models/grinchfox/head_wear/headwrap.mdl"] = {
			pos = Vector(0.1,0.1,0),
			ang =  Angle(0,0,0),
			scale = Vector(1.05,1.05,1.1)
		},
		["models/tallmancor/hatnx/boroda.mdl"] = {
			pos = Vector(0,0,0.6)
		},
	},

	["models/player/phoenix.mdl"] = {
		bones = pretty_bones_for_css_models,
	},

	["models/player/arctic.mdl"] = {
		bones = pretty_bones_for_css_models,
	},

	["models/player/guerilla.mdl"] = {
		bones = pretty_bones_for_css_models,
		["models/tallmancor/hatnx/boroda.mdl"] = {
			pos = Vector(0,0,0.6)
		},
	},

	-- Medic
	["models/player/kleiner.mdl"] = {
		eyes = {
			pos = Vector(0.1,-0.1,-0.3),
			ang = Angle(0,0,0),
			scale = Vector(1.05,1.05,1.05)
		}
	},

	["models/player/group03m/male_09.mdl"] = {
		bones = pretty_bones_for_wear,
		eyes = {
			pos = Vector(0.16,-0.15,0),
			ang = Angle(-2,2,0),
			scale = Vector(1.06,1.05,1)
		},
	},

	-- Gundealer
	["models/player/alyx.mdl"] = {
		bones = pretty_bones_for_women_neck_boobies,
		eyes = {
			pos = Vector(0.1,0,0),
			ang = Angle(0,0,0),
			scale = Vector(1,1,1)
		},
		["models/grinchfox/head_wear/baseballhat.mdl"] = {
			pos = Vector(-0.4,0,0),
			ang =  Angle(-0,0,0),
			scale = Vector(1.03,1.02,1.1)
		},
		["models/grinchfox/head_wear/caphat.mdl"] = {
			pos = Vector(-0.4,0,0),
			ang =  Angle(-0,0,0),
			scale = Vector(1.03,1.02,1.1)
		},
		["models/donial/head_wear/colorglasses.mdl"] = {
			pos = Vector(-0.018574237823486328, -0.00146484375, -9.5367431640625e-07),
			ang = Angle(-9.4941543693494168e-07, 0.2169952392578125, -6.431246788451972e-07),
			scale = Vector(1, 1, 1),
		},
		["models/donial/head_wear/snowglasses.mdl"] = {
			pos = Vector(-0.018574237823486328, -0.00146484375, -9.5367431640625e-07),
			ang = Angle(-9.4941543693494168e-07, 0.2169952392578125, -6.431246788451972e-07),
			scale = Vector(1, 1, 1),
		},
	},

	["models/player/monk.mdl"] = {
		bones = pretty_bones_for_wear,
		eyes = {
			pos = Vector(0.1,0,0),
			ang = Angle(0,0,0),
			scale = Vector(1.05,1.15,1.05)
		},
		["models/grinchfox/head_wear/baseballhat.mdl"] = {
			pos = Vector(0.6,0,-0.6),
			ang =  Angle(-10,0,0),
			scale = Vector(0.9,0.9,1)
		},
		["models/grinchfox/head_wear/caphat.mdl"] = {
			pos = Vector(0.6,0,-0.6),
			ang =  Angle(-10,0,0),
			scale = Vector(0.9,0.9,1)
		},
		["models/grinchfox/head_wear/gangwrap.mdl"] = {
			pos = Vector(-0.5,-0.1,-0.2),
			ang =  Angle(0,0,0),
			scale = Vector(1.1,1.1,1.1)
		},
		["models/donial/head_wear/colorglasses.mdl"] = {
			pos = Vector(-0.51125001907348633, 0.119873046875, -0.063328742980957031),
			ang = Angle(9.2580094133154489e-06, -2.040771484375, 5.8189125411445275e-06),
			scale = Vector(1.0499999523162842, 1, 1),
		},
		["models/donial/head_wear/snowglasses.mdl"] = {
			pos = Vector(-0.51125001907348633, 0.119873046875, -0.063328742980957031),
			ang = Angle(9.2580094133154489e-06, -2.040771484375, 5.8189125411445275e-06),
			scale = Vector(1.0499999523162842, 1, 1),
		},
	},

	-- Trader
	["models/player/mossman.mdl"] = {
		bones = pretty_bones_for_women_neck_boobies,
		eyes = {
			pos = Vector(0,0,0),
			ang = Angle(0,0,0),
			scale = Vector(1.05,1,1.02)
		},
		["models/grinchfox/head_wear/baseballhat.mdl"] = {
			pos = Vector(1.5,-0.1,-0.5),
			ang =  Angle(-20,0,0),
			scale = Vector(1,1.02,1.1)
		},
		["models/grinchfox/head_wear/caphat.mdl"] = {
			pos = Vector(1.5,-0.1,-0.5),
			ang =  Angle(-20,0,0),
			scale = Vector(1,1.02,1.1)
		},
		["models/grinchfox/head_wear/headwrap.mdl"] = {
			pos = Vector(0.1,0.1,0),
			ang =  Angle(0,0,0),
			scale = Vector(1.05,1.05,1.1)
		},
		["models/grinchfox/head_wear/eyecover.mdl"] = {
			scale = Vector(0.9,0.95,1),
			pos = Vector(0.15,-0.1,0)
		}
	},

	["models/player/barney.mdl"] = {
		bones = pretty_bones_for_wear,
		eyes = {
			pos = Vector(0.1,0,-0.1),
			ang = Angle(0,0,0),
			scale = Vector(1,1.03,1.1)
		},
		["models/grinchfox/head_wear/baseballhat.mdl"] = {
			pos = Vector(1,-0.1,-0.5),
			ang =  Angle(-20,0,0),
			scale = Vector(1.1,1.03,1.1)
		},
		["models/grinchfox/head_wear/caphat.mdl"] = {
			pos = Vector(1.0867676734924316, -0.0498046875, -0.50000619888305664),
			ang = Angle(-20, 0, 0),
			scale = Vector(1.1000000238418579, 1.0299999713897705, 1.1000000238418579),
		},
		["models/grinchfox/head_wear/christmas_hat.mdl"] = {
			pos = Vector(-0.37905263900756836, -0.191162109375, 1.430511474609375e-06),
			ang = Angle(0, 0, 0),
			scale = Vector(1.0199999809265137, 1, 1),
		},
		["models/grinchfox/head_wear/headwrap.mdl"] = {
			pos = Vector(-0.1,-0.1,-0.5),
			ang =  Angle(0,0,0),
			scale = Vector(1.1,1.1,1.1)
		},
		["models/grinchfox/head_wear/tophat.mdl"] = {
			pos = Vector(-0.32900381088256836, 0.139892578125, 1.430511474609375e-06),
			ang = Angle(0, 0, 0),
			scale = Vector(1.059999942779541, 1.0399999618530273, 1),
		},
		["models/tallmancor/hatnx/boroda.mdl"] = {
			pos = Vector(0.5,0,0.5)
		},
	},

	-- Car master
	-- a copy of citizen
	["models/player/group02/male_01.mdl"] = {
		eyes = {
			pos = Vector(0.15,0,-0.3),
			ang = Angle(-7,0,0),
			scale = Vector(1.08,1.1,1.05)
		}
	},

	["models/player/group02/male_02.mdl"] = {
		eyes = {
			pos = Vector(0.3,-0.18,-0.3),
			ang = Angle(-5,3,0),
			scale = Vector(1,1.04,1)
		},
		["models/donial/head_wear/colorglasses.mdl"] = {
			pos = Vector(-0.77790069580078125, -0.10198241472244263, 0.76461005210876465),
			ang = Angle(4.8095602989196777, 0.34912872314453125, 4.844022274017334),
			scale = Vector(1.0700000524520874, 1, 1),
		},
		["models/donial/head_wear/snowglasses.mdl"] = {
			pos = Vector(-0.77790069580078125, -0.10198241472244263, 0.76461005210876465),
			ang = Angle(4.8095602989196777, 0.34912872314453125, 4.844022274017334),
			scale = Vector(1.0700000524520874, 1, 1),
		},
	},

	["models/player/group02/male_03.mdl"] = {
		eyes = {
			pos = Vector(0.5,-0.2,-0.5),
			ang = Angle(-7,2.5,0),
			scale = Vector(1,1,1)
		}
	},

	["models/player/group02/male_04.mdl"] = {
		eyes = {
			pos = Vector(0.25,0,-0.3),
			ang = Angle(-5,0,0),
			scale = Vector(1.02,1.05,1)
		}
	},

	["models/player/group02/male_05.mdl"] = {
		eyes = {
			pos = Vector(0.1,-0.1,0),
			ang = Angle(0,1,0),
			scale = Vector(1.05,1.03,1)
		}
	},

	["models/player/group02/male_06.mdl"] = {
		eyes = {
			pos = Vector(0.2,-0.2,0),
			ang = Angle(0,3,0),
			scale = Vector(1,1.115,1.1)
		}
	},

	["models/player/group02/male_07.mdl"] = {
		eyes = {
			pos = Vector(0.3,0,0.1),
			ang = Angle(0,1,0),
			scale = Vector(1.05,0.99,1.01)
		}
	},

	["models/player/group02/male_08.mdl"] = {
		eyes = {
			pos = Vector(-0.1,-0.1,0.05),
			ang = Angle(1,2,0),
			scale = Vector(1.03,1.05,1.03)
		}
	},

	["models/player/group02/male_09.mdl"] = {
		eyes = {
			pos = Vector(0.16,-0.15,0),
			ang = Angle(-2,2,0),
			scale = Vector(1.06,1.05,1)
		}
	},

	["models/player/group02/female_01.mdl"] = {
		bones = pretty_bones_for_women_neck,
		eyes = {
			pos = Vector(0.2,0,0),
			ang = Angle(0,0,0),
			scale = Vector(1,1.05,1)
		},
		["models/grinchfox/head_wear/baseballhat.mdl"] = {
			pos = Vector(1.7,0,-1.2),
			ang =  Angle(-24,0,0),
			scale = Vector(1,1.03,1.2)
		},
		["models/grinchfox/head_wear/caphat.mdl"] = {
			pos = Vector(1.7,0,-1.2),
			ang =  Angle(-24,0,0),
			scale = Vector(1,1.03,1.2)
		}
	},

	["models/player/group02/female_02.mdl"] = {
		bones = pretty_bones_for_women_neck,
		eyes = {
			pos = Vector(0.2,0,0),
			ang = Angle(0,0,0),
			scale = Vector(1,1.02,1)
		},
		["models/grinchfox/head_wear/baseballhat.mdl"] = {
			pos = Vector(1.5,-0.1,-0.5),
			ang =  Angle(-20,0,0),
			scale = Vector(1,1.02,1.1)
		},
		["models/grinchfox/head_wear/caphat.mdl"] = {
			pos = Vector(1.5,-0.1,-0.5),
			ang =  Angle(-20,0,0),
			scale = Vector(1,1.02,1.1)
		}
	},

	["models/player/group02/female_03.mdl"] = {
		bones = pretty_bones_for_women_neck,
		eyes = {
			pos = Vector(-0.5,-0.1,0.1),
			ang = Angle(0,1,0),
			scale = Vector(1.1,1.1,1)
		},
		["models/grinchfox/head_wear/sunglasses.mdl"] = {
			pos = Vector(0,0,0),
			ang =  Angle(0,0,0),
			scale = Vector(1,0.91,1)
		},
		["models/grinchfox/head_wear/fancyglasses2.mdl"] = {
			pos = Vector(0.4,0,0),
			ang =  Angle(0,1,0),
			scale = Vector(0.9,0.82,1)
		},
		["models/grinchfox/head_wear/fancyglasses3.mdl"] = {
			pos = Vector(0.7,0,0),
			ang =  Angle(0,1,0),
			scale = Vector(0.9,0.82,1)
		},
		["models/grinchfox/head_wear/hat1.mdl"] = {
			pos = Vector(0,0,0),
			ang =  Angle(0,1,0),
			scale = Vector(0.9,0.82,1)
		}
	},

	["models/player/group02/female_04.mdl"] = {
		bones = pretty_bones_for_women_neck,
		eyes = {
			pos = Vector(0,0,0),
			ang = Angle(0,0,0),
			scale = Vector(1,1.02,1)
		},
		["models/grinchfox/head_wear/baseballhat.mdl"] = {
			pos = Vector(1.5,-0.1,-0.5),
			ang =  Angle(-20,0,0),
			scale = Vector(1,1.02,1.1)
		},
		["models/grinchfox/head_wear/caphat.mdl"] = {
			pos = Vector(1.5,-0.1,-0.5),
			ang =  Angle(-20,0,0),
			scale = Vector(1,1.02,1.1)
		}
	},

	["models/player/group02/female_05.mdl"] = {
		bones = pretty_bones_for_women_neck,
		eyes = {
			pos = Vector(-0.5,-0.1,0.1),
			ang = Angle(0,1,0),
			scale = Vector(1.1,1.15,1)
		},
		["models/grinchfox/head_wear/sunglasses.mdl"] = {
			pos = Vector(0,0,0),
			ang =  Angle(0,0,0),
			scale = Vector(1,0.91,1)
		},
		["models/grinchfox/head_wear/fancyglasses2.mdl"] = {
			pos = Vector(0.4,0,0),
			ang =  Angle(0,1,0),
			scale = Vector(0.9,0.82,1)
		},
		["models/grinchfox/head_wear/fancyglasses3.mdl"] = {
			pos = Vector(0.7,0,0),
			ang =  Angle(0,1,0),
			scale = Vector(0.9,0.82,1)
		},
		["models/grinchfox/head_wear/hat1.mdl"] = {
			pos = Vector(0,0,0),
			ang =  Angle(0,1,0),
			scale = Vector(0.9,0.82,1)
		}
	},

	-- Security guard
	["models/player/odessa.mdl"] = {
		eyes = {
			pos = Vector(0.15,-0.05,0.1),
			ang = Angle(0,0,0),
			scale = Vector(1,1.08,1.07)
		},
		["models/donial/head_wear/colorglasses.mdl"] = {
			pos = Vector(-0.22995138168334961, -0.0085937492549419403, -0.30023050308227539),
			ang = Angle(-0.67349827289581299, -0.00386810302734375, 0.59550434350967407),
			scale = Vector(1.0499999523162842, 1, 1),
		},
		["models/donial/head_wear/snowglasses.mdl"] = {
			pos = Vector(-0.22995138168334961, -0.0085937492549419403, -0.30023050308227539),
			ang = Angle(-0.67349827289581299, -0.00386810302734375, 0.59550434350967407),
			scale = Vector(1.0499999523162842, 1, 1),
		},
	},

	-- Taxi Driver
	["models/player/hostage/hostage_01.mdl"] = {
		eyes = {
			pos = Vector(0.1,-0.1,0),
			ang = Angle(0,1,0),
			scale = Vector(1.05,1.03,1)
		}
	},

	-- Hobo
	["models/player/corpse1.mdl"] = {
		eyes = {
			pos = Vector(-0.1,-0.2,0.1),
			ang = Angle(0,2,0),
			scale = Vector(1,1,1)
		},
		["models/donial/head_wear/colorglasses.mdl"] = {
			pos = Vector(-0.13449239730834961, 0.23442383110523224, 0.076631069183349609),
			ang = Angle(2.0969284378224984e-05, -4.65899658203125, 1.3535105608752929e-05),
			scale = Vector(1, 1, 1),
		},
		["models/donial/head_wear/snowglasses.mdl"] = {
			pos = Vector(-0.13449239730834961, 0.23442383110523224, 0.076631069183349609),
			ang = Angle(2.0969284378224984e-05, -4.65899658203125, 1.3535105608752929e-05),
			scale = Vector(1, 1, 1),
		},
	},

	-- Prem
	["models/characters/badasses/grigori.mdl"] = {
		["models/tallmancor/hatnx/boroda.mdl"] = {
			pos = Vector(0,0,0.8)
		},
		["models/grinchfox/head_wear/sunglasses.mdl"] = {
			pos = Vector(0, 0.1, 0.8),
			scale = Vector(1, 1.15, 1),
		},
	},

	["models/characters/badasses/eli.mdl"] = {
		["models/tallmancor/hatnx/boroda.mdl"] = {
			pos = Vector(0,0,0.8)
		},
	},

	["models/characters/badasses/kleiner.mdl"] = {
		["models/tallmancor/hatnx/boroda.mdl"] = {
			pos = Vector(0,0,0.8)
		},
	},

	["models/characters/badasses/breen.mdl"] = {
		["models/tallmancor/hatnx/boroda.mdl"] = {
			pos = Vector(0,0,0.4)
		},
	},

	["models/characters/badasses/barney.mdl"] = {
		["models/tallmancor/hatnx/boroda.mdl"] = {
			pos = Vector(0.1,0,0)
		},
	},

	-- nxpm
	["models/nxserv/player/male_01.mdl"] = {
		eyes = {
			pos = Vector(0.15,0,-0.3),
			ang = Angle(-7,0,0),
			scale = Vector(1.08,1.1,1.05)
		},
		["models/grinchfox/head_wear/eyecover.mdl"] = {
			scale = Vector(0.95,0.95,1),
			pos = Vector(0.1,0.2,-0.3)
		},
		["models/tallmancor/hatnx/boroda.mdl"] = {
			pos = Vector(0.2,0,0.2)
		},
	},

	["models/nxserv/player/male_02.mdl"] = {
		eyes = {
			pos = Vector(0.3,-0.18,-0.3),
			ang = Angle(-5,3,0),
			scale = Vector(1,1.04,1)
		},
		["models/grinchfox/head_wear/eyecover.mdl"] = {
			scale = Vector(0.98,1,1),
			pos = Vector(0,0,0)
		},
	},

	["models/nxserv/player/male_03.mdl"] = {
		eyes = {
			pos = Vector(0.5,-0.2,-0.5),
			ang = Angle(-7,2.5,0),
			scale = Vector(1,1,1)
		},
		["models/grinchfox/head_wear/eyecover.mdl"] = {
			scale = Vector(0.93,1,1),
			pos = Vector(0,0.15,0)
		},
		["models/tallmancor/hatnx/boroda.mdl"] = {
			pos = Vector(0.2,0,0.2)
		},
	},

	["models/nxserv/player/male_04.mdl"] = {
		eyes = {
			pos = Vector(0.25,0,-0.3),
			ang = Angle(-5,0,0),
			scale = Vector(1.02,1.05,1)
		},
		["models/grinchfox/head_wear/eyecover.mdl"] = {
			scale = Vector(0.95,0.98,1),
			pos = Vector(0.15,0.1,0)
		},
	},

	["models/nxserv/player/male_06.mdl"] = {
		eyes = {
			pos = Vector(0.2,-0.2,0),
			ang = Angle(0,3,0),
			scale = Vector(1,1.115,1.1)
		},
		["models/grinchfox/head_wear/eyecover.mdl"] = {
			scale = Vector(0.98,1,1),
			pos = Vector(-0.15,0,0)
		},
		["models/grinchfox/head_wear/gangwrap.mdl"] = {
			pos = Vector(-0.5,0,0),
			ang =  Angle(0,-2,0),
			scale = Vector(1.1,1.05,1)
		},
	},

	["models/nxserv/player/male_07.mdl"] = {
		eyes = {
			pos = Vector(0.3,0,0.1),
			ang = Angle(0,1,0),
			scale = Vector(1.05,0.99,1.01)
		},
		["models/grinchfox/head_wear/eyecover.mdl"] = {
			scale = Vector(0.95,1,1),
			pos = Vector(-0.2,0.1,0)
		},
	},

	["models/nxserv/player/male_08.mdl"] = {
		eyes = {
			pos = Vector(-0.1,-0.1,0.05),
			ang = Angle(1,2,0),
			scale = Vector(1.03,1.05,1.03)
		},
		["models/grinchfox/head_wear/eyecover.mdl"] = {
			scale = Vector(0.98,0.98,1),
			pos = Vector(-0.2,0,0)
		},
	},

	["models/nxserv/player/male_09.mdl"] = {
		eyes = {
			pos = Vector(0.16,-0.15,0),
			ang = Angle(-2,2,0),
			scale = Vector(1.06,1.05,1)
		},
		["models/grinchfox/head_wear/eyecover.mdl"] = {
			scale = Vector(0.95,1,1),
			pos = Vector(-0.1,0.08,0)
		},
	},

	-- evocity police
	["models/ccz/cop1.mdl"] = {
		eyes = {
			pos = Vector(0.15,0,-0.3),
			ang = Angle(-7,0,0),
			scale = Vector(1.08,1.1,1.05)
		},
		["models/grinchfox/head_wear/eyecover.mdl"] = {
			scale = Vector(0.95,0.95,1),
			pos = Vector(0.1,0.2,-0.3)
		},
		["models/tallmancor/hatnx/boroda.mdl"] = {
			pos = Vector(0.2,0,0.2)
		},
		["models/donial/head_wear/colorglasses.mdl"] = {
			pos = Vector(-0.52609395980834961, 0.0010986328125, 0.2512662410736084),
			ang = Angle(7.0232577323913574, 0.004608154296875, -0.072638824582099915),
			scale = Vector(1, 1, 1),
		},
		["models/donial/head_wear/snowglasses.mdl"] = {
			pos = Vector(-0.52609395980834961, 0.0010986328125, 0.2512662410736084),
			ang = Angle(7.0232577323913574, 0.004608154296875, -0.072638824582099915),
			scale = Vector(1, 1, 1),
		},
	},

	["models/ccz/cop2.mdl"] = {
		eyes = {
			pos = Vector(0.3,-0.18,-0.3),
			ang = Angle(-5,3,0),
			scale = Vector(1,1.04,1)
		},
		["models/grinchfox/head_wear/eyecover.mdl"] = {
			scale = Vector(0.98,1,1),
			pos = Vector(0,0,0)
		},
		["models/donial/head_wear/colorglasses.mdl"] = {
			pos = Vector(-0.43976593017578125, 0.21015137434005737, 0.3775479793548584),
			ang = Angle(4.1088881492614746, -3.3927078247070312, 0.46284672617912292),
			scale = Vector(1, 1, 1),
		},
		["models/donial/head_wear/snowglasses.mdl"] = {
			pos = Vector(-0.43976593017578125, 0.21015137434005737, 0.3775479793548584),
			ang = Angle(4.1088881492614746, -3.3927078247070312, 0.46284672617912292),
			scale = Vector(1, 1, 1),
		},
	},

	["models/ccz/cop3.mdl"] = {
		eyes = {
			pos = Vector(0.5,-0.2,-0.5),
			ang = Angle(-7,2.5,0),
			scale = Vector(1,1,1)
		},
		["models/grinchfox/head_wear/eyecover.mdl"] = {
			scale = Vector(0.93,1,1),
			pos = Vector(0,0.15,0)
		},
		["models/tallmancor/hatnx/boroda.mdl"] = {
			pos = Vector(0.2,0,0.2)
		},
		["models/donial/head_wear/colorglasses.mdl"] = {
			pos = Vector(-0.46496105194091797, 0.15385742485523224, 0.41368389129638672),
			ang = Angle(6.3460912704467773, -1.580230712890625, -1.1217195987701416),
			scale = Vector(1, 1, 1),
		},
		["models/donial/head_wear/snowglasses.mdl"] = {
			pos = Vector(-0.46496105194091797, 0.15385742485523224, 0.41368389129638672),
			ang = Angle(6.3460912704467773, -1.580230712890625, -1.1217195987701416),
			scale = Vector(1, 1, 1),
		},
	},

	["models/ccz/cop4.mdl"] = {
		eyes = {
			pos = Vector(0.25,0,-0.3),
			ang = Angle(-5,0,0),
			scale = Vector(1.02,1.05,1)
		},
		["models/grinchfox/head_wear/eyecover.mdl"] = {
			scale = Vector(0.95,0.98,1),
			pos = Vector(0.15,0.1,0)
		},
		["models/donial/head_wear/colorglasses.mdl"] = {
			pos = Vector(-0.30041027069091797, 0.1923828125, 0.11653876304626465),
			ang = Angle(4.4139523506164551, -1.7877883911132812, -1.4331995248794556),
			scale = Vector(1, 1, 1),
		},
		["models/donial/head_wear/snowglasses.mdl"] = {
			pos = Vector(-0.30041027069091797, 0.1923828125, 0.11653876304626465),
			ang = Angle(4.4139523506164551, -1.7877883911132812, -1.4331995248794556),
			scale = Vector(1, 1, 1),
		},
	},

	["models/ccz/cop7.mdl"] = {
		eyes = {
			pos = Vector(0.3,0,0.1),
			ang = Angle(0,1,0),
			scale = Vector(1.05,0.99,1.01)
		},
		["models/grinchfox/head_wear/eyecover.mdl"] = {
			scale = Vector(0.95,1,1),
			pos = Vector(-0.2,0.1,0)
		},
	},

	["models/ccz/cop9.mdl"] = {
		eyes = {
			pos = Vector(0.16,-0.15,0),
			ang = Angle(-2,2,0),
			scale = Vector(1.06,1.05,1)
		},
		["models/grinchfox/head_wear/eyecover.mdl"] = {
			scale = Vector(0.95,1,1),
			pos = Vector(-0.1,0.08,0)
		},
	},

	["models/ccz/femalecop2.mdl"] = {
		bones = table.Copy(pretty_bones_for_women_neck),
		eyes = {
			pos = Vector(-0.4,0.45,0.2),
			ang = Angle(0,1,0),
			scale = Vector(1.1,1.15,1)
		},
		["models/grinchfox/head_wear/sunglasses.mdl"] = {
			pos = Vector(0,0,0),
			ang =  Angle(0,0,0),
			scale = Vector(1,0.91,1)
		},
		["models/grinchfox/head_wear/fancyglasses2.mdl"] = {
			pos = Vector(0.4,0,0),
			ang =  Angle(0,1,0),
			scale = Vector(0.9,0.82,1)
		},
		["models/grinchfox/head_wear/fancyglasses3.mdl"] = {
			pos = Vector(0.7,0,0),
			ang =  Angle(0,1,0),
			scale = Vector(0.9,0.82,1)
		},
		["models/grinchfox/head_wear/hat1.mdl"] = {
			pos = Vector(0,0,0),
			ang =  Angle(0,1,0),
			scale = Vector(0.9,0.82,1)
		},
		["models/grinchfox/head_wear/eyecover.mdl"] = {
			scale = Vector(0.9,0.8,1),
			pos = Vector(0.15,0,0)
		},
		["models/grinchfox/head_wear/smokingpipe_monkey.mdl"] = {
			pos = Vector(0,0,0.2)
		},
		["models/tallmancor/hatnx/boroda.mdl"] = {
			pos = Vector(0.2, 0.6, 0.2)
		},
		["models/donial/head_wear/colorglasses.mdl"] = {
			pos = Vector(-0.66774415969848633, -0.15361326932907104, -7.8678131103515625e-06),
			ang = Angle(0, 0, 0),
			scale = Vector(1, 1, 1),
		},
		["models/donial/head_wear/snowglasses.mdl"] = {
			pos = Vector(-0.66774415969848633, -0.15361326932907104, -7.8678131103515625e-06),
			ang = Angle(0, 0, 0),
			scale = Vector(1, 1, 1),
		},
	},

	-- prem
	["models/joshers/badasses/playermodels/grigori_closed.mdl"] = {
		bones = table.Copy(pretty_bones_for_wear),
		eyes = {
			pos = Vector(-0.7, 0.1, 0.9),
			ang = Angle(0,0,0),
			scale = Vector(1.05,1.15,1.05)
		},
		["models/grinchfox/head_wear/baseballhat.mdl"] = {
			pos = Vector(0.6,0,-0.6),
			ang =  Angle(-10,0,0),
			scale = Vector(0.9,0.9,1)
		},
		["models/grinchfox/head_wear/caphat.mdl"] = {
			pos = Vector(0.6,0,-0.6),
			ang =  Angle(-10,0,0),
			scale = Vector(0.9,0.9,1)
		},
		["models/grinchfox/head_wear/gangwrap.mdl"] = {
			pos = Vector(-0.5,-0.1,-0.2),
			ang =  Angle(0,0,0),
			scale = Vector(1.1,1.1,1.1)
		},
	},

	["models/joshers/badasses/playermodels/gman_closed.mdl"] = {
		eyes = {
			pos = Vector(0.2,-0.2,0.05),
			ang = Angle(0,2,0),
			scale = Vector(1,1,1.05)
		},
		["models/grinchfox/head_wear/baseballhat.mdl"] = {
			pos = Vector(1.5,-0.1,-0.5),
			ang =  Angle(-20,0,0),
			scale = Vector(1,1.02,1.1)
		},
		["models/grinchfox/head_wear/caphat.mdl"] = {
			pos = Vector(1.5,-0.1,-0.5),
			ang =  Angle(-20,0,0),
			scale = Vector(1,1.02,1.1)
		},
		["models/grinchfox/head_wear/eyecover.mdl"] = {
			scale = Vector(0.95,0.93,1),
			pos = Vector(0.13,0.05,-0.2)
		},
		["models/tallmancor/hatnx/boroda.mdl"] = {
			pos = Vector(0.5,0,0.5)
		},
	},

	["models/joshers/badasses/playermodels/breen_closed.mdl"] = {
		eyes = {
			pos = Vector(-0.4, 0, -0.4),
			ang = Angle(-4,0,0),
			scale = Vector(1,1.04,1)
		},
		["models/grinchfox/head_wear/paperbaghat.mdl"] = {
			pos = Vector(0.6,0,0),
			ang =  Angle(0,0,0),
			scale = Vector(1,1,1)
		},
		["models/grinchfox/head_wear/baseballhat.mdl"] = {
			pos = Vector(0,-0.07,0),
			ang =  Angle(0,0,0),
			scale = Vector(0.95,0.98,1.05)
		},
		["models/grinchfox/head_wear/caphat.mdl"] = {
			pos = Vector(0,-0.07,0),
			ang =  Angle(0,0,0),
			scale = Vector(0.95,0.98,1.05)
		},
		["models/grinchfox/head_wear/eyecover.mdl"] = {
			scale = Vector(0.95,1,1),
			pos = Vector(0.1,0,0)
		},
		["models/tallmancor/hatnx/boroda.mdl"] = {
			pos = Vector(-0.5,-0.2,-0.1)
		},
		["models/grinchfox/head_wear/sunglasses.mdl"] = {
			pos = Vector(0, 0, 0),
			scale = Vector(1, 1.1, 1),
		},
	},

	["models/joshers/badasses/playermodels/barney_closed.mdl"] = {
		bones = table.Copy(pretty_bones_for_wear),
		eyes = {
			pos = Vector(0.1,0,-0.1),
			ang = Angle(0,0,0),
			scale = Vector(1,1.03,1.1)
		},
		["models/grinchfox/head_wear/baseballhat.mdl"] = {
			pos = Vector(1,-0.1,-0.5),
			ang =  Angle(-20,0,0),
			scale = Vector(1.1,1.03,1.1)
		},
		["models/grinchfox/head_wear/caphat.mdl"] = {
			pos = Vector(1,-0.1,-0.5),
			ang =  Angle(-20,0,0),
			scale = Vector(1.1,1.03,1.1)
		},
		["models/grinchfox/head_wear/headwrap.mdl"] = {
			pos = Vector(-0.1,-0.1,-0.5),
			ang =  Angle(0,0,0),
			scale = Vector(1.1,1.1,1.1)
		},
		["models/tallmancor/hatnx/boroda.mdl"] = {
			pos = Vector(0.5,0,0.5)
		},
		["models/donial/head_wear/colorglasses.mdl"] = {
			pos = Vector(0.039042949676513672, -0.034423828125, -0.041766643524169922),
			ang = Angle(0, 0, 0),
			scale = Vector(1, 1, 1),
		},
		["models/donial/head_wear/snowglasses.mdl"] = {
			pos = Vector(0.039042949676513672, -0.034423828125, -0.041766643524169922),
			ang = Angle(0, 0, 0),
			scale = Vector(1, 1, 1),
		},
	},

	-- Additional player models
	["models/joshers/badasses/playermodels/barney.mdl"] = {
		["models/grinchfox/head_wear/caphat.mdl"] = {
			pos = Vector(-0.27685546875, 0.0450439453125, 0.722198486328125),
			ang = Angle(-0.90341174602508545, -0.46851885318756104, 0.25410404801368713),
			scale = Vector(1.1299999952316284, 1.1100000143051147, 1),
		},
		["models/grinchfox/head_wear/christmas_hat.mdl"] = {
			pos = Vector(-0.421875, -0.08856201171875, 0.1985321044921875),
			ang = Angle(0, 0, 0),
			scale = Vector(1.0700000524520874, 1.0099999904632568, 1),
		},
		["models/grinchfox/head_wear/hat1.mdl"] = {
			pos = Vector(-0.23828125, 0.12542724609375, 7.62939453125e-06),
			ang = Angle(0, 0, 0),
			scale = Vector(1.059999942779541, 1.0199999809265137, 1),
		},
		["models/grinchfox/head_wear/tophat.mdl"] = {
			pos = Vector(-0.31103515625, 0.04803466796875, 0.2427978515625),
			ang = Angle(0, 0, 0),
			scale = Vector(1.0499999523162842, 1, 1),
		},
	},

	["models/joshers/badasses/playermodels/breen.mdl"] = {
		["models/donial/head_wear/colorglasses.mdl"] = {
			pos = Vector(-0.40490245819091797, 0.070556640625, -0.16942310333251953),
			ang = Angle(2.6703048206400126e-05, -2.168975830078125, 2.4059869247139432e-05),
			scale = Vector(1, 1, 1),
		},
		["models/donial/head_wear/snowglasses.mdl"] = {
			pos = Vector(-0.40490245819091797, 0.070556640625, -0.16942310333251953),
			ang = Angle(2.6703048206400126e-05, -2.168975830078125, 2.4059869247139432e-05),
			scale = Vector(1, 1, 1),
		},
	},

	["models/joshers/badasses/playermodels/eli.mdl"] = {
		["models/donial/head_wear/colorglasses.mdl"] = {
			pos = Vector(-0.72179698944091797, -0.09356689453125, 0.49623394012451172),
			ang = Angle(0.33560791611671448, 2.288818359375e-05, 0.00035212264629080892),
			scale = Vector(1, 1, 1),
		},
		["models/donial/head_wear/snowglasses.mdl"] = {
			pos = Vector(-0.72179698944091797, -0.09356689453125, 0.49623394012451172),
			ang = Angle(0.33560791611671448, 2.288818359375e-05, 0.00035212264629080892),
			scale = Vector(1, 1, 1),
		},
	},

	["models/joshers/badasses/playermodels/gman.mdl"] = {
		["models/donial/head_wear/colorglasses.mdl"] = {
			pos = Vector(0.17859363555908203, -0.146240234375, -1.239776611328125e-05),
			ang = Angle(0, 0, 0),
			scale = Vector(1, 1, 1),
		},
		["models/donial/head_wear/snowglasses.mdl"] = {
			pos = Vector(0.17859363555908203, -0.146240234375, -1.239776611328125e-05),
			ang = Angle(0, 0, 0),
			scale = Vector(1, 1, 1),
		},
	},

	["models/joshers/badasses/playermodels/grigori.mdl"] = {
		["models/donial/head_wear/colorglasses.mdl"] = {
			pos = Vector(-0.022822380065917969, 0.03515625, 0.85985851287841797),
			ang = Angle(0, 0, 0),
			scale = Vector(1.0499999523162842, 1, 1),
		},
		["models/donial/head_wear/snowglasses.mdl"] = {
			pos = Vector(-0.022822380065917969, 0.03515625, 0.85985851287841797),
			ang = Angle(0, 0, 0),
			scale = Vector(1.0499999523162842, 1, 1),
		},
		["models/grinchfox/head_wear/gangwrap.mdl"] = {
			pos = Vector(-1.26708984375, -0.18562011420726776, 1.0295853614807129),
			ang = Angle(0.71605700254440308, 0.00018549679953139275, 0.028050949797034264),
			scale = Vector(1.2000000476837158, 1.2879999876022339, 1.1000000238418579),
		},
		["models/grinchfox/head_wear/hat1.mdl"] = {
			pos = Vector(-0.40087890625, -0.1119384765625, 0),
			ang = Angle(0, 0, 0),
			scale = Vector(1, 1, 1),
		},
	},

	["models/joshers/badasses/playermodels/kleiner.mdl"] = {
		["models/donial/head_wear/colorglasses.mdl"] = {
			pos = Vector(-0.37853527069091797, 0.171875, 2.86102294921875e-06),
			ang = Angle(0, 0, 0),
			scale = Vector(1, 1, 1),
		},
		["models/donial/head_wear/snowglasses.mdl"] = {
			pos = Vector(-0.37853527069091797, 0.171875, 2.86102294921875e-06),
			ang = Angle(0, 0, 0),
			scale = Vector(1, 1, 1),
		},
	},

	["models/player/police.mdl"] = {
		["models/donial/head_wear/colorglasses.mdl"] = {
			pos = Vector(0.53064441680908203, 0.01031494140625, -1.239776611328125e-05),
			ang = Angle(0, 0, 0),
			scale = Vector(1.1000000238418579, 1.1000000238418579, 1),
		},
		["models/donial/head_wear/snowglasses.mdl"] = {
			pos = Vector(0.6826171875, 0.04541015625, -3.0994415283203125e-06),
			ang = Angle(0, 0, 0),
			scale = Vector(1.1000000238418579, 1, 1),
		},
		["models/grinchfox/head_wear/caphat.mdl"] = {
			pos = Vector(-1.83056640625, -0.0810546875, 1.3154449462890625),
			ang = Angle(9.3889923095703125, -0.023261919617652893, -0.2838766872882843),
			scale = Vector(1.0499999523162842, 1.0900000333786011, 1),
		},
		["models/grinchfox/head_wear/christmas_hat.mdl"] = {
			pos = Vector(-1.0498046875, 0.029052734375, 0.16349029541015625),
			ang = Angle(2.1412019729614258, 0.0011162346927449107, 0.059230785816907883),
			scale = Vector(1.1000000238418579, 1, 1),
		},
		["models/grinchfox/head_wear/dealglasses_fix.mdl"] = {
			pos = Vector(0.74277353286743164, 0.03369140625, -9.059906005859375e-06),
			ang = Angle(0, 0, 0),
			scale = Vector(1, 1.1399999856948853, 1),
		},
		["models/grinchfox/head_wear/fancyglasses2.mdl"] = {
			pos = Vector(0.67167973518371582, 0.06134033203125, 0),
			ang = Angle(4.7679282033641357e-06, -1.0681322813034058, -5.4880565585335717e-06),
			scale = Vector(1, 1.1499999761581421, 1),
		},
		["models/grinchfox/head_wear/fancyglasses4.mdl"] = {
			pos = Vector(0.82470703125, 0.008056640625, -7.62939453125e-06),
			ang = Angle(0, 0, 0),
			scale = Vector(1, 1.2000000476837158, 1),
		},
		["models/grinchfox/head_wear/fancyglasses5.mdl"] = {
			pos = Vector(0.53369140625, -0.028778076171875, -7.62939453125e-06),
			ang = Angle(0, 0, 0),
			scale = Vector(1, 1.1000000238418579, 1),
		},
		["models/grinchfox/head_wear/hat1.mdl"] = {
			pos = Vector(-1.38916015625, 0.01318359375, 0.8965606689453125),
			ang = Angle(1.5244771242141724, -0.00058055808767676353, -0.045690510421991348),
			scale = Vector(1.1000000238418579, 1, 1),
		},
		["models/grinchfox/head_wear/stereoglasses.mdl"] = {
			pos = Vector(0.92041015625, 0.031890869140625, -9.059906005859375e-06),
			ang = Angle(0, 0, 0),
			scale = Vector(1, 1.1299999952316284, 1),
		},
		["models/grinchfox/head_wear/sunglasses.mdl"] = {
			pos = Vector(0.87646484375, -0.086090087890625, -3.0994415283203125e-06),
			ang = Angle(0, 0, 0),
			scale = Vector(1, 1.2999999523162842, 1),
		},
		["models/grinchfox/head_wear/tophat.mdl"] = {
			pos = Vector(-1.1494140625, -0.07275390625, 0.84853363037109375),
			ang = Angle(0.36778205633163452, 0.0065859323367476463, -0.39391130208969116),
			scale = Vector(1.0499999523162842, 1, 1),
		},
	},

	["models/player/swat.mdl"] = {
		["models/donial/head_wear/colorglasses.mdl"] = {
			pos = Vector(1.179326057434082, -0.199951171875, 0.84124279022216797),
			ang = Angle(0, 0, 0),
			scale = Vector(1, 1, 1),
		},
		["models/donial/head_wear/snowglasses.mdl"] = {
			pos = Vector(1.179326057434082, -0.199951171875, 0.84124279022216797),
			ang = Angle(0, 0, 0),
			scale = Vector(1, 1, 1),
		},
	},
}

-- nxpm
fixup["models/nxserv/player/female_01.mdl"] = fixup["models/player/group01/female_01.mdl"]
fixup["models/nxserv/player/female_02.mdl"] = fixup["models/player/group01/female_02.mdl"]
fixup["models/nxserv/player/female_03.mdl"] = fixup["models/player/group01/female_03.mdl"]
fixup["models/nxserv/player/female_04.mdl"] = fixup["models/player/group01/female_04.mdl"]
fixup["models/nxserv/player/female_06.mdl"] = fixup["models/player/group01/female_06.mdl"]
fixup["models/nxserv/player/female_07.mdl"] = fixup["models/player/group01/female_06.mdl"]
fixup["models/nxserv/player/male_05.mdl"] = fixup["models/player/group01/male_05.mdl"]

-- evocity police
-- what the fuck happened to these models??
fixup["models/ccz/femalecop1.mdl"] = table.Copy(fixup["models/player/group01/female_02.mdl"])
fixup["models/ccz/femalecop1.mdl"]["models/tallmancor/hatnx/boroda.mdl"] = {
	pos = Vector(0.2, 0.25, 0.1)
}
fixup["models/ccz/femalecop1.mdl"].eyes.pos = Vector(0.2,0.25,0.1)


-- prem
fixup["models/joshers/badasses/playermodels/kleiner_closed.mdl"] = table.Copy(fixup["models/player/kleiner.mdl"])
fixup["models/joshers/badasses/playermodels/kleiner_closed.mdl"].eyes.pos = Vector(-0.9, 0.1, 0.4)

----

local function LinkAdjustments(source_model, target_model)
	for playermodel, adjustments in pairs(fixup) do
		if adjustments[source_model] and not adjustments[target_model] then
			adjustments[target_model] = adjustments[source_model]
		end
	end
end

LinkAdjustments("models/grinchfox/head_wear/headwrap.mdl", "models/grinchfox/head_wear/gangwrap.mdl")

function nxshop.addPlayerAttachmentFixup( model, data )
	fixup[model]=data
end

-- table.Copy shares Vector/Angle userdata; editor overlays may edit individual axes.
local function copyAdjustment(value)
	if isvector(value) then return Vector(value) end
	if isangle(value) then return Angle(value) end
	if not istable(value) then return value end
	local copy = {}
	for key, entry in pairs(value) do copy[key] = copyAdjustment(entry) end
	return copy
end

-- Shared with gameplay fixups. Treat the registry and its entries as read-only.
nxshop.boneFitPresets = {
	pretty_bones_for_css_models = pretty_bones_for_css_models,
	pretty_bones_for_wear = pretty_bones_for_wear,
	pretty_bones_for_women_neck_boobies = pretty_bones_for_women_neck_boobies,
	pretty_bones_for_women_neck = pretty_bones_for_women_neck,
}

function nxshop.getPlayerBoneFitPreset(model)
	local source = fixup[model]
	if not source or not source.bones then return end
	for name, bones in pairs(nxshop.boneFitPresets) do
		if source.bones == bones then return name end
	end
end

function nxshop.copyPlayerAttachmentFixup(model, presetName)
	local preset = nxshop.boneFitPresets[presetName]
	if not preset then return copyAdjustment(fixup[model]) or {} end

	local copy = {bones = copyAdjustment(preset)}
	for key, entry in pairs(fixup[model] or {}) do
		if key ~= "bones" then copy[key] = copyAdjustment(entry) end
	end
	return copy
end

function nxshop.resolveFollowBoneFit(item, fit)
	-- An explicit false disables a catalog followBone for just this player model.
	if fit and fit.followBone ~= nil then return fit.followBone and fit or nil end
	return item.followBone and item or nil
end

local _a1 = Angle()
local _v1 = Vector(1,1,1)
local _v0 = Vector()
function nxshop.ResetBoneMods( ent )
	for i=0, ent:GetBoneCount() do
		ent:ManipulateBoneAngles(i, _a1)
		ent:ManipulateBoneScale(i, _v1)
		ent:ManipulateBonePosition(i, _v0)
	end
end

function nxshop.ApplyBoneMods( ent, list )
	for bonename, tbl in pairs( list ) do
		local bid = ent:LookupBone( bonename )
		if bid then
			if tbl.scale then
				ent:ManipulateBoneScale( bid, type(tbl.scale) == "number" and Vector(tbl.scale,tbl.scale,tbl.scale) or tbl.scale )
			end
			if tbl.pos then	ent:ManipulateBonePosition( bid, tbl.pos ) end
			if tbl.ang then	ent:ManipulateBoneAngles( bid, tbl.ang ) end
		end
	end
end

function nxshop.attachHat(pl, hat, item, active, modelFixup)
	local playerModel = pl:GetModel()
	local fu = modelFixup or fixup[playerModel]
	local fit = fu and fu[item.model]
	local boneFit = nxshop.resolveFollowBoneFit(item, fit)
	if boneFit then
		if hat.nxshopBoneFit == boneFit and hat.nxshopBoneFitModel == playerModel and hat:GetParent() == pl then return end
		local bone = pl:LookupBone(boneFit.followBone)
		if bone then
			nxshop.ResetBoneMods(hat)
			hat:RemoveEffects(EF_BONEMERGE)
			hat:FollowBone(pl, bone)
			hat:SetLocalPos(boneFit.pos or _v0)
			hat:SetLocalAngles(boneFit.ang or _a1)
			hat.nxshopBoneFit = boneFit
			hat.nxshopBoneFitModel = playerModel
			return
		end
	end

	if hat.nxshopBoneFit then
		hat:FollowBone(NULL, 0)
		hat:SetLocalPos(_v0)
		hat:SetLocalAngles(_a1)
		hat.nxshopBoneFit = nil
		hat.nxshopBoneFitModel = nil
	end

	nxshop.ResetBoneMods( hat )
	if item.bonemerge then
		hat:SetParent(pl)
		hat:AddEffects(EF_BONEMERGE)
		if fu and fu.bones then nxshop.ApplyBoneMods( hat, fu.bones ) end
		return
	end

	local attname = item.attachment or "eyes"
	local id = pl:LookupAttachment(attname)
	if not id or id <= 0 then
		return
	end

	if active then
		local att = pl:GetAttachment(id)
		--hat:SetParent(pl)
		hat:SetRenderOrigin(att.Pos)
		hat:SetRenderAngles(att.Ang)
	else
		hat:SetParent(pl, id)
		hat:SetLocalPos(Vector())
		hat:SetLocalAngles(Angle())
	end

	if not hat.matrix then
		local lpos = (item.pos or Vector()) + vector_up * (css_guys[pl:GetModel()] and 1 or 0)
		local lang = item.ang or Angle(0, 0, 0)
		local lscale = isvector(item.scale) and item.scale or Vector(1,1,1)
		if fu then
			local fuatt = fu[attname] -- fixup of attachment
			if fuatt then
				lpos = fuatt.pos and (lpos + fuatt.pos) or lpos
				lang = fuatt.ang and (lang + fuatt.ang) or lang
				lscale = fuatt.scale and (lscale * fuatt.scale) or lscale
			end
			if fit then
				lpos = fit.pos and (lpos + fit.pos) or lpos
				lang = fit.ang and (lang + fit.ang) or lang
				lscale = fit.scale and (lscale * fit.scale) or lscale
			end
		end

		hat.matrix = Matrix()
		hat.matrix:Identity()
		local scale = (isnumber(item.scale) and item.scale or 1) + (css_guys[playerModel] and 0.1 or 0)
		hat.matrix:Translate(lpos)
		hat.matrix:Rotate(lang)
		hat.matrix:Scale(lscale * scale)
	end

	hat:EnableMatrix("RenderMultiply", hat.matrix)
end

if SERVER then return end

function CleanCSModels()
	for i, ent in pairs(ents.GetAll()) do
		if not ent.CSHats then continue end
		for k, v in next, ent.CSHats do
			if v:IsValid() then
				v:Remove()
			end
		end
	end
end

CleanCSModels()

