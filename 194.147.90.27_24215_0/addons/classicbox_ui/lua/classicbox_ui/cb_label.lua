-- oink.industries
-- lua source: addons/classicbox_ui/lua/classicbox_ui/cb_label.lua
local PANEL={}

AccessorFunc(PANEL,"Text","Text",FORCE_STRING)
AccessorFunc(PANEL,"Font","Font",FORCE_STRING)
AccessorFunc(PANEL,"ShadowFont","ShadowFont",FORCE_STRING)
AccessorFunc(PANEL,"ShadowIntensity","ShadowIntensity",FORCE_NUMBER)
AccessorFunc(PANEL,"EnableShadow","EnableShadow",FORCE_BOOL)
AccessorFunc(PANEL,"Color","Color",FORCE_COLOR)

PANEL.Text="Label"
PANEL.Font="CBFont"
PANEL.ShadowFont="CBFont_Shadow"
PANEL.ShadowIntensity=3
PANEL.Color=Color(255,255,255)

surface.SetFont(PANEL.Font)
PANEL.TextWidth,PANEL.TextHeight=surface.GetTextSize(PANEL.Text)

function PANEL:InvalidateCache()
surface.SetFont(self.Font)
self.TextWidth,self.TextHeight=surface.GetTextSize(self.Text)
end

function PANEL:SetText(text)
self.Text=tostring(text)
self:InvalidateCache()
end

function PANEL:SetFont(font)
self.Font=tostring(font)
self:InvalidateCache()
end

function PANEL:GetContentSize()
return self.TextWidth,self.TextHeight
end

function PANEL:SizeToContents()
if self.TextWidth>self:GetWide()then
 self:SetWide(self.TextWidth)
end

 if self.TextHeight>self:GetTall()then
 self:SetTall(self.TextHeight)
end
end

function PANEL:Paint(w,h)
local tH=h/ 2 - self.TextHeight/ 2

 if self.EnableShadow then
 surface.SetFont(self.ShadowFont)
surface.SetTextColor(0,0,0)

for i=1,self.ShadowIntensity do
 surface.SetTextPos(0,tH)
surface.DrawText(self.Text)
end
 end

 surface.SetFont(self.Font)

local color=self.Color
 surface.SetTextColor(color.r,color.g,color.b,color.a)
surface.SetTextPos(0,tH)
surface.DrawText(self.Text)
end

vgui.Register("CBLabel",PANEL)
