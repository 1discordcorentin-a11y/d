-- oink.industries
-- lua source: addons/vg_framework/lua/vg/framework/elements/label_cl.lua
local PANEL = {}

function PANEL:Init()
    self.color = color_white
end

function PANEL:SetInfo(text, font)
    self:SetText(text)
    self:SetFontInternal(font)

    self:SizeToContents()
end

function PANEL:SetColor(color)
    self.color = color

    self:InvalidateLayout()
end

function PANEL:PerformLayout()
    self:SetFGColor(self.color)
end

vgui.Register('vg.label', PANEL, 'Label')
