-- oink.industries
-- lua source: lua/entities/gtav_wolfsbane.lua
AddCSLuaFile()

ENT.Type="anim"
ENT.Base="base_glide_motorcycle"
ENT.PrintName="Wolfsbane"

ENT.GlideCategory="Default"
ENT.ChassisModel="models/gta5/vehicles/wolfsbane/chassis.mdl"

DEFINE_BASECLASS("base_glide_motorcycle")


function ENT:GetFirstPersonOffset(_,localEyePos)
return localEyePos
end

 do
 ENT.CameraOffset=Vector(-170,0,40)
ENT.StartSound="Glide.Engine.BikeStart2"
ENT.WheelSkidmarkScale=0.45

 ENT.ExhaustOffsets={
{pos=Vector(-30,-7.5,-13.5),scale=0.7},
{pos=Vector(-7,-5.5,-15.6),scale=0.7}
}

ENT.EngineSmokeStrips={
{offset=Vector(5,0,-5),angle=Angle(40,180,0),width=15}
}

ENT.EngineFireOffsets={
{offset=Vector(-3,5,-5),angle=Angle(90,90,0),scale=0.4},
{offset=Vector(-3,-5,-5),angle=Angle(90,270,0),scale=0.4}
}

ENT.LightSprites={
{type="brake",offset=Vector(-45,0,5),dir=Vector(-1,0,0),lightRadius=50},
{type="taillight",offset=Vector(-45,0,5),dir=Vector(-1,0,0),size=15},
{type="headlight",offset=Vector(27,0,17),dir=Vector(1,0,0)}
}

ENT.Headlights={
{offset=Vector(28,0,27),texture="glide/effects/headlight_circle2"}
}

function ENT:OnCreateEngineStream(stream)
stream.offset=Vector(5,0,0)
stream:LoadPreset("wolfsbane")
end

 local POSE_DATA={
["ValveBiped.Bip01_L_Thigh"]=Angle(-5,-25,0),
["ValveBiped.Bip01_L_Calf"]=Angle(-8,30,25),
["ValveBiped.Bip01_R_Thigh"]=Angle(5,-25,0),
["ValveBiped.Bip01_R_Calf"]=Angle(8,30,-25)
}

local DRIVER_POSE_DATA={
["ValveBiped.Bip01_L_UpperArm"]=Angle(-8,10,0),
["ValveBiped.Bip01_R_UpperArm"]=Angle(10,8,5),

["ValveBiped.Bip01_L_Thigh"]=Angle(-3,2,0),
["ValveBiped.Bip01_L_Calf"]=Angle(-1,7,0),
["ValveBiped.Bip01_L_Foot"]=Angle(0,-35,0),

["ValveBiped.Bip01_R_Thigh"]=Angle(5,2,0),
["ValveBiped.Bip01_R_Calf"]=Angle(-1,7,0),
["ValveBiped.Bip01_R_Foot"]=Angle(0,-35,0),
}

local FrameTime=FrameTime
 local ExpDecayAngle=Glide.ExpDecayAngle



 function ENT:GetSeatBoneManipulations(seatIndex)
if seatIndex>1 then
 return POSE_DATA
 end

 local decay=5
 local dt=FrameTime()
local resting=self:GetVelocity():Length()<30

 local thigh=DRIVER_POSE_DATA["ValveBiped.Bip01_L_Thigh"]
local calf=DRIVER_POSE_DATA["ValveBiped.Bip01_L_Calf"]
local foot=DRIVER_POSE_DATA["ValveBiped.Bip01_L_Foot"]

thigh[1]=ExpDecayAngle(thigh[1],resting&&-25||-3,decay,dt)
thigh[2]=ExpDecayAngle(thigh[2],resting&&15||2,decay,dt)
thigh[3]=ExpDecayAngle(thigh[3],resting&&-5||0,decay,dt)

calf[1]=ExpDecayAngle(calf[1],resting&&-3||-1,decay,dt)
calf[2]=ExpDecayAngle(calf[2],resting&&3||7,decay,dt)

foot[2]=ExpDecayAngle(foot[2],resting&&0||-35,decay,dt)

return DRIVER_POSE_DATA
 end

 function ENT:OnActivateMisc()
BaseClass.OnActivateMisc(self)

self.frontBoneId=self:LookupBone("wheel_f")
self.rearBoneId=self:LookupBone("wheel_r")
self.beltTextureScroll=Vector()
end

 local spinAng=Angle()

function ENT:OnUpdateAnimations()


BaseClass.OnUpdateAnimations(self)

if!self.frontBoneId then return end



 spinAng[3]=-self:GetWheelSpin(1)
self:ManipulateBoneAngles(self.frontBoneId,spinAng,false)

spinAng[3]=-self:GetWheelSpin(2)
self:ManipulateBoneAngles(self.rearBoneId,spinAng,false)

local scroll=self.beltTextureScroll
 if scroll&&self:IsEngineOn()then
 scroll[1]=(scroll[1]+FrameTime()*(4+self.rpmFraction*15))%1
 end
 end

 local matScroll=Material("models/gta5/vehicles/wolfsbane/vehicle_gen_bikedetail_diff_scroll")
local scrollMatrix=Matrix()

function ENT:Draw(flags)
local scroll=self.beltTextureScroll
 if!scroll then return end

 scrollMatrix:SetTranslation(scroll)
matScroll:SetMatrix("$basetexturetransform",scrollMatrix)

BaseClass.Draw(self,flags)
end
end
