-- oink.industries
-- lua source: lua/entities/gtav_airbus.lua
AddCSLuaFile()

ENT.Type="anim"
ENT.Base="base_glide_car"
ENT.PrintName="Airport Bus"

ENT.GlideCategory="Default"
ENT.ChassisModel="models/gta5/vehicles/airbus/chassis.mdl"

do
 ENT.CameraOffset=Vector(-600,0,120)

ENT.StartSound="Glide.Engine.TruckStart"
ENT.ExhaustPopSound=""
ENT.StartedSound="glide/engines/start_tail_truck.wav"
ENT.StoppedSound="glide/engines/shut_down_truck_1.wav"
ENT.HornSound="glide/horns/large_truck_horn_1.wav"

ENT.ReverseSound="glide/alarms/reverse_warning.wav"
ENT.BrakeLoopSound="glide/wheels/rig_brake_disc_2.wav"
ENT.BrakeReleaseSound="glide/wheels/rig_brake_release.wav"
ENT.BrakeSqueakSound="Glide.Brakes.Squeak"

ENT.ExhaustAlpha=120
 ENT.ExhaustOffsets={
{pos=Vector(-298,44,96),scale=2}
}

ENT.EngineSmokeStrips={
{offset=Vector(-288,0,-8),angle=Angle(0,180,0),width=60},
{offset=Vector(-286,0,14),angle=Angle(0,180,0),width=60}
}

ENT.EngineFireOffsets={
{offset=Vector(-270,-65,5),angle=Angle(270,90,0)}
}

ENT.Headlights={
{offset=Vector(292,30,-10),texture="glide/effects/headlight_circle"},
{offset=Vector(292,-30,-10),texture="glide/effects/headlight_circle"}
}

ENT.LightSprites={
{type="brake",offset=Vector(-293,41,10.5),dir=Vector(-1,0,0)},
{type="brake",offset=Vector(-293,-41,10.5),dir=Vector(-1,0,0)},
{type="reverse",offset=Vector(-293,36,10.5),dir=Vector(-1,0,0)},
{type="reverse",offset=Vector(-293,-36,10.5),dir=Vector(-1,0,0)},
{type="taillight",offset=Vector(-293,47,10.5),dir=Vector(-1,0,0)},
{type="taillight",offset=Vector(-293,-47,10.5),dir=Vector(-1,0,0)},

{type="headlight",offset=Vector(290,41.5,-11),dir=Vector(1,0,0)},
{type="headlight",offset=Vector(290,-41.5,-11),dir=Vector(1,0,0)},
{type="headlight",offset=Vector(290,31,-11),dir=Vector(1,0,0)},
{type="headlight",offset=Vector(290,-31,-11),dir=Vector(1,0,0)},

{type="signal_left",offset=Vector(-293,52,10.5),dir=Vector(-1,0,0),color=Glide.DEFAULT_TURN_SIGNAL_COLOR},
{type="signal_right",offset=Vector(-293,-52,10.5),dir=Vector(-1,0,0),color=Glide.DEFAULT_TURN_SIGNAL_COLOR},
{type="signal_left",offset=Vector(290,51.2,-10.5),dir=Vector(1,0,0),color=Glide.DEFAULT_TURN_SIGNAL_COLOR},
{type="signal_right",offset=Vector(290,-51.2,-10.5),dir=Vector(1,0,0),color=Glide.DEFAULT_TURN_SIGNAL_COLOR}
}

function ENT:OnCreateEngineStream(stream)
stream.offset=Vector(-100,0,0)
stream:LoadPreset("airbus")
end
end
