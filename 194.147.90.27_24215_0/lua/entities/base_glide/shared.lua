-- oink.industries
-- lua source: lua/entities/base_glide/shared.lua
ENT.Type="anim"
ENT.Base="base_anim"

ENT.PrintName="Glide Base Vehicle"
ENT.Author="StyledStrike"
ENT.Purpose="Move around"
ENT.Instructions="Aim at it, then press USE to enter"
ENT.AdminOnly=false
ENT.RenderGroup=RENDERGROUP_BOTH

ENT.VJ_ID_Destructible=true
ENT.VJ_ID_Vehicle=true


ENT.IsGlideVehicle=true
ENT.VehicleType=Glide.VEHICLE_TYPE.UNDEFINED


ENT.MaxChassisHealth=1000


ENT.CanSwitchHeadlights=false


ENT.CanSwitchTurnSignals=false


ENT.TurnSignalCycle=0.8










function ENT:SetupDataTables()



self:NetworkVar("Entity","Driver")
self:NetworkVar("Int","EngineState")
self:NetworkVar("Bool","IsEngineOnFire")
self:NetworkVar("Bool","IsLocked")

self:NetworkVar("Int","LockOnState")
self:NetworkVar("Entity","LockOnTarget")

self:NetworkVar("Float","ChassisHealth")
self:NetworkVar("Float","EngineHealth")

self:NetworkVar("Float","BrakeValue")
self:NetworkVar("Int","HeadlightState")
self:NetworkVar("Int","TurnSignalState")
self:NetworkVar("Int","ConnectedReceptacleCount")







self:NetworkVar("Int","WaterState")

do
 self:NetworkVarNotify("WaterState",self.OnWaterStateChange)
end


 local editData=nil

 if self.CanSwitchHeadlights then
 editData={KeyName="HeadlightColor",Edit={type="VectorColor",order=0,category="#glide.settings"}}
end

 self:NetworkVar("Vector","HeadlightColor",editData)


self:SetDriver(NULL)
self:SetEngineState(0)
self:SetIsEngineOnFire(false)

self:SetLockOnState(0)
self:SetLockOnTarget(NULL)

self:SetBrakeValue(0)
self:SetHeadlightState(0)
self:SetTurnSignalState(0)


self:NetworkVarNotify("EngineState",self.OnEngineStateChange)

do

 self:NetworkVarNotify("LockOnState",self.OnLockOnStateChange)


self:NetworkVarNotify("HeadlightColor",self.OnHeadlightColorChange)
end
end

function ENT:GravGunPickupAllowed(_ply)
return false
end

do
 local gravGunPuntCvar=GetConVar("glide_allow_gravity_gun_punt")

function ENT:GravGunPunt(_ply)
return gravGunPuntCvar:GetBool()
end
end


function ENT:IsEngineOn()
return self:GetEngineState()>1
end



function ENT:IsReversing()
return false
end



function ENT:IsBraking()
return self:GetBrakeValue()>0.1
end


function ENT:OnPostInitialize()end
function ENT:OnEntityReload()end
function ENT:OnTurnOn()end
function ENT:OnTurnOff()end
function ENT:UpdatePlayerPoseParameters(_ply)return false end

function ENT:GetPlayerSitSequence(seatIndex)


return seatIndex>1&&"sit"||"drive_jeep"
end

function ENT:GetFirstPersonOffset(_seatIndex,localEyePos)
localEyePos[1]=localEyePos[1]+10
 localEyePos[3]=localEyePos[3]+5

 return localEyePos
end

 do
 ENT.Spawnable=false


 ENT.CameraOffset=Vector(-200,0,50)
ENT.CameraCenterOffset=Vector(0,0,0)
ENT.CameraAngleOffset=Angle(6,0,0)



ENT.CameraTrailerDistanceMultiplier=0.3


 ENT.CameraTrailerOffset=Vector(-150,0,10)





ENT.MaxFeaturesDistance=5000


 ENT.StartSound=""
ENT.StartTailSound=""






ENT.EngineFireOffsets={}


ENT.WheelSkidmarkScale=0.5


 ENT.LightSprites={}


ENT.Headlights={}


ENT.TurnSignalPitch=90
 ENT.TurnSignalVolume=0.75
 ENT.TurnSignalTickOnSound=")glide/headlights_on.wav"
ENT.TurnSignalTickOffSound=")glide/headlights_off.wav"





ENT.FallOnWaterSound="Glide.Collision.BoatLandOnWater"

ENT.WaterSideSlideLoop=")ambient/levels/canals/dam_water_loop2.wav"
ENT.WaterSideSlideVolume=0.8
 ENT.WaterSideSlidePitch=255

 ENT.FastWaterLoop="vehicles/airboat/pontoon_fast_water_loop1.wav"
ENT.FastWaterPitch=110
 ENT.FastWaterVolume=0.5

 ENT.CalmWaterLoop=")vehicles/airboat/pontoon_stopped_water_loop1.wav"
ENT.CalmWaterPitch=100
 ENT.CalmWaterVolume=0.9



 ENT.PropellerPositions={}



ENT.WaterParticlesScale=1


 function ENT:ShouldActivateSounds()return true end
 function ENT:OnActivateSounds()end
 function ENT:OnDeactivateSounds()end
 function ENT:OnUpdateSounds()end
 function ENT:OnUpdateAnimations()end

 function ENT:OnLocalPlayerEnter(_seatIndex)end
 function ENT:OnLocalPlayerExit()end

 function ENT:OnActivateMisc()end
 function ENT:OnDeactivateMisc()end
 function ENT:OnUpdateMisc()end
 function ENT:OnUpdateParticles()end
 function ENT:OnActivateWheel(_wheel,_index)end

 function ENT:GetSeatBoneManipulations(_seatIndex)end
 function ENT:AllowFirstPersonMuffledSound(_seatIndex)return true end
 function ENT:AllowWindSound(_seatIndex)return false,0 end

 function ENT:GetCameraType(_seatIndex)
return 0
 end





 function ENT:OverrideWheelSound(_soundType,_surfaceType)
return nil
 end
end
