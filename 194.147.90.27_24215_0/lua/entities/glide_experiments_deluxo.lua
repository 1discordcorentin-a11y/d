-- oink.industries
-- lua source: lua/entities/glide_experiments_deluxo.lua
AddCSLuaFile()

ENT.Type="anim"
ENT.Base="base_glide_car"
ENT.PrintName="Deluxo"
ENT.GlideCategory="StyledsExperiments"

ENT.ChassisModel="models/gta5/vehicles/deluxo/chassis.mdl"

ENT.UneditableNWVars={
WheelRadius=true,
SuspensionLength=true
}


ENT.AutomaticFrameAdvance=true

DEFINE_BASECLASS("base_glide_car")

function ENT:SetupDataTables()
BaseClass.SetupDataTables(self)

self:NetworkVar("Float","HoverValue")
self:NetworkVar("Float","FlightValue")
end

function ENT:GetFirstPersonOffset(_,localEyePos)
localEyePos[1]=localEyePos[1]+15
 localEyePos[2]=localEyePos[2]- 2
 localEyePos[3]=localEyePos[3]+7
 return localEyePos
end

 do
 ENT.CameraOffset=Vector(-240,0,50)

ENT.ExhaustOffsets={
{pos=Vector(-92.5,31,-8),angle=Angle(0,0,0)},
{pos=Vector(-92.5,-31,-8),angle=Angle(0,0,0)}
}

ENT.EngineSmokeStrips={
{offset=Vector(89,0,8),angle=Angle(40,0,0),width=30}
}

ENT.EngineFireOffsets={
{offset=Vector(60,0,10),angle=Angle(0,0,0)}
}

ENT.Headlights={
{offset=Vector(88,25.5,8)},
{offset=Vector(88,-25.5,8)}
}

ENT.LightSprites={
{type="headlight",offset=Vector(87,25.5,7.5),dir=Vector(1,0,0)},
{type="headlight",offset=Vector(87,-25.5,7.5),dir=Vector(1,0,0)},
{type="taillight",offset=Vector(-92,25,16),dir=Vector(-1,0,0),size=20},
{type="taillight",offset=Vector(-92,-25,16),dir=Vector(-1,0,0),size=20},
{type="brake",offset=Vector(-92,20.5,10.8),dir=Vector(-1,0,0),size=30},
{type="brake",offset=Vector(-92,-20.5,10.8),dir=Vector(-1,0,0),size=30},
{type="reverse",offset=Vector(-92,26.3,10.8),dir=Vector(-1,0,0)},
{type="reverse",offset=Vector(-92,-26.3,10.8),dir=Vector(-1,0,0)},
{type="signal_left",offset=Vector(-92,31.3,10.8),dir=Vector(-1,0,0),color=Glide.DEFAULT_TURN_SIGNAL_COLOR},
{type="signal_right",offset=Vector(-92,-31.3,10.8),dir=Vector(-1,0,0),color=Glide.DEFAULT_TURN_SIGNAL_COLOR},
{type="signal_left",offset=Vector(93,29,1),dir=Vector(1,0,0),color=Glide.DEFAULT_TURN_SIGNAL_COLOR},
{type="signal_right",offset=Vector(93,-29,1),dir=Vector(1,0,0),color=Glide.DEFAULT_TURN_SIGNAL_COLOR},
}

ENT.StartedSound="glide_experiments/deluxo/started.wav"
ENT.StoppedSound="glide_experiments/deluxo/stopped.wav"
ENT.HornSound="glide/horns/car_horn_med_9.wav"
ENT.ExhaustPopSound="GlideExperiments.BlazerAqua.ExhaustPop"

function ENT:OnCreateEngineStream(stream)
stream.offset=Vector(15,0,0)
stream:LoadPreset("experiment-deluxo")
end

 DEFINE_BASECLASS("base_glide_car")

function ENT:OnActivateMisc()
BaseClass.OnActivateMisc(self)

self.steerLF=self:LookupBone("wheel_steer_pivot_lf")
self.steerRF=self:LookupBone("wheel_steer_pivot_rf")

self.wheelLF=self:LookupBone("wheel_lf")
self.wheelRF=self:LookupBone("wheel_rf")
self.wheelLR=self:LookupBone("wheel_lr")
self.wheelRR=self:LookupBone("wheel_rr")

