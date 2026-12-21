-- oink.industries
-- lua source: lua/entities/base_glide_car/cl_init.lua
include("shared.lua")

ENT.AutomaticFrameAdvance=true


function ENT:OnPostInitialize()
self.slowBrakePressure=0
 self.fastBrakePressure=0
 self.turboInertia=0

 self.rpmFraction=0
 self.streamJSONOverride=nil
end

function ENT:OnGearChange(_,_,gear)
if self.lastGear then
 self.doWobble=gear>1&&gear>self.lastGear
 end

 self.lastGear=gear

 if self.stream&&self.stream.firstPerson then
 if self.InternalGearSwitchSound~=""then
 Glide.PlaySoundSet(self.InternalGearSwitchSound,self)
end

 elseif self.ExternalGearSwitchSound~=""then
 Glide.PlaySoundSet(self.ExternalGearSwitchSound,self)
end
end

local GetVolume=Glide.Config.GetVolume


function ENT:OnTurnOn()
if self.StartedSound~=""then
 Glide.PlaySoundSet(self.StartedSound,self,GetVolume("carVolume"),nil,85)
end
end


function ENT:OnTurnOff()
if self.StoppedSound~=""then
 Glide.PlaySoundSet(self.StoppedSound,self,GetVolume("carVolume"),nil,85)
end

 if self.stream then
 self.stream:Destroy()
self.stream=nil
 end


 local sounds=self.sounds

 for k,snd in pairs(sounds)do
 if k~="horn"&&k~="siren"then
 snd:Stop()
sounds[k]=nil
 end
 end
end


function ENT:OnActivateMisc()
self.slowBrakePressure=0
 self.fastBrakePressure=0
 self.rpmFraction=0
 self.turboInertia=0
end


function ENT:OnDeactivateSounds()
if self.stream then
 self.stream:Destroy()
self.stream=nil
 end
end

local Clamp=math.Clamp
local FrameTime=FrameTime
local ExpDecay=Glide.ExpDecay

function ENT:UpdateTurboSound(sounds,dt)
local lastInertia=self.turboInertia
 local inertia=ExpDecay(lastInertia,self:GetEngineThrottle(),1,dt)

if inertia<lastInertia&&inertia>0.6&&self.rpmFraction>0.5&&self.TurboBlowoffSound~=""then
 Glide.PlaySoundSet(self.TurboBlowoffSound,self,self.TurboBlowoffVolume*inertia*GetVolume("carVolume"))
inertia=0
 end

 if inertia>0.2 then
 local volume=inertia*0.5*GetVolume("carVolume")
local pitch=self.TurboPitch*0.5
 pitch=pitch+self.rpmFraction*pitch

 if sounds.turbo then
 sounds.turbo:ChangeVolume(volume)
sounds.turbo:ChangePitch(pitch)

elseif self.TurboLoopSound~=""then
 local snd=self:CreateLoopingSound("turbo",Glide.GetRandomSound(self.TurboLoopSound),80,self)
snd:PlayEx(volume,pitch)
end

 elseif sounds.turbo then
 sounds.turbo:Stop()
sounds.turbo=nil
 end

 self.turboInertia=inertia
end

local Min=math.min
local Pow=math.pow


function ENT:OnUpdateSounds()
local sounds=self.sounds

 local dt=FrameTime()
local isSirenEnabled=self.lastSirenEnableTime&&CurTime()- self.lastSirenEnableTime>0.25
 local isHonking=self:GetIsHonking()

if isHonking&&self.HornSound&&self.HornSound~=""then
 local volume=GetVolume("hornVolume")*(isSirenEnabled&&self.SirenVolume||1)

if sounds.horn then
 sounds.horn:ChangeVolume(volume)
else
 local snd=self:CreateLoopingSound("horn",Glide.GetRandomSound(
isSirenEnabled&&self.SirenLoopAltSound||self.HornSound),85,self)
snd:PlayEx(volume,100)
end

 elseif sounds.horn then
 if sounds.horn:GetVolume()>0 then
 sounds.horn:ChangeVolume(sounds.horn:GetVolume()- dt*8)
else
 sounds.horn:Stop()
sounds.horn=nil
 end
 end

 if isSirenEnabled&&!isHonking then
 if sounds.siren then
 sounds.siren:ChangeVolume(self.SirenVolume*GetVolume("hornVolume"))
else
 local snd=self:CreateLoopingSound("siren",Glide.GetRandomSound(self.SirenLoopSound),90,self)
snd:PlayEx(self.SirenVolume*GetVolume("hornVolume"),100)
end

 elseif sounds.siren then
 sounds.siren:Stop()
