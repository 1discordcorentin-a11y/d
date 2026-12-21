-- oink.industries
-- lua source: lua/entities/gtav_hauler.lua
AddCSLuaFile()

ENT.Type="anim"
ENT.Base="base_glide_car"
ENT.PrintName="Hauler"

ENT.GlideCategory="Default"
ENT.ChassisModel="models/gta5/vehicles/hauler/chassis.mdl"
ENT.MaxChassisHealth=2000

 do
 ENT.CameraOffset=Vector(-500,0,140)
ENT.CameraTrailerDistanceMultiplier=0.65

 ENT.StartSound="Glide.Engine.TruckStart"
ENT.ExhaustPopSound=""
ENT.StartedSound="glide/engines/start_tail_truck.wav"
ENT.StoppedSound="glide/engines/shut_down_truck_1.wav"
ENT.HornSound="glide/horns/large_truck_horn_2.wav"

ENT.ReverseSound="glide/alarms/reverse_warning.wav"
ENT.BrakeLoopSound="glide/wheels/rig_brake_disc_1.wav"
ENT.BrakeReleaseSound="glide/wheels/rig_brake_release.wav"
ENT.BrakeSqueakSound="Glide.Brakes.Squeak"

ENT.ExhaustAlpha=120
 ENT.ExhaustOffsets={
{pos=Vector(45,47,128),scale=2},
{pos=Vector(45,-47,128),scale=2}
}

ENT.EngineSmokeStrips={
{offset=Vector(144,0,-8),width=55}
}

ENT.EngineFireOffsets={
{offset=Vector(144,0,8),angle=Angle(90,0,0)}
}

ENT.Headlights={
{offset=Vector(142,40,-3)},
{offset=Vector(142,-40,-3)}
}

ENT.LightSprites={
{type="taillight",offset=Vector(-152,33,-9.5),dir=Vector(-1,0,0)},
{type="taillight",offset=Vector(-152,-33,-9.5),dir=Vector(-1,0,0)},
{type="brake",offset=Vector(-152,41,-9.5),dir=Vector(-1,0,0)},
{type="brake",offset=Vector(-152,-41,-9.5),dir=Vector(-1,0,0)},
{type="reverse",offset=Vector(-152,12,-9.5),dir=Vector(-1,0,0)},
{type="reverse",offset=Vector(-152,-12,-9.5),dir=Vector(-1,0,0)},

{type="headlight",offset=Vector(142,41,-5),dir=Vector(1,0,0)},
{type="headlight",offset=Vector(142,51,-5),dir=Vector(1,0,0)},
{type="headlight",offset=Vector(142,-41,-5),dir=Vector(1,0,0)},
{type="headlight",offset=Vector(142,-51,-5),dir=Vector(1,0,0)},

{type="signal_left",offset=Vector(-152,50,-9.5),dir=Vector(-1,0,0),color=Glide.DEFAULT_TURN_SIGNAL_COLOR},
{type="signal_right",offset=Vector(-152,-50,-9.5),dir=Vector(-1,0,0),color=Glide.DEFAULT_TURN_SIGNAL_COLOR},
}

function ENT:OnCreateEngineStream(stream)
stream.offset=Vector(50,0,0)
stream:LoadPreset("hauler")
end
end
