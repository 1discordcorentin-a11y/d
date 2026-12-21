-- oink.industries
-- lua source: lua/weapons/gmod_tool/stools/ballsocketcentre.lua


TOOL.Category="Constraints"
TOOL.Name="#tool.ballsocketcentre.listname"
TOOL.Command=nil
TOOL.ConfigName=nil

TOOL.ClientConVar[ "forcelimit"]=0
TOOL.ClientConVar[ "torquelimit"]=0
TOOL.ClientConVar[ "nocollide"]=0
TOOL.ClientConVar[ "moveprop"]=0
TOOL.ClientConVar[ "simpleballsocket"]=0
TOOL.ClientConVar[ "rotationonly"]=0

TOOL.ClientConVar[ "CXRotMin"]="-180"
TOOL.ClientConVar[ "CXRotMax"]="180"
TOOL.ClientConVar[ "CYRotMin"]="-180"
TOOL.ClientConVar[ "CYRotMax"]="180"
TOOL.ClientConVar[ "CZRotMin"]="-180"
TOOL.ClientConVar[ "CZRotMax"]="180"
TOOL.ClientConVar[ "CXRotFric"]="0"
TOOL.ClientConVar[ "CYRotFric"]="0"
TOOL.ClientConVar[ "CZRotFric"]="0"

do
 language.Add("tool.ballsocketcentre.name","Centre Ball Socket Constraint")
language.Add("tool.ballsocketcentre.listname","Ball Socket - Centre")
language.Add("tool.ballsocketcentre.desc","Ball socket props by centre of mass")
language.Add("tool.ballsocketcentre.0","Left Click: Select prop to ball socket.")
language.Add("tool.ballsocketcentre.1","Left Click: Select base prop to ball socket to.")
language.Add("tool.ballsocketcentre.nocollide","Nocollide")
language.Add("tool.ballsocketcentre.simpleballsocket","Simple Ball Socket (ignore adv settings)")
language.Add("tool.ballsocketcentre.rotationonly","Rotation Constraint")
language.Add("tool.ballsocketcentre.moveprop","Move first prop (remember to nocollide!)")
language.Add("Undone_Ballsocket Centre","Undone Ball Socket Centre")
language.Add("Undone_Rotation Constraint","Undone Rotation Constraint")

end

function TOOL:LeftClick(trace)
if trace.Entity:IsPlayer()then return false end


 local iNum=self:NumObjects()
local Phys=trace.Entity:GetPhysicsObjectNum(trace.PhysicsBone)
self:SetObject(iNum+1,trace.Entity,trace.HitPos,Phys,trace.PhysicsBone,trace.HitNormal)


if iNum==0 then
 if trace.Entity:IsWorld()then
 self:ClearObjects()
return false
 end
 end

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
Folder="ballsocketcentre",
Options={},
CVars=
{
[0]="ballsocketcentre_forcelimit",
[1]="ballsocketcentre_torquelimit",
[0]="ballsocketcentre_CXRotMin",
[1]="ballsocketcentre_CXRotMax",
[2]="ballsocketcentre_CYRotMin",
[3]="ballsocketcentre_CYRotMax",
[4]="ballsocketcentre_CZRotMin",
[5]="ballsocketcentre_CZRotMax",
[6]="ballsocketcentre_CXRotFric",
[7]="ballsocketcentre_CYRotFric",
[8]="ballsocketcentre_CZRotFric",
[9]="ballsocketcentre_nocollide",
[10]="ballsocketcentre_moveprop",
[11]="ballsocketcentre_simpleballsocket",
[12]="ballsocketcentre_rotationonly"
}
})
Panel:AddControl("Slider",{Label="Force Limit",
Type="Float",
Min=0,
Max=50000,
Command="ballsocketcentre_forcelimit",
Description="The amount of force it takes for the constraint to break. 0 means never break."})

