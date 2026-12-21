-- oink.industries
-- lua source: addons/advdupe2/lua/weapons/gmod_tool/stools/advdupe2.lua










TOOL.Category="Construction"
TOOL.Name="#Tool.advdupe2.name"
cleanup.Register("AdvDupe2")
require("controlpanel")




















































































































































































































































































































































































































































































































































































































































































































































































































































































do

 function TOOL:LeftClick(trace)
if trace&&AdvDupe2.HeadGhost then
 return true
 end
 return false
 end

 function TOOL:RightClick(trace)
if self:GetOwner():KeyDown(IN_SPEED)&&!self:GetOwner():KeyDown(IN_WALK)then
 return false
 end
 return true
 end


 function TOOL:ReleaseGhostEntity()
AdvDupe2.RemoveGhosts()
AdvDupe2.RemoveSelectBox()
if AdvDupe2.Rotation then
 hook.Remove("PlayerBindPress","AdvDupe2_BindPress")
hook.Remove("CreateMove","AdvDupe2_MouseControl")
end
 return
 end

 function TOOL:Reload(trace)
if trace&&(AdvDupe2.HeadGhost||self:GetStage()==1)then
 return true
 end
 return false
 end


 local function MouseWheelScrolled(ply,bind,pressed)

if bind=="invprev"then
 if ply:GetTool("advdupe2"):GetStage()==1 then
 local size=math.min(tonumber(ply:GetInfo("advdupe2_area_copy_size"))+25,30720)
RunConsoleCommand("advdupe2_area_copy_size",size)
else
 local Z=tonumber(ply:GetInfo("advdupe2_offset_z"))+5
 RunConsoleCommand("advdupe2_offset_z",Z)
end
 return true
 elseif bind=="invnext"then
 if ply:GetTool("advdupe2"):GetStage()==1 then
 local size=math.max(tonumber(ply:GetInfo("advdupe2_area_copy_size"))- 25,25)
RunConsoleCommand("advdupe2_area_copy_size",size)
else
 local Z=tonumber(ply:GetInfo("advdupe2_offset_z"))- 5
 RunConsoleCommand("advdupe2_offset_z",Z)
end
 return true
 end

 GAMEMODE:PlayerBindPress(ply,bind,pressed)
end

 local YawTo=0
 local BsAng=Angle()

local function GetRotationSign(ply)
local VY=tonumber(ply:GetInfo("advdupe2_offset_yaw"))||0
 BsAng:Zero() BsAng:RotateAroundAxis(BsAng:Up(),VY)
local PR=ply:GetRight()
local DP=BsAng:Right():Dot(PR)
local DR=BsAng:Forward():Dot(PR)
if math.abs(DR)>math.abs(DP)then
 if DR>=0 then return -1,1 else return 1,-1 end
 else
 if DP>=0 then return 1,1 else return -1,-1 end
 end
 end

 local function MouseControl(cmd)
local ply=LocalPlayer()
local X=cmd:GetMouseX()/ 20
 local Y=-cmd:GetMouseY()/ 20
 local ru=ply:KeyDown(IN_SPEED)
local mm=input.IsMouseDown(MOUSE_MIDDLE)

if mm then
 if ru then
 YawTo=0
 RunConsoleCommand("advdupe2_offset_pitch",0)
RunConsoleCommand("advdupe2_offset_yaw",0)
RunConsoleCommand("advdupe2_offset_roll",0)
else
 if Y~=0 then
 local VR=tonumber(ply:GetInfo("advdupe2_offset_roll"))||0
 local VP=tonumber(ply:GetInfo("advdupe2_offset_pitch"))||0
 local SP,SR,P,R=GetRotationSign(ply)
if SP~=SR then
 P=math.NormalizeAngle(VP+X*SR)
R=math.NormalizeAngle(VR+Y*SP)
else
 P=math.NormalizeAngle(VP+Y*SP)
R=math.NormalizeAngle(VR+X*SR)
end
 RunConsoleCommand("advdupe2_offset_pitch",P)
RunConsoleCommand("advdupe2_offset_roll",R)
end
 end
 else
 if X~=0 then
 local VY=tonumber(ply:GetInfo("advdupe2_offset_yaw"))||0
 if ru then
 YawTo=YawTo+X
 RunConsoleCommand("advdupe2_offset_yaw",math.SnapTo(math.NormalizeAngle(YawTo),45))
else
 YawTo=VY+X
 RunConsoleCommand("advdupe2_offset_yaw",math.NormalizeAngle(YawTo))
end
 end
 end
 end


 function TOOL:Think()

if AdvDupe2.HeadGhost then
 AdvDupe2.UpdateGhosts()
end

 if LocalPlayer():KeyDown(IN_USE)then
 if!AdvDupe2.Rotation then
 hook.Add("PlayerBindPress","AdvDupe2_BindPress",MouseWheelScrolled)
hook.Add("CreateMove","AdvDupe2_MouseControl",MouseControl)
AdvDupe2.Rotation=true
 end
 else
 if AdvDupe2.Rotation then
 AdvDupe2.Rotation=false
 hook.Remove("PlayerBindPress","AdvDupe2_BindPress")
hook.Remove("CreateMove","AdvDupe2_MouseControl")
end
 end
 end


 function TOOL:FreezeMovement()
return AdvDupe2.Rotation
 end

 TOOL.Information={
{name="left"},
{name="right",stage=0},
{name="right_world",stage=0,icon2="icon16/world.png"},
{name="right_shift",stage=0,icon2="gui/info"},
{name="right_alt",stage=1},
{name="reload_alt",stage=1},
{name="right_shift_alt",stage=1,icon2="gui/info"},
}