self.suspLF=self:LookupBone("suspension_lf")
self.suspRF=self:LookupBone("suspension_rf")
self.suspLR=self:LookupBone("suspension_lr")
self.suspRR=self:LookupBone("suspension_rr")
end

 local FrameTime=FrameTime
 local Clamp=math.Clamp
 local ExpDecay=Glide.ExpDecay
 local GetVolume=Glide.Config.GetVolume

 function ENT:OnUpdateSounds()
BaseClass.OnUpdateSounds(self)

local sounds=self.sounds
 local hover=self:GetHoverValue()


if hover<0.05 then
 if sounds.hoverBass then
 sounds.hoverBass:Stop()
sounds.hoverBass=nil
 end

 if sounds.hoverTreble then
 sounds.hoverTreble:Stop()
sounds.hoverTreble=nil
 end

 return
 end

 local volume=GetVolume("carVolume")*hover
 local throttle=self:GetEngineThrottle()

if sounds.hoverBass then
 sounds.hoverBass:ChangePitch(30+throttle*20)
sounds.hoverBass:ChangeVolume(volume*(0.3+throttle*0.4))
else
 local snd=self:CreateLoopingSound("hoverBass","glide/aircraft/thrust_b11.wav",80,self)
snd:PlayEx(0.0,100)
end

 local dt=FrameTime()
local targetPitch=(throttle*10)+
Clamp(self:GetVelocity():Length()/ 50,0,30)

local hoverPitch=ExpDecay(self.hoverPitch||0,targetPitch,5,dt)
local hoverExtraPitch=ExpDecay(self.hoverExtraPitch||0,throttle,throttle>0.2&&0.2||5,dt)

self.hoverPitch=hoverPitch
 self.hoverExtraPitch=hoverExtraPitch

 if sounds.hoverTreble then
 sounds.hoverTreble:ChangePitch(70+hoverPitch+(20*hoverExtraPitch))
sounds.hoverTreble:ChangeVolume(volume*(0.6+throttle*0.2))
else
 local snd=self:CreateLoopingSound("hoverTreble","glide_experiments/deluxo/hover_high.wav",80,self)
snd:PlayEx(0.0,100)
end

 if sounds.hoverEnergy then
 sounds.hoverEnergy:ChangeVolume(volume*(0.5+self:GetFlightValue()))
else
 local snd=self:CreateLoopingSound("hoverEnergy",")glide_experiments/deluxo/hover_energy.wav",80,self)
snd:PlayEx(0.0,80)
end
 end

 local Lerp=Lerp
 local pos=Vector()
local ang=Angle()

function ENT:OnUpdateAnimations()
self:SetPoseParameter("vehicle_steer",self:GetSteering())
self:SetPoseParameter("extend_wings",self:GetFlightValue())
self:InvalidateBoneCache()

if!self.steerLF then return end

 local hover=self:GetHoverValue()
local invHover=1 - hover


 ang[1]=self:GetSteering()*-self:GetMaxSteerAngle()*invHover
 ang[2]=0
 ang[3]=0
 self:ManipulateBoneAngles(self.steerLF,ang)
self:ManipulateBoneAngles(self.steerRF,ang)


ang[1]=0
 ang[2]=-self:GetWheelSpin(1)*invHover
 self:ManipulateBoneAngles(self.wheelLF,ang)

ang[2]=-self:GetWheelSpin(2)*invHover
 self:ManipulateBoneAngles(self.wheelRF,ang)

ang[2]=-self:GetWheelSpin(3)*invHover
 self:ManipulateBoneAngles(self.wheelLR,ang)

ang[2]=-self:GetWheelSpin(4)*invHover
 self:ManipulateBoneAngles(self.wheelRR,ang)


pos[1]=Lerp(hover,5+self:GetWheelOffset(1),-1)
self:ManipulateBonePosition(self.suspLF,pos)

pos[1]=Lerp(hover,5+self:GetWheelOffset(2),-1)
self:ManipulateBonePosition(self.suspRF,pos)

pos[1]=Lerp(hover,3+self:GetWheelOffset(3),-1)
self:ManipulateBonePosition(self.suspLR,pos)

pos[1]=Lerp(hover,3+self:GetWheelOffset(4),-1)
self:ManipulateBonePosition(self.suspRR,pos)

ang[1]=Lerp(hover,0,30)
ang[2]=0
 ang[3]=0
 self:ManipulateBoneAngles(self.suspLF,ang)
self:ManipulateBoneAngles(self.suspLR,ang)

ang[1]=-ang[1]
self:ManipulateBoneAngles(self.suspRF,ang)
self:ManipulateBoneAngles(self.suspRR,ang)
end
end


 do return end
