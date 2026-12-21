-- oink.industries
-- lua source: addons/wire/lua/wire/client/sound_browser.lua



local max_char_count=200
local max_char_chat_count=110

local Disabled_Gray=Color(140,140,140,255)

local SoundBrowserPanel=nil
local TabFileBrowser=nil
local TabSoundPropertyList=nil
local TabFavourites=nil
local SoundInfoTree=nil
local SoundInfoTreeRoot=nil

local SoundObj=nil
local SoundObjNoEffect=nil

local TranslateCHAN={
[CHAN_REPLACE]="CHAN_REPLACE",
[CHAN_AUTO]="CHAN_AUTO",
[CHAN_WEAPON]="CHAN_WEAPON",
[CHAN_VOICE]="CHAN_VOICE",
[CHAN_ITEM]="CHAN_ITEM",
[CHAN_BODY]="CHAN_BODY",
[CHAN_STREAM]="CHAN_STREAM",
[CHAN_STATIC]="CHAN_STATIC",
[CHAN_VOICE2]="CHAN_VOICE2",
[CHAN_VOICE_BASE]="CHAN_VOICE_BASE",
[CHAN_USER_BASE]="CHAN_USER_BASE",
}

local function normalizeSoundFilePath(path)

if!string.match(path,"[%\\%/]")then
 return path
 end


 path=string.gsub(path,"[%\\%/]+","/")


if string.sub(path,1,6)=="sound/"then
 path=string.gsub(path,"^sound/%W*","sound/")
end

 return path
end


local function GetFileInfos(relativePath)
if!relativePath||relativePath==""then return end

 relativePath=normalizeSoundFilePath("sound/".. relativePath)

local nsize=tonumber(file.Size(relativePath,"GAME")||"-1")
local strformat=string.lower(string.GetExtensionFromFilename(relativePath)||"n/a")

return nsize,strformat
end

local function GetFileSource(absolutePath)
if!absolutePath||absolutePath==""then return end


 if!string.match(absolutePath,"/")then return end

 absolutePath=normalizeSoundFilePath(absolutePath)





do

 local games=engine.GetGames()
for _,v in ipairs(games)do
 if v.mounted then
 local gameFolder,title=v.folder,v.title
 if file.Exists(absolutePath,gameFolder)then
 return gameFolder,"game",title
 end
 end
 end
 end

 do
 local _,legacyAddons=file.Find("garrysmod/addons/*","BASE_PATH")
for _,folder in ipairs(legacyAddons)do
 if file.Exists("garrysmod/addons/".. folder .. "/".. absolutePath,"BASE_PATH")then
 return folder,"legacy",folder
 end
 end
 end

 do
 local addons=engine.GetAddons()
for _,v in ipairs(addons)do
 if v.mounted then
 local addon=v.title
 if file.Exists(absolutePath,addon)then
 return addon,"workshop",addon
 end
 end
 end
 end

 if file.Exists(absolutePath,"DOWNLOAD")then
 return "Server Download","download","Server Download"
end

 if file.Exists(absolutePath,"BSP")then
 return game.GetMap(),"bspfile","Current Map (".. game.GetMap().. ")"
end

 if file.Exists(absolutePath,"MOD")then
 return "garrysmod","game","Garry's Mod"
end


 return nil
end

local function FormatSize(nsize)
if!nsize then return end


 if nsize<0 then return end

 return nsize,string.NiceSize(nsize)
end

local function FormatLength(nduration)
if!nduration then return end


 if nduration<0 then return end

 local nm=math.floor(nduration/ 60)
local ns=math.floor(nduration%60)
local nms=(nduration%1)*1000
 return nduration,string.format("%01d:%02d.%03d",nm,ns,nms)
end

local iconByTypeMap={
legacy="icon16/folder_brick.png",
workshop="games/16/all.png",
download="icon16/transmit.png",
bspfile="icon16/world.png",
}

local function GetInfoTable(relativePath)
local nsize,strformat=GetFileInfos(relativePath)
if!nsize then return end

 local propertyTable=sound.GetProperties(relativePath)