language.Add("Tool.advdupe2.name","Advanced Duplicator 2")
language.Add("Tool.advdupe2.desc","Duplicate things.")
language.Add("Tool.advdupe2.left","Paste")
language.Add("Tool.advdupe2.right","Copy")
language.Add("Tool.advdupe2.right_world","Hit the world to select/deselect all")
language.Add("Tool.advdupe2.right_shift","Press Shift to area copy")
language.Add("Tool.advdupe2.right_alt","Copy an area")
language.Add("Tool.advdupe2.reload_alt","Autosave an area")
language.Add("Tool.advdupe2.right_shift_alt","Press Shift to cancel")
language.Add("Undone_AdvDupe2","Undone AdvDupe2 paste")
language.Add("Cleanup_AdvDupe2","AdvDupe2 Duplications")
language.Add("Cleaned_AdvDupe2","Cleaned up all AdvDupe2 Duplications")
language.Add("SBoxLimit_AdvDupe2","You've reached the AdvDupe2 Duplicator limit!")

CreateClientConVar("advdupe2_offset_world",0,false,true)
CreateClientConVar("advdupe2_offset_z",0,false,true)
CreateClientConVar("advdupe2_offset_pitch",0,false,true)
CreateClientConVar("advdupe2_offset_yaw",0,false,true)
CreateClientConVar("advdupe2_offset_roll",0,false,true)
CreateClientConVar("advdupe2_original_origin",0,false,true)
CreateClientConVar("advdupe2_paste_constraints",1,false,true)
CreateClientConVar("advdupe2_sort_constraints",1,true,true)
CreateClientConVar("advdupe2_paste_parents",1,false,true)
CreateClientConVar("advdupe2_paste_unfreeze",0,false,true)
CreateClientConVar("advdupe2_preserve_freeze",0,false,true)
CreateClientConVar("advdupe2_copy_outside",0,false,true)
CreateClientConVar("advdupe2_copy_only_mine",1,false,true)
CreateClientConVar("advdupe2_limit_ghost",100,false,true,nil,0,100)
CreateClientConVar("advdupe2_ghost_rate",5,true,true,nil,1,50)
CreateClientConVar("advdupe2_area_copy_size",300,false,true)
CreateClientConVar("advdupe2_auto_save_contraption",0,false,true)
CreateClientConVar("advdupe2_auto_save_overwrite",1,false,true)
CreateClientConVar("advdupe2_auto_save_time",2,false,true)


CreateClientConVar("advdupe2_contr_spawner_key",-1,false,true)
CreateClientConVar("advdupe2_contr_spawner_undo_key",-1,false,true)
CreateClientConVar("advdupe2_contr_spawner_delay",0,false,true)
CreateClientConVar("advdupe2_contr_spawner_undo_delay",10,false,true)
CreateClientConVar("advdupe2_contr_spawner_disgrav",0,false,true)
CreateClientConVar("advdupe2_contr_spawner_disdrag",0,false,true)
CreateClientConVar("advdupe2_contr_spawner_addvel",1,false,true)
CreateClientConVar("advdupe2_contr_spawner_hideprops",0,false,true)


CreateClientConVar("advdupe2_paste_disparents",0,false,true)
CreateClientConVar("advdupe2_paste_protectoveride",1,false,true)
CreateClientConVar("advdupe2_debug_openfile",1,false,true)

local function BuildCPanel(CPanel)
CPanel:ClearControls()

local FileBrowser=vgui.Create("advdupe2_browser")
CPanel:AddItem(FileBrowser)
FileBrowser:SetSize(CPanel:GetWide(),405)
AdvDupe2.FileBrowser=FileBrowser

 local Check=vgui.Create("DCheckBoxLabel")

Check:SetText("Paste at original position")
Check:SetDark(true)
Check:SetConVar("advdupe2_original_origin")
Check:SetValue(0)
Check:SetToolTip("Paste at the position originally copied")
CPanel:AddItem(Check)

Check=vgui.Create("DCheckBoxLabel")
Check:SetText("Paste with constraints")
Check:SetDark(true)
Check:SetConVar("advdupe2_paste_constraints")
Check:SetValue(1)
Check:SetToolTip("Paste with or without constraints")
CPanel:AddItem(Check)

Check=vgui.Create("DCheckBoxLabel")
Check:SetText("Paste with parenting")
Check:SetDark(true)
Check:SetConVar("advdupe2_paste_parents")
Check:SetValue(1)
Check:SetToolTip("Paste with or without parenting")
CPanel:AddItem(Check)

local Check_1=vgui.Create("DCheckBoxLabel")
local Check_2=vgui.Create("DCheckBoxLabel")

Check_1:SetText("Unfreeze all after paste")
Check_1:SetDark(true)
Check_1:SetConVar("advdupe2_paste_unfreeze")
Check_1:SetValue(0)
Check_1.OnChange=function()
if Check_1:GetChecked()&&Check_2:GetChecked()then
 Check_2:SetValue(0)
end
 end
 Check_1:SetToolTip("Unfreeze all props after pasting")
CPanel:AddItem(Check_1)

Check_2:SetText("Preserve frozen state after paste")
Check_2:SetDark(true)
Check_2:SetConVar("advdupe2_preserve_freeze")
Check_2:SetValue(0)
Check_2.OnChange=function()
if Check_2:GetChecked()&&Check_1:GetChecked()then
 Check_1:SetValue(0)
end
 end
 Check_2:SetToolTip("Makes props have the same frozen state as when they were copied")
CPanel:AddItem(Check_2)

Check=vgui.Create("DCheckBoxLabel")
Check:SetText("Area copy constrained props outside of box")
Check:SetDark(true)
Check:SetConVar("advdupe2_copy_outside")
Check:SetValue(0)
Check:SetToolTip("Copy entities outside of the area copy that are constrained to entities insde")
CPanel:AddItem(Check)

