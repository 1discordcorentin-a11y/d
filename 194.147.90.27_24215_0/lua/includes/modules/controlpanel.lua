-- oink.industries
-- lua source: lua/includes/modules/controlpanel.lua

local ControlPanels={}

module("controlpanel",package.seeall)



local function ShouldReCreate(pnl)
if!IsValid(pnl)||pnl:IsMarkedForDeletion()then return true end

 local p=pnl

 while IsValid(p)&&p:GetParent()!=nil do
 if p:GetParent():IsMarkedForDeletion()then return true end
 p=p:GetParent()
end

 return false
end

function Get(name)

if ShouldReCreate(ControlPanels[ name])then
 local cp=vgui.Create("ControlPanel")
if!cp then

 debug.Trace()
Error("controlpanel.Get() - Error creating a ControlPanel!\nYou're calling this function too early! Call it in a hook!\n")
return nil

 end

 cp:SetVisible(false)
cp.Name=name
 ControlPanels[ name]=cp

 end

 return ControlPanels[ name]

end

function Clear()

ControlPanels={}

end