if propertyTable then
 propertyTable.IsFile=false
 return propertyTable
 end

 local absolutePath=normalizeSoundFilePath("sound/".. relativePath)
relativePath=normalizeSoundFilePath(relativePath)

local strSource,strSourceType,strSourceName=GetFileSource(absolutePath)

local nduration=SoundDuration(relativePath)
if nduration then
 nduration=math.Round(nduration*1000)/ 1000
 end

 local strSourceIcon=nil

 if strSourceType=="game"then
 if strSource then
 strSourceIcon="games/16/".. strSource .. ".png"
end
 else
 strSourceIcon=iconByTypeMap[strSourceType]
end

 strSourceIcon=strSourceIcon||"icon16/folder_link.png"
strSourceName=strSourceName||strSource

 local nduration,strduration=FormatLength(nduration,nsize)
local nsizeB,strsize=FormatSize(nsize)

local infoTable={}

local valid=file.Exists(absolutePath,"GAME")

infoTable.Path={
relativePath=relativePath,
strSource=strSource,
strSourceType=strSourceType,
strSourceName=strSourceName,
strSourceIcon=strSourceIcon,
valid=valid,
}

infoTable.Duration={strduration||"n/a",nduration&&nduration .. " sec"}
infoTable.Size={strsize||"n/a",nsizeB&&nsizeB .. " Bytes"}
infoTable.Format=strformat
 infoTable.IsFile=true

 return infoTable
end



local function GenerateInfoTree(relativePath,parentnode,count)
local SoundData=GetInfoTable(relativePath)
local IsFile=SoundData.IsFile

 if!IsValid(parentnode)then
 if IsValid(SoundInfoTreeRoot)then
 SoundInfoTreeRoot:Remove()
end
 end

 if!SoundData then
 return
 end

 local strcount=""
if count then
 strcount=" (".. count .. ")"
end

 if IsFile then
 local mainnode=nil

 if IsValid(parentnode)then
 mainnode=parentnode:AddNode("Sound File".. strcount,"icon16/sound.png")
else
 mainnode=SoundInfoTree:AddNode("Sound File","icon16/sound.png")
SoundInfoTreeRoot=mainnode
 end

 do
 local index="Path"
local item=SoundData[index]
local node=mainnode:AddNode(index,"icon16/link.png")
node:SetExpanded(true)

local valid=item.valid

 local subnode=node:AddNode(
item.relativePath,
valid&&"icon16/page.png"||"icon16/page_error.png"
)

subnode.IsDataNode=true
 subnode.IsSoundNode=true

 if valid&&item.strSourceType then
 node:AddNode(item.strSourceName,item.strSourceIcon)
end

 if!valid then
 subnode:SetTooltip("File was not found.")
end
 end
 do
 local index="Duration"
local item=SoundData[index]
local node=mainnode:AddNode(index,"icon16/time.png")
for k,v in pairs(item)do
 local subnode=node:AddNode(v,"icon16/page.png")
subnode.IsDataNode=true
 end
 end
 do
 local index="Size"
local item=SoundData[index]
local node=mainnode:AddNode(index,"icon16/disk.png")
for k,v in pairs(item)do
 local subnode=node:AddNode(v,"icon16/page.png")
subnode.IsDataNode=true
 end
 end
 do
 local index="Format"
local item=SoundData[index]
local node=mainnode:AddNode(index,"icon16/page_white_key.png")
local subnode=node:AddNode(item,"icon16/page.png")
subnode.IsDataNode=true
 end

 if!count then
 mainnode:SetExpanded(true)
end
 else
 local mainnode=nil

 if IsValid(parentnode)then
 mainnode=parentnode:AddNode("Sound Property".. strcount,"icon16/table_gear.png")
else
 mainnode=SoundInfoTree:AddNode("Sound Property","icon16/table_gear.png")
SoundInfoTreeRoot=mainnode
 end

 do
 local node=mainnode:AddNode("Name","icon16/sound.png")
