-- oink.industries
-- lua source: lua/entities/gtav_rhino.lua
AddCSLuaFile()

ENT.Type="anim"
ENT.Base="base_glide_tank"
ENT.PrintName="Rhino"

ENT.GlideCategory="Default"
ENT.ChassisModel="models/gta5/vehicles/rhino/chassis.mdl"


ENT.CanSwitchHeadlights=false
ENT.CanSwitchTurnSignals=false

ENT.MaxYawSpeed=40
ENT.YawAcceleration=1000

DEFINE_BASECLASS("base_glide_tank")

do
 ENT.CameraOffset=Vector(-380,0,150)

ENT.EngineFireOffsets={
{offset=Vector(-110,0,30),angle=Angle(0,90,0),scale=1.5}
}

ENT.EngineSmokeStrips={
{offset=Vector(-130,40,18),angle=Angle(0,180,0),width=35},
{offset=Vector(-130,-40,18),angle=Angle(0,180,0),width=35}
}

ENT.HornSound="glide/horns/large_truck_horn_2.wav"
ENT.ExhaustPopSound=""

function ENT:OnCreateEngineStream(stream)
stream:LoadPreset("rhino")
stream.offset=Vector(-30,0,0)
end

 function ENT:OnActivateMisc()
self:SetupLeftTrack(4,"models/gta5/vehicles/rhino/tracks","models/gta5/vehicles/rhino/tracks_n")
self:SetupRightTrack(5,"models/gta5/vehicles/rhino/tracks","models/gta5/vehicles/rhino/tracks_n")

self.lastSpinL=0
 self.lastSpinR=0


 self.turretBase=self:LookupBone("turret_base")
self.cannonBase=self:LookupBone("cannon_base")


self.pivotFL=self:LookupBone("misc_fl")
self.pivotRL=self:LookupBone("misc_rl")
self.pivotFR=self:LookupBone("misc_fr")
self.pivotRR=self:LookupBone("misc_rr")


self.suspensionL1=self:LookupBone("suspension_l1")
self.suspensionL2=self:LookupBone("suspension_l2")
self.suspensionL3=self:LookupBone("suspension_l3")
self.suspensionL4=self:LookupBone("suspension_l4")
self.suspensionL5=self:LookupBone("suspension_l5")

self.leftWheels={
self:LookupBone("wheel_l1"),
self:LookupBone("wheel_l2"),
self:LookupBone("wheel_l3"),
self:LookupBone("wheel_l4"),
self:LookupBone("wheel_l5")
}


self.suspensionR1=self:LookupBone("suspension_r1")
self.suspensionR2=self:LookupBone("suspension_r2")
self.suspensionR3=self:LookupBone("suspension_r3")
self.suspensionR4=self:LookupBone("suspension_r4")
self.suspensionR5=self:LookupBone("suspension_r5")

self.rightWheels={
self:LookupBone("wheel_r1"),
self:LookupBone("wheel_r2"),
self:LookupBone("wheel_r3"),
self:LookupBone("wheel_r4"),
self:LookupBone("wheel_r5")
}
end

 local spinAng=Angle()
local offset=Vector()

function ENT:OnUpdateAnimations()
if!self.pivotFL then return end

 local dt=FrameTime()
local spinL=-self:GetWheelSpin(2)

spinAng[1]=0
 spinAng[2]=0
 spinAng[3]=spinL

 self.leftTrackScroll[1]=self.leftTrackScroll[1]+(self.lastSpinL - spinL)*dt*0.4
 self.lastSpinL=spinL

 self:ManipulateBoneAngles(self.pivotFL,spinAng)
self:ManipulateBoneAngles(self.pivotRL,spinAng)

for _,id in ipairs(self.leftWheels)do
 self:ManipulateBoneAngles(id,spinAng)
end

 local spinR=-self:GetWheelSpin(5)
spinAng[3]=spinR

 self.rightTrackScroll[1]=self.rightTrackScroll[1]+(self.lastSpinR - spinR)*dt*0.35
 self.lastSpinR=spinR

 self:ManipulateBoneAngles(self.pivotFR,spinAng)
self:ManipulateBoneAngles(self.pivotRR,spinAng)

for _,id in ipairs(self.rightWheels)do
 self:ManipulateBoneAngles(id,spinAng)
end


 local l1=self:GetWheelOffset(1)+14
 local l3=self:GetWheelOffset(2)+14
 local l5=self:GetWheelOffset(3)+14

 offset[2]=l1
 self:ManipulateBonePosition(self.suspensionL1,offset)

offset[2]=(l1+l3)*0.5
 self:ManipulateBonePosition(self.suspensionL2,offset)

offset[2]=l3
 self:ManipulateBonePosition(self.suspensionL3,offset)

offset[2]=(l3+l5)*0.5
 self:ManipulateBonePosition(self.suspensionL4,offset)

offset[2]=l5
 self:ManipulateBonePosition(self.suspensionL5,offset)


local r1=self:GetWheelOffset(4)+14
 local r3=self:GetWheelOffset(5)+14
 local r5=self:GetWheelOffset(6)+14

 offset[2]=r1
 self:ManipulateBonePosition(self.suspensionR1,offset)

offset[2]=(r1+r3)*0.5
 self:ManipulateBonePosition(self.suspensionR2,offset)

offset[2]=r3
 self:ManipulateBonePosition(self.suspensionR3,offset)

offset[2]=(r3+r5)*0.5
 self:ManipulateBonePosition(self.suspensionR4,offset)

offset[2]=r5
 self:ManipulateBonePosition(self.suspensionR5,offset)
end
end

































































local ang=Angle()

function ENT:ManipulateTurretBones(turretAng)
if!self.turretBase then return end

 ang[1]=turretAng[2]
ang[2]=0
 ang[3]=0

 self:ManipulateBoneAngles(self.turretBase,ang,false)

ang[1]=0
 ang[2]=0
 ang[3]=turretAng[1]

self:ManipulateBoneAngles(self.cannonBase,ang,false)
end
