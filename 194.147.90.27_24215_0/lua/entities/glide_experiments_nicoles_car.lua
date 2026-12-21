-- oink.industries
-- lua source: lua/entities/glide_experiments_nicoles_car.lua
AddCSLuaFile()

ENT.Type="anim"
ENT.Base="base_glide_car"
ENT.PrintName="Nicole's Honda Civic"
ENT.Author="Model ported by aegis1994"
ENT.GlideCategory="StyledsExperiments"

ENT.ChassisModel="models/zzz/vehicles/nicoles_car/chassis.mdl"
ENT.MaxChassisHealth=1200
ENT.CanSwitchTurnSignals=true

function ENT:GetFirstPersonOffset(_,localEyePos)
localEyePos[1]=localEyePos[1]+10
 localEyePos[3]=localEyePos[3]+8
 return localEyePos
end

 do
 ENT.CameraOffset=Vector(-240,0,55)

ENT.ExhaustOffsets={
{pos=Vector(-69.2,23.9,-9)},
{pos=Vector(-69.2,20.3,-9)},
{pos=Vector(-69.2,-23.9,-9)},
{pos=Vector(-69.2,-20.3,-9)},
}

ENT.EngineSmokeStrips={
{offset=Vector(79,0,8),angle=Angle(40,0,0),width=30}
}

ENT.EngineFireOffsets={
{offset=Vector(58,0,22),angle=Angle(0,0,0)}
}

ENT.Headlights={
{offset=Vector(78,27,13),texture="glide/effects/headlight_circle2"},
{offset=Vector(78,-27,13),texture="glide/effects/headlight_circle2"}
}

ENT.LightSprites={
{type="headlight",offset=Vector(78,27,7.5),dir=Vector(1,0,0)},
{type="headlight",offset=Vector(78,-27,7.5),dir=Vector(1,0,0)},
{type="taillight",offset=Vector(-69,31,13),dir=Vector(-1,0,0)},
{type="taillight",offset=Vector(-69,-31,13),dir=Vector(-1,0,0)},
{type="brake",offset=Vector(-70,31,13),dir=Vector(-1,0,0),size=25},
{type="brake",offset=Vector(-70,-31,13),dir=Vector(-1,0,0),size=25},
{type="reverse",offset=Vector(-70,31,10),dir=Vector(-1,0,0)},
{type="reverse",offset=Vector(-70,-31,10),dir=Vector(-1,0,0)},
{type="signal_left",offset=Vector(-66,36,13),dir=Vector(-0.6,0.4,0),color=Glide.DEFAULT_TURN_SIGNAL_COLOR},
{type="signal_right",offset=Vector(-66,-36,13),dir=Vector(-0.6,-0.4,0),color=Glide.DEFAULT_TURN_SIGNAL_COLOR},
}

ENT.ExhaustPopSound="GlideExperiments.Rotary.ExhaustPop"

ENT.TurboBlowoffSound="GlideExperiments.Rotary.DumpValve"
ENT.TurboBlowoffVolume=1.0
 ENT.TurboPitch=100

 function ENT:OnCreateEngineStream(stream)
stream.offset=Vector(10,0,0)
stream:LoadPreset("experiment-monstrociti")
end
end


 do return end