local subnode=node:AddNode(SoundData["name"],"icon16/page.png")
subnode.IsSoundNode=true
 subnode.IsDataNode=true
 end
 do
 local tabchannel=SoundData["channel"]||0
 if istable(tabchannel)then
 local node=mainnode:AddNode("Channel","icon16/page_white_gear.png")
for k,v in pairs(tabchannel)do
 local subnode=node:AddNode(v,"icon16/page.png")
subnode.IsDataNode=true
 subnode=node:AddNode(TranslateCHAN[v]||TranslateCHAN[CHAN_USER_BASE],"icon16/page.png")
subnode.IsDataNode=true
 end
 else
 local node=mainnode:AddNode("Channel","icon16/page_white_gear.png")
local subnode=node:AddNode(tabchannel,"icon16/page.png")
subnode.IsDataNode=true
 subnode=node:AddNode(TranslateCHAN[tabchannel]||TranslateCHAN[CHAN_USER_BASE],"icon16/page.png")
subnode.IsDataNode=true
 end
 end
 do
 local tablevel=SoundData["level"]||0
 if istable(tablevel)then
 local node=mainnode:AddNode("Level","icon16/page_white_gear.png")
for k,v in pairs(tablevel)do
 local subnode=node:AddNode(v,"icon16/page.png")
subnode.IsDataNode=true
 subnode=node:AddNode(v,"icon16/page.png")
subnode.IsDataNode=true
 end
 else
 local node=mainnode:AddNode("Level","icon16/page_white_gear.png")
local subnode=node:AddNode(tablevel,"icon16/page.png")
subnode.IsDataNode=true
 end
 end
 do
 local tabpitch=SoundData["volume"]||0
 if istable(tabpitch)then
 local node=mainnode:AddNode("Volume","icon16/page_white_gear.png")
for k,v in pairs(tabpitch)do
 local subnode=node:AddNode(v,"icon16/page.png")
subnode.IsDataNode=true
 end
 else
 local node=mainnode:AddNode("Volume","icon16/page_white_gear.png")
local subnode=node:AddNode(tabpitch,"icon16/page.png")
subnode.IsDataNode=true
 end
 end
 do
 local tabpitch=SoundData["pitch"]||0
 if istable(tabpitch)then
 local node=mainnode:AddNode("Pitch","icon16/page_white_gear.png")
for k,v in pairs(tabpitch)do
 local subnode=node:AddNode(v,"icon16/page.png")
subnode.IsDataNode=true
 end
 else
 local node=mainnode:AddNode("Pitch","icon16/page_white_gear.png")
local subnode=node:AddNode(tabpitch,"icon16/page.png")
subnode.IsDataNode=true
 end
 end
 do
 local node=nil
 local tabsound=SoundData["sound"]||""
if istable(tabsound)then
 node=mainnode:AddNode("Sounds","icon16/table_multiple.png")
else
 node=mainnode:AddNode("Sound","icon16/table.png")
end

 node.SubData=tabsound
 node.ParentNode=mainnode

 if istable(tabsound)then
 for k,v in pairs(tabsound)do
 GenerateInfoTree(v,node,k)
end
 else
 GenerateInfoTree(tabsound,node)
end

 node:SetExpanded(true)
end
 end

 if IsValid(parentnode)then
 return
 end

 if IsValid(SoundInfoTreeRoot)then
 SoundInfoTreeRoot:SetExpanded(true)
end
end


local function SetSoundVolume(volume)
if!SoundObj then return end

 SoundObj:ChangeVolume(tonumber(volume)||1,0.1)
end


local function SetSoundPitch(pitch)
if!SoundObj then return end

 SoundObj:ChangePitch(tonumber(pitch)||100,0.1)
end


local function PlaySound(file,volume,pitch)
if SoundObj then
 SoundObj:Stop()
SoundObj=nil
 end

 if!file||file==""then return end

 local ply=LocalPlayer()
if!IsValid(ply)then return end

 SoundObj=CreateSound(ply,file)
if SoundObj then
 SoundObj:PlayEx(tonumber(volume)||1,tonumber(pitch)||100)
