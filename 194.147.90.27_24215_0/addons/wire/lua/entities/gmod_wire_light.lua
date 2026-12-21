-- oink.industries
-- lua source: addons/wire/lua/entities/gmod_wire_light.lua
AddCSLuaFile()
DEFINE_BASECLASS("base_wire_entity")
ENT.PrintName="Wire Light"
ENT.WantsTranslucency=true
ENT.WireDebugName="Light"

function ENT:SetupDataTables()
self:NetworkVar("Bool",0,"On")
self:NetworkVar("Bool",1,"Glow")
self:NetworkVar("Float",0,"Brightness")
self:NetworkVar("Float",1,"Size")
self:NetworkVar("Float",2,"SpriteSize")
self:NetworkVar("Int",0,"R")
self:NetworkVar("Int",1,"G")
self:NetworkVar("Int",2,"B")
end

 do
 local matLight=Material("sprites/light_ignorez")
local matBeam=Material("effects/lamp_beam")

function ENT:Initialize()
self.PixVis=util.GetPixelVisibleHandle()






self:SetOverlayData({})
end

 function ENT:GetMyColor()
return Color(self:GetR(),self:GetG(),self:GetB(),255)
end

 function ENT:DrawTranslucent(flags)
BaseClass.DrawTranslucent(self,flags)
if!self:GetOn()then return end

 local LightPos=self:GetPos()
render.SetMaterial(matLight)

local ViewNormal=self:GetPos()- EyePos()
local Distance=ViewNormal:Length()
ViewNormal:Normalize()

local Visible=util.PixelVisible(LightPos,4,self.PixVis)

if!Visible||Visible<0.1 then return end

 local c=self:GetMyColor()
if self:GetModel()=="models/maxofs2d/light_tubular.mdl"then
 local up=self:GetUp()
render.DrawSprite(LightPos - up*2,8,8,c,Visible)
render.DrawSprite(LightPos - up*4,8,8,c,Visible)
render.DrawSprite(LightPos - up*6,8,8,c,Visible)
render.DrawSprite(LightPos - up*5,self:GetSpriteSize(),self:GetSpriteSize(),c,Visible)
else
 render.DrawSprite(self:LocalToWorld(self:OBBCenter()),self:GetSpriteSize(),self:GetSpriteSize(),c,Visible)
end
 end

 local wire_light_block=CreateClientConVar("wire_light_block",0,false,false)

function ENT:Think()
if self:GetOn()&&self:GetGlow()&&!wire_light_block:GetBool()&&self:GetSize()>0 then
 local dlight=DynamicLight(self:EntIndex())
if dlight then
 dlight.Pos=self:GetPos()

local c=self:GetMyColor()
dlight.r=c.r
 dlight.g=c.g
 dlight.b=c.b

 dlight.Brightness=self:GetBrightness()
dlight.Decay=self:GetSize()*5
 dlight.Size=self:GetSize()
dlight.DieTime=CurTime()+1
 end
 end
 end

 local color_box_size=64
 function ENT:GetWorldTipBodySize()

local w_total,h_total=surface.GetTextSize("Color:\n255,255,255,255")


w_total=math.max(w_total,color_box_size)


h_total=h_total+18+color_box_size+18/2

 return w_total,h_total
 end

 local function drawColorBox(color,x,y)
surface.SetDrawColor(color)
surface.DrawRect(x,y,color_box_size,color_box_size)

local size=color_box_size

 surface.SetDrawColor(0,0,0)
surface.DrawLine(x,y,x+size,y)
surface.DrawLine(x+size,y,x+size,y+size)
surface.DrawLine(x+size,y+size,x,y+size)
surface.DrawLine(x,y+size,x,y)
end

 function ENT:DrawWorldTipBody(pos)

local color=self:GetMyColor()


local color_text=string.format("Color:\n%d,%d,%d",color.r,color.g,color.b)

local w,h=surface.GetTextSize(color_text)
draw.DrawText(color_text,"GModWorldtip",pos.center.x,pos.min.y+pos.edgesize,color_white,TEXT_ALIGN_CENTER)


drawColorBox(color,pos.center.x - color_box_size/ 2,pos.min.y+pos.edgesize*1.5+h)
end

 return
end
