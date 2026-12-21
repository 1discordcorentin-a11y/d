-- oink.industries
-- lua source: gamemodes/darkrp/entities/entities/zck_snowball/shared.lua
ENT.Type = "anim"
ENT.Base = "base_anim"
ENT.AutomaticFrameAdvance = true
ENT.Model = "models/zerochain/props_christmas/snowballswep/zck_w_snowballswep.mdl"
ENT.Spawnable = false
ENT.AdminSpawnable = false
ENT.PrintName = "Snowball"
ENT.Category = "Zeros Snowball Swep"
ENT.RenderGroup = RENDERGROUP_OPAQUE

game.AddParticles("particles/zck_snowball.pcf")
PrecacheParticleSystem( "zck_snowball_explode" )
PrecacheParticleSystem( "zck_snowball_pickup" )
PrecacheParticleSystem( "zck_snowball_trail" )

sound.Add({
    name = "zck_snowball_impact",
    channel = CHAN_STATIC,
    volume = 1,
    level = SNDLVL_65dB,
    pitch = {98, 100},
    sound = {"weapons/snowball/snowball_impact01.wav","weapons/snowball/snowball_impact02.wav"}
})

sound.Add({
    name = "zck_snowball_pickup",
    channel = CHAN_STATIC,
    volume = 1,
    level = SNDLVL_65dB,
    pitch = {98, 100},
    sound = {
        "weapons/snowball/zck_snowball_pickup01.wav",
        "weapons/snowball/zck_snowball_pickup02.wav",
        "weapons/snowball/zck_snowball_pickup03.wav",
        "weapons/snowball/zck_snowball_pickup04.wav",
        "weapons/snowball/zck_snowball_pickup05.wav"
    }
})

