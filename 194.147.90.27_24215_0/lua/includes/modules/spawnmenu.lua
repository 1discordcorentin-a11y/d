-- oink.industries
-- lua source: lua/includes/modules/spawnmenu.lua

local spawnmenu_engine=spawnmenu

module("spawnmenu",package.seeall)

local g_ToolMenu={}
local CreationMenus={}
local PropTable={}
local PropTableCustom={}

local ActiveToolPanel=nil
local ActiveSpawnlistID=1000







function SetActiveControlPanel(pnl)
ActiveToolPanel=pnl
end

function ActiveControlPanel()
return ActiveToolPanel
end

function GetTools()
return g_ToolMenu
end

function GetToolMenu(name,label,icon)




if name=="Main"then name="AAAAAAA_Main"end

 label=label||name
 icon=icon||"icon16/wrench.png"

for k,v in ipairs(g_ToolMenu)do

 if v.Name==name then return v.Items end

 end

 local NewMenu={Name=name,Items={},Label=label,Icon=icon}
table.insert(g_ToolMenu,NewMenu)




table.SortByMember(g_ToolMenu,"Name",true)

return NewMenu.Items

end

function ClearToolMenus()

g_ToolMenu={}

end

function AddToolTab(strName,strLabel,Icon)

GetToolMenu(strName,strLabel,Icon)

end

function SwitchToolTab(id)

local Tab=g_SpawnMenu:GetToolMenu():GetToolPanel(id)
if!IsValid(Tab)||!IsValid(Tab.PropertySheetTab)then return end

 Tab.PropertySheetTab:DoClick()

end

function ActivateToolPanel(tabId,ctrlPnl,toolName)

local Tab=g_SpawnMenu:GetToolMenu():GetToolPanel(tabId)
if!IsValid(Tab)then return end

 spawnmenu.SetActiveControlPanel(ctrlPnl)

if ctrlPnl then
 Tab:SetActive(ctrlPnl)
end

 SwitchToolTab(tabId)

if toolName&&Tab.SetActiveToolText then
 Tab:SetActiveToolText(toolName)
end

end


function ActivateTool(strName,noCommand)


for tab,v in ipairs(g_ToolMenu)do
 for _,category in pairs(v.Items)do
 for _,item in pairs(category)do

 if istable(item)&&item.ItemName&&item.ItemName==strName then

 if!noCommand&&item.Command&&string.len(item.Command)>1 then
 RunConsoleCommand(unpack(string.Explode(" ",item.Command)))
end

 local cp=controlpanel.Get(strName)
if!cp:GetInitialized()then
 cp:FillViaTable({Text=item.Text,ControlPanelBuildFunction=item.CPanelFunction})
end

 ActivateToolPanel(tab,cp,strName)

return

 end

 end
 end
 end

end

function AddToolCategory(tab,RealName,PrintName)

local Menu=GetToolMenu(tab)


for k,v in ipairs(Menu)do

 if v.Text==PrintName then return end
 if v.ItemName==RealName then return end

 end

 table.insert(Menu,{Text=PrintName,ItemName=RealName})

end

function AddToolMenuOption(tab,category,itemname,text,command,controls,cpanelfunction,TheTable)

local Menu=GetToolMenu(tab)
local CategoryTable=nil

 for k,v in ipairs(Menu)do
 if v.ItemName&&v.ItemName==category then CategoryTable=v break end
 end


 if!CategoryTable then
 CategoryTable={Text="#".. category,ItemName=category}
table.insert(Menu,CategoryTable)
end

 TheTable=TheTable||{}

TheTable.ItemName=itemname
 TheTable.Text=text
 TheTable.Command=command
 TheTable.Controls=controls
 TheTable.CPanelFunction=cpanelfunction

 table.insert(CategoryTable,TheTable)


table.SortByMember(CategoryTable,"Text",true)

end






function AddCreationTab(strName,pFunction,pMaterial,iOrder,strTooltip)

iOrder=iOrder||1000

 pMaterial=pMaterial||"icon16/exclamation.png"

CreationMenus[ strName]={Function=pFunction,Icon=pMaterial,Order=iOrder,Tooltip=strTooltip}

end

function GetCreationTabs()

return CreationMenus

end

function SwitchCreationTab(id)

local tab=g_SpawnMenu:GetCreationMenu():GetCreationTab(id)
if!tab||!IsValid(tab.Tab)then return end

 tab.Tab:DoClick()

end






function GetPropTable()

return PropTable

end

function GetCustomPropTable()

return PropTableCustom

end

function AddPropCategory(strFilename,strName,tabContents,icon,id,parentid,needsapp)

PropTableCustom[ strFilename]={
name=strName,
contents=tabContents,
icon=icon,
id=id||ActiveSpawnlistID,
parentid=parentid||0,
needsapp=needsapp
}

if!id then ActiveSpawnlistID=ActiveSpawnlistID+1 end

end


function PopulateFromEngineTextFiles()



PropTable={}

spawnmenu_engine.PopulateFromTextFiles(function(strFilename,strName,tabContents,icon,id,parentid,needsapp)
PropTable[ strFilename]={
name=strName,
contents=tabContents,
icon=icon,
id=id,
parentid=parentid||0,
needsapp=needsapp
}
end)

end


function DoSaveToTextFiles(props)

spawnmenu_engine.SaveToTextFiles(props)

end


















local cp={}

function AddContentType(name,func)
cp[ name]=func
end

function GetContentType(name)

if!name then
 ErrorNoHaltWithStack("spawnmenu.GetContentType got an invalid value\n")
return
 end

 if!cp[ name]then

 cp[ name]=function()end
 Msg("spawnmenu.GetContentType( ",name," ) - not found!\n")

end

 return cp[ name]
end

function CreateContentIcon(type,parent,tbl)

local ctrlpnl=GetContentType(type)
if ctrlpnl then return ctrlpnl(parent,tbl)end

end
