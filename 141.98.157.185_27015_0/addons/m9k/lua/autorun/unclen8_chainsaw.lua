-- oink.industries
-- lua source: addons/m9k/lua/autorun/unclen8_chainsaw.lua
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
	killicon.Add(  "unclen8_chainsaw",		"vgui/hud/unclen8_chainsaw", icol  )
end

sound.Add({
	name = 			"ryrychains.single",
	channel = 		CHAN_USER_BASE+10,
	volume = 		1.0,
	sound = 			"weapons/chainsaw/fire1.wav"
})

sound.Add({
	name = 			"ryrychains.deploy",
	channel = 		CHAN_ITEM,
	volume = 		1.0,
	sound = 			"weapons/chainsaw/deploy.wav"
})

sound.Add({
	name = 			"ryrychains.button",
	channel = 		CHAN_ITEM,
	volume = 		1.0,
	sound = 			"weapons/chainsaw/button.wav"
})

sound.Add({
	name = 			"ryrychains.coverup",
	channel = 		CHAN_ITEM,
	volume = 		1.0,
	sound = 			"weapons/chainsaw/coverup.wav"
})

sound.Add({
	name = 			"ryrychains.shoulder",
	channel = 		CHAN_ITEM,
	volume = 		1.0,
	sound = 			"weapons/chainsaw/Shoulder.wav"
})

sound.Add({
	name = 			"ryrychains.chain",
	channel = 		CHAN_ITEM,
	volume = 		1.0,
	sound = 			"weapons/chainsaw/chain.wav"
})

sound.Add({
	name = 			"ryrychains.boxout",
	channel = 		CHAN_ITEM,
	volume = 		1.0,
	sound = 			"weapons/chainsaw/boxout.wav"
})

sound.Add({
	name = 			"ryrychains.boxin",
	channel = 		CHAN_ITEM,
	volume = 		1.0,
	sound = 			"weapons/chainsaw/boxin.wav"
})

sound.Add({
	name = 			"ryrychains.pocketrussle",
	channel = 		CHAN_ITEM,
	volume = 		1.0,
	sound = 			"weapons/chainsaw/PocketRussle.wav"
})

sound.Add({
	name = 			"ryrychains.hit2",
	channel = 		CHAN_ITEM,
	volume = 		1.0,
	sound = 			"weapons/chainsaw/hit2.wav"
})

sound.Add({
	name = 			"ryrychains.hit3",
	channel = 		CHAN_ITEM,
	volume = 		1.0,
	sound = 			"weapons/chainsaw/hit3.wav"
})

sound.Add({
	name = 			"ryrychains.hit1",
	channel = 		CHAN_ITEM,
	volume = 		1.0,
	sound = 			"weapons/chainsaw/hit1.wav"
})

sound.Add({
	name = 			"ryrychains.coverdown",
	channel = 		CHAN_ITEM,
	volume = 		1.0,
	sound = 			"weapons/chainsaw/coverdown.wav"
})

sound.Add({
	name = 			"ryrychains.deploy1",
	channel = 		CHAN_ITEM,
	volume = 		1.0,
	sound = 			"weapons/chainsaw/deploy1.wav"
})

assault_autorun_mounted = true
