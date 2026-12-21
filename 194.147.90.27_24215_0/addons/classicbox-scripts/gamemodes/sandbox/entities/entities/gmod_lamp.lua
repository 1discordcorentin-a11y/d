-- oink.industries
-- lua source: addons/classicbox-scripts/gamemodes/sandbox/entities/entities/gmod_lamp.lua
AddCSLuaFile()

DEFINE_BASECLASS("base_gmodentity")
ENT.PrintName="Lamp"
ENT.Editable=true

function ENT:SetupDataTables()
self:NetworkVar("Bool",0,"On",{KeyName="on",Edit={type="Boolean",order=1,title="#entedit.enabled"}})
self:NetworkVar("Bool",1,"Toggle",{KeyName="toggle",Edit={type="Boolean",order=2,title="#tool.lamp.toggle"}})
self:NetworkVar("Float",0,"LightFOV",{KeyName="fov",Edit={type="Float",order=3,min=10,max=170,title="#tool.lamp.fov"}})
self:NetworkVar("Float",1,"Distance",{KeyName="dist",Edit={type="Float",order=4,min=64,max=2048,title="#tool.lamp.distance"}})
self:NetworkVar("Float",2,"Brightness",{KeyName="bright",Edit={type="Float",order=5,min=0,max=8,title="#tool.lamp.brightness"}})
self:NetworkVar("String",0,"FlashlightTexture")

do
 self:NetworkVarNotify("On",self.OnUpdateLight)
self:NetworkVarNotify("LightFOV",self.OnUpdateLight)
self:NetworkVarNotify("Brightness",self.OnUpdateLight)
self:NetworkVarNotify("Distance",self.OnUpdateLight)
self:NetworkVarNotify("FlashlightTexture",self.OnUpdateLight)
end
end

function ENT:GetEntityDriveMode()
return "drive_noclip"
end

function ENT:Initialize()





do
 self.PixVis=util.GetPixelVisibleHandle()
end
end

function ENT:GetLightInfo()
return list.GetForEdit("LampModels")[self:GetModel()]||{}
end

 do
 local light=Material("sprites/light_ignorez")
local vector_offset=Vector(5,0,0)
ENT.WantsTranslucency=true

 function ENT:DrawTranslucent(flags)
BaseClass.DrawTranslucent(self,flags)

if self:GetOn()then
 local light_info=self:GetLightInfo()
local lightpos=self:LocalToWorld(light_info.Offset||vector_offset)

local viewnormal=EyePos()
viewnormal:Negate()
viewnormal:Add(lightpos)

local distance=viewnormal:Length()
viewnormal:Negate()

local viewdot=viewnormal:Dot(self:LocalToWorldAngles(light_info.Angle||angle_zero):Forward())/ distance
 if viewdot<0 then return end

 local visibile=util.PixelVisible(lightpos,16,self.PixVis)
local visdot=visibile*viewdot

 render.SetMaterial(light)

local color=self:GetColor()
color.a=math.Clamp((1000 - math.Clamp(distance,32,800))*visdot,0,100)

local size=math.Clamp(distance*visdot*(light_info.Scale||2),64,512)
render.DrawSprite(lightpos,size,size,color)

color.r,color.g,color.b=255,255,255
 render.DrawSprite(lightpos,size*0.4,size*0.4,color)
end
 end

 function ENT:OnUpdateLight(name,old,new)
local flashlight=self.Flashlight
 if!flashlight then return end

 if name=="LightFOV"then
 flashlight:SetFOV(game.SinglePlayer()&&new||math.Clamp(new,0,170))
elseif name=="Distance"then
 flashlight:SetFarZ(game.SinglePlayer()&&new||math.Clamp(new,64,2048))
elseif name=="Brightness"then
 flashlight:SetBrightness(game.SinglePlayer()&&new||math.Clamp(new,0,8))
elseif name=="FlashlightTexture"then
 flashlight:SetTexture(new)
end

 self.LastLampMatrix=nil
 self.LastLampColor=nil
 end

 function ENT:Think()
BaseClass.Think(self)

if self:IsDormant()||!self:GetOn()then
 self:OnRemove()

return
 end

 if!self.Flashlight then
 local light_info=self:GetLightInfo()
local flashlight=ProjectedTexture()
local singleplayer=game.SinglePlayer()

flashlight:SetNearZ(light_info.NearZ||12)
flashlight:SetFarZ(singleplayer&&self:GetDistance()||math.Clamp(self:GetDistance(),64,2048))
flashlight:SetFOV(singleplayer&&self:GetLightFOV()||math.Clamp(self:GetLightFOV(),0,170))
flashlight:SetBrightness(singleplayer&&self:GetBrightness()||math.Clamp(self:GetBrightness(),0,8))
flashlight:SetTexture(self:GetFlashlightTexture())

self.Flashlight=flashlight
 end

 local matrix=self:GetWorldTransformMatrix()
local color=self:GetColor()

if self.LastLampMatrix~=matrix||self.LastLampColor~=color then
 local flashlight=self.Flashlight
 local light_info=self:GetLightInfo()
local lightpos=self:LocalToWorld(light_info.Offset||vector_offset)

flashlight:SetColor(color)
flashlight:SetPos(lightpos)
flashlight:SetAngles(self:LocalToWorldAngles(light_info.Angle||angle_zero))
flashlight:Update()

self.LastLampMatrix=matrix
 self.LastLampColor=color
 end
 end

 function ENT:OnRemove()
if self.Flashlight then
 self.Flashlight:Remove()
self.Flashlight=nil
 self.LastLampMatrix=nil
 self.LastLampColor=nil
 end
 end

 function ENT:GetOverlayText()
return self:GetPlayerName()
end
















end
