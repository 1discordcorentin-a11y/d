-- oink.industries
-- lua source: lua/vgui/prop_boolean.lua







local PANEL={}

function PANEL:Init()
end

function PANEL:Setup(vars)

self:Clear()

local ctrl=self:Add("DCheckBox")
ctrl:SetPos(0,2)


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
ctrl:SetChecked(tobool(val))
end


 ctrl.OnChange=function(slf,newval)

if newval then newval=1 else newval=0 end

 self:ValueChanged(newval)

end

end

derma.DefineControl("DProperty_Boolean","",PANEL,"DProperty_Generic")
