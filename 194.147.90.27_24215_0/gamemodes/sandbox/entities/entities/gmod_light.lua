-- oink.industries
-- lua source: gamemodes/sandbox/entities/entities/gmod_light.lua

AddCSLuaFile()
DEFINE_BASECLASS("base_gmodentity")

ENT.PrintName="Light"
ENT.Editable=true

local MODEL=Model("models/maxofs2d/light_tubular.mdl")




function ENT:SetupDataTables()

self:NetworkVar("Bool",0,"On",{KeyName="on",Edit={type="Boolean",order=1,title="#entedit.enabled"}})
self:NetworkVar("Bool",1,"Toggle",{KeyName="tg",Edit={type="Boolean",order=2,title="#tool.light.toggle"}})
self:NetworkVar("Float",1,"LightSize",{KeyName="sz",Edit={type="Float",order=3,min=0,max=1024,title="#tool.light.size"}})
self:NetworkVar("Float",2,"Brightness",{KeyName="br",Edit={type="Int",order=4,min=0,max=6,title="#tool.light.brightness"}})

self:NetworkVar("Bool",2,"LightWorld",{KeyName="world",Edit={type="Boolean",order=5,title="#tool.light.noworld",category="#entedit.advanced"}})
self:NetworkVar("Bool",3,"LightModels",{KeyName="models",Edit={type="Boolean",order=6,title="#tool.light.nomodels",category="#entedit.advanced"}})

end

function ENT:Initialize()

do

 self.PixVis=util.GetPixelVisibleHandle()

end












end

function ENT:OnTakeDamage(dmginfo)

self:TakePhysicsDamage(dmginfo)
end

function ENT:Toggle()
self:SetOn(!self:GetOn())
end

function ENT:Think()

self.BaseClass.Think(self)

do

 if self:IsDormant()then return end
 if!self:GetOn()then return end

 local noworld=self:GetLightWorld()
local dlight=DynamicLight(self:EntIndex(),noworld)

if dlight then

 local c=self:GetColor()

local size=self:GetLightSize()
local brght=self:GetBrightness()

if!game.SinglePlayer()then
 size=math.Clamp(size,0,1024)
brght=math.Clamp(brght,0,6)
end

 dlight.Pos=self:GetPos()
dlight.r=c.r
 dlight.g=c.g
 dlight.b=c.b
 dlight.Brightness=brght
 dlight.Decay=size*5
 dlight.Size=size
 dlight.DieTime=CurTime()+1

 dlight.noworld=noworld
 dlight.nomodel=self:GetLightModels()

end

 end

end

function ENT:GetOverlayText()
return self:GetPlayerName()
end

local matLight=Material("sprites/light_ignorez")
local tubeCol=Color(255,255,255,255)
function ENT:DrawEffects()

if!self:GetOn()then return end

 local LightPos=self:GetPos()

local Visible=util.PixelVisible(LightPos,4,self.PixVis)
if!Visible||Visible<0.1 then return end

 local c=self:GetColor()
local up=self:GetAngles():Up()

tubeCol.a=255*Visible

 render.SetMaterial(matLight)
render.DrawSprite(LightPos - up*2,8,8,tubeCol)
render.DrawSprite(LightPos - up*4,8,8,tubeCol)
render.DrawSprite(LightPos - up*6,8,8,tubeCol)
render.DrawSprite(LightPos - up*5,64,64,Color(c.r,c.g,c.b,64))

end

ENT.WantsTranslucency=true
function ENT:DrawTranslucent(flags)
BaseClass.DrawTranslucent(self,flags)
self:DrawEffects()
end
