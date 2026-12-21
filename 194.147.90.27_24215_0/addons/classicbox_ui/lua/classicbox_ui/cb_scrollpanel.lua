-- oink.industries
-- lua source: addons/classicbox_ui/lua/classicbox_ui/cb_scrollpanel.lua
local PANEL={}

AccessorFunc(PANEL,"backgroundColor","BackgroundColor",FORCE_COLOR)
AccessorFunc(PANEL,"vbarColor","VBarColor",FORCE_COLOR)
AccessorFunc(PANEL,"shouldDrawVBarBackground","ShouldDrawVBarBackground",FORCE_BOOL)
AccessorFunc(PANEL,"gripColor","GripColor",FORCE_COLOR)
AccessorFunc(PANEL,"gripHoveredColor","GripHoveredColor",FORCE_COLOR)

PANEL.backgroundColor=Color(66,66,66)
PANEL.shouldDrawVBarBackground=false
PANEL.vbarColor=Color(44,44,44)
PANEL.gripColor=Color(88,88,88)
PANEL.gripHoveredColor=Color(103,103,103)

function PANEL:Init()
local panel=self
 self.VBar:SetWide(self.VBar:GetWide()/ 2)
self.VBar:SetHideButtons(true)
self.VBar.btnGrip.Color=Color(88,88,88)

function self.VBar:Paint(w,h)
if panel.shouldDrawVBarBackground then
 local color=panel.vbarColor
 surface.SetDrawColor(color.r,color.g,color.b,color.a)
surface.DrawRect(0,0,w,h)
end
 end

 function self.VBar.btnGrip:Paint(w,h)
local color=self.Color

 if self:IsHovered()then
 color=color:Lerp(panel.gripHoveredColor,RealFrameTime()*15)
else
 color=color:Lerp(panel.gripColor,RealFrameTime()*10)
end

 self.Color=color
 surface.SetDrawColor(color.r,color.g,color.b,color.a)
surface.DrawRect(2,0,w - 2,h)
end

 function self.pnlCanvas:Paint(w,h)
local color=panel.backgroundColor
 surface.SetDrawColor(color.r,color.g,color.b,color.a)
surface.DrawRect(0,0,w,h)
end
end

vgui.Register("CBScrollPanel",PANEL,"DScrollPanel")