Panel:AddControl("Slider",{Label="Torque Limit",
Type="Float",
Min=0,
Max=50000,
Command="ballsocketcentre_torquelimit",
Description="The amount of torque it takes for the constraint to break. 0 means never break."})

Panel:AddControl("Slider",{Label="X Rotation Minimum",
Type="Float",
Min=-180,
Max=180,
Command="ballsocketcentre_CXRotMin",
Description="Rotation minimum of advanced ballsocket in X axis"})

Panel:AddControl("Slider",{Label="X Rotation Maximum",
Type="Float",
Min=-180,
Max=180,
Command="ballsocketcentre_CXRotMax",
Description="Rotation maximum of advanced ballsocket in X axis"})

Panel:AddControl("Slider",{Label="Y Rotation Minimum",
Type="Float",
Min=-180,
Max=180,
Command="ballsocketcentre_CYRotMin",
Description="Rotation minimum of advanced ballsocket in Y axis"})

Panel:AddControl("Slider",{Label="Y Rotation Maximum",
Type="Float",
Min=-180,
Max=180,
Command="ballsocketcentre_CYRotMax",
Description="Rotation maximum of advanced ballsocket in Y axis"})

Panel:AddControl("Slider",{Label="Z Rotation Minimum",
Type="Float",
Min=-180,
Max=180,
Command="ballsocketcentre_CZRotMin",
Description="Rotation minimum of advanced ballsocket in Z axis"})

Panel:AddControl("Slider",{Label="Z Rotation Maximum",
Type="Float",
Min=-180,
Max=180,
Command="ballsocketcentre_CZRotMax",
Description="Rotation maximum of advanced ballsocket in Z axis"})

Panel:AddControl("Slider",{Label="X Rotation Friction",
Type="Float",
Min=0,
Max=100,
Command="ballsocketcentre_CXRotFric",
Description="Rotation friction of advanced ballsocket in X axis"})

Panel:AddControl("Slider",{Label="Y Rotation Friction",
Type="Float",
Min=0,
Max=100,
Command="ballsocketcentre_CYRotFric",
Description="Rotation friction of advanced ballsocket in Y axis"})

Panel:AddControl("Slider",{Label="Z Rotation Friction",
Type="Float",
Min=0,
Max=100,
Command="ballsocketcentre_CZRotFric",
Description="Rotation friction of advanced ballsocket in Z axis"})

Panel:AddControl("Header",{Text="#tool.ballsocketcentre.name",Description="#tool.ballsocketcentre.desc"})
Panel:AddControl("CheckBox",{Label="#tool.ballsocketcentre.nocollide",Description="",Command="ballsocketcentre_nocollide"})
Panel:AddControl("CheckBox",{Label="#tool.ballsocketcentre.moveprop",Description="Move prop so both centres overlap",Command="ballsocketcentre_moveprop"})
Panel:AddControl("CheckBox",{Label="#tool.ballsocketcentre.simpleballsocket",Description="Create a simple ballsocket with no angle limits",Command="ballsocketcentre_simpleballsocket"})
Panel:AddControl("CheckBox",{Label="#tool.ballsocketcentre.rotationonly",Description="Creates 3 separate X/Y/Z ballsockets to match rotation between the two constrained entities",Command="ballsocketcentre_rotationonly"})
Panel:AddControl("Label",{Text="Note: The Rotation Constraint creates 3 separate X/Y/Z ball sockets to match rotation between the two constrained entities. Selecting this option overrides all other settings besides nocollide and force limit.",Description=""})

Panel:AddControl("Label",{
Text=""
})


local button_help=vgui.Create("DButton",Panel)

button_help:SetText("Help")
button_help:SetToolTip("Open online help using the Steam in-game browser")
button_help.DoClick=function()
return gui.OpenURL("http://sourceforge.net/userapps/mediawiki/wenli/index.php?title=Ball_Socket_Centre")
end

 button_help.PerformLayout=function()
button_help:SetSize(60,20)
button_help:AlignRight(10)
button_help:AlignBottom(10)
end
end
