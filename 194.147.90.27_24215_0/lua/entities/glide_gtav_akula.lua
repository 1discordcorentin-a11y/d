-- oink.industries
-- lua source: lua/entities/glide_gtav_akula.lua
AddCSLuaFile()

if!Glide then return end

ENT.GlideCategory="GTAV_Helicopters"

ENT.Type="anim"
ENT.Base="glide_gtav_armed_heli"
ENT.PrintName="Akula"

ENT.MainRotorOffset=Vector(22,0,120)
ENT.TailRotorOffset=Vector(-320,0,30)

do
 ENT.CameraOffset=Vector(-750,0,200)

ENT.ExhaustPositions={
Vector(-30,15,90),
Vector(-30,-15,90)
}

ENT.EngineFireOffsets={
{offset=Vector(22,0,95),angle=Angle(330,0,0)}
}

ENT.StrobeLights={
{offset=Vector(-365,0,118),blinkTime=0},
{offset=Vector(24,20,-16),blinkTime=0.1},
{offset=Vector(24,-20,-16),blinkTime=0.6}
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
 ENT.MidSoundVol=0.7
 ENT.HighSoundVol=0.4

 ENT.WeaponInfo={
{name="#glide.weapons.mgs",icon="glide/icons/bullets.png"}
}

ENT.CrosshairInfo={
{iconType="dot",traceOrigin=Vector(0,0,-15)}
}

ENT.MinigunFireLoop="glide/weapons/turret_mg_loop.wav"
ENT.MinigunFireStop="glide/weapons/turret_mg_end.wav"
end
