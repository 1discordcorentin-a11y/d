-- oink.industries
-- lua source: lua/entities/glide_gtav_savage.lua
AddCSLuaFile()

if!Glide then return end

ENT.GlideCategory="GTAV_Helicopters"

ENT.Type="anim"
ENT.Base="glide_gtav_armed_heli"
ENT.PrintName="Savage"

ENT.MaxChassisHealth=1500
ENT.MainRotorOffset=Vector(0,0,120)
ENT.TailRotorOffset=Vector(-423,25,113)

function ENT:GetFirstPersonOffset(_seatIndex,localEyePos)
localEyePos[3]=localEyePos[3]- 1
 return localEyePos
end

 do
 ENT.CameraOffset=Vector(-800,0,200)

ENT.ExhaustPositions={
Vector(0,40,65),
Vector(0,-40,65)
}

ENT.EngineFireOffsets={
{offset=Vector(0,0,102),angle=Angle(300,0,0)}
}

ENT.StartSound="glide/helicopters/start_2.wav"
ENT.DistantSoundPath="glide/helicopters/distant_loop_1.wav"
ENT.TailSoundPath="glide/helicopters/tail_rotor_2.wav"

ENT.JetSoundPath="glide/helicopters/jet_1.wav"
ENT.JetSoundLevel=65
 ENT.JetSoundVolume=0.15

 ENT.BassSoundSet="Glide.MilitaryRotor.Bass"
ENT.MidSoundSet="Glide.MilitaryRotor.Mid"
ENT.HighSoundSet="Glide.MilitaryRotor.High"

ENT.BassSoundVol=1.0
 ENT.MidSoundVol=0.85
 ENT.HighSoundVol=0.4

 ENT.WeaponInfo={
{name="#glide.weapons.explosive_cannon",icon="glide/icons/bullets.png"},
{name="#glide.weapons.homing_missiles",icon="glide/icons/rocket.png"},
{name="#glide.weapons.missiles",icon="glide/icons/rocket.png"}
}

ENT.CrosshairInfo={
{iconType="dot",traceOrigin=Vector(0,0,-18)},
{iconType="square"},
{iconType="square"}
}

function ENT:AllowFirstPersonMuffledSound(seatIndex)
return seatIndex<3
 end
end
