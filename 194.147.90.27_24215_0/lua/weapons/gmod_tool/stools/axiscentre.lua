-- oink.industries
-- lua source: lua/weapons/gmod_tool/stools/axiscentre.lua


TOOL.Category="Constraints"
TOOL.Name="#tool.axiscentre.listname"
TOOL.Command=nil
TOOL.ConfigName=nil

TOOL.ClientConVar[ "forcelimit"]=0
TOOL.ClientConVar[ "torquelimit"]=0
TOOL.ClientConVar[ "hingefriction"]=0
TOOL.ClientConVar[ "nocollide"]=0
TOOL.ClientConVar[ "moveprop"]=0
TOOL.ClientConVar[ "rot2nd"]=0

 do
 language.Add("tool.axiscentre.name","Centre Axis Constraint")
language.Add("tool.axiscentre.listname","Axis - Centre")
language.Add("tool.axiscentre.desc","Axis props by centre of mass")
language.Add("tool.axiscentre.0","Left Click: Select first prop.")
language.Add("tool.axiscentre.1","Left Click: Select second prop.")
language.Add("tool.axiscentre.nocollide","Nocollide")
language.Add("tool.axiscentre.rot2nd","Rotation direction by second prop")
language.Add("tool.axiscentre.moveprop","Move first prop (remember to nocollide!)")
language.Add("Undone_Axis Centre","Undone Axis Centre")
end

function TOOL:LeftClick(trace)
if trace.Entity:IsPlayer()then return false end


 local iNum=self:NumObjects()
local Phys=trace.Entity:GetPhysicsObjectNum(trace.PhysicsBone)
self:SetObject(iNum+1,trace.Entity,trace.HitPos,Phys,trace.PhysicsBone,trace.HitNormal)

if iNum>0 then
 do
 self:ClearObjects()
return true
 end

























































 else
 self:SetStage(iNum+1)
end

 return true
end

function TOOL:Reload(trace)
if!trace.Entity:IsValid()||trace.Entity:IsPlayer()then return false end
 do return true end



end

function TOOL:Holster(trace)
self:ClearObjects()
end

function TOOL:RightClick(trace)
end

function TOOL.BuildCPanel(Panel)
Panel:AddControl("ComboBox",
{
Label="#Presets",
MenuButton=1,
Folder="axiscentre",
Options={},
CVars=
{
[0]="axiscentre_forcelimit",
[1]="axiscentre_torquelimit",
[2]="axiscentre_hingefriction",
[3]="axiscentre_nocollide",
[4]="axiscentre_rot2nd"
}
})

Panel:AddControl("Slider",{
Label="Force Limit",
Type="Float",
Min=0,
Max=50000,
Command="axiscentre_forcelimit",
Description="The amount of force it takes for the constraint to break. 0 means never break."})

Panel:AddControl("Slider",{
Label="Torque Limit",
Type="Float",
Min=0,
Max=50000,
Command="axiscentre_torquelimit",
Description="The amount of torque it takes for the constraint to break. 0 means never break."})

Panel:AddControl("Slider",{
Label="Rotation Friction",
Type="Float",
Min=0,
Max=100,
Command="axiscentre_hingefriction",
Description="Rotation friction of advanced axis in Z axis"})

Panel:AddControl("Header",{Text="#tool.axiscentre.name",Description="#tool.axiscentre.desc"})
Panel:AddControl("CheckBox",{Label="#tool.axiscentre.nocollide",Description="",Command="axiscentre_nocollide"})
Panel:AddControl("CheckBox",{Label="#tool.axiscentre.moveprop",Description="",Command="axiscentre_moveprop"})
Panel:AddControl("CheckBox",{Label="#tool.axiscentre.rot2nd",Description="",Command="axiscentre_rot2nd"})

Panel:AddControl("Label",{
Text=""
})


local button_help=vgui.Create("DButton",Panel)

button_help:SetText("Help")
button_help:SetToolTip("Open online help using the Steam in-game browser")
button_help.DoClick=function()
return gui.OpenURL("http://sourceforge.net/userapps/mediawiki/wenli/index.php?title=Axis_Centre")
end

 button_help.PerformLayout=function()
button_help:SetSize(60,20)
button_help:AlignRight(10)
button_help:AlignBottom(10)
end
end
