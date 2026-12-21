-- oink.industries
-- lua source: addons/precision-alignment/lua/vgui/pa_constraint_slider.lua
local CONSTRAINT_SLIDER={}

function CONSTRAINT_SLIDER:Init()

self.Label:SetSize(100)
self:SetMinMax(0,50000)
end


vgui.Register("PA_Constraint_Slider",CONSTRAINT_SLIDER,"PA_XYZ_Slider")
