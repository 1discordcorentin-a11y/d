-- oink.industries
-- lua source: lua/vgui/prop_float.lua







local PANEL={}

function PANEL:Init()
end

function PANEL:GetDecimals()
return 2
end

function PANEL:Setup(vars)

self:Clear()

vars=vars||{}

local ctrl=self:Add("DNumSlider")
ctrl:Dock(FILL)
ctrl:SetDark(true)
ctrl:SetDecimals(self:GetDecimals())


ctrl:SetMin(vars.min||0)
ctrl:SetMax(vars.max||1)


self:GetRow().Label:SetMouseInputEnabled(true)

ctrl.Scratch:SetParent(self:GetRow().Label)

ctrl.Label:SetVisible(false)

ctrl.TextArea:Dock(LEFT)

ctrl.Slider:DockMargin(0,3,8,3)


self.IsEditing=function(slf)
return ctrl:IsEditing()
end


 self.IsEnabled=function(slf)
return ctrl:IsEnabled()
end
 self.SetEnabled=function(slf,b)
ctrl:SetEnabled(b)
end


 self.SetValue=function(slf,val)
ctrl:SetValue(val)
end


 ctrl.OnValueChanged=function(slf,newval)

self:ValueChanged(newval)

end

 self.Paint=function()


ctrl.Slider:SetVisible(self:IsEditing()||self:GetRow():IsChildHovered())

end

end

derma.DefineControl("DProperty_Float","",PANEL,"DProperty_Generic")