sounds.siren=nil
 end


 local brake=self:IsEngineOn()&&self:GetBrakeValue()||0

 if brake>0.1 then
 local isSlow=self:GetVelocity():LengthSqr()<1000

 self.slowBrakePressure=Min(isSlow&&self.slowBrakePressure+dt||0,1)
self.fastBrakePressure=Min(isSlow&&0||self.fastBrakePressure+dt,1)
else
 if self.slowBrakePressure>0.5&&self.BrakeReleaseSound~=""then
 Glide.PlaySoundSet(self.BrakeReleaseSound,self,0.8)
end

 self.slowBrakePressure=0
 self.fastBrakePressure=0
 end

 if self.fastBrakePressure>0.1 then
 if sounds.brakeLoop then
 sounds.brakeLoop:ChangeVolume((self.fastBrakePressure - 0.1)*self.BrakeLoopVolume*brake)

elseif self.BrakeLoopSound&&self.BrakeLoopSound~=""then
 local snd=self:CreateLoopingSound("brakeLoop",Glide.GetRandomSound(self.BrakeLoopSound),80,self)
snd:PlayEx(0.0,100)
end

 elseif sounds.brakeLoop then
 sounds.brakeLoop:Stop()
sounds.brakeLoop=nil

 if self.BrakeSqueakSound~=""then
 Glide.PlaySoundSet(self.BrakeSqueakSound,self,0.8)
end
 end

 if self.IsAmphibious then
 self:DoWaterSounds()
end

 if!self:IsEngineOn()then return end

 if self:GetGear()==-1&&self.ReverseSound~=""then
 if!sounds.reverse then
 local snd=self:CreateLoopingSound("reverse",self.ReverseSound,85,self)
snd:PlayEx(GetVolume("hornVolume")*0.9,100)
end

 elseif sounds.reverse then
 sounds.reverse:Stop()
sounds.reverse=nil
 end

 if self:GetTurboCharged()then
 self:UpdateTurboSound(sounds,dt)

elseif sounds.turbo then
 sounds.turbo:Stop()
sounds.turbo=nil
 end


 local stream=self.stream

 if!stream then
 if self:GetEngineState()<3 then
 self.stream=Glide.CreateEngineStream(self)

if self.streamJSONOverride then
 self.stream:LoadJSON(self.streamJSONOverride)
else
 self:OnCreateEngineStream(self.stream)
end

 self.stream:Play()
end

 return
 end

 stream.firstPerson=self.isLocalPlayerInFirstPerson

 local health=self:GetEngineHealth()
local engineThrottle=self:GetEngineThrottle()
local inputs=stream.inputs

 if engineThrottle>inputs.throttle&&self.doWobble then
 stream.wobbleTime=1
 end

 inputs.rpmFraction=self.rpmFraction||0
 inputs.throttle=Pow(engineThrottle,0.6)

local isRedlining=self:GetIsRedlining()&&inputs.throttle>0.9&&inputs.rpmFraction>0.9

 if isRedlining~=stream.isRedlining then
 stream.isRedlining=isRedlining

 if!isRedlining&&inputs.rpmFraction>0.5&&(self:GetGear()<3||health<0.1)then
 self:DoExhaustPop()
end
 end


 if health<0.4 then
 if sounds.runDamaged then
 sounds.runDamaged:ChangePitch(100+self.rpmFraction*20)
sounds.runDamaged:ChangeVolume(Clamp((0.75 - health)+inputs.throttle,0,1)*0.8)
else
 local snd=self:CreateLoopingSound("runDamaged","glide/engines/run_damaged_1.wav",75,self)
snd:PlayEx(0.5,100)
end

 elseif sounds.runDamaged then
 sounds.runDamaged:Stop()
sounds.runDamaged=nil
 end

 if health<0.6 then
 if sounds.rattle then
 sounds.rattle:ChangeVolume(Clamp(self.rpmFraction - inputs.throttle,0,1)*(1 - health)*0.9)
else
 local snd=self:CreateLoopingSound("rattle","glide/engines/exhaust_rattle.wav",75,self)
snd:PlayEx(0.5,100)
end

 elseif sounds.rattle then
 sounds.rattle:Stop()
sounds.rattle=nil
 end
end

local CurTime=CurTime
local DrawLight=Glide.DrawLight
local DrawLightSprite=Glide.DrawLightSprite

local DEFAULT_SIREN_COLOR=Color(255,255,255,255)


