-- oink.industries
-- lua source: addons/roasts-tokens/lua/roasts-tokens/plugins/accessories/sh_adjustments.lua
local function AddAdjustment(id, model, data)
	for k, v in pairs(Tokens.Accessories.Hats) do
		if k == id then
			if !v.model_adjustments then
				v.model_adjustments = {}
			end

			v.model_adjustments[model] = data
			return
		end
	end

	for k, v in pairs(Tokens.Accessories.Masks) do
		if k == id then
			if !v.model_adjustments then
				v.model_adjustments = {}
			end

			v.model_adjustments[model] = data
			return
		end
	end
end

AddAdjustment("infected_2024", "models/player/suits/robber_tuckedtie.mdl", {offpos=Vector(4,-0.2,1.3), offang=Angle(0,11,0),scale=1})
AddAdjustment("horns_2024", "models/player/leet.mdl", {offpos=Vector(3.06,0,5.5),offang=Angle(0,-10,4.4),scale=1})
AddAdjustment('captaincap', 'models/player/kleiner.mdl', {offpos=Vector(1.19,-0.07,3.66), offang=Angle(0,18.51,4.78), scale=0.54})
AddAdjustment('doctorscap', 'models/player/kleiner.mdl', {offpos=Vector(2.23,0,3.21),offang=Angle(0,25.66,8.85),scale=0.56})
AddAdjustment('scientistcap', 'models/player/kleiner.mdl', {offpos=Vector(1.47,0,3.26),offang=Angle(0,13.68,9.07),scale=0.53})
AddAdjustment('subzero', 'models/player/soldier_stripped.mdl', {offpos=Vector(0.5,0,-0.65), offang=Angle(2,6,6), scale=0.94})
AddAdjustment("cowboy_hat", "models/player/suits/male_03_open_tie.mdl", {offpos=Vector(2.82,0,5.63),offang=Angle(0,30.42,0),scale=0.65})
AddAdjustment("wrench_mask", "models/player/lordvipes/rerc_vector/vector_cvp.mdl", {offpos=Vector(6.73,-0.61,-5.5),offang=Angle(0,17.61,2.2),scale=0.49})
AddAdjustment("frankenstein_2024", "models/player/suits/robber_tuckedtie.mdl", {offpos=Vector(5,0,1),offang=Angle(0,0,0),scale=1})
AddAdjustment("bucket_hat", "models/player/suits/robber_tuckedtie.mdl", {offpos=Vector(0.1,0,5),offang=Angle(0,0,90),scale=1.04})
AddAdjustment("hawk2_mask", "models/player/lordvipes/rerc_vector/vector_cvp.mdl", {offpos=Vector(1.55,0,-1.22),offang=Angle(0,-11.01,0),scale=1.19})
AddAdjustment("hawk2_mask", "models/ghost/bz.mdl", {offpos=Vector(1.83,0,1.83),offang=Angle(0,11.01,0),scale=1.16})
AddAdjustment("hawk2_mask", "models/player/group03m/female_04.mdl", {offpos=Vector(0,0,-1.83),offang=Angle(0,4.4,0),scale=1})
AddAdjustment("lucifier_2024", "models/ghost/bz.mdl", {offpos=Vector(5.5,-0.1,3.06),offang=Angle(0,8.81,4.4),scale=1.13})
AddAdjustment("hawk_mask", "models/player/p2_chell.mdl", {offpos=Vector(-1.83,0,-2.45),offang=Angle(0,0,0),scale=1.1})
AddAdjustment("mask_3_2", "models/ghost/bz.mdl", {offpos=Vector(0.61,0,1.83),offang=Angle(0,0,0),scale=1.06})
AddAdjustment("sun_hat", "models/player/soldier_stripped.mdl", {offpos=Vector(-3.06,0,1.83),offang=Angle(0,8.81,0),scale=0.93})
AddAdjustment("cowboy_hat", "models/player/suits/male_03_closed_coat_tie.mdl", {offpos=Vector(2.82,0,5.64),offang=Angle(0,30.42,3.38),scale=0.65})
AddAdjustment("cowboy_hat", "models/player/charple.mdl", {offpos=Vector(0,0,5.8),offang=Angle(0,10.14,0),scale=0.52})
AddAdjustment("cowboy_hat", "models/player/kleiner.mdl", {offpos=Vector(1.88,0,6.57),offang=Angle(0,30.42,0),scale=0.63})
AddAdjustment("cowboy_hat", "models/player/p2_chell.mdl", {offpos=Vector(0.94,0,6.6),offang=Angle(0,16.9,0),scale=0.6})
AddAdjustment("gang_helmet_12", "models/player/soldier_stripped.mdl", {offpos=Vector(-0.61,0,1.22),offang=Angle(8.81,8.81,-2.2),scale=0.91})
AddAdjustment("gang_helmet_12", "models/player/suits/robber_shirt_2.mdl", {offpos=Vector(1.53,0,3.57),offang=Angle(0,-1.84,0),scale=0.87})
AddAdjustment("devil_2024", "models/half-dead/gopniks/extra/playermodelonly.mdl", {offpos=Vector(2.5,0,3),offang=Angle(0,2,0),scale=1})
AddAdjustment("tsuchikage", "models/player/charple.mdl", {offpos=Vector(0,0,-67.82),offang=Angle(0,0,0),scale=1})
AddAdjustment("nose_2024", "models/player/suits/male_05_open_tie.mdl", {offpos=Vector(3.1,0,2.96),offang=Angle(0,0,0),scale=1})
AddAdjustment("oni", "models/player/suits/male_04_open_tie.mdl", {offpos=Vector(1.83,0,0),offang=Angle(0,19.82,6.61),scale=1.18})
AddAdjustment("striped_beanie2", "models/player/suits/male_04_open_tie.mdl", {offpos=Vector(1.7,-0.3,4),offang=Angle(5,30,0),scale=1.05})
AddAdjustment("bucket_hat", "models/player/suits/robber_shirt_2.mdl", {offpos=Vector(0.21,0,4.28),offang=Angle(0,0,90.28),scale=1.07})
AddAdjustment("mario_64", "models/ghost/bz.mdl", {offpos=Vector(1.83,0,4.28),offang=Angle(0,0,0),scale=0.65})
AddAdjustment("payday_veryhardskull", "models/player/group01/male_07.mdl", {offpos=Vector(3.67,0,2.45),offang=Angle(0,8.81,0),scale=0.9})
AddAdjustment("makerscap", "models/player/soldier_stripped.mdl", {offpos=Vector(1,0,1.83),offang=Angle(4.4,22.02,0),scale=0.56})
AddAdjustment("subzero", "models/player/p2_chell.mdl", {offpos=Vector(0.7,0.1,0),offang=Angle(4.4,0,2.2),scale=1})
AddAdjustment("oni", "models/player/charple.mdl", {offpos=Vector(-0.61,0,0),offang=Angle(0,0,0),scale=1.15})
AddAdjustment("cap6", "models/ghost/bz.mdl", {offpos=Vector(0.61,0,6.12),offang=Angle(0,0,0),scale=1})
AddAdjustment("makerscap", "models/player/guerilla.mdl", {offpos=Vector(1.83,0,3.67),offang=Angle(0,19.82,0),scale=0.67})
AddAdjustment("subzero", "models/player/suits/male_01_shirt_tie.mdl", {offpos=Vector(1.8,-0.25,0),offang=Angle(0,8,0),scale=1.05})
AddAdjustment("makerscap", "models/player/breen.mdl", {offpos=Vector(1.22,0,2.45),offang=Angle(0,19.82,0),scale=0.58})
AddAdjustment("flat_cap", "models/player/suits/robber_open.mdl", {offpos=Vector(0,0.25,5.25),offang=Angle(10,0,0),scale=1})
AddAdjustment("bandana", "models/player/suits/robber_shirt_2.mdl", {offpos=Vector(2.3,-0.1,-0.4),offang=Angle(0,-4.74,0),scale=1})
AddAdjustment("clownhair", "models/player/suits/male_06_shirt.mdl", {offpos=Vector(0.83,-0.28,4.45),offang=Angle(2,0,1),scale=0.75})
AddAdjustment("payday_hardskull", "models/player/suits/robber_tuckedtie.mdl", {offpos=Vector(4.28,0,2.45),offang=Angle(0,6.61,6.61),scale=1})
AddAdjustment("samuraicap", "models/kuma96/joshuagraham/joshuagraham_pm.mdl", {offpos=Vector(0,-0.15,1.28),offang=Angle(0,0,0),scale=0.7})
AddAdjustment("santa_hat", "models/player/charple.mdl", {offpos=Vector(-0.8,0,3.67),offang=Angle(0,0,0),scale=0.7})
AddAdjustment("fox_mask", "models/kuma96/joshuagraham/joshuagraham_pm.mdl", {offpos=Vector(-1.42,0,2.48),offang=Angle(0,0,0),scale=1.04})
AddAdjustment("twd_sheriff_hat", "models/player/p2_chell.mdl", {offpos=Vector(0,0,3.67),offang=Angle(0,0,90),scale=1})
AddAdjustment("frog_beanie", "models/player/formula_exe/formula_exe.mdl", {offpos=Vector(0.44,0,6.71),offang=Angle(0,9.2,0),scale=0.62})
AddAdjustment("santa_hat", "models/johndoe_pm.mdl", {offpos=Vector(0,0,6.12),offang=Angle(0,0,0),scale=0.85})
AddAdjustment("goldcap", "models/player/p2_chell.mdl", {offpos=Vector(1.22,0,2.6),offang=Angle(0,11.01,0),scale=0.6})
AddAdjustment("goldcap", "models/player/alyx.mdl", {offpos=Vector(1.22,0,3.06),offang=Angle(0,11.01,0),scale=0.6})
AddAdjustment("freddy_mask", "models/player/mossman.mdl", {offpos=Vector(0,0,-2.19),offang=Angle(1.58,0,92.95),scale=0.69})
AddAdjustment("cap7", "models/player/formula_exe/formula_exe.mdl", {offpos=Vector(1.83,0,3.6),offang=Angle(6.61,4.4,-4.4),scale=1.05})
AddAdjustment("cowboy_hat", "models/player/breen.mdl", {offpos=Vector(1.83,0,5.5),offang=Angle(0,22.02,0),scale=0.72})
AddAdjustment("twd_sheriff_hat", "models/player/group03m/male_03.mdl", {offpos=Vector(0,0,6),offang=Angle(0,0,90),scale=1.05})
AddAdjustment("rope_bag_2025", "models/johndoe_pm.mdl", {offpos=Vector(2,0,2),offang=Angle(0,0,0),scale=0.8})
AddAdjustment("gang_lego_head", "models/player/combine_soldier.mdl", {offpos=Vector(1.45,0,3.06),offang=Angle(0.36,1,0),scale=1.09})
AddAdjustment("flat_cap", "models/player/suits/male_04_open_tie.mdl", {offpos=Vector(0,0.19,5.31),offang=Angle(0,2.12,5.77),scale=1.07})
AddAdjustment("waluigicap", "models/player/group01/female_02.mdl", {offpos=Vector(2.45,0,1.83),offang=Angle(0,15.41,0),scale=0.54})





