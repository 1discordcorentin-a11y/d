-- oink.industries
-- lua source: addons/starfallex/lua/weapons/gmod_tool/stools/starfall_component.lua
TOOL.Category="Starfall"
TOOL.Wire_MultiCategories={"Chips, Gates"}
TOOL.Name="Starfall - Components"
TOOL.Command=nil
TOOL.ConfigName=""



TOOL.ClientConVar["Model"]="models/hunter/plates/plate2x2.mdl"
TOOL.ClientConVar["ModelHUD"]="models/bull/dynamicbuttonsf.mdl"
TOOL.ClientConVar["Type"]="1"
TOOL.ClientConVar["parent"]="0"
TOOL.ClientConVar["createflat"]="0"
cleanup.Register("starfall_components")

local MakeComponent






























do
 language.Add("Tool.starfall_component.name","Starfall - Component")
language.Add("Tool.starfall_component.desc","Spawns a Starfall component. (Press Shift+F to switch to the processor tool)")
language.Add("Tool.starfall_component.parent","Parent instead of Weld")
language.Add("Tool.starfall_component.createflat","Create flat to surface")
language.Add("sboxlimit_starfall_components","You've hit the Starfall Component limit!")
language.Add("undone_Starfall Screen","Undone Starfall Screen")
language.Add("undone_Starfall HUD","Undone Starfall HUD")
language.Add("Cleanup_starfall_components","Starfall Components")
TOOL.Information={
{name="left",stage=0,text="Spawn a component"},
{name="right_0",stage=0,text="Link to processor"},
{name="reload",stage=0,text="Clear the link"},
{name="right_1",stage=1,text="Select the processor to link to"},
}
for _,info in pairs(TOOL.Information)do
 language.Add("Tool.starfall_component.".. info.name,info.text)
end
end


function TOOL:GetAngle(trace,model,disable_flat)
local createflat=self:GetClientNumber("createflat")
if disable_flat then createflat=0 end

 local Ang
 if math.abs(trace.HitNormal.x)<0.001&&math.abs(trace.HitNormal.y)<0.001 then
 Ang=Vector(0,0,trace.HitNormal.z):Angle()
else
 Ang=trace.HitNormal:Angle()
end
 if self.GetGhostAngle then
 Ang=self:GetGhostAngle(trace)
elseif self.GhostAngle then
 Ang=Ang+self.GhostAngle
 end

 if string.find(model,"pcb")||string.find(model,"hunter")then

 if createflat==0 then
 Ang.pitch=Ang.pitch+180
 else
 Ang.pitch=Ang.pitch+90
 end
 else
 if createflat==0 then
 Ang.pitch=Ang.pitch+90
 end
 end

 return Ang
end


function TOOL:GetPos(ent,trace,model,disable_flat)
local createflat=self:GetClientNumber("createflat")
if disable_flat then createflat=0 end


 local min=ent:OBBMins()
if self.GetGhostMin then
 return(trace.HitPos - trace.HitNormal*self:GetGhostMin(min,trace))
elseif self.GhostMin then
 return(trace.HitPos - trace.HitNormal*min[self.GhostMin])
elseif self.ClientConVar.createflat&&(createflat==1)~=((string.find(model,"pcb")||string.find(model,"hunter"))~=nil)then

 return(trace.HitPos+trace.HitNormal*ent:OBBMaxs().x)
else
 return(trace.HitPos - trace.HitNormal*min.z)
end
end

function TOOL:LeftClick(trace)
if!trace.HitPos then return false end
 if trace.Entity:IsPlayer()||trace.Entity:IsNPC()then return false end
 do return true end





































































end

function TOOL:RightClick(trace)
if!trace.HitPos||!(trace.Entity&&trace.Entity:IsValid())||trace.Entity:IsPlayer()then return false end
 do return true end







































end

function TOOL:Reload(trace)
if!trace.HitPos||!(trace.Entity&&trace.Entity:IsValid())||trace.Entity:IsPlayer()then return false end
 do return true end













end

function TOOL:DrawHUD()
end

function TOOL:Think()

if(SERVER&&game.SinglePlayer())||(CLIENT&&!game.SinglePlayer())then
 local model
 local Type=self:GetClientInfo("Type")
if Type=="1"then
 model=self:GetClientInfo("Model")
else
 model=self:GetClientInfo("ModelHUD")
end

 local ghost=self.GhostEntity
 if!(ghost&&ghost:IsValid()&&ghost:GetModel()==model)then
 self:MakeGhostEntity(model,Vector(0,0,0),Angle(0,0,0))
ghost=self.GhostEntity
 end

 if ghost&&ghost:IsValid()then
 local trace=self:GetOwner():GetEyeTrace()
if trace.Hit then
 ghost:SetPos(self:GetPos(ghost,trace,model,Type=="2"))
ghost:SetAngles(self:GetAngle(trace,model,Type=="2"))
end
 end
 end
end

 do

 function TOOL:DrawStarfallToolScreen(w,h)
if self:GetClientInfo("Type")=="1"then
 local models=scripted_ents.GetStored("starfall_screen").t.Monitor_Offsets
 local mdl=self:GetClientInfo("Model")
if models[mdl]then
 mdl=models[mdl].Name
 else
 mdl=string.match(self:GetClientInfo("Model"),"^.*/(.*)$")
end
 SF.DrawToolgunScreen(w,h,"SCREEN",mdl)
else
 SF.DrawToolgunScreen(w,h,"HUD")
end
 end
 local custom_toolscreen_convar=GetConVar("starfall_toolscreen")
if custom_toolscreen_convar&&custom_toolscreen_convar:GetBool()then
 TOOL.DrawToolScreen=TOOL.DrawStarfallToolScreen
 end

 function TOOL.BuildCPanel(panel)
panel:AddControl("Header",{Text="#Tool.starfall_component.name",Description="#Tool.starfall_component.desc"})
panel:AddControl("CheckBox",{Label="#Tool.starfall_component.parent",Command="starfall_component_parent"})
panel:AddControl("CheckBox",{Label="#Tool.starfall_component.createflat",Command="starfall_component_createflat"})

local modelPanel=vgui.Create("DPanelSelect",panel)
modelPanel:EnableVerticalScrollbar()
modelPanel:SetTall(66*5+2)
for model,v in pairs(scripted_ents.GetStored("starfall_screen").t.Monitor_Offsets)do
 local icon=vgui.Create("SpawnIcon")
icon:SetModel(model)
icon.Model=model
 icon:SetSize(64,64)
icon:SetTooltip(v.Name)
icon.OpenMenu=function(button)
local menu=DermaMenu()
menu:AddOption("#spawnmenu.menu.copy",function()SetClipboardText(model)end):SetIcon("icon16/page_copy.png")
menu:Open()
end
 modelPanel:AddPanel(icon,{["starfall_component_Model"]=model})
end
 modelPanel:SortByMember("Model",false)
panel:AddPanel(modelPanel)

panel:AddControl("Label",{Text=""})


local cbox={}
cbox.Label="Component Type"
cbox.MenuButton=0
 cbox.Options={}
cbox.Options.Screen={starfall_component_Type=1}
cbox.Options.HUD={starfall_component_Type=2}
panel:AddControl("ComboBox",cbox)

end
end