Check=vgui.Create("DCheckBoxLabel")
Check:SetText("World/Area copy only your own props")
Check:SetDark(true)
Check:SetConVar("advdupe2_copy_only_mine")
Check:SetValue(1)
Check:SetToolTip("Copy entities outside of the area copy that are constrained to entities insde")
CPanel:AddItem(Check)

Check=vgui.Create("DCheckBoxLabel")
Check:SetText("Sort constraints by their connections")
Check:SetDark(true)
Check:SetConVar("advdupe2_sort_constraints")
Check:SetValue(GetConVarNumber("advdupe2_sort_constraints"))
Check:SetToolTip("Orders constraints so that they build a rigid constraint system.")
CPanel:AddItem(Check)


local NumSlider=vgui.Create("DNumSlider")
NumSlider:SetText("Ghost Percentage:")
NumSlider.Label:SetDark(true)
NumSlider:SetMin(0)
NumSlider:SetMax(100)
NumSlider:SetDecimals(0)
NumSlider:SetConVar("advdupe2_limit_ghost")
NumSlider:SetToolTip("Change the percent of ghosts to spawn")

local func=NumSlider.Slider.OnMouseReleased
 NumSlider.Slider.OnMouseReleased=function(self,mcode)func(self,mcode)AdvDupe2.StartGhosting()end
 local func2=NumSlider.Slider.Knob.OnMouseReleased
 NumSlider.Slider.Knob.OnMouseReleased=function(self,mcode)func2(self,mcode)AdvDupe2.StartGhosting()end
 local func3=NumSlider.Wang.Panel.OnLoseFocus
 NumSlider.Wang.Panel.OnLoseFocus=function(txtBox)func3(txtBox)AdvDupe2.StartGhosting()end
 CPanel:AddItem(NumSlider)


NumSlider=vgui.Create("DNumSlider")
NumSlider:SetText("Ghost speed:")
NumSlider.Label:SetDark(true)
NumSlider:SetMin(1)
NumSlider:SetMax(50)
NumSlider:SetDecimals(0)
NumSlider:SetConVar("advdupe2_ghost_rate")
NumSlider:SetToolTip("Change how quickly the ghosts are generated")
CPanel:AddItem(NumSlider)


NumSlider=vgui.Create("DNumSlider")
NumSlider:SetText("Area Copy Size:")
NumSlider.Label:SetDark(true)
NumSlider:SetMin(0)
NumSlider:SetMax(30720)
NumSlider:SetDecimals(0)
NumSlider:SetConVar("advdupe2_area_copy_size")
NumSlider:SetToolTip("Change the size of the area copy")
CPanel:AddItem(NumSlider)

local Category1=vgui.Create("DCollapsibleCategory")
CPanel:AddItem(Category1)
Category1:SetLabel("Offsets")
Category1:SetExpanded(0)

local parent=FileBrowser:GetParent():GetParent():GetParent():GetParent()

local CategoryContent1=vgui.Create("DPanelList")
CategoryContent1:SetAutoSize(true)
CategoryContent1:SetDrawBackground(false)
CategoryContent1:SetSpacing(1)
CategoryContent1:SetPadding(2)
CategoryContent1.OnMouseWheeled=function(self,dlta)parent:OnMouseWheeled(dlta)end

 Category1:SetContents(CategoryContent1)

NumSlider=vgui.Create("DNumSlider")
NumSlider:SetText("Height Offset")
NumSlider.Label:SetDark(true)
NumSlider:SetMin(-2500)
NumSlider:SetMax(2500)
NumSlider:SetDefaultValue(0)
NumSlider:SetDecimals(3)
NumSlider:SetConVar("advdupe2_offset_z")
NumSlider:SetToolTip("Changes the dupe Z offset")
CategoryContent1:AddItem(NumSlider)

Check=vgui.Create("DCheckBoxLabel")
Check:SetText("Use World Angles")
Check:SetDark(true)
Check:SetConVar("advdupe2_offset_world")
Check:SetValue(0)
Check:SetToolTip("Use world angles for the offset instead of the main entity")
CategoryContent1:AddItem(Check)

NumSlider=vgui.Create("DNumSlider")
NumSlider:SetText("Pitch Offset")
NumSlider.Label:SetDark(true)
NumSlider:SetMin(-180)
NumSlider:SetMax(180)
NumSlider:SetDefaultValue(0)
NumSlider:SetDecimals(3)
NumSlider:SetToolTip("Changes the dupe pitch offset")
NumSlider:SetConVar("advdupe2_offset_pitch")
CategoryContent1:AddItem(NumSlider)

NumSlider=vgui.Create("DNumSlider")
NumSlider:SetText("Yaw Offset")
NumSlider.Label:SetDark(true)
NumSlider:SetMin(-180)
NumSlider:SetMax(180)
NumSlider:SetDefaultValue(0)
NumSlider:SetDecimals(3)
NumSlider:SetToolTip("Changes the dupe yaw offset")
NumSlider:SetConVar("advdupe2_offset_yaw")
CategoryContent1:AddItem(NumSlider)

NumSlider=vgui.Create("DNumSlider")
NumSlider:SetText("Roll Offset")
NumSlider.Label:SetDark(true)
NumSlider:SetMin(-180)
NumSlider:SetMax(180)
NumSlider:SetDefaultValue(0)
NumSlider:SetDecimals(3)
NumSlider:SetToolTip("Changes the dupe roll offset")
NumSlider:SetConVar("advdupe2_offset_roll")
CategoryContent1:AddItem(NumSlider)

local Btn=vgui.Create("DButton")
Btn:SetText("Reset")
Btn.DoClick=function()
RunConsoleCommand("advdupe2_offset_z",0)
RunConsoleCommand("advdupe2_offset_pitch",0)
RunConsoleCommand("advdupe2_offset_yaw",0)
RunConsoleCommand("advdupe2_offset_roll",0)
end
 CategoryContent1:AddItem(Btn)



