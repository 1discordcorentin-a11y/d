-- oink.industries
-- lua source: lua/entities/glide_gtav_skylift.lua
AddCSLuaFile()

if!Glide then return end

ENT.GlideCategory="GTAV_Helicopters"

ENT.Type="anim"
ENT.Base="base_glide_heli"
ENT.PrintName="Skylift"

ENT.MaxChassisHealth=1500
ENT.MainRotorOffset=Vector(-128,0,180)
ENT.TailRotorOffset=Vector(-725,8,130)

do
 ENT.CameraOffset=Vector(-1300,0,300)

ENT.ExhaustPositions={
Vector(-80,50,120),
Vector(-80,-50,120)
}

ENT.EngineFireOffsets={
{offset=Vector(-130,-50,120),angle=Angle(300,90,0),scale=1.5},
{offset=Vector(-130,50,120),angle=Angle(300,270,0),scale=1.5}
}

ENT.StartSound="glide/helicopters/start_2.wav"
ENT.TailSoundPath="glide/helicopters/prop_1.wav"
ENT.TailSoundLevel=70

 ENT.EngineSoundPath="glide/helicopters/jet_2.wav"
ENT.EngineSoundLevel=75
 ENT.EngineSoundVolume=0.8

 ENT.JetSoundPath="glide/helicopters/howl_1.wav"
ENT.JetSoundLevel=60
 ENT.JetSoundVolume=0.4

 ENT.DistantSoundPath="glide/helicopters/distant_loop_1.wav"
ENT.RotorBeatInterval=0.088

 ENT.BassSoundVol=1.0
 ENT.MidSoundVol=0.8

 function ENT:GetCameraType(seatIndex)
return seatIndex>2&&Glide.CAMERA_TYPE.TURRET||Glide.CAMERA_TYPE.AIRCRAFT
 end
end
