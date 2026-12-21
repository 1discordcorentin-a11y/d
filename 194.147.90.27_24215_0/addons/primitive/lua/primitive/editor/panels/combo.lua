-- oink.industries
-- lua source: addons/primitive/lua/primitive/editor/panels/combo.lua

local PANEL={}


function PANEL:Init()
end


function PANEL:Setup(editData)
editData=editData||{}

self:Clear()

local combo=vgui.Create("DComboBox",self)
combo:Dock(FILL)
combo:DockMargin(0,0,0,0)
combo:SetValue(editData.text||"Select...")





local hasIcons,pattern,icon=editData.icons
 if isstring(hasIcons)then pattern=true elseif!istable(hasIcons)then hasIcons=nil end

 for id,thing in SortedPairs(editData.values||{})do
 if hasIcons then
 if pattern then icon=string.format(hasIcons,id)else icon=hasIcons[ id]end
 end

 combo:AddChoice(id,thing,id==editData.select,icon)
combo:AddSpacer()
end

 self.IsEditing=function(self)
return combo:IsMenuOpen()
end

 self.SetValue=function(self,val)
for id,data in pairs(combo.Data)do
 if data==val then
 combo:ChooseOptionID(id)
end
 end
 end

 combo.OnSelect=function(_,id,val,data)
self:ValueChanged(data,true)
end

 combo.Paint=function(combo,w,h)
if self:IsEditing()||self:GetRow():IsHovered()||self:GetIsDragging()||self:GetRow():IsChildHovered()then
 DComboBox.Paint(combo,w,h)
end
 end

 self:GetRow().AddChoice=function(_,value,data,select)
combo:AddChoice(value,data,select)
end

 self:GetRow().SetSelected=function(_,id)
combo:ChooseOptionID(id)
end

 self.IsEnabled=function(_)
return combo:IsEnabled()
end

 self.SetEnabled=function(_,b)
combo:SetEnabled(b)
end
end


vgui.Register("DTreeEditorBase_Combo",PANEL,"DTreeEditorBase_Generic")
