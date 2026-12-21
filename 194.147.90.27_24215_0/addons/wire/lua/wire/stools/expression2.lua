-- oink.industries
-- lua source: addons/wire/lua/wire/stools/expression2.lua
WireToolSetup.setCategory("Chips, Gates")
WireToolSetup.open("expression2","Expression 2","gmod_wire_expression2",nil,"Expression2s")

do
 language.Add("Tool.wire_expression2.name","Expression 2 Tool (Wire)")
language.Add("Tool.wire_expression2.desc","Spawns an Expression 2 chip for use with the wire system.")
language.Add("sboxlimit_wire_expressions","You've hit the Expression limit!")

TOOL.Information={
{name="left",text="Create ".. TOOL.Name},
{name="right",text="Open ".. TOOL.Name .. " in Editor"},
}


WireToolSetup.setToolMenuIcon("vgui/e2logo")
end

TOOL.ClientConVar={
model="models/beer/wiremod/gate_e2.mdl",
modelsize="",
scriptmodel="",
select="",
autoindent=1
}

TOOL.MaxLimitName="wire_expressions"
WireToolSetup.BaseLang()



local BetterChatPrint=function()end







do

 net.Receive("WireExpression2_BetterChatPrint",function()
chat.AddText(net.ReadString())
end)
end


























































































































































































































































































































































































































































































































 do




 net.Receive("wire_expression_sync_ops",function(len)
local num=net.ReadInt(16)
for i=1,num do
 local E2=net.ReadEntity()
if E2.GetOverlayData&&E2.SetOverlayData then
 local prfbench=net.ReadDouble()
local prfcount=net.ReadDouble()
local timebench=net.ReadDouble()

local data=E2:GetOverlayData()||{}

E2:SetOverlayData({
txt=data.txt||"(generic)",
error=data.error||false,
prfbench=prfbench,
prfcount=prfcount,
timebench=timebench
})
end
 end
 end)


local uploadQueue={}
local uploading=false
 local function uploadNext(targetEntID,datastr)
if targetEntID then
 if uploading then table.insert(uploadQueue,{targetEntID,datastr})return end
 elseif uploadQueue[1]then
 if uploading then return end
 targetEntID,datastr=unpack(table.remove(uploadQueue,1))
else
 return
 end

 net.Start("wire_expression2_upload")
net.WriteUInt(targetEntID,16)
uploading=net.WriteStream(datastr,function()
uploading=false
 uploadNext()
end)
net.SendToServer()
end


 net.Receive("wire_expression2_upload",function()
WireLib.AddNotify(LocalPlayer(),net.ReadString(),NOTIFY_ERROR,7,NOTIFYSOUND_DRIP3)
uploading:Remove()
uploading=false
 end)

function WireLib.Expression2Upload(targetEntID,code,filepath)
if isentity(targetEntID)then
 targetEntID=targetEntID:EntIndex()
end

 if!targetEntID then
 local aimEnt=LocalPlayer():GetEyeTrace().Entity
 if IsValid(aimEnt)then
 targetEntID=aimEnt:EntIndex()
else
 WireLib.AddNotify("No target Expression 2 chip specified.",NOTIFY_ERROR,7,NOTIFYSOUND_DRIP3)
return
 end
 end

 if uploadQueue[targetEntID]then
 WireLib.AddNotify("You're already uploading that E2!",NOTIFY_ERROR,7,NOTIFYSOUND_ERROR1)
return
 end

 if filepath then
 code=file.Read(filepath)
if!code then
 WireLib.AddNotify("Unable to read requested filepath! "..tostring(filepath),NOTIFY_ERROR,7,NOTIFYSOUND_ERROR1)
return
 end
 end

 if!code&&!wire_expression2_editor then return end
 code=code||wire_expression2_editor:GetCode()
filepath=filepath||wire_expression2_editor:GetChosenFile()
local err,includes,_warnings

 if e2_function_data_received then
 err,includes,_warnings=E2Lib.Validate(code)
if err&&err[1]then
 WireLib.AddNotify(err[1].message,NOTIFY_ERROR,7,NOTIFYSOUND_ERROR1)
return
 end
 else
 WireLib.AddNotify("The Expression 2 function data has not been transferred to the client yet;\n uploading the E2 to the server for validation.\nNote that any includes will not be sent. You must wait for the function data to finish\n transmitting before you are able to use includes.",NOTIFY_ERROR,14,NOTIFYSOUND_DRIP3)


Msg("The Expression 2 function data has not been transferred to the client yet; uploading the E2 to the server for validation.\nNote that any includes will not be sent. You must wait for the function data to finish transmitting before you are able to use includes.\n")
end

 local datastr
 if includes then
 local newincludes={}
