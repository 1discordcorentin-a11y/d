-- oink.industries
-- lua source: addons/precision-alignment/lua/vgui/pa_xyz_slider.lua
local MAX_TRACE_LENGTH=1.732050807569*2*(MAX_COORD_FLOAT||math.pow(2,14))

local XYZ_SLIDER={}
function XYZ_SLIDER:Init()


self:SetMinMax(-MAX_TRACE_LENGTH,MAX_TRACE_LENGTH)
self:SetDecimals(3)
self:SetValue(0)


self:GetTextArea().Type="PA"
end

vgui.Register("PA_XYZ_Slider",XYZ_SLIDER,"DNumSlider")
