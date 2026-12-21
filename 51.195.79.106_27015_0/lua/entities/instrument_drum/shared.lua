-- oink.industries
-- lua source: lua/entities/instrument_drum/shared.lua
ENT.Base = "gmt_instrument_base"
ENT.PrintName = "Playable Drums"
ENT.Category = "Fun + Games"
ENT.Spawnable = true

ENT.Model = Model("models/yukitheater/drums.mdl")
ENT.ChairModel = Model("models/yukitheater/drumseat.mdl")

ENT.SoundDir = "yukitheater/instruments/drums/"
ENT.SoundExt = ".wav"

ENT.BasicKeys = {
	[KEY_A] = { Sound = "a1", X = 0, Y = 0},
	[KEY_S] = { Sound = "a2", X = 0, Y = 0},
	[KEY_D] = { Sound = "a3", X = 0, Y = 0},
	[KEY_F] = { Sound = "a4", X = 0, Y = 0},
	[KEY_SPACE] = { Sound = "a5", X = 0, Y = 0},
	[KEY_J] = { Sound = "a6", X = 0, Y = 0},
	[KEY_K] = { Sound = "a7", X = 0, Y = 0},
	[KEY_L] = { Sound = "a8", X = 0, Y = 0},
	[KEY_SEMICOLON] = { Sound = "a9", X = 0, Y = 0},
	[KEY_Q] = { Sound = "a10", X = 0, Y = 0},
	[KEY_H] = { Sound = "a5", X = 0, Y = 0},
}
