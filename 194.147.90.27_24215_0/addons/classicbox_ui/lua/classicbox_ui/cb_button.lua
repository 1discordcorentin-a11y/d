-- oink.industries
-- lua source: addons/classicbox_ui/lua/classicbox_ui/cb_button.lua
local PANEL={}

AccessorFunc(PANEL,"Text","Text",FORCE_STRING)
AccessorFunc(PANEL,"Font","Font",FORCE_STRING)
AccessorFunc(PANEL,"ShadowFont","ShadowFont",FORCE_STRING)
AccessorFunc(PANEL,"EnableShadow","EnableShadow",FORCE_BOOL)
AccessorFunc(PANEL,"Material","Material")

PANEL.Font="CBFont"
PANEL.ShadowFont="CBFont_Shadow"

function PANEL:InvalidateCache()
if self.Text then
 surface.SetFont(self.Font)
self.TextWidth,self.TextHeight=surface.GetTextSize(self.Text)
end
end

function PANEL:SetText(text)
self.Text=tostring(text)
self:InvalidateCache()
end

function PANEL:SetFont(font)
self.Font=tostring(font)
self:InvalidateCache()
end

function PANEL:Init()
self:SetHovering(true)
self:SetCursor("hand")
end

function PANEL:SizeToContents()
local w,h=self:GetSize()
self:SetSize(math.max(w,self.TextWidth||0),math.max(h,self.TextHeight||0))
end

function PANEL:PaintOver(w,h)
if self.Material then
 surface.SetDrawColor(255,255,255)
surface.SetMaterial(self.Material)
surface.DrawTexturedRect(0,0,w,h)
end

 if self.Text then
 local tW,tH=w/ 2 - self.TextWidth/ 2,h/ 2 - self.TextHeight/ 2

 if self.EnableShadow then
 surface.SetFont(self.ShadowFont)
surface.SetTextColor(0,0,0)

for i=1,3 do
 surface.SetTextPos(tW,tH)
surface.DrawText(self.Text)
end
 end

 surface.SetFont(self.Font)
surface.SetTextColor(255,255,255)
surface.SetTextPos(tW,tH)
surface.DrawText(self.Text)
end
end

vgui.Register("CBButton",PANEL,"CBPanel")
