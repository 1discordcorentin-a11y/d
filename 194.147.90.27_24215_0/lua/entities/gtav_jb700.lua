-- oink.industries
-- lua source: lua/entities/gtav_jb700.lua
AddCSLuaFile()

ENT.Type="anim"
ENT.Base="base_glide_car"
ENT.PrintName="JB 700"

ENT.GlideCategory="Default"
ENT.ChassisModel="models/gta5/vehicles/jb700/chassis.mdl"

function ENT:GetFirstPersonOffset(_,localEyePos)
localEyePos[1]=localEyePos[1]+15
 localEyePos[3]=localEyePos[3]+8
 return localEyePos
end

 do
 ENT.CameraOffset=Vector(-240,0,45)
ENT.HornSound="glide/horns/car_horn_med_3.wav"

ENT.ExhaustOffsets={
{pos=Vector(-106,16.5,-13),angle=Angle(-30,0,0)},
{pos=Vector(-106,-16.5,-13),angle=Angle(-30,0,0)}
}

ENT.EngineSmokeStrips={
{offset=Vector(85,0,0),width=30}
}

ENT.EngineFireOffsets={
{offset=Vector(55,0,20),angle=Angle()}
}

ENT.Headlights={
{offset=Vector(78,30,10),texture="glide/effects/headlight_circle2"},
{offset=Vector(78,-30,10),texture="glide/effects/headlight_circle2"}
}

ENT.LightSprites={
{type="headlight",offset=Vector(75,30,7),dir=Vector(1,0,0)},
{type="headlight",offset=Vector(75,-30,7),dir=Vector(1,0,0)},
{type="taillight",offset=Vector(-106,28,7),dir=Vector(-1,0,0),size=16},
{type="taillight",offset=Vector(-106,-28,7),dir=Vector(-1,0,0),size=16},
{type="brake",offset=Vector(-106,28,7),dir=Vector(-1,0,0),size=30},
{type="brake",offset=Vector(-106,-28,7),dir=Vector(-1,0,0),size=30},
{type="signal_left",offset=Vector(-106,28,11.5),dir=Vector(-1,0,0),color=Glide.DEFAULT_TURN_SIGNAL_COLOR},
{type="signal_right",offset=Vector(-106,-28,11.5),dir=Vector(-1,0,0),color=Glide.DEFAULT_TURN_SIGNAL_COLOR},
{type="signal_left",offset=Vector(84,33,-1.5),dir=Vector(0.7,0.5,0),color=Glide.DEFAULT_TURN_SIGNAL_COLOR},
{type="signal_right",offset=Vector(84,-33,-1.5),dir=Vector(0.7,-0.5,0),color=Glide.DEFAULT_TURN_SIGNAL_COLOR}
}

function ENT:OnCreateEngineStream(stream)
stream:LoadPreset("jb700")
end
end
