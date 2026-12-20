-- oink.industries
-- lua source: addons/m9k/lua/autorun/tfa_cso.lua

if CLIENT then
	killicon.Add( "tfa_cso_darkknight_v6", "vgui/killicons/tfa_cso_darkknight_v6", Color( 255, 255, 255, 255 ) )
	killicon.Add( "tfa_cso_elvenranger", "vgui/killicons/tfa_cso_elvenranger", Color( 255, 255, 255, 255 ) )
	killicon.Add( "tfa_cso_turbulent3", "vgui/killicons/tfa_cso_turbulent3", Color( 255, 255, 255, 255 ) )
	killicon.Add( "tfa_cso_thanatos9", "vgui/killicons/tfa_cso_thanatos9", Color( 255, 255, 255, 255 ) )
end

local soundData = {
	name 		= "DarkKnight.Idle" ,
	channel 	= CHAN_WEAPON,
	volume 		= 1,
	soundlevel 	= 80,
	pitchstart 	= 100,
	pitchend 	= 100,
	sound 		= "weapons/tfa_cso/darkknight/idle.wav"
}

sound.Add(soundData)

local soundData = {
	name 		= "DarkKnight.Clipout" ,
	channel 	= CHAN_WEAPON,
	volume 		= 1,
	soundlevel 	= 80,
	pitchstart 	= 100,
	pitchend 	= 100,
	sound 		= "weapons/tfa_cso/darkknight/clipout.wav"
}

sound.Add(soundData)

local soundData = {
	name 		= "DarkKnight.Clipin1" ,
	channel 	= CHAN_WEAPON,
	volume 		= 1,
	soundlevel 	= 80,
	pitchstart 	= 100,
	pitchend 	= 100,
	sound 		= "weapons/tfa_cso/darkknight/clipin1.wav"
}

sound.Add(soundData)

local soundData = {
	name 		= "DarkKnight.Clipin2" ,
	channel 	= CHAN_WEAPON,
	volume 		= 1,
	soundlevel 	= 80,
	pitchstart 	= 100,
	pitchend 	= 100,
	sound 		= "weapons/tfa_cso/darkknight/clipin2.wav"
}

sound.Add(soundData)

local soundData = {
	name 		= "DarkKnight.Fire" ,
	channel 	= CHAN_USER_BASE+11,
	volume 		= 1,
	soundlevel 	= 80,
	pitchstart 	= 100,
	pitchend 	= 100,
	sound 		= "weapons/tfa_cso/darkknight/fire.wav"
}

sound.Add(soundData)

local soundData = {
	name 		= "DarkKnight.Fire2" ,
	channel 	= CHAN_USER_BASE+11,
	volume 		= 1,
	soundlevel 	= 80,
	pitchstart 	= 100,
	pitchend 	= 100,
	sound 		= "weapons/tfa_cso/darkknight/fire2.wav"
}

sound.Add(soundData)

local soundData = {
	name 		= "ElvenRanger.Idle" ,
	channel 	= CHAN_WEAPON,
	volume 		= 1,
	soundlevel 	= 80,
	pitchstart 	= 100,
	pitchend 	= 100,
	sound 		= "weapons/tfa_cso/elvenranger/idle.wav"
}

sound.Add(soundData)

local soundData = {
	name 		= "ElvenRanger.Reload" ,
	channel 	= CHAN_WEAPON,
	volume 		= 1,
	soundlevel 	= 80,
	pitchstart 	= 100,
	pitchend 	= 100,
	sound 		= "weapons/tfa_cso/elvenranger/reload.wav"
}

sound.Add(soundData)

local soundData = {
	name 		= "ElvenRanger.Fire" ,
	channel 	= CHAN_USER_BASE+11,
	volume 		= 1,
	soundlevel 	= 80,
	pitchstart 	= 100,
	pitchend 	= 100,
	sound 		= "weapons/tfa_cso/elvenranger/fire.wav"
}

sound.Add(soundData)

local soundData = {
    name        = "Turbulent3.Idle" ,
    channel     = CHAN_WEAPON,
    volume      = 1,
    soundlevel  = 80,
    pitchstart  = 100,
    pitchend    = 100,
    sound       = "weapons/tfa_cso/turbulent3/idle.wav"
}
 
sound.Add(soundData)

local soundData = {
    name        = "Turbulent3.Draw" ,
    channel     = CHAN_WEAPON,
    volume      = 1,
    soundlevel  = 80,
    pitchstart  = 100,
    pitchend    = 100,
    sound       = "weapons/tfa_cso/turbulent3/draw.wav"
}
 
sound.Add(soundData)
 
local soundData = {
    name        = "Turbulent3.Fire" ,
    channel     = CHAN_USER_BASE+11,
    volume      = 1,
    soundlevel  = 80,
    pitchstart  = 100,
    pitchend    = 100,
    sound       = "weapons/tfa_cso/turbulent3/fire.wav"
}
 
sound.Add(soundData)

local soundData = {
	name 		= "PlasmaGun.Idle" ,
	channel 	= CHAN_WEAPON,
	volume 		= 1,
	soundlevel 	= 80,
	pitchstart 	= 100,
	pitchend 	= 100,
	sound 		= "weapons/tfa_cso/plasma_gun/idle.wav"
}

sound.Add(soundData)

local soundData = {
	name 		= "PlasmaGun.ClipOut" ,
	channel 	= CHAN_WEAPON,
	volume 		= 1,
	soundlevel 	= 80,
	pitchstart 	= 100,
	pitchend 	= 100,
	sound 		= "weapons/tfa_cso/plasma_gun/clipout.wav"
}

sound.Add(soundData)

local soundData = {
	name 		= "PlasmaGun.ClipIn1" ,
	channel 	= CHAN_WEAPON,
	volume 		= 1,
	soundlevel 	= 80,
	pitchstart 	= 100,
	pitchend 	= 100,
	sound 		= "weapons/tfa_cso/plasma_gun/clipin_1.wav"
}

sound.Add(soundData)

local soundData = {
	name 		= "PlasmaGun.ClipIn2" ,
	channel 	= CHAN_WEAPON,
	volume 		= 1,
	soundlevel 	= 80,
	pitchstart 	= 100,
	pitchend 	= 100,
	sound 		= "weapons/tfa_cso/plasma_gun/clipin_2.wav"
}

sound.Add(soundData)

local soundData = {
	name 		= "PlasmaGun.Draw" ,
	channel 	= CHAN_WEAPON,
	volume 		= 1,
	soundlevel 	= 80,
	pitchstart 	= 100,
	pitchend 	= 100,
	sound 		= "weapons/tfa_cso/plasma_gun/draw.wav"
}

sound.Add(soundData)

local soundData = {
	name 		= "PlasmaGun.Fire" ,
	channel 	= CHAN_USER_BASE+11,
	volume 		= 1,
	soundlevel 	= 80,
	pitchstart 	= 100,
	pitchend 	= 100,
	sound 		= "weapons/tfa_cso/plasma_gun/fire.wav"
}

sound.Add(soundData)