local Category2=vgui.Create("DCollapsibleCategory")
CPanel:AddItem(Category2)
Category2:SetLabel("Dupe Information")
Category2:SetExpanded(0)

local CategoryContent2=vgui.Create("DPanelList")
CategoryContent2:SetAutoSize(true)
CategoryContent2:SetDrawBackground(false)
CategoryContent2:SetSpacing(3)
CategoryContent2:SetPadding(2)
Category2:SetContents(CategoryContent2)
CategoryContent2.OnMouseWheeled=function(self,dlta)parent:OnMouseWheeled(dlta)end

 AdvDupe2.Info={}

local lbl=vgui.Create("DLabel")
lbl:SetText(AdvDupe2.InfoText.File||"File: ")
lbl:SetDark(true)
CategoryContent2:AddItem(lbl)
AdvDupe2.Info.File=lbl

 lbl=vgui.Create("DLabel")
lbl:SetText(AdvDupe2.InfoText.Creator||"Creator:")
lbl:SetDark(true)
CategoryContent2:AddItem(lbl)
AdvDupe2.Info.Creator=lbl

 lbl=vgui.Create("DLabel")
lbl:SetText(AdvDupe2.InfoText.Date||"Date:")
lbl:SetDark(true)
CategoryContent2:AddItem(lbl)
AdvDupe2.Info.Date=lbl

 lbl=vgui.Create("DLabel")
lbl:SetText(AdvDupe2.InfoText.Time||"Time:")
lbl:SetDark(true)
CategoryContent2:AddItem(lbl)
AdvDupe2.Info.Time=lbl

 lbl=vgui.Create("DLabel")
lbl:SetText(AdvDupe2.InfoText.Size||"Size:")
lbl:SetDark(true)
CategoryContent2:AddItem(lbl)
AdvDupe2.Info.Size=lbl

 lbl=vgui.Create("DLabel")
lbl:SetText(AdvDupe2.InfoText.Desc||"Desc:")
lbl:SetDark(true)
CategoryContent2:AddItem(lbl)
AdvDupe2.Info.Desc=lbl

 lbl=vgui.Create("DLabel")
lbl:SetText(AdvDupe2.InfoText.Entities||"Entities:")
lbl:SetDark(true)
CategoryContent2:AddItem(lbl)
AdvDupe2.Info.Entities=lbl

 lbl=vgui.Create("DLabel")
lbl:SetText(AdvDupe2.InfoText.Constraints||"Constraints:")
lbl:SetDark(true)
CategoryContent2:AddItem(lbl)
AdvDupe2.Info.Constraints=lbl


 local Category3=vgui.Create("DCollapsibleCategory")
CPanel:AddItem(Category3)
Category3:SetLabel("Contraption Spawner")
Category3:SetExpanded(0)

local CategoryContent3=vgui.Create("DPanelList")
CategoryContent3:SetAutoSize(true)
CategoryContent3:SetDrawBackground(false)
CategoryContent3:SetSpacing(3)
CategoryContent3:SetPadding(2)
Category3:SetContents(CategoryContent3)
CategoryContent3.OnMouseWheeled=function(self,dlta)parent:OnMouseWheeled(dlta)end

 local ctrl=vgui.Create("CtrlNumPad")
ctrl:SetConVar1("advdupe2_contr_spawner_key")
ctrl:SetConVar2("advdupe2_contr_spawner_undo_key")
ctrl:SetLabel1("Spawn Key")
ctrl:SetLabel2("Undo Key")
CategoryContent3:AddItem(ctrl)

NumSlider=vgui.Create("DNumSlider")
NumSlider:SetText("Spawn Delay")
NumSlider.Label:SetDark(true)
if game.SinglePlayer()then
 NumSlider:SetMin(0)
else
 local min=tonumber(GetConVarString("AdvDupe2_MinContraptionSpawnDelay"))||0.2
 if tonumber(LocalPlayer():GetInfo("advdupe2_contr_spawner_delay"))<min then
 RunConsoleCommand("advdupe2_contr_spawner_delay",tostring(min))
end
 NumSlider:SetMin(min)
end
 NumSlider:SetMax(60)
NumSlider:SetDecimals(1)
NumSlider:SetConVar("advdupe2_contr_spawner_delay")
CategoryContent3:AddItem(NumSlider)

NumSlider=vgui.Create("DNumSlider")
NumSlider:SetText("Undo Delay")
NumSlider.Label:SetDark(true)
if game.SinglePlayer()then
 NumSlider:SetMin(0)
NumSlider:SetMax(60)
else
 local min=tonumber(GetConVarString("AdvDupe2_MinContraptionUndoDelay"))||10
 local max=tonumber(GetConVarString("AdvDupe2_MaxContraptionUndoDelay"))||60
 if tonumber(LocalPlayer():GetInfo("advdupe2_contr_spawner_undo_delay"))<min then
 RunConsoleCommand("advdupe2_contr_spawner_undo_delay",tostring(min))
elseif tonumber(LocalPlayer():GetInfo("advdupe2_contr_spawner_undo_delay"))>max then
 RunConsoleCommand("advdupe2_contr_spawner_undo_delay",tostring(max))
end
 NumSlider:SetMin(min)
NumSlider:SetMax(max)
end
 NumSlider:SetDecimals(1)
NumSlider:SetConVar("advdupe2_contr_spawner_undo_delay")
CategoryContent3:AddItem(NumSlider)

Check=vgui.Create("DCheckBoxLabel")
Check:SetText("Disable gravity for all spawned props")
Check:SetDark(true)
Check:SetConVar("advdupe2_contr_spawner_disgrav")
Check:SetValue(0)
CategoryContent3:AddItem(Check)

