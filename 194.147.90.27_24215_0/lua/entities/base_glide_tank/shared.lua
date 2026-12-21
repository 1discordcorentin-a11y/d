-- oink.industries
-- lua source: lua/entities/base_glide_tank/shared.lua
ENT.Type="anim"
ENT.Base="base_glide_car"

ENT.PrintName="Glide Tank"
ENT.Author="StyledStrike"
ENT.AdminOnly=false
ENT.AutomaticFrameAdvance=true


ENT.VehicleType=Glide.VEHICLE_TYPE.TANK


ENT.MaxChassisHealth=6000


ENT.UneditableNWVars={
WheelRadius=true,
BrakePower=true,
SuspensionLength=true,
SpringStrength=true,
SpringDamper=true,

SideTractionMultiplier=true,
SideTractionMaxAng=true,
SideTractionMin=true,
SideTractionMax=true,

MinRPM=true,
MaxRPM=true,
MinRPMTorque=true,
MaxRPMTorque=true,
DifferentialRatio=true,
TransmissionEfficiency=true,
PowerDistribution=true,
ForwardTractionMax=true,
ForwardTractionBias=true
}







ENT.TurretOffset=Vector(0,0,50)


ENT.PitchAngMax=-25
ENT.PitchAngMin=10

ENT.MaxYawSpeed=50
ENT.YawAcceleration=1500

DEFINE_BASECLASS("base_glide_car")


function ENT:SetupDataTables()
BaseClass.SetupDataTables(self)

self:NetworkVar("Float","TrackSpeed")
self:NetworkVar("Angle","TurretAngle")
self:NetworkVar("Bool","IsAimingAtTarget")
end


function ENT:GetFirstPersonOffset()
return Vector(0,0,90)
end


function ENT:GetPlayerSitSequence(_seatIndex)
return "sit"
end







function ENT:ManipulateTurretBones(_turretAngle)end

 do
 ENT.WheelSkidmarkScale=1


 function ENT:GetCameraType(_seatIndex)
return 1
 end


 ENT.TrackSound=")glide/tanks/tracks_leopard.wav"
ENT.TrackVolume=0.7


 ENT.TurrentMoveSound="glide/tanks/turret_move.wav"
ENT.TurrentMoveVolume=1.0


 ENT.StartSound="Glide.Engine.TruckStart"
ENT.StartedSound="glide/engines/start_tail_truck.wav"
end












































local Clamp=math.Clamp
local ExpDecayAngle=Glide.ExpDecayAngle
local AngleDifference=Glide.AngleDifference

function ENT:UpdateTurret(driver,dt,currentAng)
local aimPos=SERVER&&driver:GlideGetAimPos()||Glide.GetCameraAimPos()
local origin=self:LocalToWorld(self.TurretOffset)
local targetDir=aimPos - origin
 targetDir:Normalize()

local targetAng=self:WorldToLocalAngles(targetDir:Angle())
local isAimingAtTarget=true

 if targetAng[1]>self.PitchAngMin then
 targetAng[1]=self.PitchAngMin
 isAimingAtTarget=false

 elseif targetAng[1]<self.PitchAngMax then
 targetAng[1]=self.PitchAngMax
 isAimingAtTarget=false
 end

 currentAng[1]=ExpDecayAngle(currentAng[1],targetAng[1],10,dt)
currentAng[2]=currentAng[2]+Clamp(AngleDifference(currentAng[2],targetAng[2])*self.YawAcceleration*0.01,-self.MaxYawSpeed,self.MaxYawSpeed)*dt

 isAimingAtTarget=isAimingAtTarget&&targetDir:Dot(self:LocalToWorldAngles(currentAng):Forward())>0.99

 return currentAng,isAimingAtTarget
end
