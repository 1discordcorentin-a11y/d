-- oink.industries
-- lua source: lua/entities/glide_gtav_valkyrie.lua
AddCSLuaFile()

if!Glide then return end

ENT.GlideCategory="GTAV_Helicopters"

ENT.Type="anim"
ENT.Base="base_glide_heli"
ENT.PrintName="Valkyrie"

ENT.MainRotorOffset=Vector(5,0,110)
ENT.TailRotorOffset=Vector(-374,0,17)

DEFINE_BASECLASS("base_glide_heli")

do
 ENT.CameraOffset=Vector(-900,0,200)

ENT.ExhaustPositions={
Vector(-120,15,50),
Vector(-120,-15,50)
}

ENT.EngineFireOffsets={
{offset=Vector(-10,0,90),angle=Angle(300,0,0)}
}

ENT.MidSoundVol=0.6
 ENT.HighSoundVol=0.6

 ENT.DistantSoundPath="glide/helicopters/distant_loop_1.wav"
ENT.TailSoundPath="glide/helicopters/tail_rotor_2.wav"

ENT.JetSoundPath="glide/helicopters/jet_1.wav"
ENT.JetSoundLevel=65
 ENT.JetSoundVolume=0.15

 function ENT:OnLocalPlayerEnter(seatIndex)
self:DisableCrosshair()
self.isUsingTurret=false

 if seatIndex>2 then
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

 function ENT:AllowFirstPersonMuffledSound(seatIndex)
return seatIndex<3
 end

 local CAMERA_TYPE=Glide.CAMERA_TYPE

 function ENT:GetCameraType(seatIndex)
return seatIndex>2&&CAMERA_TYPE.TURRET||CAMERA_TYPE.AIRCRAFT
 end
end
