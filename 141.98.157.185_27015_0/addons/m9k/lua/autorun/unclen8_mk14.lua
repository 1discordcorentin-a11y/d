-- oink.industries
-- lua source: addons/m9k/lua/autorun/unclen8_mk14.lua
//this part is for making kill icons
local icol = Color( 255, 255, 255, 255 ) 
if CLIENT then

killicon.Add(  "unclen8_mk14",		"vgui/hud/unclen8_mk14", icol  )
	--			weapon name			location of weapon's kill icon, I just used the hud icon
end
	
//M14 EBR
sound.Add({
	name = 			"Weapon_M14EBR.1",
	channel = 		CHAN_USER_BASE+10,
	volume = 		1.0,
	sound = 			"weapons/m14_ins/m14_ins-1.wav"
})

sound.Add({
	name =			"draw",
	channel =		CHAN_USER_BASE+10,
	volume =		1,
	sound =			"weapons/m14_ins/draw.wav"
})

sound.Add({
	name =			"boltback",
	channel =		CHAN_ITEM,
	volume =		1,
	sound =			"weapons/m14_ins/boltback.wav"
})

sound.Add({
	name =			"boltrelease",
	channel =		CHAN_ITEM,
	volume =		1,
	sound =			"weapons/m14_ins/boltrelease.wav"
})

sound.Add({
	name =			"release",
	channel =		CHAN_ITEM,
	volume =		1,
	sound =			"weapons/m14_ins/release.wav"
})

sound.Add({
	name =			"hit",
	channel =		CHAN_ITEM,
	volume =		1,
	sound =			"weapons/m14_ins/hit.wav"
})

sound.Add({
	name = 			"magin",
	channel = 		CHAN_USER_BASE+10,
	volume = 		1.0,
	sound = 			"weapons/m14_ins/magin.wav"
})

sound.Add({
	name = 			"magout",
	channel = 		CHAN_USER_BASE+10,
	volume = 		1.0,
	sound = 			"weapons/m14_ins/magout.wav"
})

sound.Add({
	name = 			"rattle",
	channel = 		CHAN_USER_BASE+10,
	volume = 		1.0,
	sound = 			"weapons/m14_ins/rattle.wav"
})
