-- oink.industries
-- lua source: lua/entities/gtav_gauntlet_classic.lua
AddCSLuaFile()

ENT.Type="anim"
ENT.Base="base_glide_car"
ENT.PrintName="Gauntlet Classic"

ENT.GlideCategory="Default"
ENT.ChassisModel="models/gta5/vehicles/gauntlet_classic/chassis.mdl"

do
 ENT.CameraOffset=Vector(-240,0,60)

Glide.AddSoundSet("Glide.GautletClassic.ExhaustPop",75,95,105,{
"glide/streams/gauntlet_classic/exhaust_pop_1.wav",
"glide/streams/gauntlet_classic/exhaust_pop_2.wav",
"glide/streams/gauntlet_classic/exhaust_pop_3.wav"
})

ENT.StartedSound="glide/streams/gauntlet_classic/start.wav"
ENT.ExhaustPopSound="Glide.GautletClassic.ExhaustPop"
ENT.HornSound="glide/horns/car_horn_med_9.wav"

ENT.ExhaustOffsets={
{pos=Vector(-98,13,3)},
{pos=Vector(-98,19,3)},
{pos=Vector(-98,-13,3)},
{pos=Vector(-98,-19,3)}
}

ENT.EngineSmokeStrips={
{offset=Vector(108,0,12),angle=Angle(),width=50}
}

ENT.EngineFireOffsets={
{offset=Vector(75,0,20),angle=Angle()}
}

ENT.Headlights={
{offset=Vector(102,25,14)},
{offset=Vector(102,-25,14)}
}

ENT.LightSprites={
{type="headlight",offset=Vector(104,33,13.5),dir=Vector(1,0,0)},
{type="headlight",offset=Vector(104,25.5,13.5),dir=Vector(1,0,0)},
{type="headlight",offset=Vector(104,-33,13.5),dir=Vector(1,0,0)},
{type="headlight",offset=Vector(104,-25.5,13.5),dir=Vector(1,0,0)},

{type="taillight",offset=Vector(-100,19,18),dir=Vector(-1,0,0)},
{type="taillight",offset=Vector(-100,-19,18),dir=Vector(-1,0,0)},

{type="brake",offset=Vector(-100,34.2,18),dir=Vector(-1,0,0),signal="left"},
{type="brake",offset=Vector(-100,-34.2,18),dir=Vector(-1,0,0),signal="right"},

{type="reverse",offset=Vector(-99,27,6),dir=Vector(-1,0,0)},
{type="reverse",offset=Vector(-99,-27,6),dir=Vector(-1,0,0)},

{type="brake",offset=Vector(-100,24.5,18),dir=Vector(-1,0,0),size=15},
{type="brake",offset=Vector(-100,29.4,18),dir=Vector(-1,0,0),size=15},
{type="brake",offset=Vector(-100,-24.5,18),dir=Vector(-1,0,0),size=15},
{type="brake",offset=Vector(-100,-29.4,18),dir=Vector(-1,0,0),size=15},
}

function ENT:OnCreateEngineStream(stream)
stream:LoadPreset("gauntlet_classic")
end
end
