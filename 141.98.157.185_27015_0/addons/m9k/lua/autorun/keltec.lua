-- oink.industries
-- lua source: addons/m9k/lua/autorun/keltec.lua
--the skin maker is a fucking saint for including these file paths. it's not hard, I'm just lazy
local icol = Color( 255, 255, 255, 255 ) 
if CLIENT then
	killicon.Add( "m9k_keltec", "VGUI/hud/m9k_keltec_kill", icol  )


end

//KelTec KSG12
sound.Add({
	name =			"keltec.Single", --any sound tied to the model hex (ie reload click clacks) must match the hex EXACTLY
	channel =		CHAN_USER_BASE+10, --use user base +10 for gunshots, item for other shit. 
	volume =		1,
	sound =			"weapons/mw3_ksg12/ksg_fire.wav"
})

sound.Add({
	name =			"ksg.insert",
	channel =		CHAN_ITEM,
	volume =		1,
	sound =			"weapons/mw3_ksg12/ksg_insert.wav"
})

sound.Add({
	name =			"ksg.pump",
	channel =		CHAN_ITEM,
	volume =		1,
	sound =			"weapons/mw3_ksg12/ksg_pump.wav"
})
sound.Add({
	name =			"ksg.deploy",
	channel =		CHAN_ITEM,
	volume =		1,
	sound =			"weapons/mw3_ksg12/ksg_deploy.wav"
})
