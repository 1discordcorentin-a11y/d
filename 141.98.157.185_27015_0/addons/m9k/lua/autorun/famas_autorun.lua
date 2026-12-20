-- oink.industries
-- lua source: addons/m9k/lua/autorun/famas_autorun.lua
local icol = Color( 255, 255, 255, 255 ) 
if CLIENT then
	killicon.Add( "m9k_bo1_fms", "vgui/hud/m9k_bo1_fms", icol )
end


sound.Add({
	name = 			"robotnik_bo1_famas.Single",			// <-- Sound Name That gets called for
	channel = 		CHAN_STATIC +10,
	volume = 		1.0,
	sound = {			"weapons/robotnik_bo1_famas/fire.wav","weapons/robotnik_bo1_famas/fire1.wav","weapons/robotnik_bo1_famas/fire2.wav","weapons/robotnik_bo1_famas/fire3.wav","weapons/robotnik_bo1_famas/fire4.wav"	// <-- Sound Path
}
})

sound.Add({
	name = 			"robotnik_bo1_famas.out",			
	channel = 		CHAN_ITEM,
	volume = 		1.0,
	sound = 			"weapons/robotnik_bo1_famas/out.wav"	
})

sound.Add({
	name = 			"robotnik_bo1_famas.in1",			
	channel = 		CHAN_ITEM,
	volume = 		1.0,
	sound = 			"weapons/robotnik_bo1_famas/in1.wav"	
})

sound.Add({
	name = 			"robotnik_bo1_famas.in2",			
	channel = 		CHAN_ITEM,
	volume = 		1.0,
	sound = 			"weapons/robotnik_bo1_famas/in2.wav"	
})

sound.Add({
	name = 			"robotnik_bo1_famas.pull",			
	channel = 		CHAN_ITEM,
	volume = 		1.0,
	sound = 			"weapons/robotnik_bo1_famas/pull.wav"	
})

sound.Add({
	name = 			"robotnik_bo1_famas.deploy",			
	channel = 		CHAN_ITEM,
	volume = 		1.0,
	sound = 			"weapons/robotnik_bo1_famas/deploy.wav"	
})


