-- oink.industries
-- lua source: lua/vgui/prop_generic.lua







local PANEL={}

AccessorFunc(PANEL,"m_pRow","Row")

function PANEL:Init()
end

function PANEL:Think()




if!self:IsEditing()&&isfunction(self.m_pRow.DataUpdate)then

 self.m_pRow:DataUpdate()

end

end




function PANEL:ValueChanged(newval,bForce)

if(self:IsEditing()||bForce)&&isfunction(self.m_pRow.DataChanged)then

 self.m_pRow:DataChanged(newval)

end

end

function PANEL:Setup(vars)

self:Clear()

local text=self:Add("DTextEntry")
if!vars||!vars.waitforenter then text:SetUpdateOnType(true)end
 text:SetPaintBackground(false)
text:Dock(FILL)


self.IsEditing=function(slf)
return text:IsEditing()
end


 self.IsEnabled=function(slf)
return text:IsEnabled()
end
 self.SetEnabled=function(slf,b)
text:SetEnabled(b)
end


 self.SetValue=function(slf,val)
text:SetText(util.TypeToString(val))
end


 text.OnValueChange=function(slf,newval)

self:ValueChanged(newval)

end

end

derma.DefineControl("DProperty_Generic","",PANEL,"Panel")