end
end


local function PlaySoundNoEffect(file)
if SoundObjNoEffect then
 SoundObjNoEffect:Stop()
SoundObjNoEffect=nil
 end

 if!file||file==""then return end

 local ply=LocalPlayer()
if!IsValid(ply)then return end

 SoundObjNoEffect=CreateSound(ply,file)
if SoundObjNoEffect then
 SoundObjNoEffect:PlayEx(1,100)
end
end

local function SetupSoundemitter(strSound)

RunConsoleCommand("wire_soundemitter_sound",strSound)


spawnmenu.ActivateTool("wire_soundemitter")
end

local function SetupClipboard(strSound)

SetClipboardText(strSound)
end

local function Sendmenu(strSound,SoundEmitter,nSoundVolume,nSoundPitch)
if!isstring(strSound)then return end
 if strSound==""then return end

 local Menu=DermaMenu()
local MenuItem=nil

 if SoundEmitter then


 MenuItem=Menu:AddOption("Setup soundemitter",function()
SetupSoundemitter(strSound)
end)
MenuItem:SetImage("icon16/sound.png")


MenuItem=Menu:AddOption("Setup soundemitter and close",function()
SetupSoundemitter(strSound)
SoundBrowserPanel:Close()
end)
MenuItem:SetImage("icon16/sound.png")


MenuItem=Menu:AddOption("Copy to clipboard",function()
SetupClipboard(strSound)
end)
MenuItem:SetImage("icon16/page_paste.png")


MenuItem=Menu:AddOption("Copy to clipboard and close",function()
SetupClipboard(strSound)
SoundBrowserPanel:Close()
end)
MenuItem:SetImage("icon16/page_paste.png")

else


 MenuItem=Menu:AddOption("Copy to clipboard",function()
SetupClipboard(strSound)
end)
MenuItem:SetImage("icon16/page_paste.png")


MenuItem=Menu:AddOption("Copy to clipboard and close",function()
SetupClipboard(strSound)
SoundBrowserPanel:Close()
end)
MenuItem:SetImage("icon16/page_paste.png")


MenuItem=Menu:AddOption("Setup soundemitter",function()
SetupSoundemitter(strSound)
end)
MenuItem:SetImage("icon16/sound.png")


MenuItem=Menu:AddOption("Setup soundemitter and close",function()
SetupSoundemitter(strSound)
SoundBrowserPanel:Close()
end)
MenuItem:SetImage("icon16/sound.png")

end

 Menu:AddSpacer()

if IsValid(TabFavourites)then

 if TabFavourites:ItemInList(strSound)then


 MenuItem=Menu:AddOption("Remove from favourites",function()
TabFavourites:RemoveItem(strSound)
end)
MenuItem:SetImage("icon16/bin_closed.png")

else


 MenuItem=Menu:AddOption("Add to favourites",function()
TabFavourites:AddItem(strSound,sound.GetProperties(strSound)&&"property"||"file")
end)
MenuItem:SetImage("icon16/star.png")
local max_item_count=TabFavourites:GetMaxItems()
local count=TabFavourites.TabfileCount
 if count>=max_item_count then
 MenuItem:SetTextColor(Disabled_Gray)
MenuItem.DoClick=function()end

 MenuItem:SetTooltip("The favourites list is Full! It can't hold more than "..max_item_count.." items!")
end

 end
 end

 Menu:AddSpacer()


MenuItem=Menu:AddOption("Print to console",function()

local ply=LocalPlayer()
if!IsValid(ply)then return end

 ply:PrintMessage(HUD_PRINTTALK,strSound)
end)
MenuItem:SetImage("icon16/monitor_go.png")


MenuItem=Menu:AddOption("Print to Chat",function()

RunConsoleCommand("say",strSound)
end)
MenuItem:SetImage("icon16/group_go.png")

local len=#strSound
 if len>max_char_chat_count then
 MenuItem:SetTextColor(Disabled_Gray)
MenuItem.DoClick=function()end

 MenuItem:SetTooltip("The filepath ("..len.." chars) is too long to print in chat. It should be shorter than "..max_char_chat_count.." chars!")
