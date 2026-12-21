-- oink.industries
-- lua source: lua/entities/base_glide_car/shared.lua
ENT.Type="anim"
ENT.Base="base_glide"

ENT.PrintName="Glide Car"
ENT.Author="StyledStrike"
ENT.AdminOnly=false
ENT.Editable=true


ENT.VehicleType=Glide.VEHICLE_TYPE.CAR


ENT.UneditableNWVars={}


ENT.CanSwitchSiren=false


ENT.CanSwitchHeadlights=true


ENT.CanSwitchTurnSignals=true


ENT.IsAmphibious=false

DEFINE_BASECLASS("base_glide")


function ENT:SetupDataTables()
BaseClass.SetupDataTables(self)



self:NetworkVar("Bool","IsRedlining")
self:NetworkVar("Bool","IsHonking")
self:NetworkVar("Bool","IsCruiseControlEnabled")
self:NetworkVar("Int","SirenState")

self:NetworkVar("Int","Gear")
self:NetworkVar("Float","Steering")
self:NetworkVar("Float","EngineRPM")
self:NetworkVar("Float","EngineThrottle")


self:NetworkVar("Vector","TireSmokeColor",{KeyName="TireSmokeColor",Edit={type="VectorColor",order=0,category="#glide.editvar.wheels"}})

local order=0
 local uneditable=self.UneditableNWVars


 local function AddFloatVar(key,min,max,category)
order=order+1

 local editData=Either(uneditable[key]==true||category==nil,nil,{
KeyName=key,
Edit={type="Float",order=order,min=min,max=max,category=category}
})

self:NetworkVar("Float",key,editData)
end

 local function AddBoolVar(key,category)
order=order+1

 self:NetworkVar("Bool",key,{
KeyName=key,
Edit={type="Bool",order=order,category=category}
})
end


 AddFloatVar("MaxSteerAngle",10,80,"#glide.editvar.steering")
AddFloatVar("SteerConeChangeRate",2,20,"#glide.editvar.steering")
AddFloatVar("SteerConeMaxSpeed",100,5000,"#glide.editvar.steering")
AddFloatVar("SteerConeMaxAngle",0.05,0.9,"#glide.editvar.steering")
AddFloatVar("CounterSteer",0,1,"#glide.editvar.steering")


AddBoolVar("TurboCharged","#glide.editvar.engine")
AddBoolVar("FastTransmission","#glide.editvar.engine")

AddFloatVar("MinRPM",500,5000,"#glide.editvar.engine")
AddFloatVar("MaxRPM",6000,30000,"#glide.editvar.engine")
AddFloatVar("MinRPMTorque",10,20000,"#glide.editvar.engine")
AddFloatVar("MaxRPMTorque",10,20000,"#glide.editvar.engine")
AddFloatVar("DifferentialRatio",0.05,4,"#glide.editvar.engine")
AddFloatVar("TransmissionEfficiency",0.3,1,"#glide.editvar.engine")
AddFloatVar("PowerDistribution",-1,1,"#glide.editvar.engine")


AddFloatVar("WheelRadius",10,40,"#glide.editvar.wheels")
AddFloatVar("BrakePower",500,5000,"#glide.editvar.wheels")

AddFloatVar("SuspensionLength",5,50,"#glide.editvar.suspension")
AddFloatVar("SpringStrength",100,5000,"#glide.editvar.suspension")
AddFloatVar("SpringDamper",100,10000,"#glide.editvar.suspension")

AddFloatVar("ForwardTractionMax",1000,10000,"#glide.editvar.traction")
AddFloatVar("ForwardTractionBias",-1,1,"#glide.editvar.traction")

AddFloatVar("SideTractionMultiplier",5,100,"#glide.editvar.traction")
AddFloatVar("SideTractionMaxAng",5,90,"#glide.editvar.traction")
AddFloatVar("SideTractionMax",100,5000,"#glide.editvar.traction")
AddFloatVar("SideTractionMin",100,5000,"#glide.editvar.traction")









do

 self:NetworkVarNotify("Gear",self.OnGearChange)
end
end


function ENT:UpdatePlayerPoseParameters(ply)
ply:SetPlaybackRate(1)

if CLIENT&&ply==self:GetDriver()then
 ply:SetPoseParameter("vehicle_steer",self:GetSteering())
ply:InvalidateBoneCache()
end

 return true
end


function ENT:IsReversing()
return self:GetGear()==-1
end

 do
 ENT.CameraOffset=Vector(-230,0,50)
ENT.CameraAngleOffset=Angle(4,0,0)


ENT.StartSound="Glide.Engine.CarStart"
ENT.StartTailSound="Glide.Engine.CarStartTail"
ENT.ExhaustPopSound="Glide.ExhaustPop.Sport"
ENT.StartedSound=""
ENT.StoppedSound="glide/engines/shut_down_1.wav"

ENT.ExternalGearSwitchSound="Glide.GearSwitch.External"
ENT.InternalGearSwitchSound="Glide.GearSwitch.Internal"
ENT.HornSound=")glide/horns/police_horn_1.wav"

ENT.SirenLoopSound=")glide/alarms/police_siren_3.wav"
ENT.SirenLoopAltSound=")glide/horns/police_horn_2.wav"
ENT.SirenInterruptSound="Glide.Wail.Interrupt"
ENT.SirenVolume=0.8

 ENT.TurboLoopSound="glide/engines/turbo_spin.wav"
ENT.TurboBlowoffSound="glide/engines/turbo_blowoff.wav"
ENT.TurboVolume=0.95
 ENT.TurboBlowoffVolume=0.3
 ENT.TurboPitch=100

 ENT.ReverseSound=""
ENT.BrakeReleaseSound=""
ENT.BrakeSqueakSound=""

ENT.BrakeLoopSound="Glide.BrakeDisk.Car"
ENT.BrakeLoopVolume=0.6


 ENT.ExhaustOffsets={}
ENT.ExhaustAlpha=50


 ENT.EngineSmokeStrips={}


ENT.EngineSmokeMaxZVel=100


 ENT.SirenCycle=0.8







 ENT.SirenLights={}



function ENT:OnCreateEngineStream(_stream)end



 function ENT:OnUpdateAnimations()
self:SetPoseParameter("vehicle_steer",self:GetSteering())
self:InvalidateBoneCache()
end
end
