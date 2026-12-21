-- oink.industries
-- lua source: addons/starfallex/lua/weapons/gmod_tool/stools/starfall_processor.lua
TOOL.Category="Starfall"
TOOL.Name="Starfall - Processor"
TOOL.Command=nil
TOOL.ConfigName=""



local MakeSF

TOOL.ClientConVar["Model"]="models/spacecode/sfchip.mdl"
TOOL.ClientConVar["ScriptModel"]=""
TOOL.ClientConVar["parent"]="0"
cleanup.Register("starfall_processor")










































do
 language.Add("Tool.starfall_processor.name","Starfall - Processor")
language.Add("Tool.starfall_processor.desc","Spawns a Starfall processor. (Press Shift+F to switch to the component tool)")
language.Add("Tool.starfall_processor.left","Spawn a processor / upload code")
language.Add("Tool.starfall_processor.right","Open editor")
language.Add("Tool.starfall_processor.reload","Update code without changing main file")
language.Add("Tool.starfall_processor.parent","Parent instead of Weld")
language.Add("sboxlimit_starfall_processor","You've hit the Starfall processor limit!")
language.Add("undone_Starfall Processor","Undone Starfall Processor")
language.Add("Cleanup_starfall_processor","Starfall Processors")
TOOL.Information={"left","right","reload"}

net.Receive("starfall_openeditor",function(len)
SF.Editor.open()

if net.ReadBool()then
 net.ReadStarfall(nil,function(ok,sfdata,err)
if ok then
 local mainfile=sfdata.files[sfdata.mainfile]
sfdata.files[sfdata.mainfile]=nil
 for filename,code in pairs(sfdata.files)do
 SF.Editor.openWithCode(filename,code,nil,true)
end

 SF.Editor.openWithCode(sfdata.mainfile,mainfile,nil,false)
else
 SF.AddNotify(LocalPlayer(),"Error downloading SF code. (".. err .. ")","ERROR",7,"ERROR1")
end
 end)
end
 end)
end

function TOOL:LeftClick(trace)
if!trace.HitPos then return false end
 if trace.Entity:IsPlayer()then return false end
 do return true end
































































end

function TOOL:RightClick(trace)
return false
end

function TOOL:Reload(trace)
if!trace.HitPos then return false end
 local ply=self:GetOwner()
local sf=trace.Entity

 if sf:IsValid()&&sf:GetClass()=="starfall_processor"&&sf.sfdata then
 do return true end









 else
 return false
 end
end

function TOOL:DrawHUD()
end

function TOOL:OpenEditor(ply,ent)
if ent then
 if ent.sfdata then
 net.Start("starfall_openeditor")
net.WriteBool(true)
local ok=pcall(net.WriteStarfall,ent.sfdata,nil,{ply})
if ok then net.Send(ply)else net.Abort()end
 end
 else
 net.Start("starfall_openeditor")
net.WriteBool(false)
net.Send(ply)
end
end

function TOOL:Think()
local ply=self:GetOwner()
local trace=ply:GetEyeTrace()
local ent=trace.Entity


 if(SERVER&&game.SinglePlayer())||(CLIENT&&!game.SinglePlayer())then
 local model=self:GetClientInfo("ScriptModel")
if model==""then
 model=self:GetClientInfo("Model")
end

 local ghost=self.GhostEntity
 if!(ghost&&ghost:IsValid()&&ghost:GetModel()==model)then
 self:MakeGhostEntity(model,Vector(0,0,0),Angle(0,0,0))
ghost=self.GhostEntity
 end

 if ghost&&ghost:IsValid()then
 if ent:IsValid()&&ent:GetClass()=="starfall_processor"||ent:IsPlayer()then
 ghost:SetNoDraw(true)
elseif trace.Hit then
 local Ang=trace.HitNormal:Angle()
Ang.pitch=Ang.pitch+90

 local min=ghost:OBBMins()
ghost:SetPos(trace.HitPos - trace.HitNormal*min.z)
ghost:SetAngles(Ang)
ghost:SetNoDraw(false)
end
 end
 end

















end

 do

 function TOOL:DrawStarfallToolScreen(w,h)
local ent=LocalPlayer():GetEyeTrace().Entity
 local ent_tbl=ent:GetTable()
local script_name
 if ent_tbl&&ent:GetClass()=="starfall_processor"then
 if ent_tbl.error then
 script_name="< clientside errored >"
elseif ent_tbl.GetCPUstate(ent)==2 then
 script_name="< serverside errored >"
else
 script_name=ent_tbl.name||"Generic"
end
 elseif SF.Editor.editor then
 script_name=SF.Editor.editor:GetActiveTab():GetText()
end
 SF.DrawToolgunScreen(w,h,"PROCESSOR",script_name)
end
 local custom_toolscreen_convar=GetConVar("starfall_toolscreen")
if custom_toolscreen_convar&&custom_toolscreen_convar:GetBool()then
 TOOL.DrawToolScreen=TOOL.DrawStarfallToolScreen
 end

 local function GotoDocs(button)
gui.OpenURL(SF.Editor.HelperURL:GetString())
end

 function TOOL.BuildCPanel(panel)
panel:AddControl("Header",{Text="#Tool.starfall_processor.name",Description="#Tool.starfall_processor.desc"})
panel:AddControl("CheckBox",{Label="#Tool.starfall_processor.parent",Command="starfall_processor_parent"})

local gateModels=list.Get("Starfall_gate_Models")
table.Merge(gateModels,list.Get("Wire_gate_Models"))

local modelPanel=vgui.Create("DPanelSelect",panel)
modelPanel:EnableVerticalScrollbar()
modelPanel:SetTall(66*5+2)
for model,v in pairs(gateModels)do
 local icon=vgui.Create("SpawnIcon")
icon:SetModel(model)
icon.Model=model
 icon:SetSize(64,64)
icon:SetTooltip(model)
modelPanel:AddPanel(icon,{["starfall_processor_Model"]=model})
end
 modelPanel:SortByMember("Model",false)
panel:AddPanel(modelPanel)
panel:AddControl("Label",{Text=""})

local docbutton=vgui.Create("DButton",panel)
panel:AddPanel(docbutton)
docbutton:SetText("Starfall Documentation")
docbutton.DoClick=GotoDocs

 local filebrowser=vgui.Create("StarfallFileBrowser")
panel:AddPanel(filebrowser)
filebrowser.tree:Setup("starfall")
filebrowser:SetSize(235,400)

local lastClick=0
 filebrowser.tree.DoClick=function(self,node)
if CurTime()<=lastClick+0.5 then
 SF.Editor.openFile(node:GetFileName())
end
 lastClick=CurTime()
end

 local openeditor=vgui.Create("DButton",panel)
panel:AddPanel(openeditor)
openeditor:SetText("Open Editor")
openeditor.DoClick=SF.Editor.open
 end

 local function hookfunc(ply,bind,pressed)
if!pressed then return end

 if bind=="impulse 100"&&ply:KeyDown(IN_SPEED)then
 local activeWep=ply:GetActiveWeapon()
if activeWep:IsValid()&&activeWep:GetClass()=="gmod_tool"then
 if activeWep.Mode=="starfall_processor"then
 spawnmenu.ActivateTool("starfall_component")
return true
 elseif activeWep.Mode=="starfall_component"then
 spawnmenu.ActivateTool("starfall_processor")
return true
 end
 end
 end
 end

 if game.SinglePlayer()then
 timer.Simple(5,function()hook.Add("PlayerBindPress","sf_toolswitch",hookfunc)end)
else
 hook.Add("PlayerBindPress","sf_toolswitch",hookfunc)
end
end
