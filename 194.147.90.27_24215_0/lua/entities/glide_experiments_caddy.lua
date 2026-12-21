-- oink.industries
-- lua source: lua/entities/glide_experiments_caddy.lua
AddCSLuaFile()

ENT.Type="anim"
ENT.Base="base_glide_car"
ENT.PrintName="Caddy"
ENT.GlideCategory="StyledsExperiments"

ENT.ChassisModel="models/gta5/vehicles/caddy2/chassis.mdl"
ENT.MaxChassisHealth=600
ENT.CanSwitchTurnSignals=false

 do
 ENT.CameraOffset=Vector(-170,0,55)
ENT.EngineSmokeMaxZVel=60

 ENT.EngineSmokeStrips={
{offset=Vector(45,0,-5),angle=Angle(40,0,0),width=15}
}

ENT.EngineFireOffsets={
{offset=Vector(45,0,-5),angle=Angle(90,0,0),scale=0.4}
}

ENT.Headlights={
{offset=Vector(45,12.5,1),texture="glide/effects/headlight_circle2"},
{offset=Vector(45,-12.5,1),texture="glide/effects/headlight_circle2"}
}

ENT.LightSprites={
{type="headlight",offset=Vector(48,12.5,1),dir=Vector(1,0,0)},
{type="headlight",offset=Vector(48,-12.5,1),dir=Vector(1,0,0)},
}

ENT.StartSound=""
ENT.StartedSound=""
ENT.StoppedSound=""

ENT.HornSound="glide/horns/car_horn_light_1.wav"
ENT.ExhaustPopSound=""
ENT.ExternalGearSwitchSound=""
ENT.InternalGearSwitchSound=""

function ENT:AllowWindSound()
return true,1
 end

 function ENT:AllowFirstPersonMuffledSound()
return false
 end

 function ENT:OnCreateEngineStream(stream)
stream.offset=Vector(15,0,0)
stream:LoadPreset("experiment-caddy")
end

 DEFINE_BASECLASS("base_glide_car")





















function ENT:OnActivateMisc()
BaseClass.OnActivateMisc(self)

self.suspensionLRBone=self:LookupBone("suspension_lr")
self.suspensionRRBone=self:LookupBone("suspension_rr")
end

 local pos=Vector()

function ENT:OnUpdateAnimations()
BaseClass.OnUpdateAnimations(self)

if!self.suspensionLRBone then return end

 pos[1]=self:GetWheelOffset(3)+2.8
 self:ManipulateBonePosition(self.suspensionLRBone,pos)

pos[1]=self:GetWheelOffset(4)+2.8
 self:ManipulateBonePosition(self.suspensionRRBone,pos)
end
end