end

 Menu:AddSpacer()


MenuItem=Menu:AddOption("Play",function()
PlaySound(strSound,nSoundVolume,nSoundPitch,strtype)
PlaySoundNoEffect()
end)
MenuItem:SetImage("icon16/control_play.png")


MenuItem=Menu:AddOption("Play without effects",function()
PlaySound()
PlaySoundNoEffect(strSound,strtype)
end)
MenuItem:SetImage("icon16/control_play_blue.png")

Menu:Open()
end

local function Infomenu(parent,node,SoundEmitter,nSoundVolume,nSoundPitch)
if!IsValid(node)then return end
 if!node.IsDataNode then return end

 local strNodeName=node:GetText()
local IsSoundNode=node.IsSoundNode

 if IsSoundNode then
 Sendmenu(strNodeName,SoundEmitter,nSoundVolume,nSoundPitch)
return
 end

 local Menu=DermaMenu()
local MenuItem


 MenuItem=Menu:AddOption("Copy to clipboard",function()
SetupClipboard(strNodeName)
end)
MenuItem:SetImage("icon16/page_paste.png")


MenuItem=Menu:AddOption("Print to console",function()

local ply=LocalPlayer()
if!IsValid(ply)then return end

 ply:PrintMessage(HUD_PRINTTALK,strNodeName)
end)
MenuItem:SetImage("icon16/monitor_go.png")


MenuItem=Menu:AddOption("Print to Chat",function()

RunConsoleCommand("say",strNodeName)
end)
MenuItem:SetImage("icon16/group_go.png")

local len=#strNodeName
 if len>max_char_chat_count then
 MenuItem:SetTextColor(Disabled_Gray)
MenuItem.DoClick=function()end

 MenuItem:SetTooltip("The filepath ("..len.." chars) is too long to print in chat. It should be shorter than "..max_char_chat_count.." chars!")
end

 Menu:Open()
end



local function SaveFilePath(panel,file)
if!IsValid(panel)then return end
 if panel.Soundemitter then return end

 panel:SetCookie("wire_soundfile",file)
end


local function CreateSoundBrowser(path,se)
local strSound=""
local nSoundVolume=1
 local nSoundPitch=100

 if IsValid(SoundBrowserPanel)then SoundBrowserPanel:Remove()end
 if IsValid(TabFileBrowser)then TabFileBrowser:Remove()end
 if IsValid(TabSoundPropertyList)then TabSoundPropertyList:Remove()end
 if IsValid(TabFavourites)then TabFavourites:Remove()end
 if IsValid(SoundInfoTree)then SoundInfoTree:Remove()end
 if IsValid(SoundInfoTreeRoot)then SoundInfoTreeRoot:Remove()end

 SoundBrowserPanel=vgui.Create("DFrame")
SoundBrowserPanel:SetPos(50,25)
SoundBrowserPanel:SetSize(1000,700)
SoundBrowserPanel:Center()

SoundBrowserPanel:SetMinWidth(700)
SoundBrowserPanel:SetMinHeight(400)

SoundBrowserPanel:SetSizable(true)
SoundBrowserPanel:SetDeleteOnClose(false)
SoundBrowserPanel:SetTitle("Sound Browser")
SoundBrowserPanel:SetVisible(false)
SoundBrowserPanel:SetCookieName("wire_sound_browser")

TabFileBrowser=vgui.Create("wire_filebrowser")
TabSoundPropertyList=vgui.Create("wire_soundpropertylist")
TabFavourites=vgui.Create("wire_listeditor")

TabFileBrowser:SetListSpeed(6)
TabFileBrowser:SetMaxItemsPerPage(200)

TabSoundPropertyList:SetListSpeed(100)
TabSoundPropertyList:SetMaxItems(400)

TabFavourites:SetListSpeed(40)
TabFavourites:SetMaxItems(512)

