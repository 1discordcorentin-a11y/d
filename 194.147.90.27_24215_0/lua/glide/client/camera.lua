-- oink.industries
-- lua source: lua/glide/client/camera.lua
local Camera=Glide.Camera

Camera.hooks=Camera.hooks||{}
Camera.isInFirstPerson=Camera.isInFirstPerson==true
Camera.lastAimPos=Vector()
Camera.isPlayerUsingCamController=false

function Glide.GetCameraAimPos()
return Camera.lastAimPos
end

hook.Add("Glide_OnLocalEnterVehicle","Glide.SetupCamera",function(vehicle,seatIndex)
Camera:Initialize(LocalPlayer(),vehicle,seatIndex)
end)

hook.Add("Glide_OnLocalExitVehicle","Glide.ShutdownCamera",function()
Camera:Shutdown()
end)

local function AddHook(name,priority)
local id="GlideCamera_".. name
 Camera.hooks[id]=name

 hook.Add(name,id,function(a,b,c,d,e,f)
return Camera[name](Camera,a,b,c,d,e,f)
end,priority)
end

function Camera:Initialize(user,vehicle,seatIndex)
self.user=user
 self.vehicle=vehicle
 self.seatIndex=seatIndex

 self.fov=80
 self.position=Vector()
self.angles=self.vehicle:GetAngles()

self.mode=0
 self.isActive=false
 self.isUsingDirectMouse=false
 self.muffleSound=false
 self.allowRolling=false
 self.centerStrength=0
 self.lastMouseMoveTime=0

 self.distanceFraction=1
 self.trailerDistanceFraction=0

 self.punchAngle=Angle()
self.punchVelocity=Angle()
self.shakeOffset=Vector()

self.lastAimEntity=NULL
 self.lastAimPosAnglesFromEyes=Angle()
self.lastAimPosDistanceFromEyes=0

 self:SetFirstPerson(self.isInFirstPerson)

AddHook("Think")
AddHook("CalcView")
AddHook("CreateMove",HOOK_HIGH)
AddHook("PlayerBindPress")
AddHook("InputMouseApply",HOOK_HIGH)
AddHook("CalcViewModelView",HOOK_HIGH)
end

function Camera:Shutdown()
if IsValid(self.vehicle)then
 self.vehicle.isLocalPlayerInFirstPerson=false
 end

 if IsValid(self.user)then
 self.user:SetDSP(1)
self.user:SetEyeAngles(Angle())
end

 self.user=nil
 self.vehicle=nil
 self.seatIndex=nil
 self.lastAimEntity=NULL
 self.muffleSound=false

 for id,name in pairs(self.hooks)do
 hook.Remove(name,id)
end

 table.Empty(self.hooks)
end

function Camera:ShouldBeActive()
if!self.user:Alive()then
 return false
 end

 if self.user:GetViewEntity()~=self.user then
 return false
 end

 if self.isPlayerUsingCamController then
 return false
 end

 if pace&&pace.Active then
 return false
 end

 return true
end

function Camera:SetFirstPerson(enable)
local wasFixed=self:IsFixed()

self.isInFirstPerson=enable
 self.centerStrength=0
 self.lastMouseMoveTime=0

 local muffleSound=self.isInFirstPerson
 local vehicle=self.vehicle

 if IsValid(vehicle)then
 vehicle.isLocalPlayerInFirstPerson=enable
 muffleSound=muffleSound&&vehicle:AllowFirstPersonMuffledSound(self.seatIndex)

if self:IsFixed()~=wasFixed then
 if wasFixed then
 self.angles=vehicle:LocalToWorldAngles(self.angles)
else
 self.angles=vehicle:WorldToLocalAngles(self.angles)
end
 end
 end

 self.muffleSound=muffleSound

 if IsValid(self.user)then
 self.user:SetDSP(muffleSound&&30||1)
end
end

local Config=Glide.Config

