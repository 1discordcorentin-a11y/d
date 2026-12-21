-- oink.industries
-- lua source: lua/entities/glide_gtav_annihilator.lua
AddCSLuaFile()

if!Glide then return end

ENT.GlideCategory="GTAV_Helicopters"

ENT.Type="anim"
ENT.Base="glide_gtav_armed_heli"
ENT.PrintName="Annihilator"

ENT.MainRotorOffset=Vector(0,0,110)
ENT.TailRotorOffset=Vector(-397,15,115)

do
 ENT.CameraOffset=Vector(-800,0,180)
ENT.MidSoundVol=0.5

 ENT.ExhaustPositions={
Vector(-88,38,70),
Vector(-88,-38,70)
}

ENT.EngineFireOffsets={
{offset=Vector(0,0,90),angle=Angle(300,0,0),scale=1.5}
}

ENT.WeaponInfo={
{name="#glide.weapons.mgs",icon="glide/icons/bullets.png"}
}

ENT.CrosshairInfo={
{iconType="dot"}
}

function ENT:AllowFirstPersonMuffledSound(seatIndex)
return seatIndex<3
 end
end
