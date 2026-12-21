-- oink.industries
-- lua source: lua/vgui/dmodelselect.lua

local PANEL={}

function PANEL:Init()

self:EnableVerticalScrollbar()
self:SetHeight(2)

end

function PANEL:SetHeight(numHeight)

self:SetTall(66*(numHeight||2)+2)

end

function PANEL:SetModelList(modelList,conVar,dontSort,dontCallListConVars)

for model,v in pairs(modelList)do

 local icon=vgui.Create("SpawnIcon")
icon:SetModel(model)
icon:SetSize(64,64)
icon:SetTooltip(model)
icon.Model=model
 icon.ConVars=v

 local convars={}



if!dontCallListConVars&&istable(v)then
 table.Merge(convars,v)
end


 if conVar then
 convars[ conVar]=model
 end

 self:AddPanel(icon,convars)

end

 if!dontSort then
 self:SortByMember("Model",false)
end

end

derma.DefineControl("DModelSelect","",PANEL,"DPanelSelect")
