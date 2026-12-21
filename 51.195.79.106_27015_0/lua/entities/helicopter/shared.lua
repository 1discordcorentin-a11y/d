-- oink.industries
-- lua source: lua/entities/helicopter/shared.lua
ENT.Base = "base_anim"
ENT.Type = "anim"

ENT.PrintName = "Helicopter"
ENT.Author = "Sakarias88"
ENT.Category = "Air Vehicles"
ENT.Contact = ""
ENT.Purpose = ""
ENT.Instructions = ""

ENT.Spawnable = true
ENT.AdminSpawnable = true

sound.Add({
	name = "heli_engine",
	channel = CHAN_STATIC,
	volume = 1,
	level = 100,
	pitch = 100,
	sound = "^npc/attack_helicopter/aheli_rotor_loop1.wav"
})
