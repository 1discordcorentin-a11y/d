-- oink.industries
-- lua source: lua/entities/glide_gtav_cargobob.lua
AddCSLuaFile()

if!Glide then return end

ENT.GlideCategory="GTAV_Helicopters"

ENT.Type="anim"
ENT.Base="base_glide_heli"
ENT.PrintName="Cargobob"

ENT.MainRotorOffset=Vector(175,0,120)
ENT.TailRotorOffset=Vector(-215,0,140)

do
 ENT.CameraOffset=Vector(-900,0,200)

ENT.ExhaustPositions={
Vector(50,55,63),
Vector(50,-55,63)
}

ENT.EngineFireOffsets={
{offset=Vector(175,0,120),angle=Angle(300,0,0)},
{offset=Vector(-215,0,140),angle=Angle(300,0,0)}
}

ENT.StartSound="glide/helicopters/start_2.wav"
ENT.TailSoundPath=""

ENT.EngineSoundPath="glide/helicopters/jet_1.wav"
ENT.EngineSoundLevel=75
 ENT.EngineSoundVolume=0.7

 ENT.JetSoundPath="glide/helicopters/jet_3.wav"
ENT.JetSoundLevel=60
 ENT.JetSoundVolume=0.3

 ENT.DistantSoundPath="glide/helicopters/distant_loop_1.wav"

ENT.RotorBeatInterval=0.089

 ENT.BassSoundSet="Glide.HeavyRotor.Bass"
ENT.MidSoundSet="Glide.HeavyRotor.Mid"
ENT.HighSoundSet="Glide.HeavyRotor.High"

ENT.BassSoundVol=1.0
 ENT.MidSoundVol=0.6
 ENT.HighSoundVol=0.75

 function ENT:GetCameraType(seatIndex)
return seatIndex>2&&Glide.CAMERA_TYPE.TURRET||Glide.CAMERA_TYPE.AIRCRAFT
 end
end
