-- oink.industries
-- lua source: addons/m9k/lua/autorun/commando_autorun.lua
local icol = Color( 255, 255, 255, 255 ) 
if CLIENT then
	killicon.Add( "m9k_bo1_commando", "vgui/hud/m9k_bo1_commando", icol )
end

sound.Add({
	name = 			"robotnik_bo1_commando.Single",			// <-- Sound Name That gets called for
	channel = 		CHAN_STATIC +10,
	volume = 		1.0,
	sound = {			"weapons/robotnik_bo1_commando/fire.wav","weapons/robotnik_bo1_commando/fire1.wav","weapons/robotnik_bo1_commando/fire2.wav","weapons/robotnik_bo1_commando/fire3.wav","weapons/robotnik_bo1_commando/fire4.wav"	// <-- Sound Path
}
})

sound.Add({
	name = 			"robotnik_bo1_commando.out",			
	channel = 		CHAN_ITEM,
	volume = 		1.0,
	sound = 			"weapons/robotnik_bo1_commando/out.wav"	
})

sound.Add({
	name = 			"robotnik_bo1_commando.in",			
	channel = 		CHAN_ITEM,
	volume = 		1.0,
	sound = 			"weapons/robotnik_bo1_commando/in.wav"	
})

sound.Add({
	name = 			"robotnik_bo1_commando.catch",			
	channel = 		CHAN_ITEM,
	volume = 		1.0,
	sound = 			"weapons/robotnik_bo1_commando/catch.wav"	
})

sound.Add({
	name = 			"robotnik_bo1_commando.deploy1",			
	channel = 		CHAN_ITEM,
	volume = 		1.0,
	sound = 			"weapons/robotnik_bo1_commando/deploy1.wav"	
})

sound.Add({
	name = 			"robotnik_bo1_commando.deploy2",			
	channel = 		CHAN_AUTO,
	volume = 		1.0,
	sound = 			"weapons/robotnik_bo1_commando/deploy2.wav"	
})

sound.Add({
	name = 			"robotnik_bo1_commando.grab",			
	channel = 		CHAN_AUTO,
	volume = 		1.0,
	sound = 			"weapons/robotnik_bo1_commando/grab.wav"	
})

sound.Add({
	name = 			"robotnik_bo1_commando.Silenced",			// <-- Sound Name That gets called for
	channel = 		CHAN_STATIC +10,
	volume = 		1.0,
	sound = {			"weapons/combine_bo1_sil/silenced_00.wav","weapons/combine_bo1_sil/silenced_01.wav","weapons/combine_bo1_sil/silenced_02.wav","weapons/combine_bo1_sil/silenced_03.wav","weapons/combine_bo1_sil/silenced_04.wav"	// <-- Sound Path
}
})
