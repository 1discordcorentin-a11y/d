-- oink.industries
-- lua source: lua/entities/base_glide_apc/shared.lua
ENT.Type="anim"
ENT.Base="base_glide_car"

ENT.PrintName="Glide Tank"
ENT.Author=".kkrill"
ENT.AdminOnly=false
ENT.AutomaticFrameAdvance=true


ENT.VehicleType=Glide.VEHICLE_TYPE.TANK


ENT.MaxChassisHealth=6000



ENT.TurretOffset=Vector(0,0,50)
ENT.HighPitchAng=-25
ENT.LowPitchAng=10
ENT.MaxYawSpeed=50
ENT.YawSpeed=1500









DEFINE_BASECLASS("base_glide_car")


function ENT:SetupDataTables()
BaseClass.SetupDataTables(self)

self:NetworkVar("Float","EnginePower")

self:NetworkVar("Angle","TurretAngle")
self:NetworkVar("Bool","IsAimingAtTarget")
end


function ENT:GetFirstPersonOffset()
return Vector(0,0,90)
end






function ENT:ManipulateTurretBones(_turretAngle)end

 do
 ENT.MaxMiscDistance=5000
 ENT.WheelSkidmarkScale=1


 function ENT:GetCameraType(_seatIndex)
return 1
 end


 ENT.EngineSmokeStrips={}


ENT.EngineSmokeMaxZVel=50


 ENT.TrackSound=")glide/tanks/tracks_leopard.wav"
ENT.TrackVolume=0.7


 ENT.StartSound="Glide.Engine.TruckStart"
ENT.StartTailSound="Glide.Engine.CarStartTail"
ENT.StartedSound="glide/engines/start_tail_truck.wav"
ENT.StoppedSound="glide/engines/shut_down_1.wav"


ENT.TurrentMoveSound="glide/tanks/turret_move.wav"
ENT.TurrentMoveVolume=1.0



 function ENT:OnCreateEngineStream(_stream)end



 function ENT:OnUpdateAnimations()end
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

 if targetAng[1]>self.LowPitchAng then
 targetAng[1]=self.LowPitchAng
 isAimingAtTarget=false

 elseif targetAng[1]<self.HighPitchAng then
 targetAng[1]=self.HighPitchAng
 isAimingAtTarget=false
 end

 currentAng[1]=ExpDecayAngle(currentAng[1],targetAng[1],10,dt)
currentAng[2]=currentAng[2]+Clamp(AngleDifference(currentAng[2],targetAng[2])*self.YawSpeed*dt,-self.MaxYawSpeed,self.MaxYawSpeed)*dt

 isAimingAtTarget=isAimingAtTarget&&targetDir:Dot(self:LocalToWorldAngles(currentAng):Forward())>0.99

 return currentAng,isAimingAtTarget
end
