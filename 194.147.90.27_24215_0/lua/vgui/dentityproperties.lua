-- oink.industries
-- lua source: lua/vgui/dentityproperties.lua

local PANEL={}

function PANEL:Init()



end





function PANEL:SetEntity(entity)

if self.m_Entity==entity then return end

 self.m_Entity=entity
 self:RebuildControls()

end




function PANEL:RebuildControls()




self:Clear()




if!IsValid(self.m_Entity)then return end
 if!isfunction(self.m_Entity.GetEditingData)then return end




 local editor=self.m_Entity:GetEditingData()

local i=1000
 for name,edit in pairs(editor)do
 if edit.order==nil then edit.order=i end
 i=i+1
 end

 for name,edit in SortedPairsByMemberValue(editor,"order")do
 self:EditVariable(name,edit)
end

end




function PANEL:EditVariable(varname,editdata)

if!istable(editdata)then return end
 if!isstring(editdata.type)then return end




 local row=self:CreateRow(editdata.category||"#entedit.general",editdata.title||varname)





row:Setup(editdata.type,editdata)






row.DataUpdate=function(_)
if!IsValid(self.m_Entity)then self:EntityLost()return end
 row:SetValue(self.m_Entity:GetNetworkKeyValue(varname))
end





 row.DataChanged=function(_,val)
if!IsValid(self.m_Entity)then self:EntityLost()return end
 self.m_Entity:EditValue(varname,tostring(val))
end

end




function PANEL:EntityLost()

self:Clear()
self:OnEntityLost()

end

function PANEL:OnEntityLost()



end






PANEL.AllowAutoRefresh=true

function PANEL:PreAutoRefresh()
end

function PANEL:PostAutoRefresh()

self:RebuildControls()

end

derma.DefineControl("DEntityProperties","",PANEL,"DProperties")