local BrowserTabs=vgui.Create("DPropertySheet")
BrowserTabs:DockMargin(5,5,5,5)
BrowserTabs:AddSheet("File Browser",TabFileBrowser,"icon16/folder.png",false,false,"Browse your sound folder.")
BrowserTabs:AddSheet("Sound Property Browser",TabSoundPropertyList,"icon16/table_gear.png",false,false,"Browse the sound properties.")
BrowserTabs:AddSheet("Favourites",TabFavourites,"icon16/star.png",false,false,"View your favourites.")

SoundInfoTree=vgui.Create("DTree")
SoundInfoTree:SetClickOnDragHover(false)
local oldClicktime=CurTime()
SoundInfoTree.DoClick=function(parent,node)
if!IsValid(parent)then return end
 if!IsValid(node)then return end
 parent:SetSelectedItem(node)

local Clicktime=CurTime()
if(Clicktime - oldClicktime)>0.3 then oldClicktime=Clicktime return end
 oldClicktime=Clicktime

 if!node.IsSoundNode then return end

 local file=node:GetText()
PlaySound(file,nSoundVolume,nSoundPitch)
PlaySoundNoEffect()
end
 SoundInfoTree.DoRightClick=function(parent,node)
if!IsValid(parent)then return end
 if!IsValid(node)then return end

 parent:SetSelectedItem(node)
Infomenu(parent,node,SoundEmitter,nSoundVolume,nSoundPitch)
end

 SoundInfoTree.OnNodeSelected=function(parent,node)
if!IsValid(parent)then return end
 if!IsValid(node)then return end

 local parentnode=node.ParentNode
 if!IsValid(parentnode)then
 node:SetExpanded(!node.m_bExpanded)
return
 end

 local tabsound=node.SubData
 if!tabsound then
 node:SetExpanded(!node.m_bExpanded)
return
 end

 parent:SetSelectedItem(node)
node:SetExpanded(!node.m_bExpanded)
end

 local SplitPanel=SoundBrowserPanel:Add("DHorizontalDivider")
SplitPanel:Dock(FILL)
SplitPanel:SetLeft(BrowserTabs)
SplitPanel:SetRight(SoundInfoTree)
SplitPanel:SetLeftWidth(770)
SplitPanel:SetLeftMin(500)
SplitPanel:SetRightMin(150)
SplitPanel:SetDividerWidth(3)

TabFileBrowser:SetRootName("sound")
TabFileBrowser:SetRootPath("sound")
TabFileBrowser:SetWildCard("GAME")
TabFileBrowser:SetFileTyps({"*.mp3","*.wav","*.ogg"})


local Columns=TabFileBrowser:AddColumns("Format","Size")
Columns[1]:SetFixedWidth(70)
Columns[1]:SetWide(70)
Columns[2]:SetFixedWidth(70)
Columns[2]:SetWide(70)

TabFileBrowser.LineData=function(self,id,relativePath,...)
if#relativePath>max_char_count then return nil,true end

 local nsize,strformat=GetFileInfos(relativePath)
if!nsize then return end

 local _,strsize=FormatSize(nsize,nduration)

return{strformat,strsize||"n/a"}
end

 TabFileBrowser.OnLineAdded=function(self,id,line,relativePath,...)

end

 TabFileBrowser.DoClick=function(parent,file)
SaveFilePath(SoundBrowserPanel,file)

strSound=file
 GenerateInfoTree(file)
end

 TabFileBrowser.DoDoubleClick=function(parent,file)
PlaySound(file,nSoundVolume,nSoundPitch)
PlaySoundNoEffect()
SaveFilePath(SoundBrowserPanel,file)

strSound=file
 end

 TabFileBrowser.DoRightClick=function(parent,file)
Sendmenu(file,SoundBrowserPanel.Soundemitter,nSoundVolume,nSoundPitch)
SaveFilePath(SoundBrowserPanel,file)

strSound=file
 GenerateInfoTree(file)
end


 TabSoundPropertyList.DoClick=function(parent,property)
SaveFilePath(SoundBrowserPanel,property)

strSound=property
 GenerateInfoTree(property)
end

 TabSoundPropertyList.DoDoubleClick=function(parent,property)