Check=vgui.Create("DCheckBoxLabel")
Check:SetText("Disable drag for all spawned props")
Check:SetDark(true)
Check:SetConVar("advdupe2_contr_spawner_disdrag")
Check:SetValue(0)
CategoryContent3:AddItem(Check)

Check=vgui.Create("DCheckBoxLabel")
Check:SetText("Add spawner's velocity to contraption")
Check:SetDark(true)
Check:SetConVar("advdupe2_contr_spawner_addvel")
Check:SetValue(1)
CategoryContent3:AddItem(Check)

Check=vgui.Create("DCheckBoxLabel")
Check:SetText("Disable drawing spawner props")
Check:SetDark(true)
Check:SetConVar("advdupe2_contr_spawner_hideprops")
Check:SetValue(0)
CategoryContent3:AddItem(Check)


local Category4=vgui.Create("DCollapsibleCategory")
CPanel:AddItem(Category4)
Category4:SetLabel("Area Auto Save")
Category4:SetExpanded(0)

local CategoryContent4=vgui.Create("DPanelList")
CategoryContent4:SetAutoSize(true)
CategoryContent4:SetDrawBackground(false)
CategoryContent4:SetSpacing(3)
CategoryContent4:SetPadding(2)
Category4:SetContents(CategoryContent4)
CategoryContent4.OnMouseWheeled=function(self,dlta)parent:OnMouseWheeled(dlta)end

 Check=vgui.Create("DCheckBoxLabel")
Check:SetText("Only copy contraption")
Check:SetDark(true)
Check:SetConVar("advdupe2_auto_save_contraption")
Check:SetValue(0)
Check:SetToolTip("Only copy a contraption instead of an area")
CategoryContent4:AddItem(Check)

Check=vgui.Create("DCheckBoxLabel")
Check:SetText("Overwrite File")
Check:SetDark(true)
Check:SetConVar("advdupe2_auto_save_overwrite")
Check:SetValue(1)
Check:SetToolTip("Overwrite the file instead of creating a new one everytime")
CategoryContent4:AddItem(Check)

NumSlider=vgui.Create("DNumSlider")
NumSlider:SetText("Minutes to Save:")
NumSlider.Label:SetDark(true)
NumSlider:SetMin(2)
NumSlider:SetMax(30)
NumSlider:SetDecimals(0)
NumSlider:SetConVar("advdupe2_auto_save_time")
NumSlider:SetToolTip("Interval time to save in minutes")
CategoryContent4:AddItem(NumSlider)

local pnl=vgui.Create("Panel")
pnl:SetWide(CPanel:GetWide()-40)
pnl:SetTall(75)
pnl:SetPos(0,50)
CategoryContent4:AddItem(pnl)

local label=vgui.Create("DLabel",pnl)
label:SetText("Directory: ")
label:SizeToContents()
label:SetDark(true)
label:SetPos(5,7)

AdvDupe2.AutoSavePath=""
local txtbox=vgui.Create("DTextEntry",pnl)
txtbox:SetWide(pnl:GetWide()-100)
txtbox:SetPos(60,5)
txtbox:SetUpdateOnType(true)
txtbox.OnTextChanged=function(self)
self:SetValue(AdvDupe2.AutoSavePath)
end

 local btn=vgui.Create("DImageButton",pnl)
local x,y=txtbox:GetPos()
btn:SetPos(x+txtbox:GetWide()+5,7)
btn:SetMaterial("icon16/folder_explore.png")
btn:SizeToContents()
btn:SetToolTip("Browse")
btn.DoClick=function()
local ScrollBar=parent.VBar
 ScrollBar:AnimateTo(0,1,0,0.2)

FileBrowser.Submit:SetMaterial("icon16/disk.png")
FileBrowser.Submit:SetTooltip("Directory for Area Auto Save")
if FileBrowser.FileName:GetValue()=="Folder_Name..."then
 FileBrowser.FileName:SetValue("File_Name...")
end
 FileBrowser.Desc:SetVisible(true)
FileBrowser.Info:SetVisible(false)
FileBrowser.FileName:SetVisible(true)
FileBrowser.FileName:SelectAllOnFocus(true)
FileBrowser.FileName:OnMousePressed()
FileBrowser.FileName:RequestFocus()
FileBrowser.Expanding=true
 FileBrowser:Slide(true)
FileBrowser.Submit.DoClick=function()
local name=FileBrowser.FileName:GetValue()
if name==""||name=="File_Name..."then
 AdvDupe2.Notify("Name field is blank.",NOTIFY_ERROR)
FileBrowser.FileName:SelectAllOnFocus(true)
FileBrowser.FileName:OnGetFocus()
FileBrowser.FileName:RequestFocus()
return
 end
 local desc=FileBrowser.Desc:GetValue()
if desc=="Description..."then desc=""end

 if!IsValid(FileBrowser.Browser.pnlCanvas.m_pSelectedItem)||FileBrowser.Browser.pnlCanvas.m_pSelectedItem.Derma.ClassName~="advdupe2_browser_folder"then
 AdvDupe2.Notify("Folder to save Area Auto Save not selected.",NOTIFY_ERROR)
return
 end

 FileBrowser.AutoSaveNode=FileBrowser.Browser.pnlCanvas.m_pSelectedItem
 txtbox:SetValue(FileBrowser:GetFullPath(FileBrowser.Browser.pnlCanvas.m_pSelectedItem)..name)
AdvDupe2.AutoSavePath=txtbox:GetValue()
txtbox:SetToolTip(txtbox:GetValue())
AdvDupe2.AutoSaveDesc=desc

 FileBrowser:Slide(false)