function Camera:IsFixed()
local fixedMode=Config.fixedCameraMode
 if fixedMode<1 then return false end


 if fixedMode==1&&self.isInFirstPerson then return true end


 if fixedMode==2&&!self.isInFirstPerson then return true end


 return fixedMode>2
end

local Abs=math.abs

function Camera:ViewPunch(pitch,yaw,roll)
if!self.isActive then return end

 pitch=self.isInFirstPerson&&pitch*2||pitch
 if Abs(pitch)<Abs(self.punchVelocity[1])then return end

 self.punchVelocity[1]=pitch
 self.punchVelocity[2]=yaw||0
 self.punchVelocity[3]=roll||0

 self.punchAngle[1]=0
 self.punchAngle[2]=0
 self.punchAngle[3]=0
end

local Cos=math.cos
local Clamp=math.Clamp
local ExpDecay=Glide.ExpDecay

local CAMERA_TYPE=Glide.CAMERA_TYPE

function Camera:DoEffects(t,dt,speed)

local vel,ang=self.punchVelocity,self.punchAngle

 ang[1]=ExpDecay(ang[1],0,6,dt)+vel[1]
ang[2]=ExpDecay(ang[2],0,6,dt)+vel[2]

local decay=self.isInFirstPerson&&8||10
 vel[1]=ExpDecay(vel[1],0,decay,dt)
vel[2]=ExpDecay(vel[2],0,decay,dt)


speed=speed - 400

 local fov=(self.isInFirstPerson&&Config.cameraFOVInternal||Config.cameraFOVExternal)+Clamp(speed*0.01,0,20)
local keyZoom=self.user:KeyDown(IN_ZOOM)

self.fov=ExpDecay(self.fov,keyZoom&&20||fov,keyZoom&&5||2,dt)


if self.mode==CAMERA_TYPE.CAR then
 local mult=Clamp(speed*0.0005,0,1)*Config.shakeStrength

 self.shakeOffset[2]=Cos(t*1.5)*4*mult
 self.shakeOffset[3]=((Cos(t*2)*1.8)+(Cos(t*30)*0.4))*mult
 end
end

local IsValid=IsValid
local RealTime=RealTime
local FrameTime=FrameTime

local TraceLine=util.TraceLine
local ExpDecayAngle=Glide.ExpDecayAngle

local MOUSE_FLY_MODE=Glide.MOUSE_FLY_MODE
local MOUSE_STEER_MODE=Glide.MOUSE_STEER_MODE

function Camera:Think()
local vehicle=self.vehicle

 if!IsValid(vehicle)then
 self:Shutdown()
return
 end

 self.isActive=self:ShouldBeActive()
if!self.isActive then return end

 local isSwitchKeyDown=self.user:KeyDown(IN_DUCK)&&!vgui.CursorVisible()

if self.isSwitchKeyDown~=isSwitchKeyDown then
 self.isSwitchKeyDown=isSwitchKeyDown

 if isSwitchKeyDown then
 self:SetFirstPerson(!self.isInFirstPerson)
end
 end

 local t=RealTime()
local dt=FrameTime()

self.distanceFraction=ExpDecay(self.distanceFraction,1,2,dt)
self.trailerDistanceFraction=ExpDecay(self.trailerDistanceFraction,vehicle:GetConnectedReceptacleCount()>0&&1||0,2,dt)

local velocity=vehicle:GetVelocity()
local speed=Abs(velocity:Length())
local mode=vehicle:GetCameraType(self.seatIndex)

self.mode=mode
 self:DoEffects(t,dt,speed)

local freeLook=input.IsKeyDown(Config.binds.general_controls.free_look)