function ENT:OnUpdateMisc()
local dt=FrameTime()
local selfTbl=self:GetTable()
local rpmFraction=(selfTbl.GetEngineRPM(self)- selfTbl.GetMinRPM(self))/(selfTbl.GetMaxRPM(self)- selfTbl.GetMinRPM(self))

selfTbl.rpmFraction=ExpDecay(selfTbl.rpmFraction,rpmFraction,rpmFraction>selfTbl.rpmFraction&&7||4,dt)


local siren=selfTbl.GetSirenState(self)

if selfTbl.lastSirenState~=siren then
 selfTbl.lastSirenState=siren

 if siren>1 then
 selfTbl.lastSirenEnableTime=CurTime()
elseif selfTbl.lastSirenEnableTime then
 if CurTime()- selfTbl.lastSirenEnableTime<0.25 then
 Glide.PlaySoundSet(selfTbl.SirenInterruptSound,self,selfTbl.SirenVolume)
end

 selfTbl.lastSirenEnableTime=nil
 end


 for _,v in ipairs(selfTbl.SirenLights)do
 if v.bodygroup then
 self:SetBodygroup(v.bodygroup,0)
end
 end
 end

 if siren<1 then return end

 local myPos=self:GetPos()
local t=(CurTime()%selfTbl.SirenCycle)/ selfTbl.SirenCycle
 local on,pos,dir,radius

 local bodygroupState={}

for _,v in ipairs(selfTbl.SirenLights)do
 on=t>v.time&&t<v.time+(v.duration||0.125)


if v.ifBodygroupId then
 on=on&&self:GetBodygroup(v.ifBodygroupId)==(v.ifSubModelId||0)
end

 if on&&v.offset then
 pos=self:LocalToWorld(v.offset)
radius=v.lightRadius||200

 if radius>0 then
 DrawLight(pos,v.color||DEFAULT_SIREN_COLOR,radius)
end

 dir=v.dir&&self:LocalToWorld(v.dir)- myPos||nil
 DrawLightSprite(pos,dir,v.size||30,v.color||DEFAULT_SIREN_COLOR,v.spriteMaterial)
end


 if v.bodygroup then
 bodygroupState[v.bodygroup]=bodygroupState[v.bodygroup]||on
 end
 end

 for id,state in pairs(bodygroupState)do
 self:SetBodygroup(id,state&&1||0)
end
end

local DEFAULT_EXHAUST_ANG=Angle()
local EXHAUST_COLOR=Color(255,190,100)

function ENT:DoExhaustPop()
if self:GetEngineHealth()<0.3 then
 Glide.PlaySoundSet("Glide.Damaged.ExhaustPop",self)

elseif self.ExhaustPopSound==""then
 return
 end

 Glide.PlaySoundSet(self.ExhaustPopSound,self)

local eff=EffectData()
eff:SetEntity(self)

local emit

 for _,v in ipairs(self.ExhaustOffsets)do
 emit=true


 if v.ifBodygroupId then
 emit=self:GetBodygroup(v.ifBodygroupId)==(v.ifSubModelId||0)
end

 if emit then
 local pos=self:LocalToWorld(v.pos)
local dir=-self:LocalToWorldAngles(v.ang||v.angle||DEFAULT_EXHAUST_ANG):Forward()

eff:SetOrigin(pos)
eff:SetStart(pos+dir*10)
eff:SetScale(0.5)
eff:SetFlags(0)
eff:SetColor(0)
util.Effect("glide_tracer",eff)

DrawLight(pos+dir*50,EXHAUST_COLOR,80)
end
 end
end

local Effect=util.Effect
local EffectData=EffectData


function ENT:OnUpdateParticles()
local rpmFraction=self.rpmFraction
 local velocity=self:GetVelocity()

if rpmFraction<0.5&&self:IsEngineOn()then
 rpmFraction=rpmFraction*2

 local emit

 for _,v in ipairs(self.ExhaustOffsets)do
 emit=true


 if v.ifBodygroupId then
 emit=self:GetBodygroup(v.ifBodygroupId)==(v.ifSubModelId||0)
end

 if emit then
 local eff=EffectData()
eff:SetOrigin(self:LocalToWorld(v.pos))
eff:SetAngles(self:LocalToWorldAngles(v.ang||v.angle||DEFAULT_EXHAUST_ANG))
eff:SetStart(velocity)
eff:SetScale(v.scale||1)
eff:SetColor(self.ExhaustAlpha)
eff:SetMagnitude(rpmFraction*1000)
Effect("glide_exhaust",eff,true,true)
end
 end
 end

 if self.IsAmphibious&&self:GetWaterState()>0 then
 local throttle=self:GetGear()>0&&self:GetEngineThrottle()||0
 self:DoWaterParticles(rpmFraction,throttle)
