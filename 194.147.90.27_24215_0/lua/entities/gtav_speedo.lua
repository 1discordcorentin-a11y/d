-- oink.industries
-- lua source: lua/entities/gtav_speedo.lua
AddCSLuaFile()

ENT.Type="anim"
ENT.Base="base_glide_car"
ENT.PrintName="Speedo"

ENT.GlideCategory="Default"
ENT.ChassisModel="models/gta5/vehicles/speedo/chassis.mdl"

do
 ENT.CameraOffset=Vector(-300,0,70)

ENT.HornSound="glide/horns/car_horn_med_1.wav"

ENT.ExhaustOffsets={
{pos=Vector(-110,40,-19)}
}

ENT.EngineSmokeStrips={
{offset=Vector(100,0,-2),width=42}
}

ENT.EngineSmokeMaxZVel=250

 ENT.EngineFireOffsets={
{offset=Vector(90,0,15)}
}

ENT.Headlights={
{offset=Vector(105,32,6.2)},
{offset=Vector(105,-32,6.2)},
}

ENT.LightSprites={
{type="brake",offset=Vector(-118,37,20),dir=Vector(-1,0,0)},
{type="brake",offset=Vector(-118,-37,20),dir=Vector(-1,0,0)},
{type="taillight",offset=Vector(-118,38,20),dir=Vector(-1,0,0),size=15},
{type="taillight",offset=Vector(-118,-38,20),dir=Vector(-1,0,0),size=15},

{type="reverse",offset=Vector(-118,38,15),dir=Vector(-1,0,0)},
{type="reverse",offset=Vector(-118,-38,15),dir=Vector(-1,0,0)},

{type="headlight",offset=Vector(105,32,6.2),dir=Vector(1,0,0)},
{type="headlight",offset=Vector(105,-32,6.2),dir=Vector(1,0,0)},

{type="signal_left",offset=Vector(-116,37.3,26.8),dir=Vector(-0.7,0.5,0),color=Glide.DEFAULT_TURN_SIGNAL_COLOR},
{type="signal_right",offset=Vector(-116,-37.3,26.8),dir=Vector(-0.7,-0.5,0),color=Glide.DEFAULT_TURN_SIGNAL_COLOR},

{type="signal_left",offset=Vector(104,38.5,0),dir=Vector(0.7,0.5,0),color=Glide.DEFAULT_TURN_SIGNAL_COLOR},
{type="signal_right",offset=Vector(104,-38.5,0),dir=Vector(0.7,-0.5,0),color=Glide.DEFAULT_TURN_SIGNAL_COLOR}
}

ENT.ExhaustPopSound=""

function ENT:OnCreateEngineStream(stream)
stream.offset=Vector(60,0,0)
stream:LoadPreset("speedo")
end
end
