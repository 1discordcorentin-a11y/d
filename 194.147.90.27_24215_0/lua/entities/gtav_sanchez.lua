-- oink.industries
-- lua source: lua/entities/gtav_sanchez.lua
AddCSLuaFile()

ENT.Type="anim"
ENT.Base="base_glide_motorcycle"
ENT.PrintName="Sanchez"

ENT.GlideCategory="Default"
ENT.ChassisModel="models/gta5/vehicles/sanchez/chassis.mdl"

DEFINE_BASECLASS("base_glide_motorcycle")


function ENT:GetFirstPersonOffset(_,localEyePos)
return localEyePos
end

 do
 ENT.CameraOffset=Vector(-170,0,50)

ENT.ExhaustOffsets={
{pos=Vector(-40,-5,15),angle=Angle(10,0,0),scale=0.7}
}

ENT.EngineSmokeStrips={
{offset=Vector(5,0,5),angle=Angle(40,180,0),width=15}
}

ENT.EngineFireOffsets={
{offset=Vector(-3,5,5),angle=Angle(90,90,0),scale=0.4},
{offset=Vector(-3,-5,5),angle=Angle(90,270,0),scale=0.4}
}

ENT.LightSprites={
{type="brake",offset=Vector(-43,0,17.5),dir=Vector(-1,0,0),lightRadius=50},
{type="taillight",offset=Vector(-43,0,17.5),dir=Vector(-1,0,0),size=15},
{type="headlight",offset=Vector(26,0,19.6),dir=Vector(1,0,0)}
}

ENT.Headlights={
{offset=Vector(29,0,27)}
}

ENT.StoppedSound="Glide.Sanchez.EngineStop"

Glide.AddSoundSet("Glide.Sanchez.EngineStop",80,100,100,{
"glide/streams/sanchez/turn_off_1.wav",
"glide/streams/sanchez/turn_off_2.wav"
})

function ENT:OnCreateEngineStream(stream)
stream.offset=Vector(5,0,0)
stream:LoadPreset("sanchez")
end

 function ENT:OnActivateMisc()
BaseClass.OnActivateMisc(self)

self.frontBoneId=self:LookupBone("front_wheel")
self.rearBoneId=self:LookupBone("rear_wheel")
end

 local Abs=math.abs
 local spinAng=Angle()

function ENT:OnUpdateAnimations()


BaseClass.OnUpdateAnimations(self)


self:SetPoseParameter("suspension_front",1 -(Abs(self:GetWheelOffset(1))/ 7))
self:SetPoseParameter("suspension_rear",1 -(Abs(self:GetWheelOffset(2))/ 7))
self:InvalidateBoneCache()

if!self.frontBoneId then return end



 spinAng[3]=-self:GetWheelSpin(1)
self:ManipulateBoneAngles(self.frontBoneId,spinAng,false)

spinAng[3]=-self:GetWheelSpin(2)
self:ManipulateBoneAngles(self.rearBoneId,spinAng,false)
end
end
