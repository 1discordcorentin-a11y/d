-- oink.industries
-- lua source: lua/entities/glide_experiments_tubile.lua
AddCSLuaFile()

ENT.Type="anim"
ENT.Base="base_glide_car"
ENT.PrintName="Tubile"

ENT.GlideCategory="StyledsExperiments"
ENT.ChassisModel="models/glide_experiments/tubile/chassis.mdl"
ENT.MaxChassisHealth=700
ENT.CanSwitchTurnSignals=true
ENT.IsAmphibious=true

DEFINE_BASECLASS("base_glide_car")


function ENT:GetFirstPersonOffset(_,localEyePos)
return localEyePos
end

 do
 ENT.CameraOffset=Vector(-170,0,43)

ENT.PropellerPositions={
Vector(-48,0,-20)
}

ENT.ExhaustOffsets={
{pos=Vector(-43.2,11,18.5),angle=Angle(0,280,0),scale=0.7}
}

ENT.EngineSmokeStrips={
{offset=Vector(-25,0,15),angle=Angle(0,180,0),width=25}
}

ENT.EngineFireOffsets={
{offset=Vector(-25,0,15),angle=Angle(0,90,0),scale=0.4},
}

ENT.LightSprites={
{type="headlight",offset=Vector(45,0,9),dir=Vector(1,0,0)},
{type="taillight",offset=Vector(-45,9.5,11.2),dir=Vector(-1,0,0),size=15},
{type="taillight",offset=Vector(-45,-9.5,11.2),dir=Vector(-1,0,0),size=15},
{type="brake",offset=Vector(-45,9.5,11.2),dir=Vector(-1,0,0),lightRadius=50},
{type="brake",offset=Vector(-45,-9.5,11.2),dir=Vector(-1,0,0),lightRadius=50},
{type="signal_left",offset=Vector(-45,9,8),dir=Vector(-1,0,0),color=Glide.DEFAULT_TURN_SIGNAL_COLOR},
{type="signal_right",offset=Vector(-45,-9,8),dir=Vector(-1,0,0),color=Glide.DEFAULT_TURN_SIGNAL_COLOR},
}

ENT.Headlights={
{offset=Vector(45,0,11),texture="glide/effects/headlight_circle2"}
}

ENT.EngineSmokeMaxZVel=20
 ENT.ExternalGearSwitchSound=""
ENT.InternalGearSwitchSound=""

ENT.StartSound="glide/engines/start_bike_2.wav"
ENT.StartedSound="glide/streams/gauntlet_classic/start.wav"


ENT.HornSound="glide/horns/car_horn_light_1.wav"
ENT.ExhaustPopSound="GlideExperiments.Sports2.ExhaustPop"

ENT.TurboBlowoffSound="GlideExperiments.DumpValve"
ENT.TurboBlowoffVolume=0.7
 ENT.TurboPitch=100


 function ENT:AllowWindSound()
return true,1
 end


 function ENT:AllowFirstPersonMuffledSound()
return false
 end

 function ENT:OnCreateEngineStream(stream)
stream.offset=Vector(-10,0,0)
stream:LoadPreset("experiment-predator_v8")
end

 local POSE_DATA={
["ValveBiped.Bip01_L_Thigh"]=Angle(1,-8,0),
["ValveBiped.Bip01_R_Thigh"]=Angle(-2,-8,0),
["ValveBiped.Bip01_L_Calf"]=Angle(5,0,0),
["ValveBiped.Bip01_R_Calf"]=Angle(-5,0,0)
}

function ENT:GetSeatBoneManipulations()
return POSE_DATA
 end

 function ENT:OnActivateMisc()
BaseClass.OnActivateMisc(self)

self.flSpringBoneId=self:LookupBone("spring_fl")
self.frSpringBoneId=self:LookupBone("spring_fr")
self.rlSpringBoneId=self:LookupBone("spring_rl")
self.rrSpringBoneId=self:LookupBone("spring_rr")
end

 local pos=Vector()

function ENT:OnUpdateAnimations()
BaseClass.OnUpdateAnimations(self)

if!self.flSpringBoneId then return end

 pos[2]=self:GetWheelOffset(1)+9
 self:ManipulateBonePosition(self.flSpringBoneId,pos)

pos[2]=self:GetWheelOffset(2)+9
 self:ManipulateBonePosition(self.rlSpringBoneId,pos)

pos[2]=self:GetWheelOffset(3)+9
 self:ManipulateBonePosition(self.frSpringBoneId,pos)

pos[2]=self:GetWheelOffset(4)+9
 self:ManipulateBonePosition(self.rrSpringBoneId,pos)
end
end