PlaySound(property,nSoundVolume,nSoundPitch)
PlaySoundNoEffect()
SaveFilePath(SoundBrowserPanel,property)

strSound=property
 end

 TabSoundPropertyList.DoRightClick=function(parent,property)
Sendmenu(property,SoundBrowserPanel.Soundemitter,nSoundVolume,nSoundPitch)
SaveFilePath(SoundBrowserPanel,property)

strSound=property
 GenerateInfoTree(property)
end

 file.CreateDir("soundlists")
TabFavourites:SetRootPath("soundlists")

TabFavourites.DoClick=function(parent,item,data)
if file.Exists("sound/"..item,"GAME")then
 TabFileBrowser:SetOpenFile(item)
end

 strSound=item
 GenerateInfoTree(item)
end

 TabFavourites.DoDoubleClick=function(parent,item,data)
if file.Exists("sound/"..item,"GAME")then
 TabFileBrowser:SetOpenFile(item)
end

 PlaySound(item,nSoundVolume,nSoundPitch)
PlaySoundNoEffect()
strSound=item
 end

 TabFavourites.DoRightClick=function(parent,item,data)
if file.Exists("sound/"..item,"GAME")then
 TabFileBrowser:SetOpenFile(item)
end

 Sendmenu(item,SoundBrowserPanel.Soundemitter,nSoundVolume,nSoundPitch)
strSound=item
 GenerateInfoTree(item)
end

 local ControlPanel=SoundBrowserPanel:Add("DPanel")
ControlPanel:DockMargin(0,5,0,0)
ControlPanel:Dock(BOTTOM)
ControlPanel:SetTall(60)
ControlPanel:SetPaintBackground(false)

local ButtonsPanel=ControlPanel:Add("DPanel")
ButtonsPanel:DockMargin(4,0,0,0)
ButtonsPanel:Dock(RIGHT)
ButtonsPanel:SetWide(250)
ButtonsPanel:SetPaintBackground(false)

local TunePanel=ControlPanel:Add("DPanel")
TunePanel:DockMargin(0,4,0,0)
TunePanel:Dock(LEFT)
TunePanel:SetWide(350)
TunePanel:SetPaintBackground(false)

local TuneVolumeSlider=TunePanel:Add("DNumSlider")
TuneVolumeSlider:DockMargin(2,0,0,0)
TuneVolumeSlider:Dock(TOP)
TuneVolumeSlider:SetText("Volume")
TuneVolumeSlider:SetDecimals(0)
TuneVolumeSlider:SetMinMax(0,100)
TuneVolumeSlider:SetValue(100)
TuneVolumeSlider.Label:SetWide(40)
TuneVolumeSlider.OnValueChanged=function(self,val)
nSoundVolume=val/ 100
 SetSoundVolume(nSoundVolume)
end

 local TunePitchSlider=TunePanel:Add("DNumSlider")
TunePitchSlider:DockMargin(2,0,0,0)
TunePitchSlider:Dock(BOTTOM)
TunePitchSlider:SetText("Pitch")
TunePitchSlider:SetDecimals(0)
TunePitchSlider:SetMinMax(0,255)
TunePitchSlider:SetValue(100)
TunePitchSlider.Label:SetWide(40)
TunePitchSlider.OnValueChanged=function(self,val)
nSoundPitch=val
 SetSoundPitch(nSoundPitch)
end

 local PlayStopPanel=ButtonsPanel:Add("DPanel")
PlayStopPanel:DockMargin(0,0,0,2)
PlayStopPanel:Dock(TOP)
PlayStopPanel:SetPaintBackground(false)

local PlayButton=PlayStopPanel:Add("DButton")
PlayButton:SetText("Play")
PlayButton:Dock(LEFT)
PlayButton:SetWide(PlayStopPanel:GetWide()/ 2 - 2)
PlayButton.DoClick=function()
PlaySound(strSound,nSoundVolume,nSoundPitch)
PlaySoundNoEffect()
end

 local StopButton=PlayStopPanel:Add("DButton")
