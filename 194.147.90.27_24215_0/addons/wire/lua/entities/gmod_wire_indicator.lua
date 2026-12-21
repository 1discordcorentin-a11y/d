-- oink.industries
-- lua source: addons/wire/lua/entities/gmod_wire_indicator.lua
AddCSLuaFile()
DEFINE_BASECLASS("base_wire_entity")
ENT.PrintName="Wire Indicator"
ENT.WireDebugName="Indicator"


function ENT:GetFactorFromValue(value)
return math.Clamp((value-self.a)/(self.b-self.a),0,1)
end

function ENT:GetColorFromValue(value)
local factor=self:GetFactorFromValue(value,self)
local r=math.Clamp((self.br-self.ar)*factor+self.ar,0,255)
local g=math.Clamp((self.bg-self.ag)*factor+self.ag,0,255)
local b=math.Clamp((self.bb-self.ab)*factor+self.ab,0,255)
local a=math.Clamp((self.ba-self.aa)*factor+self.aa,0,255)
return Color(r,g,b,a),factor
end

 do
 local color_box_size=64
 function ENT:GetWorldTipBodySize()
return 400,80
 end

 local function drawSquare(x,y,w,h)
surface.SetDrawColor(0,0,0)
surface.DrawLine(x,y,x+w,y)
surface.DrawLine(x+w,y,x+w,y+h)
surface.DrawLine(x+w,y+h,x,y+h)
surface.DrawLine(x,y+h,x,y)
end

 local function drawColorSlider(x,y,w,h,self)
if self.a==self.b then
 draw.DrawText("Can't draw color bar because A == B",
"GModWorldtip",x+w/ 2,y+h/ 2,color_white,TEXT_ALIGN_CENTER)

return
 end

 local diff=self.b - self.a
 local len=math.abs(self.b)- math.abs(self.a)
local step=diff/ 50

 local find_selected=nil

 for i=self.a,self.b - step/2,step do
 local color,factor=self:GetColorFromValue(i)
local pos_x=math.floor(x+(factor*w))



if!find_selected then
 if diff>=0&&i>=self.value then
 find_selected=i
 elseif diff<0&&i<self.value then
 find_selected=i
 end
 end

 surface.SetDrawColor(color.r,color.g,color.b,color.a)
surface.DrawRect(pos_x,y,math.ceil(w/50),h)
end



 if self.value==self.b then find_selected=self.b end


 drawSquare(x,y,w,h)


if find_selected then
 find_selected=math.Clamp(find_selected,math.min(self.a,self.b)+step/2,math.max(self.a,self.b)-step/2)
local factor=self:GetFactorFromValue(find_selected)
local pos_x=math.floor(x+(factor*w))
drawSquare(pos_x - step/ 2,y-h*0.15,math.ceil(w/50),h*1.4)
end
 end

 function ENT:DrawWorldTipBody(pos)

local data=self:GetOverlayData()

if istable(data)then


 for k,v in pairs(data)do self[k]=v end
 else

 self.a=0
 self.ar=0
 self.ag=0
 self.ab=0
 self.aa=0
 self.b=0
 self.br=0
 self.bg=0
 self.bb=0
 self.ba=0
 self.value=0
 end


 local color_text=string.format("A color: %d,%d,%d,%d\nA value: %d",self.ar,self.ag,self.ab,self.aa,self.a)
draw.DrawText(color_text,"GModWorldtip",pos.min.x+pos.edgesize,pos.min.y+pos.edgesize,color_white,TEXT_ALIGN_LEFT)


local color_text=string.format("B color: %d,%d,%d,%d\nB value: %d",self.br,self.bg,self.bb,self.ba,self.b)
draw.DrawText(color_text,"GModWorldtip",pos.max.x - pos.edgesize,pos.min.y+pos.edgesize,color_white,TEXT_ALIGN_RIGHT)


local factor=math.Clamp((self.value-self.a)/(self.b-self.a),0,1)
local color_text=string.format("%s (%d%%)",math.Round(self.value,2),factor*100)
local w,h=surface.GetTextSize(color_text)
draw.DrawText(color_text,"GModWorldtip",pos.center.x+40,pos.min.y+pos.edgesize+h,color_white,TEXT_ALIGN_RIGHT)


drawColorSlider(pos.min.x+pos.edgesize,pos.min.y+pos.edgesize+46,401,16,self)
end

 return
end
