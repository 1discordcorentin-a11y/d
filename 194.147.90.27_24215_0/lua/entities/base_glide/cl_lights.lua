-- oink.industries
-- lua source: lua/entities/base_glide/cl_lights.lua
function ENT:OnHeadlightColorChange()

self.headlightState=0
end

function ENT:CreateHeadlight(index,offset,angles,color,texture,fovScale)
color=color||Color(255,255,255)

local state=self.headlightState
 local fov=state>1&&85||75
 local light=ProjectedTexture()

self.activeHeadlights[index]=light

 light:SetConstantAttenuation(0)
light:SetLinearAttenuation(50)
light:SetTexture(texture||"glide/effects/headlight_rect")
light:SetBrightness(state>1&&8||5)
light:SetEnableShadows(Glide.Config.headlightShadows&&self.isLocalPlayerInVehicle)
light:SetColor(color)
light:SetNearZ(10)
light:SetFarZ(state>1&&3000||1500)
light:SetFOV(fov*(fovScale||1))
light:SetPos(self:LocalToWorld(offset))
light:SetAngles(self:LocalToWorldAngles(angles||Angle()))
light:Update()
end

function ENT:RemoveHeadlights()
if!self.activeHeadlights then return end

 for _,light in pairs(self.activeHeadlights)do
 if IsValid(light)then
 light:Remove()
end
 end

 self.activeHeadlights={}
end

local IsValid=IsValid
local CurTime=CurTime
local DrawLight=Glide.DrawLight
local DrawLightSprite=Glide.DrawLightSprite

local COLOR_BRAKE=Color(255,0,0,255)
local COLOR_REV=Color(255,255,255,200)

local DEFAULT_BRIGHTNESS={
["signal_left"]=6,
["signal_right"]=6,
["taillight"]=1
}

local lightState={
brake=false,
reverse=false,
headlight=false,
taillight=false,
signal_left=false,
signal_right=false
}

local colorHeadlight=Color(255,255,255)


function ENT:UpdateLights(selfTbl)
local headlightState=selfTbl.GetHeadlightState(self)

if headlightState>0 then
 local colorVec=selfTbl.GetHeadlightColor(self)
colorHeadlight.r=colorVec[1]*255
 colorHeadlight.g=colorVec[2]*255
 colorHeadlight.b=colorVec[3]*255
 end


 if selfTbl.headlightState~=headlightState then
 selfTbl.headlightState=headlightState
 selfTbl.RemoveHeadlights(self)

if headlightState==0 then return end

 local enable

 for index,v in ipairs(selfTbl.Headlights)do
 enable=true


 if v.ifBodygroupId then
 enable=self:GetBodygroup(v.ifBodygroupId)==(v.ifSubModelId||0)
end

 if enable then
 v.angles=v.angles||Angle(10,0,0)
selfTbl.CreateHeadlight(self,index,v.offset,v.angles,v.color||colorHeadlight,v.texture,v.fovScale)
end
 end
 end

 if headlightState>0&&selfTbl.shouldThinkNow then
 local l,hasLight

 for index,data in ipairs(selfTbl.Headlights)do
 l=selfTbl.activeHeadlights[index]
hasLight=IsValid(l)

if hasLight then
 l:SetPos(self:LocalToWorld(data.offset))
l:SetAngles(self:LocalToWorldAngles(data.angles))
l:Update()
end


 if data.ifBodygroupId&&hasLight~=(self:GetBodygroup(data.ifBodygroupId)==(data.ifSubModelId||0))then
 selfTbl.headlightState=0
 end
 end
 end


 local allowLights=selfTbl.IsEngineOn(self)||headlightState>0

 lightState.brake=allowLights&&selfTbl.IsBraking(self)
lightState.reverse=allowLights&&selfTbl.IsReversing(self)
lightState.headlight=headlightState>0
 lightState.taillight=headlightState>0

 local signal=selfTbl.GetTurnSignalState(self)
local signalBlink=(CurTime()%selfTbl.TurnSignalCycle)>selfTbl.TurnSignalCycle*0.5

 lightState.signal_left=signal==1||signal==3
 lightState.signal_right=signal==2||signal==3

 local myPos=self:GetPos()
local pos,dir,ltype,enable

 for _,l in ipairs(selfTbl.LightSprites)do
 pos=self:LocalToWorld(l.offset)
dir=self:LocalToWorld(l.dir)- myPos
 ltype=l.type
 enable=lightState[ltype]


if ltype=="signal_left"||ltype=="signal_right"then
 enable=enable&&signalBlink
 end


 if l.signal&&signal>0 then
 if l.signal=="left"&&lightState.signal_left then
 enable=signalBlink

 elseif l.signal=="right"&&lightState.signal_right then
 enable=signalBlink
 end
 end



 if
(l.beamType=="low"&&headlightState~=1)||
(l.beamType=="high"&&headlightState~=2)
then
 enable=false
 end


 if l.ifBodygroupId then
 enable=enable&&self:GetBodygroup(l.ifBodygroupId)==(l.ifSubModelId||0)
end

 if enable&&ltype=="headlight"then
 DrawLightSprite(pos,dir,l.size||30,l.color||colorHeadlight,l.spriteMaterial)

elseif enable&&(ltype=="taillight"||ltype=="signal_left"||ltype=="signal_right")then
 DrawLightSprite(pos,dir,l.size||30,l.color||COLOR_BRAKE,l.spriteMaterial)
DrawLight(pos+dir*10,l.color||COLOR_BRAKE,l.lightRadius,l.lightBrightness||DEFAULT_BRIGHTNESS[ltype])

elseif enable&&ltype=="brake"then
 DrawLightSprite(pos,dir,l.size||30,l.color||COLOR_BRAKE,l.spriteMaterial)
DrawLight(pos+dir*10,l.color||COLOR_BRAKE,l.lightRadius,l.lightBrightness)

elseif enable&&ltype=="reverse"then
 DrawLightSprite(pos,dir,l.size||20,l.color||COLOR_REV,l.spriteMaterial)
DrawLight(pos+dir*10,l.color||COLOR_REV,l.lightRadius,l.lightBrightness)
end
 end
end
