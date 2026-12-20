-- oink.industries
-- lua source: addons/addons_misc/lua/pyrozooka/sh_pyrozooka.lua
local COLOURS = {"red", "green", "blue", "yellow", "pink"}

sound.Add({
	name = "Pyrozooka.Shot",
	channel = CHAN_STATIC,
	volume = 0.5,
	level = 80,
	pitch = {70, 90},
	sound = {
		"pyrozooka/cake_shot01.wav",
		"pyrozooka/cake_shot02.wav",
		"pyrozooka/cake_shot03.wav",
		"pyrozooka/cake_shot04.wav",
		"pyrozooka/cake_shot05.wav",
		"pyrozooka/cake_shot06.wav",
		"pyrozooka/cake_shot07.wav",
		"pyrozooka/cake_shot08.wav",
	},
})

sound.Add({
	name = "Pyrozooka.Fuse",
	channel = CHAN_STATIC,
	volume = 1,
	level = 80,
	pitch = {70, 90},
	sound = "pyrozooka/fuse.wav",
})

sound.Add({
	name = "Pyrozooka.Crackle",
	channel = CHAN_STATIC,
	volume = 0.5,
	level = 80,
	pitch = {70, 90},
	sound = {
		"pyrozooka/cake_shot_crackling01.wav",
		"pyrozooka/cake_shot_crackling02.wav",
		"pyrozooka/cake_shot_crackling03.wav",
	},
})

sound.Add({
	name = "Pyrozooka.Launch",
	channel = CHAN_STATIC,
	volume = 1,
	level = 90,
	pitch = {70, 90},
	sound = {
		"pyrozooka/mortar1.mp3",
		"pyrozooka/mortar2.mp3",
		"pyrozooka/schuss1.mp3",
		"pyrozooka/schuss2.mp3",
	},
})

sound.Add({
	name = "Pyrozooka.Switch",
	channel = CHAN_STATIC,
	volume = 0.3,
	level = 60,
	pitch = {70, 90},
	sound = "npc/sniper/reload1.wav",
})

game.AddParticles("particles/zerochain_pyrozooka_01.pcf")
PrecacheParticleSystem("pyrozooka_brickletfuse")

for _, colour in ipairs(COLOURS) do
	game.AddParticles("particles/zerochain_pyrozooka_" .. colour .. ".pcf")
	PrecacheParticleSystem("pyrozooka_" .. colour .. "_shot")
	PrecacheParticleSystem("pyrozooka_explosion_01_" .. colour)
end