ScrollBar:AnimateTo(ScrollBar.CanvasSize,1,0,0.2)

RunConsoleCommand("AdvDupe2_SetStage")
hook.Add("HUDPaint","AdvDupe2_DrawSelectionBox",AdvDupe2.DrawSelectionBox)
end
 FileBrowser.FileName.OnEnter=function()
FileBrowser.FileName:KillFocus()
FileBrowser.Desc:SelectAllOnFocus(true)
FileBrowser.Desc.OnMousePressed()
FileBrowser.Desc:RequestFocus()
end
 FileBrowser.Desc.OnEnter=FileBrowser.Submit.DoClick
 end

 btn=vgui.Create("DButton",pnl)
btn:SetSize(50,35)
btn:SetPos(pnl:GetWide()/4-10,30)
btn:SetText("Show")
btn.DoClick=function()
if AdvDupe2.AutoSavePos then
 RunConsoleCommand("advdupe2_area_copy_size",AdvDupe2.AutoSaveSize)
LocalPlayer():SetEyeAngles((AdvDupe2.AutoSavePos - LocalPlayer():GetShootPos()):Angle())
RunConsoleCommand("AdvDupe2_SetStage")
hook.Add("HUDPaint","AdvDupe2_DrawSelectionBox",AdvDupe2.DrawSelectionBox)
end
 end

 btn=vgui.Create("DButton",pnl)
btn:SetSize(50,35)
btn:SetPos((pnl:GetWide()/4)*3-40,30)
btn:SetText("Turn Off")
btn:SetDisabled(true)
btn.DoClick=function(self)
RunConsoleCommand("AdvDupe2_RemoveAutoSave")
self:SetDisabled(true)
AdvDupe2.AutoSavePos=nil
 end
 AdvDupe2.OffButton=btn



 local Category5=vgui.Create("DCollapsibleCategory")
CPanel:AddItem(Category5)
Category5:SetLabel("Experimental Section")
Category5:SetExpanded(0)

local CategoryContent5=vgui.Create("DPanelList")
CategoryContent5:SetAutoSize(true)
CategoryContent5:SetDrawBackground(false)
CategoryContent5:SetSpacing(3)
CategoryContent5:SetPadding(2)
Category5:SetContents(CategoryContent5)
CategoryContent5.OnMouseWheeled=function(self,dlta)parent:OnMouseWheeled(dlta)end

 Check=vgui.Create("DCheckBoxLabel")
Check:SetText("Disable parented props physics interaction")
Check:SetDark(true)
Check:SetConVar("advdupe2_paste_disparents")
Check:SetValue(0)
CategoryContent5:AddItem(Check)

Check=vgui.Create("DCheckBoxLabel")
Check:SetText("Disable Dupe Spawn Protection")
Check:SetDark(true)
Check:SetConVar("advdupe2_paste_protectoveride")
Check:SetValue(1)
Check:SetToolTip("Check this if you things don't look right after pasting.")
CategoryContent5:AddItem(Check)

Check=vgui.Create("DCheckBoxLabel")
Check:SetText("Open file after Saving")
Check:SetDark(true)
Check:SetConVar("advdupe2_debug_openfile")
Check:SetValue(1)
Check:SetToolTip("Check this if you want your files to be opened after saving them.")
CategoryContent5:AddItem(Check)


if LocalPlayer():IsAdmin()then
 local Category6=vgui.Create("DCollapsibleCategory")
CPanel:AddItem(Category6)
Category6:SetLabel("Save Map")
Category6:SetExpanded(0)

local CategoryContent6=vgui.Create("DPanelList")
CategoryContent6:SetAutoSize(true)
CategoryContent6:SetDrawBackground(false)
CategoryContent6:SetSpacing(3)
CategoryContent6:SetPadding(2)
Category6:SetContents(CategoryContent6)
CategoryContent6.OnMouseWheeled=function(self,dlta)parent:OnMouseWheeled(dlta)end

 pnl=vgui.Create("Panel")
pnl:SetWide(CPanel:GetWide()-40)
pnl:SetTall(75)
pnl:SetPos(0,50)
CategoryContent6:AddItem(pnl)

label=vgui.Create("DLabel",pnl)
label:SetText("File Name: ")
label:SizeToContents()
label:SetDark(true)
label:SetPos(5,7)

AdvDupe2.AutoSavePath=""

local txtbox2=vgui.Create("DTextEntry",pnl)
txtbox2:SetWide(pnl:GetWide()-100)
txtbox2:SetPos(60,5)

local btn2=vgui.Create("DImageButton",pnl)
x,y=txtbox2:GetPos()
btn2:SetPos(x+txtbox2:GetWide()+5,7)
btn2:SetMaterial("icon16/disk.png")
btn2:SizeToContents()
btn2:SetToolTip("Save Map")
btn2.DoClick=function()
RunConsoleCommand("AdvDupe2_SaveMap",txtbox2:GetValue())
end
 txtbox2.OnEnter=function()
btn2:DoClick()
end
 end
 end

 function TOOL.BuildCPanel(panel)
panel:ClearControls()
panel:AddControl("Header",{
Text="Advanced Duplicator 2",
Description="Duplicate stuff."
})
local function tryToBuild()
local CPanel=controlpanel.Get("advdupe2")
if CPanel&&CPanel:GetWide()>16 then
 BuildCPanel(CPanel)
else
 timer.Simple(0.1,tryToBuild)
end
 end
 tryToBuild()
end

 local StColor={r=130,g=25,b=40,a=255}
local NoColor={r=25,g=100,b=40,a=255}
local CurColor={r=25,g=100,b=40,a=255}
local CWhite=Color(255,255,255,255)
surface.CreateFont("AD2Font",{font="Arial",size=40,weight=1000})
surface.CreateFont("AD2TitleFont",{font="Arial",size=24,weight=1000})

