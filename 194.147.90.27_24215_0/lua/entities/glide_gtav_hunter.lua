-- oink.industries
-- lua source: lua/entities/glide_gtav_hunter.lua
AddCSLuaFile()

if!Glide then return end

ENT.GlideCategory="GTAV_Helicopters"

ENT.Type="anim"
ENT.Base="glide_gtav_armed_heli"
ENT.PrintName="Hunter"

ENT.MainRotorOffset=Vector(3,0,95)
ENT.TailRotorOffset=Vector(-363,3,-13)

DEFINE_BASECLASS("glide_gtav_armed_heli")

do
 ENT.CameraOffset=Vector(-950,0,200)

ENT.ExhaustPositions={
Vector(-60,45,48),
Vector(-60,-45,48)
}

ENT.EngineFireOffsets={
{offset=Vector(0,0,80),angle=Angle(300,0,0)}
}

ENT.StrobeLights={
{offset=Vector(-425,0,-25),blinkTime=0},
{offset=Vector(27,121,17),blinkTime=0.1},
{offset=Vector(27,-121,17),blinkTime=0.6}
}

ENT.DistantSoundPath="glide/helicopters/distant_loop_1.wav"
ENT.TailSoundPath="glide/helicopters/tail_rotor_2.wav"

ENT.JetSoundPath="glide/helicopters/jet_1.wav"
ENT.JetSoundLevel=65
 ENT.JetSoundVolume=0.15

 ENT.BassSoundSet="Glide.HunterRotor.Bass"
ENT.MidSoundSet="Glide.HunterRotor.Mid"
ENT.HighSoundSet="Glide.HunterRotor.High"

ENT.BassSoundVol=1.0
 ENT.MidSoundVol=0.6
 ENT.HighSoundVol=1.0

 ENT.WeaponInfo={
{name="#glide.weapons.homing_missiles",icon="glide/icons/rocket.png"},
{name="#glide.weapons.barrage_missiles",icon="glide/icons/rocket.png"}
}

ENT.CrosshairInfo={
{iconType="square",traceOrigin=Vector(0,0,-15)},
{iconType="square",traceOrigin=Vector(0,0,-15)}
}

function ENT:OnLocalPlayerEnter(seatIndex)
self:DisableCrosshair()
self.isUsingTurret=false

 if seatIndex>1 then
 self:EnableCrosshair({
iconType="dot",
color=Color(0,255,0)
})

self.isUsingTurret=true
 else
 BaseClass.OnLocalPlayerEnter(self,seatIndex)
end
 end

 function ENT:OnLocalPlayerExit()
self:DisableCrosshair()
self.isUsingTurret=false
 end

 function ENT:UpdateCrosshairPosition()
if self.isUsingTurret then
 self.crosshair.origin=Glide.GetCameraAimPos()
else
 BaseClass.UpdateCrosshairPosition(self)
end
 end

 local CAMERA_TYPE=Glide.CAMERA_TYPE

 function ENT:GetCameraType(seatIndex)
return seatIndex>1&&CAMERA_TYPE.TURRET||CAMERA_TYPE.AIRCRAFT
 end
end
