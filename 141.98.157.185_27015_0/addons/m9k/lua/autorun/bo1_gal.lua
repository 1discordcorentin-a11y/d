-- oink.industries
-- lua source: addons/m9k/lua/autorun/bo1_gal.lua
if CLIENT then
	local hudcolor = Color(255, 255, 255, 255)
	killicon.Add("m9k_bo1_gal", "vgui/hud/m9k_bo1_gal", hudcolor)
end

sound.Add({
	name = 			"robotnik_bo1_galil.Single",			// <-- Sound Name That gets called for
	channel = 		CHAN_STATIC +10,
	volume = 		1.0,
	sound = {			"weapons/robotnik_bo1_galil/fire.wav","weapons/robotnik_bo1_galil/fire1.wav","weapons/robotnik_bo1_galil/fire2.wav","weapons/robotnik_bo1_galil/fire3.wav","weapons/robotnik_bo1_galil/fire4.wav"	// <-- Sound Path
}
})

sound.Add({
	name = 			"robotnik_bo1_galil.out",			
	channel = 		CHAN_ITEM,
	volume = 		1.0,
	sound = 			"weapons/robotnik_bo1_galil/out.wav"	
})

sound.Add({
	name = 			"robotnik_bo1_galil.in1",			
	channel = 		CHAN_AUTO,
	volume = 		1.0,
	sound = 			"weapons/robotnik_bo1_galil/in1.wav"	
})

sound.Add({
	name = 			"robotnik_bo1_galil.in2",			
	channel = 		CHAN_AUTO,
	volume = 		1.0,
	sound = 			"weapons/robotnik_bo1_galil/in2.wav"	
})

sound.Add({
	name = 			"robotnik_bo1_galil.pull",			
	channel = 		CHAN_ITEM,
	volume = 		1.0,
	sound = 			"weapons/robotnik_bo1_galil/pull.wav"	
})

sound.Add({
	name = 			"robotnik_bo1_galil.deploy2",			
	channel = 		CHAN_ITEM,
	volume = 		1.0,
	sound = 			"weapons/robotnik_bo1_galil/deploy2.wav"	
})

sound.Add({
	name = 			"robotnik_bo1_galil.deploy1",			
	channel = 		CHAN_ITEM,
	volume = 		1.0,
	sound = 			"weapons/robotnik_bo1_galil/deploy1.wav"	
})
