-- oink.industries
-- lua source: addons/m9k/lua/autorun/waw_mp40.lua
local icol = Color( 255, 255, 255, 255 ) 
if CLIENT then
	killicon.Add(  "m9k_waw_mp40", 	"vgui/hud/m9k_waw_mp40", icol )
end

sound.Add({
	name = 			"waw_mp40_new.Single",			// <-- Sound Name That gets called for
	channel = 		CHAN_STATIC +10,
	volume = 		1.0,
	sound = 			"weapons/waw_mp40_new/fire.wav"	// <-- Sound Path
})

sound.Add({
	name = 			"waw_mp40_new.out",			
	channel = 		CHAN_ITEM,
	volume = 		1.0,
	sound = 			"weapons/waw_mp40_new/out.wav"	
})

sound.Add({
	name = 			"waw_mp40_new.in1",			
	channel = 		CHAN_ITEM,
	volume = 		1.0,
	sound = 			"weapons/waw_mp40_new/in1.wav"	
})

sound.Add({
	name = 			"waw_mp40_new.in2",			
	channel = 		CHAN_ITEM,
	volume = 		1.0,
	sound = 			"weapons/waw_mp40_new/in2.wav"	
})

sound.Add({
	name = 			"waw_mp40_new.pull",			
	channel = 		CHAN_ITEM,
	volume = 		1.0,
	sound = 			"weapons/waw_mp40_new/pull.wav"	
})

sound.Add({
	name = 			"waw_mp40_new.deploy1",			
	channel = 		CHAN_AUTO,
	volume = 		1.0,
	sound = 			"weapons/waw_mp40_new/deploy1.wav"	
})

sound.Add({
	name = 			"waw_mp40_new.deploy2",			
	channel = 		CHAN_AUTO,
	volume = 		1.0,
	sound = 			"weapons/waw_mp40_new/deploy2.wav"	
})
