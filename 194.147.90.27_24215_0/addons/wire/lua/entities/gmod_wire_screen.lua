-- oink.industries
-- lua source: addons/wire/lua/entities/gmod_wire_screen.lua
AddCSLuaFile()
DEFINE_BASECLASS("base_wire_entity")
ENT.PrintName="Wire Screen"
ENT.WireDebugName="Screen"
ENT.Editable=true

function ENT:SetupDataTables()
self:NetworkVar("Bool",0,"SingleValue",{KeyName="SingleValue",
Edit={type="Boolean",title="#Tool_wire_screen_singlevalue",order=1}})
self:NetworkVar("Bool",1,"SingleBigFont",{KeyName="SingleBigFont",
Edit={type="Boolean",title="#Tool_wire_screen_singlebigfont",order=2}})
self:NetworkVar("Bool",2,"LeftAlign",{KeyName="LeftAlign",
Edit={type="Boolean",title="#Tool_wire_screen_leftalign",order=3}})
self:NetworkVar("Bool",3,"Floor",{KeyName="Floor",
Edit={type="Boolean",title="#Tool_wire_screen_floor",order=4}})
self:NetworkVar("Bool",4,"FormatNumber",{KeyName="FormatNumber",
Edit={type="Boolean",title="#Tool_wire_screen_formatnumber",order=5}})
self:NetworkVar("Bool",5,"FormatTime",{KeyName="FormatTime",
Edit={type="Boolean",title="#Tool_wire_screen_formattime",order=6}})
self:NetworkVar("String",0,"TextA",{KeyName="TextA",
Edit={type="Generic",title="#Tool_wire_screen_texta",order=7}})
self:NetworkVar("String",1,"TextB",{KeyName="TextB",
Edit={type="Generic",title="#Tool_wire_screen_textb",order=8}})
self:NetworkVar("String",2,"DisplayA")
self:NetworkVar("String",3,"DisplayB")






end

 do
 function ENT:Initialize()
self.GPU=WireGPU(self,true)
end

 function ENT:OnRemove()
self.GPU:Finalize()
BaseClass.OnRemove(self)
end

 local large_font="Trebuchet36"
local small_font="Trebuchet18"
local value_large_font="screen_font_single"
local value_small_font="screen_font"

local small_height=20
 local large_height=40

 local function drawNumber(self,header,value,x,y,w,h)
local header_height=small_height
 local header_font=small_font
 local value_font=value_small_font

 if self:GetSingleValue()&&self:GetSingleBigFont()then
 header_height=large_height
 header_font=large_font
 value_font=value_large_font
 end

 surface.SetDrawColor(100,100,150,255)
surface.DrawRect(x,y,w,header_height)

surface.SetFont(header_font)
surface.SetTextColor(255,255,255)
local _w,_h=surface.GetTextSize(header)
surface.SetTextPos(x+w/ 2 - _w/ 2,y+2)
surface.DrawText(header,header_font)

if self:GetFormatTime()then
 value=WireLib.nicenumber.nicetime(tonumber(value))
elseif self:GetFormatNumber()then
 if self:GetFloor()then
 value=WireLib.nicenumber.format(math.floor(tonumber(value)),1)
else
 value=WireLib.nicenumber.formatDecimal(tonumber(value))
end
 elseif self:GetFloor()then
 value=tostring(math.floor(tonumber(value)))
end

 local align=self:GetLeftAlign()&&0||1
 surface.SetFont(value_font)
local _w,_h=surface.GetTextSize(value)
surface.SetTextPos(x+(w/ 2 - _w/ 2)*align,y+header_height)
surface.DrawText(value)
end

 function ENT:Draw(flags)
self:DrawModel(flags)

self.GPU:RenderToWorld(nil,188,function(x,y,w,h)
surface.SetDrawColor(0,0,0,255)
surface.DrawRect(x,y,w,h)

if self:GetSingleValue()then
 drawNumber(self,self:GetTextA(),self:GetDisplayA(),x,y,w,h)
else
 local h=h/2
 drawNumber(self,self:GetTextA(),self:GetDisplayA(),x,y,w,h)
drawNumber(self,self:GetTextB(),self:GetDisplayB(),x,y+h,w,h)
end
 end)

Wire_Render(self)
end

 function ENT:IsTranslucent()return true end

 local fontData={
font="coolvetica",
size=64,
weight=400,
antialias=false,
additive=false,

}
surface.CreateFont("screen_font",fontData)
fontData.size=128
 surface.CreateFont("screen_font_single",fontData)
fontData.size=36
 surface.CreateFont("Trebuchet36",fontData)

return
end
