-- oink.industries
-- lua source: addons/classicbox_ui/lua/classicbox_ui/cb_panel.lua
local PANEL={}

local rndx=classicbox.rndx

AccessorFunc(PANEL,"UnHoveredColor","MainColor",FORCE_COLOR)
AccessorFunc(PANEL,"HoveredColor","SecondColor",FORCE_COLOR)
AccessorFunc(PANEL,"Rounding","Rounding",FORCE_BOOL)
AccessorFunc(PANEL,"RoundingScale","RoundingScale",FORCE_NUMBER)
AccessorFunc(PANEL,"Hovering","Hovering",FORCE_BOOL)
AccessorFunc(PANEL,"Outlining","Outlining",FORCE_BOOL)
AccessorFunc(PANEL,"OutlineColor","OutlineColor",FORCE_COLOR)
AccessorFunc(PANEL,"OutlineThickness","OutlineThickness",FORCE_NUMBER)
AccessorFunc(PANEL,"ChildHover","ChildHover",FORCE_BOOL)

PANEL.UnHoveredColor=Color(88,88,88)
PANEL.HoveredColor=Color(103,103,103)
PANEL.Rounding=false
PANEL.RoundingScale=5
PANEL.Hovering=false
PANEL.Outlining=false
PANEL.OutlineColor=Color(0,0,0)
PANEL.OutlineThickness=1

local function ColorCopy(color,target_color)
color.r=target_color.r
 color.g=target_color.g
 color.b=target_color.b
 color.a=target_color.a
end

local function LerpColor(color,target_color,frac)
color.r=Lerp(frac,color.r,target_color.r)
color.g=Lerp(frac,color.g,target_color.g)
color.b=Lerp(frac,color.b,target_color.b)
color.a=Lerp(frac,color.a,target_color.a)
end

function PANEL:Init()
self.Color=Color(self.UnHoveredColor.r,self.UnHoveredColor.g,self.UnHoveredColor.b,self.UnHoveredColor.a)
end

function PANEL:Paint(w,h)
local color=self.Color

 if self.Hovering then
 if self:IsHovered()||(self.ChildHover&&self:IsChildHovered(false))then
 LerpColor(color,self.HoveredColor,RealFrameTime()*5)
else
 LerpColor(color,self.UnHoveredColor,RealFrameTime()*5)
end
 else
 ColorCopy(color,self.UnHoveredColor)
end

 if self.Rounding then
 rndx.Draw(self.RoundingScale,0,0,w,h,color)

if self.Outlining then
 rndx.DrawOutlined(self.RoundingScale,0,0,w,h,self.OutlineColor,self.OutlineThickness)
end
 else
 surface.SetDrawColor(color.r,color.g,color.b,color.a)
surface.DrawRect(0,0,w,h)

if self.Outlining then
 local outlinecolor=self.OutlineColor
 surface.SetDrawColor(outlinecolor.r,outlinecolor.g,outlinecolor.b,outlinecolor.a)
surface.DrawOutlinedRect(0,0,w,h,self.OutlineThickness)
end
 end
end

vgui.Register("CBPanel",PANEL,"EditablePanel")
