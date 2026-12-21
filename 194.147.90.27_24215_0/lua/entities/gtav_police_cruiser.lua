-- oink.industries
-- lua source: lua/entities/gtav_police_cruiser.lua
AddCSLuaFile()

ENT.Type="anim"
ENT.Base="base_glide_car"
ENT.PrintName="Police Cruiser"

ENT.GlideCategory="Default"
ENT.ChassisModel="models/gta5/vehicles/police/chassis.mdl"
ENT.CanSwitchSiren=true

function ENT:GetFirstPersonOffset(_,localEyePos)
localEyePos[1]=localEyePos[1]+5
 localEyePos[3]=localEyePos[3]+10
 return localEyePos
end

 do
 ENT.CameraOffset=Vector(-270,0,58)

ENT.ExhaustOffsets={
{pos=Vector(-114,24,-14)}
}

ENT.EngineSmokeStrips={
{offset=Vector(115,0,2),angle=Angle(),width=27}
}

ENT.EngineFireOffsets={
{offset=Vector(80,0,15),angle=Angle()}
}

ENT.Headlights={
{offset=Vector(110,28,8)},
{offset=Vector(110,-28,8)}
}

ENT.LightSprites={
{type="headlight",offset=Vector(113,30,4),dir=Vector(1,0,0)},
{type="headlight",offset=Vector(113,-30,4),dir=Vector(1,0,0)},
{type="headlight",offset=Vector(113,22.5,4),dir=Vector(1,0,0)},
{type="headlight",offset=Vector(113,-22.5,4),dir=Vector(1,0,0)},

{type="brake",offset=Vector(-112,31,12),dir=Vector(-1,0,0)},
{type="brake",offset=Vector(-112,-31,12),dir=Vector(-1,0,0)},

{type="taillight",offset=Vector(-112,30,10),dir=Vector(-1,0,0),size=15},
{type="taillight",offset=Vector(-112,-30,10),dir=Vector(-1,0,0),size=15},

{type="reverse",offset=Vector(-114,29,5.8),dir=Vector(-1,0,0)},
{type="reverse",offset=Vector(-114,-29,5.8),dir=Vector(-1,0,0)},


{type="signal_left",offset=Vector(-113,30,8),dir=Vector(-0.7,0.5,0),color=Glide.DEFAULT_TURN_SIGNAL_COLOR},
{type="signal_right",offset=Vector(-113,-30,8),dir=Vector(-0.7,-0.5,0),color=Glide.DEFAULT_TURN_SIGNAL_COLOR},


{type="signal_left",offset=Vector(108,38,3.5),dir=Vector(0.7,0.5,0),color=color_white},
{type="signal_right",offset=Vector(108,-38,3.5),dir=Vector(0.7,-0.5,0),color=color_white}
}

ENT.SirenLights={

{offset=Vector(-6,-21,41),time=0,color=Glide.DEFAULT_SIREN_COLOR_B},
{offset=Vector(-6,-21,41),time=0.25,color=Glide.DEFAULT_SIREN_COLOR_B},
{offset=Vector(-6,-11,41),time=0,color=Glide.DEFAULT_SIREN_COLOR_B},
{offset=Vector(-6,-11,41),time=0.25,color=Glide.DEFAULT_SIREN_COLOR_B},


{offset=Vector(-6,21,41),time=0.5,color=Glide.DEFAULT_SIREN_COLOR_A},
{offset=Vector(-6,21,41),time=0.75,color=Glide.DEFAULT_SIREN_COLOR_A},
{offset=Vector(-6,11,41),time=0.5,color=Glide.DEFAULT_SIREN_COLOR_A},
{offset=Vector(-6,11,41),time=0.75,color=Glide.DEFAULT_SIREN_COLOR_A},


{bodygroup=30,time=0,duration=0.5},
{bodygroup=31,time=0.5,duration=0.5},
{bodygroup=32,time=0,duration=0.5},
{bodygroup=27,time=0.5,duration=0.5},
{bodygroup=28,time=0,duration=0.5},
{bodygroup=29,time=0.5,duration=0.5},


{bodygroup=26,time=0,duration=0.5},
{bodygroup=25,time=0.5,duration=0.5},


{offset=Vector(114,-10,5),dir=Vector(1,0,0),time=0,color=Glide.DEFAULT_SIREN_COLOR_B,lightRadius=0},
{offset=Vector(114,-10,5),dir=Vector(1,0,0),time=0.25,color=Glide.DEFAULT_SIREN_COLOR_B,lightRadius=0},


{offset=Vector(114,10,5),dir=Vector(1,0,0),time=0.5,color=Glide.DEFAULT_SIREN_COLOR_A,lightRadius=0},
{offset=Vector(114,10,5),dir=Vector(1,0,0),time=0.75,color=Glide.DEFAULT_SIREN_COLOR_A,lightRadius=0}
}

ENT.ExhaustPopSound=""

function ENT:OnCreateEngineStream(stream)
stream:LoadPreset("police_cruiser")
end
end