for k,v in pairs(includes)do
 newincludes[k]=v
 end

 datastr=WireLib.von.serialize({code,newincludes,filepath})
else
 datastr=WireLib.von.serialize({code,{},filepath})
end

 uploadNext(targetEntID,datastr)
end

 net.Receive("wire_expression2_tool_upload",function(len,ply)
local entIndex=net.ReadUInt(16)
local filepath=net.ReadString()
WireLib.Expression2Upload(entIndex,nil,filepath~=""&&filepath||nil)
end)




net.Receive("wire_expression2_download",function(len)
local ent=net.ReadEntity()
local uploadandexit=net.ReadBit()~=0

 Expression2SetProgress(nil,nil,"Downloading")

net.ReadStream(nil,function(data)
local ok,ret=pcall(WireLib.von.deserialize,data)
if!ok then
 WireLib.AddNotify("Expression 2 download failed! Error message:\n".. ret,NOTIFY_ERROR,7,NOTIFYSOUND_DRIP3)
return
 end

 local files=ret
 local name,main
 if files[1]then
 name=files[1][1]
main=files[1][2]
end

 if!wire_expression2_editor then initE2Editor()end

 if uploadandexit then
 wire_expression2_editor.chip=ent
 end

 if files[2]&&next(files[2])then
 for k,v in pairs(files[2])do
 wire_expression2_editor:Open(k,v)
end
 end

 wire_expression2_editor:Open(name,main||"#You tried to read an E2 with compile errors!\n#Unfortunately, no code can be read from E2 with compile errors.\n#Fix your errors and try again.")
timer.Create("wire_expression2_reset_progress",0.75,1,Expression2SetProgress)
end)
end)

