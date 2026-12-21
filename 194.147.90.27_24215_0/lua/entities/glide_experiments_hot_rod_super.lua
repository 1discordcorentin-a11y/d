-- oink.industries
-- lua source: lua/entities/glide_experiments_hot_rod_super.lua
AddCSLuaFile()

ENT.Type="anim"
ENT.Base="base_glide_car"
ENT.PrintName="Hot Rod Super"
ENT.GlideCategory="StyledsExperiments"

ENT.ChassisModel="models/gta5/vehicles/hot_rod_super/chassis.mdl"
ENT.MaxChassisHealth=700
ENT.CanSwitchTurnSignals=true

function ENT:GetFirstPersonOffset(_,localEyePos)
return localEyePos
end

function ENT:GetPlayerSitSequence(_seatIndex)
return "drive_airboat"
end

 do
 ENT.CameraOffset=Vector(-170,0,50)

ENT.ExhaustOffsets={
{pos=Vector(-43,0,6),angle=Angle(20,0,0),scale=0.7}
}

ENT.EngineSmokeStrips={
{offset=Vector(5,0,-5),angle=Angle(40,180,0),width=15}
}

ENT.EngineSmokeMaxZVel=20

 ENT.EngineFireOffsets={
{offset=Vector(-3,5,-5),angle=Angle(90,90,0),scale=0.4},
{offset=Vector(-3,-5,-5),angle=Angle(90,270,0),scale=0.4}
}

ENT.LightSprites={
{type="headlight",offset=Vector(38,10,5),dir=Vector(1,0,0)},
{type="headlight",offset=Vector(38,-10,5),dir=Vector(1,0,0)},
{type="taillight",offset=Vector(-41,7.5,-1.5),dir=Vector(-1,0,0),size=15,signal="left"},
{type="taillight",offset=Vector(-41,-7.5,-1.5),dir=Vector(-1,0,0),size=15,signal="right"},
{type="brake",offset=Vector(-41,3.9,-1.5),dir=Vector(-1,0,0),lightRadius=20,size=18},
{type="brake",offset=Vector(-41,-3.9,-1.5),dir=Vector(-1,0,0),lightRadius=20,size=18}
}

ENT.Headlights={
{offset=Vector(30,0,13)}
}

ENT.StartSound="glide_experiments/rotary/ignition.wav"
ENT.StartedSound="glide_experiments/rotary/startup.wav"
ENT.StoppedSound="glide_experiments/rotary/shutdown.wav"

ENT.HornSound="glide/horns/car_horn_light_1.wav"
ENT.ExhaustPopSound="GlideExperiments.Rotary.ExhaustPop"

ENT.TurboLoopSound=""
ENT.TurboBlowoffSound="GlideExperiments.Rotary.DumpValve"
ENT.TurboBlowoffVolume=1.0
 ENT.TurboPitch=100

 ENT.ExternalGearSwitchSound=""
ENT.InternalGearSwitchSound=""

function ENT:AllowWindSound()
return true,1
 end

 function ENT:AllowFirstPersonMuffledSound()
return false
 end

 function ENT:OnCreateEngineStream(stream)
stream.offset=Vector(-15,0,0)
stream:LoadPreset("experiment-rotary")
end

 local POSE_DATA={
["ValveBiped.Bip01_L_UpperArm"]=Angle(-3,5,0),
["ValveBiped.Bip01_R_UpperArm"]=Angle(6,8,-5),
["ValveBiped.Bip01_L_Thigh"]=Angle(0,-15,0),
["ValveBiped.Bip01_L_Calf"]=Angle(-20,75,0),
["ValveBiped.Bip01_R_Thigh"]=Angle(0,-15,0),
["ValveBiped.Bip01_R_Calf"]=Angle(20,75,0),
["ValveBiped.Bip01_L_Foot"]=Angle(-10,-40,0),
["ValveBiped.Bip01_R_Foot"]=Angle(10,-40,0)
}

function ENT:GetSeatBoneManipulations()
return POSE_DATA
 end

 DEFINE_BASECLASS("base_glide_car")

function ENT:OnActivateMisc()
BaseClass.OnActivateMisc(self)

self.handlebarsBoneId=self:LookupBone("handlebars")
self.cogBoneId=self:LookupBone("cog")
self.transmissionBoneId=self:LookupBone("transmission_r")
self.rearSpringBoneId=self:LookupBone("spring_rear")
self.flSuspensionBoneId=self:LookupBone("suspension_fl")
self.frSuspensionBoneId=self:LookupBone("suspension_fr")
self.flSpringBoneId=self:LookupBone("spring_fl")
self.frSpringBoneId=self:LookupBone("spring_fr")
end

 local Abs=math.abs
 local Clamp=math.Clamp
 local ang=Angle()

function ENT:OnUpdateAnimations()
if!self.handlebarsBoneId then return end

 ang[1]=0
 ang[2]=0
 ang[3]=self:GetSteering()*-28
 self:ManipulateBoneAngles(self.handlebarsBoneId,ang)


ang[2]=0
 ang[3]=-self:GetWheelSpin(3)
self:ManipulateBoneAngles(self.cogBoneId,ang)

local offset=Clamp(Abs(self:GetWheelOffset(3)+self:GetWheelOffset(4))/ 30,0,1)
local invOffset=1 - offset


 ang[1]=0
 ang[2]=-30+invOffset*40
 ang[3]=0
 self:ManipulateBoneAngles(self.transmissionBoneId,ang)


ang[2]=0
 ang[3]=10 - offset*25
 self:ManipulateBoneAngles(self.rearSpringBoneId,ang)
self:ManipulateBoneScale(self.rearSpringBoneId,Vector(1,1,0.9+offset*0.7))


offset=Clamp(Abs(self:GetWheelOffset(1))/ 15,0,1)
ang[1]=25 - offset*75
 ang[3]=0
 self:ManipulateBoneAngles(self.flSuspensionBoneId,ang)

ang[1]=20 - offset*40
 ang[2]=0
 ang[3]=0
 self:ManipulateBoneAngles(self.flSpringBoneId,ang)
self:ManipulateBoneScale(self.flSpringBoneId,Vector(1,1,0.65+offset*0.7))

offset=Clamp(Abs(self:GetWheelOffset(2))/ 15,0,1)
ang[1]=-25+offset*75
 ang[3]=0
 self:ManipulateBoneAngles(self.frSuspensionBoneId,ang)

ang[1]=-20+offset*40
 ang[2]=0
 ang[3]=0
 self:ManipulateBoneAngles(self.frSpringBoneId,ang)
self:ManipulateBoneScale(self.frSpringBoneId,Vector(1,1,0.65+offset*0.7))
end
end
