-- oink.industries
-- lua source: lua/entities/gtav_blazer.lua
AddCSLuaFile()

ENT.Type="anim"
ENT.Base="base_glide_car"
ENT.PrintName="Blazer"

ENT.GlideCategory="Default"
ENT.ChassisModel="models/gta5/vehicles/blazer/chassis.mdl"
ENT.MaxChassisHealth=700
ENT.CanSwitchTurnSignals=false

DEFINE_BASECLASS("base_glide_car")


function ENT:GetFirstPersonOffset(_,localEyePos)
return localEyePos
end


function ENT:GetPlayerSitSequence(_seatIndex)
return "drive_airboat"
end

 do
 ENT.CameraOffset=Vector(-170,0,43)

ENT.ExhaustOffsets={
{pos=Vector(-39,10,11),angle=Angle(20,0,0),scale=0.7}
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
{type="brake",offset=Vector(-33,0,9),dir=Vector(-1,0,0),lightRadius=50},
{type="taillight",offset=Vector(-33,0,9),dir=Vector(-1,0,0),size=15},
{type="headlight",offset=Vector(20,0,9),dir=Vector(1,0,0)}
}

ENT.Headlights={
{offset=Vector(19,0,18)}
}

ENT.StartSound="Glide.Engine.BikeStart1"
ENT.StoppedSound="Glide.Sanchez.EngineStop"
ENT.HornSound="glide/horns/car_horn_light_1.wav"
ENT.ExternalGearSwitchSound=""
ENT.InternalGearSwitchSound=""


function ENT:AllowWindSound()
return true,1
 end


 function ENT:AllowFirstPersonMuffledSound()
return false
 end

 function ENT:OnCreateEngineStream(stream)
stream.offset=Vector(5,0,0)
stream:LoadPreset("sanchez")
end

 local POSE_DATA={
["ValveBiped.Bip01_L_UpperArm"]=Angle(-3,5,0),
["ValveBiped.Bip01_R_UpperArm"]=Angle(6,8,-5),
["ValveBiped.Bip01_L_Thigh"]=Angle(0,-15,0),
["ValveBiped.Bip01_L_Calf"]=Angle(-20,80,0),
["ValveBiped.Bip01_R_Thigh"]=Angle(0,-15,0),
["ValveBiped.Bip01_R_Calf"]=Angle(20,80,0)
}

function ENT:GetSeatBoneManipulations()
return POSE_DATA
 end

 function ENT:OnActivateMisc()
BaseClass.OnActivateMisc(self)

self.handlebarsBoneId=self:LookupBone("handlebars")
self.boneGear=self:LookupBone("misc_a")
self.boneTransmission=self:LookupBone("transmission")
self.boneSuspensionFL=self:LookupBone("suspension_fl")
self.boneSuspensionFR=self:LookupBone("suspension_fr")
self.boneSpringR=self:LookupBone("spring_rear")
end

 local Abs=math.abs
 local Clamp=math.Clamp

 local steerAngle=Angle()
local tempAngle=Angle()

local GEAR_OFFSET_DOWN=Vector(2,0,-10.5)
local GEAR_OFFSET_UP=Vector(0,0,4)

function ENT:OnUpdateAnimations()
if!self.handlebarsBoneId then return end

 steerAngle[1]=self:GetSteering()*-28
 self:ManipulateBoneAngles(self.handlebarsBoneId,steerAngle)


tempAngle[2]=0
 tempAngle[3]=-self:GetWheelSpin(3)
self:ManipulateBoneAngles(self.boneGear,tempAngle)


local offset=Clamp(Abs(self:GetWheelOffset(3)+self:GetWheelOffset(4))/ 30,0,1)
local invOffset=1 - offset

 tempAngle[3]=-30+invOffset*40
 self:ManipulateBoneAngles(self.boneTransmission,tempAngle)
self:ManipulateBonePosition(self.boneGear,(GEAR_OFFSET_DOWN*offset)+(GEAR_OFFSET_UP*invOffset))


tempAngle[3]=10 - offset*25
 self:ManipulateBoneAngles(self.boneSpringR,tempAngle)
self:ManipulateBoneScale(self.boneSpringR,Vector(1,0.9+offset*0.7,1))
self:ManipulateBonePosition(self.boneSpringR,Vector(0,0,1.5+offset*-5))


tempAngle[3]=0

 offset=Clamp(Abs(self:GetWheelOffset(1))/ 15,0,1)
tempAngle[2]=25 - offset*75
 self:ManipulateBoneAngles(self.boneSuspensionFL,tempAngle)

offset=Clamp(Abs(self:GetWheelOffset(2))/ 15,0,1)
tempAngle[2]=-25+offset*75
 self:ManipulateBoneAngles(self.boneSuspensionFR,tempAngle)
end
end