if self:IsFixed()then
 if mode==CAMERA_TYPE.AIRCRAFT then
 self.isUsingDirectMouse=Config.mouseFlyMode==MOUSE_FLY_MODE.DIRECT&&self.seatIndex==1&&!freeLook

 elseif mode~=CAMERA_TYPE.TURRET then
 self.isUsingDirectMouse=Config.mouseSteerMode==MOUSE_STEER_MODE.DIRECT&&self.seatIndex==1&&!freeLook
 end

 return
 end

 local angles=self.angles
 local vehicleAngles=vehicle:GetAngles()
local decay,rollDecay=3,3

 if mode==CAMERA_TYPE.TURRET then
 self.centerStrength=0
 self.allowRolling=false
 decay=0

 elseif mode==CAMERA_TYPE.AIRCRAFT then
 self.isUsingDirectMouse=Config.mouseFlyMode==MOUSE_FLY_MODE.DIRECT&&self.seatIndex==1&&!freeLook
 self.allowRolling=Config.mouseFlyMode~=MOUSE_FLY_MODE.AIM



 decay=(self.isUsingDirectMouse||self.isInFirstPerson)&&6||Clamp((speed - 5)*0.01,0,1)*3
 decay=decay*self.centerStrength

 else
 self.isUsingDirectMouse=Config.mouseSteerMode==MOUSE_STEER_MODE.DIRECT&&self.seatIndex==1&&!freeLook

 if self.isUsingDirectMouse then
 self.allowRolling=self.isInFirstPerson



 decay=6*self.centerStrength
 rollDecay=8

 elseif self.isInFirstPerson then
 self.allowRolling=true



 decay=Clamp((speed - 5)*0.002,0,1)*8*self.centerStrength
 rollDecay=8
 else
 self.allowRolling=false

 vehicleAngles=velocity:Angle()
vehicleAngles[1]=vehicleAngles[1]+5*self.trailerDistanceFraction
 vehicleAngles[3]=0



 decay=Clamp((speed - 10)*0.002,0,1)*4*self.centerStrength
 end
 end

 if self.allowRolling then

 vehicleAngles[3]=vehicleAngles[3]*vehicle:GetForward():Dot(angles:Forward())
end

 angles[1]=ExpDecayAngle(angles[1],vehicleAngles[1],decay,dt)
angles[2]=ExpDecayAngle(angles[2],vehicleAngles[2],decay,dt)
angles[3]=ExpDecayAngle(angles[3],self.allowRolling&&vehicleAngles[3]||0,rollDecay,dt)


local allowAutoCenter=Config.enableAutoCenter&&t>self.lastMouseMoveTime+Config.autoCenterDelay



 if self.seatIndex<2 then
 allowAutoCenter=allowAutoCenter||self.isUsingDirectMouse
 end



 if
(mode==CAMERA_TYPE.AIRCRAFT&&Config.mouseFlyMode==MOUSE_FLY_MODE.AIM)||
(mode~=CAMERA_TYPE.AIRCRAFT&&Config.mouseSteerMode==MOUSE_STEER_MODE.AIM)
then
 allowAutoCenter=false
 end


 if mode==CAMERA_TYPE.TURRET then
 allowAutoCenter=false
 end

 self.centerStrength=allowAutoCenter&&ExpDecay(self.centerStrength,1,2,dt)||0
end

local traceResult={}
local traceData={filter={},output=traceResult}

function Camera:CalcView()
if!self.isActive then return end

 local vehicle=self.vehicle
 if!IsValid(vehicle)then return end

 local angles=self.angles

 if self:IsFixed()then


 if self.isUsingDirectMouse then
 angles[1]=0
 angles[2]=0
 end

 angles[3]=0
 angles=vehicle:LocalToWorldAngles(angles)
end

 local user=self.user
 local offset,pivot

 if self.isInFirstPerson then
 local localEyePos=vehicle:WorldToLocal(user:EyePos())
local localPos=vehicle:GetFirstPersonOffset(self.seatIndex,localEyePos)
pivot=vehicle:LocalToWorld(localPos)
offset=Vector()
else
 angles=angles+vehicle.CameraAngleOffset
 pivot=vehicle:LocalToWorld(vehicle.CameraCenterOffset+vehicle.CameraTrailerOffset*self.trailerDistanceFraction)