net.Receive("wire_expression2_download_wantedfiles_list",function(len)
local ent=net.ReadEntity()
local uploadandexit=net.ReadBit()~=0

 net.ReadStream(nil,function(data)
local ok,ret=pcall(WireLib.von.deserialize,data)
if!ok then
 WireLib.AddNotify("Expression 2 file list download failed! Error message:\n".. ret,NOTIFY_ERROR,7,NOTIFYSOUND_DRIP3)
print("Expression 2 file list download failed! Error message:\n".. ret)
return
 end

 local files=ret
 local height=23

 local pnl=vgui.Create("DFrame")
pnl:SetSize(200,100)
pnl:Center()
pnl:SetTitle("Select files to download")

local lst=vgui.Create("DPanelList",pnl)
lst.Paint=function()end
 lst:SetSpacing(2)

local selectedfiles={main=true}
local checkboxes={}

local check=vgui.Create("DCheckBoxLabel")
check:SetText("Main")
check:Toggle()
lst:AddItem(check)
function check:OnChange(val)
selectedfiles.main=val||nil
 end

 checkboxes[#checkboxes+1]=check
 height=height+check:GetTall()+2

 for i=1,#files do
 local path=files[i]
local check=vgui.Create("DCheckBoxLabel")
check:SetText(path)
lst:AddItem(check)
function check:OnChange(val)
if val then
 selectedfiles[i]=path
 else
 selectedfiles[i]=nil
 end
 end

 checkboxes[#checkboxes+1]=check
 height=height+check:GetTall()+2
 end

 local selectall=vgui.Create("DButton")
selectall:SetText("Select all")
lst:AddItem(selectall)
function selectall:DoClick()
selectedfiles={main=true}
for k,v in pairs(files)do
 selectedfiles[#selectedfiles+1]=v
 end

 for i=1,#checkboxes do
 if!checkboxes[i]:GetChecked()then checkboxes[i]:Toggle()end
 end
 end

 height=height+selectall:GetTall()+2

 local selectnone=vgui.Create("DButton")
selectnone:SetText("Select none")
lst:AddItem(selectnone)
function selectnone:DoClick()
selectedfiles={}
for i=1,#checkboxes do
 if checkboxes[i]:GetChecked()then checkboxes[i]:Toggle()end
 end
 end

 height=height+selectnone:GetTall()+2

 local ok=vgui.Create("DButton")
ok:SetText("Ok")
ok:SetTooltip("Shortcut for this button: Right click anywhere")
lst:AddItem(ok)
function ok:DoClick()
local haschoice=next(selectedfiles)~=nil
 if!haschoice then pnl:Close()return end

 local datastr=WireLib.von.serialize(selectedfiles)
net.Start("wire_expression2_download_wantedfiles")
net.WriteEntity(ent)
net.WriteBit(uploadandexit)
net.WriteStream(datastr)
net.SendToServer()

pnl:Close()
end

 height=height+ok:GetTall()

local down=input.IsMouseDown(MOUSE_RIGHT)
function pnl:Think()
if!down&&input.IsMouseDown(MOUSE_RIGHT)then
 ok:DoClick()
end
 down=input.IsMouseDown(MOUSE_RIGHT)
end

 pnl:SetTall(math.min(height+2,ScrH()/ 2))
lst:EnableVerticalScrollbar(true)
lst:StretchToParent(2,23,2,2)
pnl:MakePopup()
pnl:SetVisible(true)
end)
end)


function TOOL.BuildCPanel(panel)
local w,_h=panel:GetSize()

WireToolHelpers.MakeModelSizer(panel,"wire_expression2_modelsize")










panel:AddControl("MaterialGallery",{
Height="100",
Width="100",
Rows=2,
Stretch=false,
ConVar="wire_expression2_select",
Options={
["Modern"]={wire_expression2_select="Modern",Value="Modern",Material="beer/wiremod/gate_e2",wire_expression2_model="models/beer/wiremod/gate_e2.mdl"},
["Expression"]={wire_expression2_select="Expression",Value="Expression",Material="models/expression 2/exprssn",wire_expression2_model="models/expression 2/cpu_expression.mdl"},
["Microchip"]={wire_expression2_select="Microchip",Value="Microchip",Material="models/expression 2/mcrochp",wire_expression2_model="models/expression 2/cpu_microchip.mdl"},
["Interface"]={wire_expression2_select="Interface",Value="Interface",Material="models/expression 2/intrfce",wire_expression2_model="models/expression 2/cpu_interface.mdl"},
["Controller"]={wire_expression2_select="Controller",Value="Controller",Material="models/expression 2/cntrllr",wire_expression2_model="models/expression 2/cpu_controller.mdl"},
["Processor"]={wire_expression2_select="Processor",Value="Processor",Material="models/expression 2/prcssor",wire_expression2_model="models/expression 2/cpu_processor.mdl"},
}
})

if wire_expression2_editor==nil then initE2Editor()end

 local FileBrowser=vgui.Create("wire_expression2_browser",panel)
FileBrowser.OpenOnSingleClick=wire_expression2_editor
 panel:AddPanel(FileBrowser)
FileBrowser:Setup("expression2")
FileBrowser:SetSize(w,300)
FileBrowser:DockMargin(5,5,5,5)
FileBrowser:DockPadding(5,5,5,5)
FileBrowser:Dock(TOP)
function FileBrowser:OnFileOpen(filepath,newtab)
wire_expression2_editor:Open(filepath,nil,newtab)
end

 local OpenEditor=panel:Button("Open Editor")
OpenEditor.DoClick=function(button)
wire_expression2_editor:Open()
end

 local NewExpression=panel:Button("New Expression")
NewExpression.DoClick=function(button)
wire_expression2_editor:Open()
wire_expression2_editor:NewScript()
end
 end

 function initE2Editor()
wire_expression2_editor=vgui.Create("Expression2EditorFrame")
wire_expression2_editor:Setup("Expression 2 Editor","expression2","E2")
end

 function openE2Editor()
if wire_expression2_editor==nil then initE2Editor()end
 wire_expression2_editor:Open()
end

 net.Receive("WireExpression2_OpenEditor",openE2Editor)






local fontTable={
font="Arial",
size=40,
weight=1000,
antialias=true,
additive=false,
}
surface.CreateFont("Expression2ToolScreenFont",fontTable)
fontTable.size=30
 surface.CreateFont("Expression2ToolScreenSubFont",fontTable)

local percent=nil
 local percent2=nil
 local name="Unnamed"
local what="Uploading"

function Expression2SetName(n)
name=n
 if!name then
 name="Unnamed"
return
 end

 surface.SetFont("Expression2ToolScreenSubFont")
local ww=surface.GetTextSize("...")

local w=surface.GetTextSize(name)
if w<240 then return end

 while true do
 local w=surface.GetTextSize(name)
if w<240 - ww then break end
 name=string.sub(name,1,-2)
end

 name=WireLib.Trim(name).. "..."
end

 function Expression2SetProgress(p,p2,w)
what=w||"Uploading"
percent=p&&math.Clamp(p,0,100)||nil
 percent2=p2&&math.Clamp(p2,0,100)||nil
 end

 local function DrawTextOutline(text,font,x,y,color,xalign,yalign,bordercolor,border)
for i=0,8 do
 draw.SimpleText(text,font,x+border*math.sin(i*math.pi/ 4),y+border*math.cos(i*math.pi/ 4),bordercolor,xalign,yalign)
end

 draw.SimpleText(text,font,x,y,color,xalign,yalign)
end

 local CogColor=Color(150,34,34,255)
local CogTexture=surface.GetTextureID("expression 2/cog")
if CogTexture==surface.GetTextureID("texturemissing")then CogTexture=nil end

 function TOOL:DrawToolScreen(width,height)
surface.SetDrawColor(32,32,32,255)
surface.DrawRect(0,0,256,256)

if CogTexture then
 local ToColor=Color(150,34,34,255)
if percent then
 ToColor=Color(34,150,34,255)
end

 local CogDelta=750*FrameTime()

CogColor.r=CogColor.r+math.max(-CogDelta,math.min(CogDelta,ToColor.r - CogColor.r))
CogColor.g=CogColor.g+math.max(-CogDelta,math.min(CogDelta,ToColor.g - CogColor.g))
CogColor.b=CogColor.b+math.max(-CogDelta,math.min(CogDelta,ToColor.b - CogColor.b))

surface.SetTexture(CogTexture)
surface.SetDrawColor(CogColor.r,CogColor.g,CogColor.b,255)
surface.DrawTexturedRectRotated(256,256,455,455,RealTime()*10)
surface.DrawTexturedRectRotated(30,30,227.5,227.5,RealTime()*-20+12.5)
end

 surface.SetFont("Expression2ToolScreenFont")
local _,h=surface.GetTextSize(" ")
surface.SetFont("Expression2ToolScreenSubFont")
local _,h2=surface.GetTextSize(" ")

if percent||percent2 then
 surface.SetFont("Expression2ToolScreenFont")
local w,h=surface.GetTextSize(what)
DrawTextOutline(what,"Expression2ToolScreenFont",128,128,Color(224,224,224,255),TEXT_ALIGN_CENTER,TEXT_ALIGN_CENTER,Color(0,0,0,255),4)

if percent then
 draw.RoundedBox(4,128 - w/ 2 - 2,128+h/ 2 - 0,((w+4)*percent)/ 100,h2 - 4,Color(0,0,0,255))
draw.RoundedBox(2,128 - w/ 2+2,128+h/ 2+4,((w-4)*percent)/ 100,h2 - 12,Color(224,224,224,255))
end

 if percent2 then
 draw.RoundedBox(4,128 - w/ 2 - 2,128+h/ 2+24,((w+4)*percent2)/ 100,h2 - 4,Color(0,0,0,255))
draw.RoundedBox(2,128 - w/ 2+2,128+h/ 2+28,((w-4)*percent2)/ 100,h2 - 12,Color(224,224,224,255))
end
 elseif name then
 DrawTextOutline("Expression 2","Expression2ToolScreenFont",128,128,Color(224,224,224,255),TEXT_ALIGN_CENTER,TEXT_ALIGN_CENTER,Color(0,0,0,255),4)
DrawTextOutline(name,"Expression2ToolScreenSubFont",128,128+(h+h2)/ 2 - 4,Color(224,224,224,255),TEXT_ALIGN_CENTER,TEXT_ALIGN_CENTER,Color(0,0,0,255),4)
end
 end
end
































 do

 local busy_players=WireLib.RegisterPlayerTable()
hook.Add("EntityRemoved","wire_expression2_busy_animation",function(ply)
busy_players[ply]=nil
 end)

local emitter=ParticleEmitter(vector_origin)

net.Receive("wire_expression2_editor_status",function(len)
local ply=net.ReadEntity()
local status=net.ReadBit()~=0
 if!IsValid(ply)||ply==LocalPlayer()then return end

 busy_players[ply]=status||nil
 end)

local rolldelta=math.rad(80)
timer.Create("wire_expression2_editor_status",1,0,function()
rolldelta=-rolldelta
 for ply,_ in pairs(busy_players)do
 local BoneIndx=ply:LookupBone("ValveBiped.Bip01_Head1")||ply:LookupBone("ValveBiped.HC_Head_Bone")||0
 local BonePos,_BoneAng=ply:GetBonePosition(BoneIndx)
local particle=emitter:Add("expression 2/cog_world",BonePos+Vector(0,0,16))
if particle then
 particle:SetColor(150,34,34)
particle:SetVelocity(Vector(0,0,17))

particle:SetDieTime(3)
particle:SetLifeTime(0)

particle:SetStartSize(10)
particle:SetEndSize(10)

particle:SetStartAlpha(255)
particle:SetEndAlpha(0)

particle:SetRollDelta(rolldelta)
end
 end
 end)
end

local prevmodel,prevvalid
local function validModelCached(model)
if model~=prevmodel then
 prevmodel=model
 prevvalid=util.IsValidModel(model)
end
 return prevvalid
end

TOOL.Model="models/beer/wiremod/gate_e2.mdl"
function TOOL:GetModel()
local scriptmodel=self:GetClientInfo("scriptmodel")
if scriptmodel&&scriptmodel~=""&&validModelCached(scriptmodel)then return Model(scriptmodel)end
 return WireToolObj.GetModel(self)
end
