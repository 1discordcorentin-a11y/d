-- oink.industries
-- lua source: addons/precision-alignment/lua/vgui/pa_hsv_colour_control.lua
local HSV_COLOUR_CONTROL={}
function HSV_COLOUR_CONTROL:Init()
self:SetSize(300,200)
self.ColorMixer=vgui.Create("DColorMixer",self)
self.ColorMixer:SetPos(0,35)
self.ColorMixer:SetSize(250,150)
self.ColorMixer:SetPalette(false)
self.ColorMixer.ValueChanged=function(_,color)
local H,S,V=ColorToHSV(color)
local A=color.a||255



 RunConsoleCommand(self.convar .. "_h",H)
RunConsoleCommand(self.convar .. "_s",S)
RunConsoleCommand(self.convar .. "_v",V)
RunConsoleCommand(self.convar .. "_a",A)
end



































































 self.button_defaults=vgui.Create("PA_Function_Button",self)
self.button_defaults:SetPos(200,5)
self.button_defaults:SetSize(90,25)
self.button_defaults:SetText("Reset Defaults")
self.button_defaults:SetFunction(function()
self:SetColor(self.default_H,self.default_S,self.default_V,self.default_A)
return true
 end)
end

function HSV_COLOUR_CONTROL:SetConVar(convar)
self.convar=convar
end

function HSV_COLOUR_CONTROL:SetDefaults(H,S,V,A)
self.default_H=H
 self.default_S=S
 self.default_V=V
 self.default_A=A
end

function HSV_COLOUR_CONTROL:SetColor(H,S,V,A)
local col=HSVToColor(H,S,V)
col.a=A
 self.ColorMixer:SetColor(col)



end

function HSV_COLOUR_CONTROL:GetColor()
local col=self.ColorMixer:GetColor()
local H,S,V=ColorToHSV(col)
local A=col.a




 return H,S,V,A
end

function HSV_COLOUR_CONTROL:Paint()
end

vgui.Register("PA_ColourControl",HSV_COLOUR_CONTROL,"DPanel")
