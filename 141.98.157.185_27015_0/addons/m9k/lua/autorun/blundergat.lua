-- oink.industries
-- lua source: addons/m9k/lua/autorun/blundergat.lua
local icol = Color( 255, 255, 255, 255 ) 
if CLIENT then
	killicon.Add( "deika_blundergat", "vgui/hud/deika_blundergat", icol) 
end

local soundData = {
    name                = "blundergat.barreldown" ,
    channel     = CHAN_WEAPON,
    volume              = 0.5,
    soundlevel  = 80,
    pitchstart  = 100,
    pitchend    = 100,
    sound               = "wunderweapons/blundergat/barreldown.wav"
}
sound.Add(soundData)
local soundData = {
    name                = "blundergat.barrelup" ,
    channel     = CHAN_WEAPON,
    volume              = 0.5,
    soundlevel  = 80,
    pitchstart  = 100,
    pitchend    = 100,
    sound               = "wunderweapons/blundergat/barrelup.wav"
}
sound.Add(soundData)
local soundData = {
    name                = "blundergat.loadshell" ,
    channel     = CHAN_WEAPON,
    volume              = 0.5,
    soundlevel  = 80,
    pitchstart  = 100,
    pitchend    = 100,
    sound               = "wunderweapons/blundergat/loadshell.wav"
}
sound.Add(soundData)

sound.Add({
	name = "acidgat.Single",
	channel = CHAN_WEAPON,
	volume = 1.0,
	soundlevel = 80,
	pitchstart = 100,
	pitchend = 100,
	sound = "weapons/blundergat/acidgat_fire.mp3"
})

