-- oink.industries
-- lua source: addons/zeros-pizzamaker_v2.5.7/lua/zpiz/util/sh_sounds.lua
/*
    Addon id: e226f4ba-3ec8-468a-b615-dd31f974c7f7
    Version: v2.5.7 (stable)
*/
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 76561199210590864
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 16705ab80178541e1d049fb3bf42c8ab6fa59c55f4103e2f73b30bfa17bed061

sound.Add({
	name = "zpiz_sfx_ovenbake",
	channel = CHAN_STATIC,
	volume = 0.6,
	level = 65,
	pitch = {80, 90},
	sound = "zpizmak/oven_sfx.wav"
})
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 19073c703221468091b04370891c596a5217a805fdda00d675349e75b957fa7d

sound.Add({
	name = "zpiz_sfx_ovendone",
	channel = CHAN_STATIC,
	volume = 1,
	level = 80,
	pitch = {90, 90},
	sound = "zpizmak/kitchentimer_ding.wav"
})

sound.Add({
	name = "zpiz_eat",
	channel = CHAN_STATIC,
	volume = 1,
	level = 80,
	pitch = {90, 90},
	sound = {"zpizmak/eat02.wav", "zpizmak/eat02.wav", "zpizmak/eat03.wav"}
})
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 76561199210590857
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 76561199210590864

