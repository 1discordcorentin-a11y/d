-- oink.industries
-- lua source: lua/weapons/gmod_tool/stools/textscreen_revamped.lua
AddCSLuaFile()

function ToHex(color)

local r=math.floor(color.r)
local g=math.floor(color.g)
local b=math.floor(color.b)
local a=math.floor(color.a)



return string.format("#%02X%02X%02X%02X",r,g,b,a)
end







TOOL.Author="Mikey"
TOOL.Name="#tool.textscreen_revamped.name"
TOOL.Category="Render"
TOOL.ClientConVar["should_parent"]=1
TOOL.ClientConVar["fullbright"]=1
TOOL.ClientConVar["pixelized"]=0

 do
 TOOL.Information={
{
name="left"
},
{
name="right"
},
{
name="reload"
},
}

language.Add("tool.textscreen_revamped.name","Text Screen Revamped")
language.Add("tool.textscreen_revamped.category","Render")
language.Add("tool.textscreen_revamped.desc","Creates a text screen.")
language.Add("tool.textscreen_revamped.left","Create a Text Screen.")
language.Add("tool.textscreen_revamped.right","Update a Text Screen.")
language.Add("tool.textscreen_revamped.reload","Create a Text Screen In The Air.")

net.Receive("SetTextscreenText",function()
local textscreenId=net.ReadUInt(MAX_EDICT_BITS)
local entryCount=net.ReadUInt(8)
local fullbright=net.ReadBool()
local pixelized=net.ReadBool()

local entries={}
for i=1,entryCount do
 entries[i]={}
entries[i].effectData={}
entries[i].text=net.ReadString()
entries[i].effectData.font=net.ReadString()
entries[i].effectData.size=net.ReadFloat()
entries[i].effectData.style=net.ReadString()
entries[i].effectData.weight=net.ReadString()
entries[i].effectData.color=net.ReadColor()
entries[i].effectData.stroke=net.ReadFloat()
entries[i].effectData.strokeColor=net.ReadColor()
entries[i].effectData.shadowBlur=net.ReadFloat()
entries[i].effectData.shadowColor=net.ReadColor()
entries[i].effectData.shadowOffset={net.ReadFloat(),net.ReadFloat()}
end

 timer.Create("WaitForTextscreen".. tostring(textscreenId),0.01,0,function()
local ent=Entity(textscreenId)
if!IsValid(ent)then return end

 if!ent.SetText then
 timer.Remove("WaitForTextscreen".. tostring(textscreenId))
return
 end

 if!ent.SetFullbright then
 timer.Remove("WaitForTextscreen".. tostring(textscreenId))
return
 end

 if!ent.SetPixelized then
 timer.Remove("WaitForTextscreen".. tostring(textscreenId))
return
 end

 ent:SetFullbright(fullbright)
ent:SetPixelized(pixelized)
ent.entries=entries

 ent:UpdateHTML()
timer.Remove("WaitForTextscreen".. tostring(textscreenId))
end)
end)

net.Receive("RetrieveTextscreenText",function()
local textscreen=net.ReadEntity()
if!IsValid(textscreen)then return end
 if textscreen:GetClass()~="revamped_textscreen"then return end

 local entryCount=net.ReadUInt(8)
local fullbright=net.ReadBool()
local pixelized=net.ReadBool()
local entries={}
for i=1,entryCount do
 entries[i]={}
entries[i].effectData={}
entries[i].text=net.ReadString()
entries[i].effectData.font=net.ReadString()
entries[i].effectData.size=net.ReadFloat()
entries[i].effectData.style=net.ReadString()
entries[i].effectData.weight=net.ReadString()
entries[i].effectData.color=net.ReadColor()
entries[i].effectData.stroke=net.ReadFloat()
entries[i].effectData.strokeColor=net.ReadColor()
entries[i].effectData.shadowBlur=net.ReadFloat()
entries[i].effectData.shadowColor=net.ReadColor()
entries[i].effectData.shadowOffset={net.ReadFloat(),net.ReadFloat()}
end

 textscreen:SetFullbright(fullbright)
textscreen:SetPixelized(pixelized)
textscreen.entries=entries
 textscreen:UpdateHTML()
end)

