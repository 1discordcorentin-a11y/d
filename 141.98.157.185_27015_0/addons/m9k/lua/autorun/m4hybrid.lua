-- oink.industries
-- lua source: addons/m9k/lua/autorun/m4hybrid.lua
/*------------------------------------------------------

If you're reading this, then that mean's you've extracted this addon, probably with intentions 
of editing it for your own needs, or that you're using a legacy addon.

I have no problem with that, but you must understand that I cannot offer support for legacy addons.
If you've extracted this addon, I cannot offer any help fixing problems that come up. It's impossible
to know what you've changed, and thus impossible to know what to fix.

"But Bob!" you might say. "I only changed one thing!" 

Well, that's a shame. Everybody is going to say this, and I know that some of those people will be
lying to me. The only thing I can do is to refuse support to everyone using legacy addons.

So, by using a legacy addon, you accept the fact that I cannot help fix anything that might be broken.

I know it's tough love, but that's the way it's got to be.

------------------------------------------------------*/
local icol = Color( 255, 255, 255, 255 ) 
if CLIENT then

	killicon.Add(  "m9k_m4hybrid",		"vgui/hud/m9k_m4hybrid", icol  )
	killicon.Add(  "m9k_m4hybrid2",		"vgui/hud/m9k_m4hybrid2", icol  )
end

//AN-94
sound.Add({
	name = 			"Weapon_M4A1.ads_up",
	channel = 		CHAN_USER_BASE+10,
	volume = 		1.0,
	sound = 			"weapons/m4a12/ads_up.wav"
})
sound.Add({
	name = 			"Weapon_M4A1SHOOT",
	channel = 		CHAN_USER_BASE+10,
	volume = 		1.0,
	sound = 			"weapons/m4a12/m4a1_unsil-2.wav"
})
sound.Add({
	name = 			"Weapon_M4A1.boltback",
	channel = 		CHAN_USER_BASE+10,
	volume = 		1.0,
	sound = 			"weapons/m4a12/boltback.wav"
})

sound.Add({
	name = 			"Weapon_M4A1.boltforward",
	channel = 		CHAN_ITEM,
	volume = 		1.0,
	sound = 			"weapons/m4a12/boltforward.wav"
})

sound.Add({
	name = 			"Weapon_M4A1.cloth",
	channel = 		CHAN_ITEM,
	volume = 		1.0,
	sound = 			"weapons/m4a12/cloth.wav"
})


sound.Add({
	name = 			"Weapon_M4A1.empty_start",
	channel = 		CHAN_ITEM,
	volume = 		1.0,
	sound = 			"weapons/m4a12/empty_start.wav"
})

sound.Add({
	name = 			"Weapon_M4A1.end_detach",
	channel = 		CHAN_ITEM,
	volume = 		1.0,
	sound = 			"weapons/m4a12/end_detach.wav"
})

sound.Add({
	name = 			"Weapon_M4A1.end_reload",
	channel = 		CHAN_ITEM,
	volume = 		1.0,
	sound = 			"weapons/m4a12/end_reload.wav"
})

//AMD 65
sound.Add({
	name = 			"Weapon_M4A1.fast_start",
	channel = 		CHAN_USER_BASE+10,
	volume = 		1.0,
	sound = 			"weapons/m4a12/fast_start.wav"
})


sound.Add({
	name = 			"Weapon_M4A1.fold",
	channel = 		CHAN_ITEM,
	volume = 		1.0,
	sound = 			"weapons/m4a12/fold.wav"
})

//tavor
sound.Add({
	name = 			"Weapon_M4A1.laser",
	channel = 		CHAN_USER_BASE+10,
	volume = 		1.0,
	sound = 			"weapons/m4a12/laser.wav"
})


sound.Add({
	name = 			"Weapon_M4A1.magin",
	channel = 		CHAN_ITEM,
	volume = 		1.0,
	sound = 			"weapons/m4a12/magin.wav"
})


sound.Add({
	name = 			"Weapon_M4A1.maginsert",
	channel = 		CHAN_ITEM,
	volume = 		1.0,
	sound = 			"weapons/m4a12/maginsert.wav"
})

sound.Add({
	name = 			"Weapon_M4A1.magout",
	channel = 		CHAN_ITEM,
	volume = 		1.0,
	sound = 			"weapons/m4a12/magout.wav"
})

sound.Add({
	name = 			"Weapon_M4A1.end_reload",
	channel = 		CHAN_ITEM,
	volume = 		1.0,
	sound = 			"weapons/m4a12/end_reload.wav"
})

//AMD 65
sound.Add({
	name = 			"Weapon_M4A1.raise_first_up",
	channel = 		CHAN_USER_BASE+10,
	volume = 		1.0,
	sound = 			"weapons/m4a12/raise_first_up.wav"
})


sound.Add({
	name = 			"Weapon_M4A1.raise_v2",
	channel = 		CHAN_ITEM,
	volume = 		1.0,
	sound = 			"weapons/m4a12/raise_v2.wav"
})

//tavor
sound.Add({
	name = 			"Weapon_M4A1.reach",
	channel = 		CHAN_USER_BASE+10,
	volume = 		1.0,
	sound = 			"weapons/m4a12/reach.wav"
})

sound.Add({
	name = 			"Weapon_M4A1.reload_arm",
	channel = 		CHAN_ITEM,
	volume = 		1.0,
	sound = 			"weapons/m4a12/reload_arm.wav"
})

//AMD 65
sound.Add({
	name = 			"Weapon_M4A1.slapmag",
	channel = 		CHAN_USER_BASE+10,
	volume = 		1.0,
	sound = 			"weapons/m4a12/slapmag.wav"
})


sound.Add({
	name = 			"Weapon_M4A1.tilt",
	channel = 		CHAN_ITEM,
	volume = 		1.0,
	sound = 			"weapons/m4a12/tilt.wav"
})