offset=vehicle.CameraOffset*Vector(Config.cameraDistance*
(1+self.trailerDistanceFraction*vehicle.CameraTrailerDistanceMultiplier),1,Config.cameraHeight)


local endPos=pivot
+angles:Forward()*offset[1]
+angles:Right()*offset[2]
+angles:Up()*offset[3]

local offsetDir=endPos - pivot
 local offsetLen=offsetDir:Length()
offsetDir:Normalize()

traceData.start=pivot
 traceData.endpos=endPos+offsetDir*10
 traceData.mask=16395

 TraceLine(traceData)

fraction=self.distanceFraction

 if traceResult.Hit then
 fraction=(offsetLen*traceResult.Fraction)/ offsetLen

 if fraction<self.distanceFraction then
 self.distanceFraction=fraction
 end
 end

 offset=self.shakeOffset+offset*fraction
 end

 self.position=pivot
+angles:Forward()*offset[1]
+angles:Right()*offset[2]
+angles:Up()*offset[3]




traceData.mask=nil
 traceData.start=pivot
+angles:Right()*offset[2]
+angles:Up()*offset[3]

traceData.endpos=traceData.start+angles:Forward()*50000
 traceData.filter[1]=user
 traceData.filter[2]=vehicle

 TraceLine(traceData)

self.lastAimPos=traceResult.HitPos
 self.lastAimEntity=traceResult.Entity



 local aimDir=traceResult.HitPos - user:EyePos()
self.lastAimPosDistanceFromEyes=aimDir:Length()

aimDir:Normalize()
self.lastAimPosAnglesFromEyes=aimDir:Angle()

return{
origin=self.position,
angles=angles+self.punchAngle,
fov=self.fov,
drawviewer=!self.isInFirstPerson
}
end

function Camera:CreateMove(cmd)
if self.isActive then
 cmd:SetViewAngles(self.lastAimPosAnglesFromEyes)
cmd:SetUpMove(Clamp(self.lastAimPosDistanceFromEyes,0,10000))
end
end

function Camera:PlayerBindPress(ply,bind)
if self.isActive&&ply==self.user&&(bind=="+right"||bind=="+left")then
 return false
 end
end

function Camera:InputMouseApply(_,x,y)
if!self.isActive then return end
 if self.isUsingDirectMouse then return end

 local vehicle=self.vehicle
 if!IsValid(vehicle)then return end

 local sensitivity=Config.lookSensitivity
 local lookX=(Config.cameraInvertX&&-x||x)*0.05*sensitivity
 local lookY=(Config.cameraInvertY&&-y||y)*0.05*sensitivity

 if Abs(lookX)+Abs(lookY)>0.1 then
 self.lastMouseMoveTime=RealTime()
self.centerStrength=0
 end

 local angles=self.allowRolling&&vehicle:WorldToLocalAngles(self.angles)||self.angles

 angles[1]=Clamp(angles[1]+lookY,-80,89)
angles[2]=(angles[2]- lookX)%360

 self.angles=self.allowRolling&&vehicle:LocalToWorldAngles(angles)||angles
end

function Camera:CalcViewModelView(weapon,vm,oldPos,oldAng)
if!self.isActive||!self.isInFirstPerson then return end

 local targetPos=self.position
 local targetAng=self.angles+self.punchAngle
 local finalPos,finalAng

 if IsValid(weapon)then
 if weapon.CalcViewModelView then
 finalPos,finalAng=weapon:CalcViewModelView(vm,oldPos,oldAng,targetPos,targetAng)
end

 if weapon.GetViewModelPosition then
 finalPos,finalAng=weapon:GetViewModelPosition(targetPos,targetAng)
end
 end

 return finalPos||targetPos,finalAng||targetAng
end