net.Receive("InitTextscreenText",function()
local ply=LocalPlayer()

local textscreenId=net.ReadInt(32)
local entries=ply.textscreen_revamped.entries

 for index,entry in ipairs(entries)do
 if!istable(entry)then
 entries[index]=nil
 end
 end

 local fullbright=ply:GetInfo("textscreen_revamped_fullbright")=="1"
local pixelized=ply:GetInfo("textscreen_revamped_pixelized")=="1"
net.Start("InitTextscreenText")
net.WriteUInt(textscreenId,MAX_EDICT_BITS)
net.WriteUInt(#entries,8)
net.WriteBool(fullbright)
net.WriteBool(pixelized)
for _,entry in ipairs(entries)do
 net.WriteString(entry.text)

net.WriteString(entry.effectData.font)
net.WriteFloat(entry.effectData.size)
net.WriteString(entry.effectData.style)
net.WriteString(entry.effectData.weight)
net.WriteColor(entry.effectData.color)
net.WriteFloat(entry.effectData.stroke)
net.WriteColor(entry.effectData.strokeColor)
net.WriteFloat(entry.effectData.shadowBlur)
net.WriteColor(entry.effectData.shadowColor)
net.WriteFloat(entry.effectData.shadowOffset[1])
net.WriteFloat(entry.effectData.shadowOffset[2])
end
 net.SendToServer()
end)
end

























function TOOL:LeftClick(trace)
local ply=self:GetOwner()
local allowed=TEXTSCREEN_REVAMPED.RatelimitPlayer(ply,"tool_textscreen_text",TEXTSCREEN_REVAMPED.RateLimitCVar:GetFloat(),1)
do return allowed end


























































end


function TOOL:Reload()
local ply=self:GetOwner()
local allowed=TEXTSCREEN_REVAMPED.RatelimitPlayer(ply,"tool_textscreen_text",TEXTSCREEN_REVAMPED.RateLimitCVar:GetFloat(),1)
do return allowed end





























































end

function TOOL:RightClick(trace)
local ply=self:GetOwner()
local allowed=TEXTSCREEN_REVAMPED.RatelimitPlayer(ply,"tool_textscreen_text",TEXTSCREEN_REVAMPED.RateLimitCVar:GetFloat(),1)
do
 return allowed&&IsValid(trace.Entity)&&trace.Entity:GetClass()=="revamped_textscreen"
end





















end


 do
 local defaultFileName="textscreen_revamped/default.txt"
local lastPresetFiles=""

if!file.Exists("textscreen_revamped","DATA")then
 file.CreateDir("textscreen_revamped")
end










 for name,data in pairs(TEXTSCREEN_REVAMPED.DEFAULT_PRESETS)do
 file.Delete("textscreen_revamped/".. name .. ".txt","DATA")
if!file.Exists("textscreen_revamped/".. name .. ".txt","DATA")then
 file.Write("textscreen_revamped/".. name .. ".txt",util.TableToJSON(data,true))
end
 end

 local function TableToColor(tbl)
return tbl&&Color(tbl.r,tbl.g,tbl.b,tbl.a)||nil
 end

 function TOOL.BuildCPanel(panel)
local presetPanel=vgui.Create("ControlPresets",panel)
local files,_=file.Find("textscreen_revamped/*.txt","DATA")

for _,fileName in pairs(files)do
 fileName=string.sub(fileName,1,-5)
presetPanel:AddOption(fileName,nil)
end

 local presetLabel=presetPanel:GetChildren()[1]
presetLabel:SetText("default")

local presetEditorIcon=presetPanel:GetChildren()[2]
presetEditorIcon:Remove()

local presetRemoveIcon=vgui.Create("DButton",presetPanel)
presetRemoveIcon:SetText("")
presetRemoveIcon:SetIcon("icon16/delete.png")
presetRemoveIcon:Dock(RIGHT)
presetRemoveIcon:SetTall(20)
presetRemoveIcon:SetWide(20)
presetRemoveIcon:SetZPos(-1)

function presetRemoveIcon:Paint()end

 function presetRemoveIcon:DoClick()
if presetLabel:GetText()~="default"then
 file.Delete("textscreen_revamped/".. presetLabel:GetText().. ".txt")

presetPanel:Clear()
local files,_=file.Find("textscreen_revamped/*.txt","DATA")

for _,fileName in pairs(files)do
 fileName=string.sub(fileName,1,-5)
presetPanel:AddOption(fileName,nil)
end
 presetLabel:SetText("default")
presetPanel:OnSelect(1,"default",nil)
end
 end

 local textSheet=vgui.Create("DPropertySheet",panel)


textSheet:SetTall(700)

textSheet.entries={}

local function updateCurrentText()
local ply=LocalPlayer()

ply.textscreen_revamped=ply.textscreen_revamped||{}
ply.textscreen_revamped.entries=textSheet.entries
 end



 function textSheet.removeTextLine(id)
if#textSheet.entries<2 then return end

 table.remove(textSheet.entries,id)

local tabs=textSheet:GetItems()
for i=#tabs,2,-1 do
 local tabData=tabs[i]
textSheet:CloseTab(tabData.Tab,true)
end
 for id,entry in ipairs(textSheet.entries)do
 textSheet.addTextLine(entry.text,entry.effectData,id)
end
 textSheet:CloseTab(textSheet:GetItems()[1].Tab,true)

updateCurrentText()
end

 function textSheet.addTextLine(text,effectData,id)
text=text||""
effectData=effectData||{}
effectData={
font=effectData.font||"Coolvetica",
size=effectData.size||6,
style=effectData.style||"regular",
weight=effectData.weight||"regular",
color=effectData.color&&TableToColor(effectData.color)||Color(255,255,255,255),
stroke=effectData.stroke||1,
strokeColor=effectData.strokeColor&&TableToColor(effectData.strokeColor)||Color(0,0,0,255),
shadowBlur=effectData.shadowBlur||1,
shadowColor=effectData.shadowColor&&TableToColor(effectData.shadowColor)||Color(0,0,0,255),
shadowOffset=effectData.shadowOffset||{0,0},
}



local panel=vgui.Create("DScrollPanel",textSheet)
panel:DockMargin(5,5,5,5)
panel:Dock(FILL)
panel:SetPaintBackgroundEnabled(true)

panel.lineId=id

 function panel:ApplySchemeSettings()
panel:SetBGColor(120,120,120,255)
end

 local buttonPanel=vgui.Create("DPanel",panel)
buttonPanel:DockMargin(5,5,5,0)
buttonPanel:Dock(TOP)
buttonPanel:SetTall(20)
function buttonPanel:Paint()end


 local addLineButton=vgui.Create("DButton",buttonPanel)
addLineButton:SetIcon("icon16/add.png")
addLineButton:SetText("")
addLineButton:Dock(RIGHT)
addLineButton:SetWidth(20)
addLineButton:SetHeight(20)
addLineButton:SetTooltip("Add a new text line")


addLineButton.Paint=function()end

 addLineButton.DoClick=function()
if#textSheet.entries>=10 then return end
 textSheet.addTextLine(nil,nil,#textSheet.entries+1)
end

 local removeLineButton=vgui.Create("DButton",buttonPanel)
removeLineButton:SetIcon("icon16/delete.png")
removeLineButton:SetText("")
removeLineButton:Dock(RIGHT)
removeLineButton:SetWidth(20)
removeLineButton:SetHeight(20)
removeLineButton:SetTooltip("Remove this text line")


removeLineButton.Paint=function()end

 removeLineButton.DoClick=function()
textSheet.removeTextLine(panel.lineId)
end


 local fontControl=vgui.Create("DComboBox",panel)
fontControl:DockMargin(50,5,5,5)
fontControl:Dock(TOP)
fontControl:InvalidateParent(true)

fontControl.label=vgui.Create("DLabel",panel)
fontControl.label:SetText("Font")
fontControl.label:SetPos(fontControl:GetX()- 45,fontControl:GetY())

for _,font in pairs(TEXTSCREEN_REVAMPED.FONTS)do
 fontControl:AddChoice(font)
end

 fontControl:SetValue(effectData.font)

function fontControl:OnSelect(index,value,data)
textSheet.entries[panel.lineId].effectData.font=value
 updateCurrentText()
end

 local orderIndex=0


 local textEntry=vgui.Create("DTextEntry",panel)
textEntry:SetMultiline(true)
textEntry:SetUpdateOnType(true)
textEntry:DockMargin(5,5,5,5)
textEntry:SetHeight(50)
textEntry:SetValue(text)
textEntry:Dock(TOP)
textEntry:SetZPos(orderIndex)
orderIndex=orderIndex+1

 textSheet.entries[panel.lineId]={
text=text,
effectData=effectData
}

local sizeControl=vgui.Create("DNumSlider",panel)
sizeControl:SetTall(20)
sizeControl:SetText("Size")
sizeControl:SetMin(1)
sizeControl:SetMax(12)
sizeControl:SetValue(effectData.size)
sizeControl:DockMargin(5,5,5,5)
sizeControl:Dock(TOP)
sizeControl:SetZPos(orderIndex)
orderIndex=orderIndex+1

 function sizeControl:OnValueChanged(value)
textSheet.entries[panel.lineId].effectData.size=value
 updateCurrentText()
end



















 local styleControl=vgui.Create("DListView",panel)
styleControl:SetMultiSelect(false)
styleControl:SetSortable(false)
styleControl:SetTall(100)
styleControl:DockMargin(5,5,5,5)
styleControl:Dock(TOP)
styleControl:SetZPos(orderIndex)
orderIndex=orderIndex+1

 styleControl:AddColumn("Style")
styleControl:AddColumn("Weight")

for _,style in pairs(TEXTSCREEN_REVAMPED.STYLES)do
 styleControl:AddLine(style.style,style.weight)
end

 function styleControl:OnRowSelected(index,line)
textSheet.entries[panel.lineId].effectData.style=line:GetValue(1)
textSheet.entries[panel.lineId].effectData.weight=line:GetValue(2)
updateCurrentText()
end


 local colorControl=vgui.Create("DColorMixer",panel)
colorControl:SetSize(200,160)
colorControl:SetColor(effectData.color)
colorControl:DockMargin(50,5,5,5)
colorControl:Dock(TOP)
colorControl:SetZPos(orderIndex)
colorControl:InvalidateParent(true)
orderIndex=orderIndex+1

 colorControl.label=vgui.Create("DLabel",panel)
colorControl.label:SetPos(colorControl:GetX()- 45,colorControl:GetY())
colorControl.label:SetText("Color")
colorControl.label:SetZPos(orderIndex)
orderIndex=orderIndex+1

 function colorControl:ValueChanged(color)
textSheet.entries[panel.lineId].effectData.color=TableToColor(color)
updateCurrentText()
end

 local effectSheet=vgui.Create("DPropertySheet",panel)
effectSheet:Dock(TOP)
effectSheet:SetTall(300)
effectSheet:DockMargin(5,5,5,5)
effectSheet:SetZPos(orderIndex)
orderIndex=orderIndex+1

 local strokePanel=vgui.Create("DPanel",effectSheet)
strokePanel:DockMargin(5,0,5,5)
strokePanel:Dock(FILL)
strokePanel:SetPaintBackgroundEnabled(true)

function strokePanel:ApplySchemeSettings()
strokePanel:SetBGColor(120,120,120,255)
end

 local strokeControl=vgui.Create("DNumSlider",strokePanel)
strokeControl:SetTall(20)
strokeControl:SetText("Stroke")
strokeControl:SetMin(0)
strokeControl:SetMax(10)
strokeControl:SetValue(effectData.stroke)
strokeControl:SetSize(300,25)
strokeControl:DockMargin(5,0,5,5)
strokeControl:Dock(TOP)

function strokeControl:OnValueChanged(value)
textSheet.entries[panel.lineId].effectData.stroke=value
 updateCurrentText()
end

 local strokeColorControl=vgui.Create("DColorMixer",strokePanel)
strokeColorControl:SetPos(5,30)
strokeColorControl:SetSize(200,160)
strokeColorControl:SetColor(effectData.strokeColor)
strokeColorControl:DockMargin(5,0,5,5)
strokeColorControl:Dock(TOP)

function strokeColorControl:ValueChanged(color)
textSheet.entries[panel.lineId].effectData.strokeColor=TableToColor(color)
updateCurrentText()
end

 effectSheet:AddSheet("Stroke",strokePanel,"icon16/pencil.png")

local shadowPanel=vgui.Create("DPanel",effectSheet)
shadowPanel:DockMargin(5,0,5,5)
shadowPanel:Dock(FILL)
shadowPanel:SetPaintBackgroundEnabled(true)

function shadowPanel:ApplySchemeSettings()
shadowPanel:SetBGColor(120,120,120,255)
end

 local shadowBlurControl=vgui.Create("DNumSlider",shadowPanel)
shadowBlurControl:SetTall(20)
shadowBlurControl:SetText("Shadow Blur")
shadowBlurControl:SetMin(0)
shadowBlurControl:SetMax(10)
shadowBlurControl:SetValue(effectData.shadowBlur)
shadowBlurControl:SetSize(300,25)
shadowBlurControl:DockMargin(5,0,5,5)
shadowBlurControl:Dock(TOP)

function shadowBlurControl:OnValueChanged(value)
textSheet.entries[panel.lineId].effectData.shadowBlur=value
 updateCurrentText()
end

 local shadowColorControl=vgui.Create("DColorMixer",shadowPanel)
shadowColorControl:SetPos(5,30)
shadowColorControl:SetSize(200,160)
shadowColorControl:SetColor(effectData.shadowColor)
shadowColorControl:DockMargin(5,5,5,5)
shadowColorControl:Dock(TOP)

function shadowColorControl:ValueChanged(color)
textSheet.entries[panel.lineId].effectData.shadowColor=TableToColor(color)
updateCurrentText()
end

 local shadowOffsetControlX=vgui.Create("DNumSlider",shadowPanel)
shadowOffsetControlX:SetTall(20)
shadowOffsetControlX:SetText("Shadow Offset X")
shadowOffsetControlX:SetMin(-10)
shadowOffsetControlX:SetMax(10)
shadowOffsetControlX:SetValue(effectData.shadowOffset[1])
shadowOffsetControlX:SetSize(300,25)
shadowOffsetControlX:DockMargin(5,0,5,5)
shadowOffsetControlX:Dock(TOP)

function shadowOffsetControlX:OnValueChanged(value)
textSheet.entries[panel.lineId].effectData.shadowOffset[1]=value
 updateCurrentText()
end

 local shadowOffsetControlY=vgui.Create("DNumSlider",shadowPanel)
shadowOffsetControlY:SetTall(20)
shadowOffsetControlY:SetText("Shadow Offset Y")
shadowOffsetControlY:SetMin(-10)
shadowOffsetControlY:SetMax(10)
shadowOffsetControlY:SetValue(effectData.shadowOffset[2])
shadowOffsetControlY:SetSize(300,25)
shadowOffsetControlY:DockMargin(5,0,5,5)
shadowOffsetControlY:Dock(TOP)

function shadowOffsetControlY:OnValueChanged(value)
textSheet.entries[panel.lineId].effectData.shadowOffset[2]=value
 updateCurrentText()
end

 effectSheet:AddSheet("Shadow",shadowPanel,"icon16/shading.png")

function textEntry:OnChange()
local text=self:GetValue()

if text==""then
 textSheet.entries[panel.lineId].text="[Insert Text Here]"
else

 local charLimit=TEXTSCREEN_REVAMPED.CharLimitCVar:GetInt()
local clamped=text:Left(charLimit)
textSheet.entries[panel.lineId].text=clamped

 if#text>charLimit then
 local caretPos=self:GetCaretPos()

self:SetText(clamped)
self:SetCaretPos(caretPos)
end
 end
 updateCurrentText()
end

 textSheet:AddSheet("Line ".. panel.lineId,panel,"icon16/book_open.png")
end

 textSheet.addTextLine(nil,nil,1)

function presetPanel:OnSelect(id,name,_)
local contents=file.Read("textscreen_revamped/".. name .. ".txt","DATA")
textSheet.entries={}

local tabs=textSheet:GetItems()
for i=#tabs,2,-1 do
 local tabData=tabs[i]
textSheet:CloseTab(tabData.Tab,true)
end

 local data=util.JSONToTable(contents)

for id,entry in pairs(data.entries)do
 textSheet.addTextLine(entry.text,entry.effectData,id)
end

 textSheet:CloseTab(textSheet:GetItems()[1].Tab,true)

updateCurrentText()
end


 function presetPanel:QuickSaveInternal(name)
name=string.lower(name)
lastPresetFiles=""

local data={
entries=textSheet.entries
}

file.Write("textscreen_revamped/".. name .. ".txt",util.TableToJSON(data,true))
presetPanel:Clear()
files,directories=file.Find("textscreen_revamped/*.txt","DATA")

for _,fileName in pairs(files)do
 fileName=string.sub(fileName,1,-5)
presetPanel:AddOption(fileName,nil)
lastPresetFiles=lastPresetFiles .. fileName
 end
 end

 timer.Simple(0,function()
presetPanel:OnSelect(1,"default",nil)
end)

panel:AddItem(presetPanel)
panel:AddItem(textSheet)
panel:CheckBox("Should Parent?","textscreen_revamped_should_parent")
panel:Help("This enables parenting to the entity you're looking at.")

panel:CheckBox("Fullbright?","textscreen_revamped_fullbright")
panel:Help("This enables fullbrighting the textscreen. ( glows in the dark. )")

local pixelizedCheckbox=panel:CheckBox("Pixelized?","textscreen_revamped_pixelized")
pixelizedCheckbox:SetValue(LocalPlayer():GetInfo("textscreen_revamped_pixelized",0)=="1")
panel:Help("This disables the visual text filtering. ( pixelates the textscreen. )")

panel:CheckBox("Show Textscreen Bounds?","textscreen_show_bounds")
panel:Help("This enables rendering bounds when holding either the toolgun or physgun.")

local renderDistanceSlider=vgui.Create("DNumSlider",panel)
renderDistanceSlider:SetText("Render Distance")
renderDistanceSlider:SetMin(0)
renderDistanceSlider:SetMax(10000)
renderDistanceSlider:SetValue(TEXTSCREEN_REVAMPED.RenderDistanceCVar:GetInt())
renderDistanceSlider:SetDecimals(0)
renderDistanceSlider:SetConVar("textscreen_render_distance")
renderDistanceSlider:Dock(TOP)
renderDistanceSlider:SetDark(true)

panel:AddItem(renderDistanceSlider)
panel:Help("This controls the render distance of the textscreen. 0 = don't draw any textscreens")

LocalPlayer().textscreen_revamped.entries=lastSavedEntries||{}
end

 hook.Add("InitPostEntity","TextscreenRevamped_PlayerInit",function()
LocalPlayer().textscreen_revamped=LocalPlayer().textscreen_revamped||{}
LocalPlayer().textscreen_revamped.entries=LocalPlayer().textscreen_revamped.entries||{}
end)
end