StopButton:SetText("Stop")
StopButton:Dock(RIGHT)
StopButton:SetWide(PlayButton:GetWide())
StopButton.DoClick=function()
PlaySound()
PlaySoundNoEffect()
end

 local SoundemitterButton=ButtonsPanel:Add("DButton")
SoundemitterButton:SetText("Send to soundemitter")
SoundemitterButton:DockMargin(0,2,0,0)
SoundemitterButton:Dock(FILL)
SoundemitterButton:SetVisible(false)
SoundemitterButton.DoClick=function(btn)
SetupSoundemitter(strSound)
end

 local ClipboardButton=ButtonsPanel:Add("DButton")
ClipboardButton:SetText("Copy to clipboard")
ClipboardButton:DockMargin(0,2,0,0)
ClipboardButton:Dock(FILL)
ClipboardButton:SetVisible(false)
ClipboardButton.DoClick=function(btn)
SetupClipboard(strSound)
end

 local oldw=SoundBrowserPanel:GetSize()
SoundBrowserPanel.PerformLayout=function(self,...)
SoundemitterButton:SetVisible(self.Soundemitter)
ClipboardButton:SetVisible(!self.Soundemitter)

local w=self:GetWide()
local rightw=SplitPanel:GetLeftWidth()+w - oldw

 if rightw<SplitPanel:GetLeftMin()then
 rightw=SplitPanel:GetLeftMin()
end
 SplitPanel:SetLeftWidth(rightw)

local minw=w - SplitPanel:GetRightMin()+SplitPanel:GetDividerWidth()
if SplitPanel:GetLeftWidth()>minw then
 SplitPanel:SetLeftWidth(minw)
end

 PlayStopPanel:SetTall(ControlPanel:GetTall()/ 2 - 2)
PlayButton:SetWide(PlayStopPanel:GetWide()/ 2 - 2)
StopButton:SetWide(PlayButton:GetWide())

if self.Soundemitter then
 SoundemitterButton:SetTall(PlayStopPanel:GetTall()- 2)
else
 ClipboardButton:SetTall(PlayStopPanel:GetTall()- 2)
end

 oldw=self:GetSize()

DFrame.PerformLayout(self,...)
end

 SoundBrowserPanel.OnClose=function()
nSoundVolume=1
 nSoundPitch=100
 TuneVolumeSlider:SetValue(nSoundVolume*100)
TunePitchSlider:SetValue(nSoundPitch)
vgui.GetWorldPanel():SetWorldClicker(false)
PlaySound()
PlaySoundNoEffect()
end

 SoundBrowserPanel:InvalidateLayout(true)
end


local function OpenSoundBrowser(pl,cmd,args)
local path=args[1]
local se=args[2]

if!IsValid(SoundBrowserPanel)then
 CreateSoundBrowser(path,se)
end

 SoundBrowserPanel:SetVisible(true)
SoundBrowserPanel:MakePopup()
SoundBrowserPanel:InvalidateLayout(true)

vgui.GetWorldPanel():SetWorldClicker(true)

if!IsValid(TabFileBrowser)then return end


 WireLib.Timedcall(function(SoundBrowserPanel,TabFileBrowser,path,se)
if!IsValid(SoundBrowserPanel)then return end
 if!IsValid(TabFileBrowser)then return end

 local soundemitter=false
 if isstring(path)&&path~=""then
 soundemitter=true
 end

 local soundemitter=false
 if isstring(path)&&path~=""then
 soundemitter=true

 if tonumber(se)~=1 then
 soundemitter=false
 end
 end

 if tonumber(se)==1 then
 soundemitter=true
 end

 SoundBrowserPanel.Soundemitter=soundemitter
 SoundBrowserPanel:InvalidateLayout(true)

if!soundemitter then
 path=SoundBrowserPanel:GetCookie("wire_soundfile","")
end
 TabFileBrowser:SetOpenFile(path)
end,SoundBrowserPanel,TabFileBrowser,path,se)
end

concommand.Add("wire_sound_browser_open",OpenSoundBrowser)
