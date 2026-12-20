-- oink.industries
-- lua source: addons/m9k/lua/autorun/l96.lua
if CLIENT then
	local hudcolor = Color(255, 255, 255, 255)
	killicon.Add("m9k_bo1_l96", "vgui/hud/m9k_bo1_l96", hudcolor)
end

sound.Add({
	name = 			"robotnik_bo1_l69a1.Single",			// <-- Sound Name That gets called for
	channel = 		CHAN_STATIC +10,
	volume = 		1.0,
	sound = 			"weapons/robotnik_bo1_l96a1/fire.wav"	// <-- Sound Path
})

sound.Add({
	name = 			"robotnik_bo1_l69a1.out",			
	channel = 		CHAN_ITEM,
	volume = 		1.0,
	sound = 			"weapons/robotnik_bo1_l96a1/out.wav"	
})

sound.Add({
	name = 			"robotnik_bo1_l69a1.in1",			
	channel = 		CHAN_ITEM,
	volume = 		1.0,
	sound = 			"weapons/robotnik_bo1_l96a1/in1.wav"	
})

sound.Add({
	name = 			"robotnik_bo1_l69a1.in2",			
	channel = 		CHAN_ITEM,
	volume = 		1.0,
	sound = 			"weapons/robotnik_bo1_l96a1/in2.wav"	
})

sound.Add({
	name = 			"robotnik_bo1_l69a1.pull",			
	channel = 		CHAN_ITEM,
	volume = 		1.0,
	sound = 			"weapons/robotnik_bo1_l96a1/pull.wav"	
})

sound.Add({
	name = 			"robotnik_bo1_l69a1.release",			
	channel = 		CHAN_ITEM,
	volume = 		1.0,
	sound = 			"weapons/robotnik_bo1_l96a1/release.wav"	
})

sound.Add({
	name = 			"robotnik_bo1_l69a1.deploy",			
	channel = 		CHAN_ITEM,
	volume = 		1.0,
	sound = 			"weapons/robotnik_bo1_l96a1/deploy.wav"	
})