end

 local health=self:GetEngineHealth()
if health>0.6 then return end

 local color=Clamp(health*255,0,255)
local scale=2 - health*2

 for _,v in ipairs(self.EngineSmokeStrips)do
 local eff=EffectData()
eff:SetOrigin(self:LocalToWorld(v.offset))
eff:SetAngles(self:LocalToWorldAngles(v.angle||DEFAULT_EXHAUST_ANG))
eff:SetStart(velocity)
eff:SetColor(color)
eff:SetMagnitude(v.width*1000)
eff:SetScale(scale)
eff:SetRadius(self.EngineSmokeMaxZVel)
Effect("glide_damaged_engine",eff,true,true)
end
end

DEFINE_BASECLASS("base_glide")

local Floor=math.floor
local SimpleText=draw.SimpleText
local RoundedBox=draw.RoundedBox

local Config=Glide.Config
local DrawIcon=Glide.DrawIcon
local DrawFilledCircle=Glide.DrawFilledCircle
local DrawOutlinedCircle=Glide.DrawOutlinedCircle

local GEAR_LABELS={
[-1]="R",
[0]="N"
}

local colors={
bg=Color(30,30,30,220),
dataBg=Color(20,20,20,200),
icon=Color(255,255,255,255),
iconDisabled=Color(60,60,60,255),
throttleBar=Glide.THEME_COLOR,
speedBars=Color(220,220,220,255),
}

local function DrawDataBox(text,radius,x,y,w,h)
RoundedBox(radius,x - w*0.5,y - h*0.5,w,h,colors.dataBg)
SimpleText(text,"GlideHUD",x,y,colors.icon,1,1)
end

local size,x,y
local throttle,needle,speedLerp=0,0,0


function ENT:DrawVehicleHUD(screenW,screenH)
local playerListWidth=BaseClass.DrawVehicleHUD(self,screenW,screenH)

if!Config.showHUD then return end

 size=Floor(screenH*0.3)
x=screenW - size - playerListWidth - Floor(screenH*0.01)
y=screenH - size - Floor(screenH*0.03)

local dt=FrameTime()
local r=size*0.5


 DrawOutlinedCircle(r,x+r,y+r,size*0.04,colors.bg,90,360)

throttle=ExpDecay(throttle,Clamp(self:GetEngineThrottle(),0,1),20,dt)
colors.throttleBar.a=255

 DrawOutlinedCircle(r*0.985,x+r,y+r,size*0.025,colors.throttleBar,89*throttle,361)


local iconSize=size*0.11
 DrawIcon(x+size - iconSize,y+size - iconSize*0.5,"glide/icons/engine.png",iconSize,self:IsEngineOn()&&colors.icon||colors.iconDisabled)


DrawIcon(x+size - iconSize,y+iconSize*0.5,"glide/icons/cruise_control.png",iconSize,self:GetIsCruiseControlEnabled()&&colors.icon||colors.iconDisabled)


local stream=self.stream
 local meterR=r*0.9
 local maxRPM=self:GetMaxRPM()

needle=ExpDecay(needle,self:GetEngineRPM()/ maxRPM,10,dt)

if stream&&stream.isRedlining then
 needle=needle - math.abs(Clamp(math.cos(RealTime()*stream.redlineFrequency),0,1)*0.01)
end

 DrawFilledCircle(meterR,x+r,y+r,colors.bg)
DrawIcon(x+size*0.5,y+size*0.5,"glide/speedometer_area.png",meterR*2,colors.speedBars)
DrawIcon(x+size*0.5,y+size*0.5,"glide/speedometer_needle.png",meterR*2,colors.icon,120 - needle*240)

SimpleText("0","GlideHUD",x+size*0.16,y+size*0.72,colors.icon,0,0)
SimpleText(Floor(maxRPM),"GlideHUD",x+size*0.84,y+size*0.72,colors.icon,2,0)


speedLerp=ExpDecay(speedLerp,self:GetVelocity():Length(),20,dt)



local speed=Config.useKMH&&(speedLerp*3600*0.0000254*0.75)||(speedLerp*3600/ 63360*0.75)
local unit=Config.useKMH&&" km/h"||" mph"
local cornerRadius=Floor(screenH*0.008)

DrawDataBox(Floor(speed).. unit,cornerRadius,x+size*0.5,y+size*0.67,size*0.35,size*0.1)


DrawDataBox(GEAR_LABELS[self:GetGear()]||self:GetGear(),cornerRadius,x+size*0.5,y+size*0.78,size*0.2,size*0.1)
end