function TOOL:DrawToolScreen()
if!AdvDupe2 then return true end

 local text="Ready"
local state,co=false
 local ply=LocalPlayer()

if AdvDupe2.Preview then
 text="Preview"
end
 if AdvDupe2.ProgressBar.Text then
 state=true
 text=AdvDupe2.ProgressBar.Text
 end

 cam.Start2D()

surface.SetDrawColor(32,32,32,255)
surface.DrawRect(0,0,256,256)

if state then
 co=StColor
 else
 co=NoColor
 end

 local rate=FrameTime()*160
 CurColor.r=math.Approach(CurColor.r,co.r,rate)
CurColor.g=math.Approach(CurColor.g,co.g,rate)

surface.SetDrawColor(CurColor)
surface.DrawRect(13,13,230,230)

surface.SetTextColor(255,255,255,255)

draw.SimpleText("Advanced Duplicator 2","AD2TitleFont",128,50,CWhite,TEXT_ALIGN_CENTER,TEXT_ALIGN_TOP)
draw.SimpleText(text,"AD2Font",128,128,CWhite,TEXT_ALIGN_CENTER,TEXT_ALIGN_CENTER)
if state then
 draw.RoundedBox(6,32,178,192,28,Color(255,255,255,150))
draw.RoundedBox(6,34,180,188*(AdvDupe2.ProgressBar.Percent/ 100),24,Color(0,255,0,255))
elseif ply:KeyDown(IN_USE)then
 local font,align="AD2TitleFont",TEXT_ALIGN_BOTTOM
 draw.SimpleText("H: "..ply:GetInfo("advdupe2_offset_z"),font,20,210,CWhite,TEXT_ALIGN_LEFT,align)
draw.SimpleText("P: "..ply:GetInfo("advdupe2_offset_pitch"),font,236,210,CWhite,TEXT_ALIGN_RIGHT,align)
draw.SimpleText("Y: "..ply:GetInfo("advdupe2_offset_yaw"),font,20,240,CWhite,TEXT_ALIGN_LEFT,align)
draw.SimpleText("R: "..ply:GetInfo("advdupe2_offset_roll"),font,236,240,CWhite,TEXT_ALIGN_RIGHT,align)
end

 cam.End2D()
end


 local function FindInBox(min,max)
local EntTable={}

for _,ent in ipairs(ents.FindInBox(min,max))do
 EntTable[ent:EntIndex()]=ent
 end

 return EntTable
 end

 local function GetCubeToScreen(pos,tracedata)
tracedata.start:Set(pos)
tracedata.endpos:Set(tracedata.offset)
tracedata.endpos:Mul(-2)
tracedata.endpos:Add(pos)
util.TraceLine(tracedata)
local top=tracedata.start
 local bot=tracedata.output.HitPos
 return top:ToScreen(),bot:ToScreen()
end


 local TraceBoxEdge={
output={},
start=Vector(),
endpos=Vector(),
corner=Vector(),
offset=Vector(),
mask=MASK_NPCWORLDSTATIC,
baseco=Color(0,255,0,255)
}

function AdvDupe2.DrawSelectionBox()
local User=LocalPlayer()
local TraceRes=User:GetEyeTrace()
local s=math.Clamp(User:GetInfoNum("advdupe2_area_copy_size",50),0,30720)
TraceBoxEdge.corner:SetUnpacked(s,s,s)
TraceBoxEdge.offset:SetUnpacked(0,0,s)


local OO=Vector(TraceRes.HitPos)
local T1=Vector(-s,-s,s) T1:Add(OO)
local T2=Vector(-s,s,s) T2:Add(OO)
local T3=Vector(s,s,s) T3:Add(OO)
local T4=Vector(s,-s,s) T4:Add(OO)

if!AdvDupe2.LastUpdate||CurTime()>=AdvDupe2.LastUpdate then

 if AdvDupe2.ColorEntities then
 for k,v in pairs(AdvDupe2.EntityColors)do
 local ent=AdvDupe2.ColorEntities[k]
if IsValid(ent)then
 AdvDupe2.ColorEntities[k]:SetColor(v)
end
 end
 end

 local B3=Vector(TraceBoxEdge.corner)
B3:Mul(-2) B3:Add(T3)
local Entities=FindInBox(B3,T3,User)
AdvDupe2.ColorEntities=Entities
 AdvDupe2.EntityColors={}
for k,v in pairs(Entities)do
 AdvDupe2.EntityColors[k]=v:GetColor()
v:SetColor(TraceBoxEdge.baseco)
end
 AdvDupe2.LastUpdate=CurTime()+0.25
 end


 local T1,B1=GetCubeToScreen(T1,TraceBoxEdge)
local T2,B2=GetCubeToScreen(T2,TraceBoxEdge)
local T3,B3=GetCubeToScreen(T3,TraceBoxEdge)
local T4,B4=GetCubeToScreen(T4,TraceBoxEdge)

surface.SetDrawColor(0,255,0,255)


surface.DrawLine(B1.x,B1.y,T1.x,T1.y)
surface.DrawLine(B2.x,B2.y,T2.x,T2.y)
surface.DrawLine(B3.x,B3.y,T3.x,T3.y)
surface.DrawLine(B4.x,B4.y,T4.x,T4.y)


surface.DrawLine(B1.x,B1.y,B2.x,B2.y)
surface.DrawLine(B2.x,B2.y,B3.x,B3.y)
surface.DrawLine(B3.x,B3.y,B4.x,B4.y)
surface.DrawLine(B4.x,B4.y,B1.x,B1.y)


surface.DrawLine(T1.x,T1.y,T2.x,T2.y)
surface.DrawLine(T2.x,T2.y,T3.x,T3.y)
surface.DrawLine(T3.x,T3.y,T4.x,T4.y)
surface.DrawLine(T4.x,T4.y,T1.x,T1.y)

