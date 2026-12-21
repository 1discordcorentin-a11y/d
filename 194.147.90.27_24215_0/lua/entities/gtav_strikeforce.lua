-- oink.industries
-- lua source: lua/entities/gtav_strikeforce.lua
AddCSLuaFile()

ENT.Type="anim"
ENT.Base="base_glide_plane"
ENT.PrintName="B-11 Strikeforce"

ENT.GlideCategory="Default"
ENT.ChassisModel="models/gta5/vehicles/strikeforce/chassis.mdl"
ENT.MaxChassisHealth=1800

ENT.PropOffset=Vector(114,0,3)

DEFINE_BASECLASS("base_glide_plane")

function ENT:SetupDataTables()
BaseClass.SetupDataTables(self)

self:NetworkVar("Bool","FiringGun")
end

 do
 ENT.CameraOffset=Vector(-600,0,150)

ENT.WeaponInfo={

[3]={name="#glide.weapons.barrage_missiles"}
}

ENT.CrosshairInfo={
{traceOrigin=Vector(0,0,-18.5)},
{traceOrigin=Vector(0,0,-19)},
{traceOrigin=Vector(0,0,-19)}
}

ENT.ExhaustPositions={
Vector(-172,50,25),
Vector(-172,-50,25)
}

ENT.StrobeLights={
{offset=Vector(-262,0,84),blinkTime=0},
{offset=Vector(-12,291,9),blinkTime=0.1},
{offset=Vector(-12,-291,9),blinkTime=0.6}
}

ENT.EngineFireOffsets={
{offset=Vector(-175,50,25),angle=Angle(270,0,0),scale=0.7},
{offset=Vector(-175,-50,25),angle=Angle(270,0,0),scale=0.7}
}

ENT.StartSound="glide/aircraft/start_4.wav"
ENT.DistantSoundPath="glide/aircraft/jet_stream.wav"
ENT.PropSoundPath=""

ENT.EngineSoundPath="glide/aircraft/engine_luxor.wav"
ENT.EngineSoundLevel=90
 ENT.EngineSoundVolume=0.45
 ENT.EngineSoundMinPitch=103
 ENT.EngineSoundMaxPitch=132

 ENT.ExhaustSoundPath="glide/aircraft/distant_laser.wav"
ENT.ExhaustSoundLevel=90
 ENT.ExhaustSoundVolume=0.5
 ENT.ExhaustSoundMinPitch=55
 ENT.ExhaustSoundMaxPitch=60

 ENT.ThrustSound="glide/aircraft/thrust_b11.wav"

function ENT:OnActivateMisc()
BaseClass.OnActivateMisc(self)

self.minigunBone=self:LookupBone("minigun")
self.propellerRBone=self:LookupBone("propeller_r")
self.propellerLBone=self:LookupBone("propeller_l")

self.rudderBone=self:LookupBone("rudder")
self.elevatorRBone=self:LookupBone("elevator_r")
self.elevatorLBone=self:LookupBone("elevator_l")
self.aileronRBone=self:LookupBone("aileron_r")
self.aileronLBone=self:LookupBone("aileron_l")

self.propSpin=0
 end

 local FrameTime=FrameTime
 local ang=Angle()

function ENT:OnUpdateAnimations()
if!self.rudderBone then return end

 ang[1]=0
 ang[2]=self:GetRudder()*-15
 ang[3]=0

 self:ManipulateBoneAngles(self.rudderBone,ang)

ang[1]=0
 ang[2]=self:GetElevator()*-20
 ang[3]=0

 self:ManipulateBoneAngles(self.elevatorRBone,ang)

ang[1]=0
 ang[2]=0
 ang[3]=self:GetElevator()*-20

 self:ManipulateBoneAngles(self.elevatorLBone,ang)

local aileron=self:GetAileron()

ang[1]=0
 ang[2]=aileron*15
 ang[3]=0

 self:ManipulateBoneAngles(self.aileronRBone,ang)

ang[2]=-ang[2]

self:ManipulateBoneAngles(self.aileronLBone,ang)

local power=self:GetPower()

if power>0.1 then
 self.propSpin=self.propSpin+FrameTime()*power*1500
 if self.propSpin>360 then self.propSpin=0 end

 ang[1]=self.propSpin
 ang[2]=0
 ang[3]=0

 self:ManipulateBoneAngles(self.propellerRBone,ang)
self:ManipulateBoneAngles(self.propellerLBone,ang)
end

 if self:GetFiringGun()then
 ang[1]=(CurTime()*500)%360
 ang[2]=0
 ang[3]=0

 self:ManipulateBoneAngles(self.minigunBone,ang)
end
 end

 function ENT:OnUpdateMisc()
BaseClass.OnUpdateMisc(self)

local sounds=self.sounds

 if self:GetFiringGun()then
 if!sounds.gunFire then
 local gunFire=self:CreateLoopingSound("gunFire",")glide/weapons/b11_turret_loop.wav",95,self)
gunFire:PlayEx(1.0,100)
end

 elseif sounds.gunFire then
 sounds.gunFire:Stop()
sounds.gunFire=nil

 self:EmitSound(")glide/weapons/b11_turret_loop_end.wav",95,100,1.0)
end
 end
end
