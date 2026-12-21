-- oink.industries
-- lua source: lua/entities/glide_gtav_buzzard2.lua
AddCSLuaFile()

if!Glide then return end

ENT.GlideCategory="GTAV_Helicopters"

ENT.Type="anim"
ENT.Base="glide_gtav_armed_heli"
ENT.PrintName="Buzzard (Weaponized)"

ENT.MainRotorOffset=Vector(0,0,92)
ENT.TailRotorOffset=Vector(-232,5,65)

ENT.CanSwitchHeadlights=true

 do
 ENT.CameraOffset=Vector(-550,0,150)

ENT.ExhaustPositions={
Vector(-100,0,25)
}

ENT.EngineFireOffsets={
{offset=Vector(0,0,75),angle=Angle(330,0,0)}
}

ENT.StrobeLights={
{offset=Vector(-245,0,124),blinkTime=0},
{offset=Vector(86,0,7.5),blinkTime=0.5}
}

ENT.StrobeLightColors={
Color(255,255,255),
Color(255,255,255)
}

ENT.Headlights={
{offset=Vector(83,0,29),texture="glide/effects/headlight_circle"}
}

ENT.LightSprites={
{type="headlight",offset=Vector(82,0,29),dir=Vector(1,0,0)}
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
{name="#glide.weapons.mgs",icon="glide/icons/bullets.png"},
{name="#glide.weapons.homing_missiles",icon="glide/icons/rocket.png"},
{name="#glide.weapons.missiles",icon="glide/icons/rocket.png"}
}

ENT.CrosshairInfo={
{iconType="dot"},
{iconType="square"},
{iconType="square"}
}

function ENT:AllowFirstPersonMuffledSound(seatIndex)
return seatIndex<3
 end
end