end

 net.Receive("AdvDupe2_DrawSelectBox",function()
hook.Add("HUDPaint","AdvDupe2_DrawSelectionBox",AdvDupe2.DrawSelectionBox)
end)

function AdvDupe2.RemoveSelectBox()
hook.Remove("HUDPaint","AdvDupe2_DrawSelectionBox")
if AdvDupe2.ColorEntities then
 for k,v in pairs(AdvDupe2.EntityColors)do
 if!IsValid(AdvDupe2.ColorEntities[k])then
 AdvDupe2.ColorEntities[k]=nil
 else
 AdvDupe2.ColorEntities[k]:SetColor(v)
end
 end
 AdvDupe2.ColorEntities={}
AdvDupe2.EntityColors={}
end
 end
 net.Receive("AdvDupe2_RemoveSelectBox",function()
AdvDupe2.RemoveSelectBox()
end)

function AdvDupe2.InitProgressBar(label)
AdvDupe2.ProgressBar={}
AdvDupe2.ProgressBar.Text=label
 AdvDupe2.ProgressBar.Percent=0
 AdvDupe2.BusyBar=true
 end
 net.Receive("AdvDupe2_InitProgressBar",function()
AdvDupe2.InitProgressBar(net.ReadString())
end)

net.Receive("AdvDupe2_UpdateProgressBar",function()
AdvDupe2.ProgressBar.Percent=net.ReadFloat()
end)

function AdvDupe2.RemoveProgressBar()
AdvDupe2.ProgressBar={}
AdvDupe2.BusyBar=false
 if AdvDupe2.Ghosting then
 AdvDupe2.InitProgressBar("Ghosting: ")
AdvDupe2.BusyBar=false
 AdvDupe2.ProgressBar.Percent=AdvDupe2.CurrentGhost/AdvDupe2.TotalGhosts*100
 end
 end
 net.Receive("AdvDupe2_RemoveProgressBar",function()
AdvDupe2.RemoveProgressBar()
end)

net.Receive("AdvDupe2_ResetOffsets",function()
RunConsoleCommand("advdupe2_original_origin","0")
RunConsoleCommand("advdupe2_paste_constraints","1")
RunConsoleCommand("advdupe2_offset_z","0")
RunConsoleCommand("advdupe2_offset_pitch","0")
RunConsoleCommand("advdupe2_offset_yaw","0")
RunConsoleCommand("advdupe2_offset_roll","0")
RunConsoleCommand("advdupe2_paste_parents","1")
RunConsoleCommand("advdupe2_paste_disparents","0")
end)

net.Receive("AdvDupe2_ReportModel",function()
print("Advanced Duplicator 2: Invalid Model: "..net.ReadString())
end)

net.Receive("AdvDupe2_ReportClass",function()
print("Advanced Duplicator 2: Invalid Class: "..net.ReadString())
end)

net.Receive("AdvDupe2_ResetDupeInfo",function()
if!AdvDupe2.Info then return end
 AdvDupe2.Info.File:SetText("File:")
AdvDupe2.Info.Creator:SetText("Creator:")
AdvDupe2.Info.Date:SetText("Date:")
AdvDupe2.Info.Time:SetText("Time:")
AdvDupe2.Info.Size:SetText("Size:")
AdvDupe2.Info.Desc:SetText("Desc:")
AdvDupe2.Info.Entities:SetText("Entities:")
AdvDupe2.Info.Constraints:SetText("Constraints:")
end)

net.Receive("AdvDupe2_CanAutoSave",function()
if AdvDupe2.AutoSavePath~=""then
 AdvDupe2.AutoSavePos=net.ReadVector()
AdvDupe2.AutoSaveSize=net.ReadFloat()
local ent=net.ReadUInt(16)
AdvDupe2.OffButton:SetDisabled(false)
net.Start("AdvDupe2_CanAutoSave")
net.WriteString(AdvDupe2.AutoSaveDesc)
net.WriteInt(ent,16)
if game.SinglePlayer()then
 net.WriteString(string.sub(AdvDupe2.AutoSavePath,10,#AdvDupe2.AutoSavePath))
end
 net.SendToServer()
else
 AdvDupe2.Notify("Select a directory for the Area Auto Save.",NOTIFY_ERROR)
end
 end)

net.Receive("AdvDupe2_SetDupeInfo",function(len,ply,len2)
if AdvDupe2.Info then
 AdvDupe2.Info.File:SetText("File: "..net.ReadString())
AdvDupe2.Info.Creator:SetText("Creator: "..net.ReadString())
AdvDupe2.Info.Date:SetText("Date: "..net.ReadString())
AdvDupe2.Info.Time:SetText("Time: "..net.ReadString())
AdvDupe2.Info.Size:SetText("Size: "..net.ReadString())
AdvDupe2.Info.Desc:SetText("Desc: "..net.ReadString())
AdvDupe2.Info.Entities:SetText("Entities: "..net.ReadString())
AdvDupe2.Info.Constraints:SetText("Constraints: "..net.ReadString())
else
 AdvDupe2.InfoText.File="File: "..net.ReadString()
AdvDupe2.InfoText.Creator="Creator: "..net.ReadString()
AdvDupe2.InfoText.Date="Date: "..net.ReadString()
AdvDupe2.InfoText.Time="Time: "..net.ReadString()
AdvDupe2.InfoText.Size="Size: "..net.ReadString()
AdvDupe2.InfoText.Desc="Desc: "..net.ReadString()
AdvDupe2.InfoText.Entities="Entities: "..net.ReadString()
AdvDupe2.InfoText.Constraints="Constraints: "..net.ReadString()
end
 end)
end
