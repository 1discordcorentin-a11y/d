-- oink.industries
-- lua source: addons/m9k/lua/autorun/bo1_spc.lua
if CLIENT then
	local hudcolor = Color(255, 255, 255, 255)
	killicon.Add("m9k_bo1_spc", "vgui/hud/m9k_bo1_spc", hudcolor)
end

sound.Add({
	name = 			"robotnik_bo1_spectre.Single",			// <-- Sound Name That gets called for
	channel = 		CHAN_STATIC +10,
	volume = 		1.0,
	sound = {			"weapons/robotnik_bo1_spectre/fire.wav","weapons/robotnik_bo1_spectre/fire1.wav","weapons/robotnik_bo1_spectre/fire2.wav","weapons/robotnik_bo1_spectre/fire3.wav","weapons/robotnik_bo1_spectre/fire4.wav"	// <-- Sound Path
}
})

sound.Add({
	name = 			"robotnik_bo1_spectre.out",			
	channel = 		CHAN_ITEM,
	volume = 		1.0,
	sound = 			"weapons/robotnik_bo1_spectre/out.wav"	
})

sound.Add({
	name = 			"robotnik_bo1_spectre.in1",			
	channel = 		CHAN_ITEM,
	volume = 		1.0,
	sound = 			"weapons/robotnik_bo1_spectre/in1.wav"	
})

sound.Add({
	name = 			"robotnik_bo1_spectre.in2",			
	channel = 		CHAN_ITEM,
	volume = 		1.0,
	sound = 			"weapons/robotnik_bo1_spectre/in2.wav"	
})

sound.Add({
	name = 			"robotnik_bo1_spectre.pull",			
	channel = 		CHAN_ITEM,
	volume = 		1.0,
	sound = 			"weapons/robotnik_bo1_spectre/pull.wav"	
})

sound.Add({
	name = 			"robotnik_bo1_spectre.release",			
	channel = 		CHAN_ITEM,
	volume = 		1.0,
	sound = 			"weapons/robotnik_bo1_spectre/release.wav"	
})

sound.Add({
	name = 			"robotnik_bo1_spectre.deploy",			
	channel = 		CHAN_ITEM,
	volume = 		1.0,
	sound = 			"weapons/robotnik_bo1_spectre/deploy.wav"	
})
