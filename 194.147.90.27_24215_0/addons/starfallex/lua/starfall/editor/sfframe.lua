-- oink.industries
-- lua source: addons/starfallex/lua/starfall/editor/sfframe.lua






if!Derma_StringRequestNoBlur then

 function Derma_StringRequestNoBlur(...)
local f=math.max

 function math.max(...)
local ret=f(...)

for i=1,20 do
 local name,value=debug.getlocal(2,i)
if name=="Window"then
 value:SetBackgroundBlur(false)
break
 end
 end

 return ret
 end
 local ok,ret=xpcall(Derma_StringRequest,debug.traceback,...)
math.max=f

 if!ok then error(ret,0)end
 return ret
 end
end

local function Derma_QueryNoBlur(...)
local f=math.max

 function math.max(...)
local ret=f(...)

for i=1,20 do
 local name,value=debug.getlocal(2,i)
if name=="Window"then
 value:SetBackgroundBlur(false)
break
 end
 end

 return ret
 end
 local ok,ret=xpcall(Derma_Query,debug.traceback,...)
math.max=f

 if!ok then error(ret,0)end
 return ret
end

local Editor={}

local function GetTabHandler(name)
if name then return SF.Editor.TabHandlers[name]end
 local handler=SF.Editor.TabHandlers[SF.Editor.CurrentTabHandler:GetString()]
if!handler then
 local handlern
 for k,v in pairs(SF.Editor.TabHandlers)do if v.IsEditor then handlern,handler=k,v break end end
 if!handlern then error("No editors found!")end
 SF.Editor.CurrentTabHandler:SetString(handlern)
end
 return handler
end





Editor.SaveTabsVar=CreateClientConVar("sf_editor_savetabs","1",true,false)
Editor.OpenOldTabsVar=CreateClientConVar("sf_editor_openoldtabs","1",true,false)
Editor.WorldClickerVar=CreateClientConVar("sf_editor_worldclicker","0",true,false)
Editor.LayoutVar=CreateClientConVar("sf_editor_layout","0",true,false)
Editor.StartHelperUndocked=CreateClientConVar("sf_helper_startundocked","0",true,false)
Editor.EditorFileAutoReload=CreateClientConVar("sf_editor_file_auto_reload","0",true,false,"Controls the auto reload functionality of Starfall's Editor")
Editor.EditorFileAutoReloadInterval=CreateClientConVar("sf_editor_file_auto_reload_interval","1",true,false,"Controls the polling interval of the auto reload functionality of Starfall's Editor")

local defaultCode=[=[--@name Untitled
--@author
--@shared

--[[
Starfall Scripting Environment

StarfallEx Addon: https://github.com/thegrb93/StarfallEx
Documentation: http://thegrb93.github.io/StarfallEx

This default code can be edited via the 'default.txt' file
]]
]=]

function SF.DefaultCode()
if file.Exists("starfall/default.txt","DATA")then
 return file.Read("starfall/default.txt","DATA")
elseif file.Exists("starfall/default.lua","DATA")then
 return file.Read("starfall/default.lua","DATA")
else
 local code=string.gsub(defaultCode,"@author","@author "..string.gsub(LocalPlayer():Nick(),"[^%w%s%p_]",""))
file.Write("starfall/default.txt",code)
return code
 end
end

cvars.AddChangeCallback("sf_editor_layout",function()
timer.Simple(0,function()RunConsoleCommand("sf_editor_restart")end)
end)

Editor.CreatedFonts={}
local function createFont(name,fontName,size,antialiasing)
local fontTable=
{
font=fontName,
size=size,
weight=400,
antialias=antialiasing,
additive=false,
italic=false,
extended=true,
}
surface.CreateFont(name,fontTable)
fontTable.weight=800
 surface.CreateFont(name.."_Bold",fontTable)
fontTable.weight=400
 fontTable.italic=false
 surface.CreateFont(name.."_Italic",fontTable)

end
function Editor:GetFont(fontName,size,antialiasing)
if!fontName||fontName==""||!size then return end
 local name="sf_".. fontName .. "_".. size .. "_"..(antialiasing&&1||0)


if!self.CreatedFonts[name]then
 self.CreatedFonts[name]=true
 createFont(name,fontName,size,antialiasing)
timer.Simple(0,function()createFont(name,fontName,size,antialiasing)end)
end

 surface.SetFont(name)
local width,height=surface.GetTextSize("_")
return name,width,height
end




local invalid_filename_chars={
["*"]="",
["?"]="",
[">"]="",
["<"]="",
["|"]="",
["\\"]="",
['"']="",
[" "]="_",
}


function Editor:Init()

for _,v in pairs(self:GetChildren())do v:Remove()end
 self.Title=""
self.subTitle=""
self.LastClick=0
 self.GuiClick=0
 self.SimpleGUI=false
 self.Location=""
self.closePopups={}
self.reloadPopups={}

self.C={}
self.Components={}


SF.CvarCallback(Editor.EditorFileAutoReloadInterval,function(val)self:setFileAutoReloadInterval(val)end,"number")
SF.CvarCallback(Editor.EditorFileAutoReload,function(val)self:setFileAutoReload(val)end,"boolean")


self:LoadEditorSettings()

local fontTable={
font="default",
size=11,
weight=300,
antialias=false,
additive=false,
}
surface.CreateFont("E2SmallFont",fontTable)
self.logo=surface.GetTextureID("radon/starfall2")

self:InitComponents()


self:SetPaintBackgroundEnabled(false)
self:SetPaintBorderEnabled(false)

self:SetV(false)

self:InitShutdownHook()
end

local size=CreateClientConVar("sf_editor_size","800_600",true,false)
local pos=CreateClientConVar("sf_editor_pos","-1_-1",true,false)

function Editor:LoadEditorSettings()


local w,h=size:GetString():match("(%d+)_(%d+)")
w=tonumber(w)
h=tonumber(h)

self:SetSize(w,h)

local x,y=pos:GetString():match("(%-?%d+)_(%-?%d+)")
x=tonumber(x)
y=tonumber(y)

if x==-1&&y==-1 then
 self:Center()
else
 self:SetPos(x,y)
end

 if x<0||y<0||x+w>ScrW()||y+h>ScrH()then
 local width,height=math.min(surface.ScreenWidth()- 200,800),math.min(surface.ScreenHeight()- 200,620)
self:SetPos((surface.ScreenWidth()- width)/ 2,(surface.ScreenHeight()- height)/ 2)
self:SetSize(width,height)

self:SaveEditorSettings()
end
end

function Editor:SaveEditorSettings()

if!self.fs then
 local w,h=self:GetSize()
RunConsoleCommand("sf_editor_size",w .. "_".. h)

local x,y=self:GetPos()
RunConsoleCommand("sf_editor_pos",x .. "_".. y)
end
end
function Editor:Paint(w,h)
draw.RoundedBox(0,0,0,w,h,SF.Editor.colors.dark)
end
function Editor:PaintOver()
local w,h=self:GetSize()

surface.SetFont("SFTitle")
surface.SetTextColor(255,255,255,255)
surface.SetTextPos(10,6)
surface.DrawText(self.Title .. self.subTitle)





surface.SetDrawColor(255,255,255,255)
surface.SetTextPos(0,0)
surface.SetFont("Default")
return true
end

function Editor:PerformLayout()
local w,h=self:GetSize()

for i=1,#self.Components do
 local c=self.Components[i]
local c_x,c_y,c_w,c_h=c.Bounds.x,c.Bounds.y,c.Bounds.w,c.Bounds.h
 if c_x<0 then c_x=w+c_x end
 if c_y<0 then c_y=h+c_y end
 if c_w<0 then c_w=w+c_w - c_x end
 if c_h<0 then c_h=h+c_h - c_y end
 c:SetPos(c_x,c_y)
c:SetSize(c_w,c_h)
end
end

function Editor:OnMousePressed(mousecode)
if mousecode~=107 then return end
 if!self.pressed then
 self.pressed=true
 self.p_x,self.p_y=self:GetPos()
self.p_w,self.p_h=self:GetSize()
self.p_mx=gui.MouseX()
self.p_my=gui.MouseY()
self.p_mode=self:GetMode()
if self.p_mode=="drag"then
 if self.GuiClick>CurTime()- 0.4 then
 self:Fullscreen()
self.pressed=false
 self.GuiClick=0
 else
 self.GuiClick=CurTime()
end
 end
 end
end

function Editor:OnMouseReleased(mousecode)
if mousecode~=107 then return end
 self.pressed=false
end

function Editor:Think()
if self.fs then return end
 if self.pressed then
 if!input.IsMouseDown(MOUSE_LEFT)then
 self.pressed=false
 end
 local movedX=gui.MouseX()- self.p_mx
 local movedY=gui.MouseY()- self.p_my
 if self.p_mode=="drag"then
 local x=self.p_x+movedX
 local y=self.p_y+movedY
 if x<10&&x>-10 then x=0 end
 if y<10&&y>-10 then y=0 end
 if x+self.p_w<surface.ScreenWidth()+10&&x+self.p_w>surface.ScreenWidth()- 10 then x=surface.ScreenWidth()- self.p_w end
 if y+self.p_h<surface.ScreenHeight()+10&&y+self.p_h>surface.ScreenHeight()- 10 then y=surface.ScreenHeight()- self.p_h end
 self:SetPos(x,y)
end
 if self.p_mode=="sizeBR"then
 local w=self.p_w+movedX
 local h=self.p_h+movedY
 if self.p_x+w<surface.ScreenWidth()+10&&self.p_x+w>surface.ScreenWidth()- 10 then w=surface.ScreenWidth()- self.p_x end
 if self.p_y+h<surface.ScreenHeight()+10&&self.p_y+h>surface.ScreenHeight()- 10 then h=surface.ScreenHeight()- self.p_y end
 if w<300 then w=300 end
 if h<200 then h=200 end
 self:SetSize(w,h)
end
 if self.p_mode=="sizeR"then
 local w=self.p_w+movedX
 if w<300 then w=300 end
 self:SetWide(w)
end
 if self.p_mode=="sizeB"then
 local h=self.p_h+movedY
 if h<200 then h=200 end
 self:SetTall(h)
end
 end
 if!self.pressed then
 local cursor="arrow"
local mode=self:GetMode()
if mode=="sizeBR"then cursor="sizenwse"
elseif mode=="sizeR"then cursor="sizewe"
elseif mode=="sizeB"then cursor="sizens"
end
 if cursor~=self.cursor then
 self.cursor=cursor
 self:SetCursor(self.cursor)
end
 end

 local x,y=self:GetPos()
local w,h=self:GetSize()

if w<518 then w=518 end
 if h<200 then h=200 end
 if x<0 then x=0 end
 if y<0 then y=0 end
 if x+w>surface.ScreenWidth()then x=surface.ScreenWidth()- w end
 if y+h>surface.ScreenHeight()then y=surface.ScreenHeight()- h end
 if y<0 then y=0 end
 if x<0 then x=0 end
 if w>surface.ScreenWidth()then w=surface.ScreenWidth()end
 if h>surface.ScreenHeight()then h=surface.ScreenHeight()end

 self:SetPos(x,y)
self:SetSize(w,h)
end



function Editor:Fullscreen()
if self.fs then
 self:SetPos(self.preX,self.preY)
self:SetSize(self.preW,self.preH)
self.fs=false
 else
 self.preX,self.preY=self:GetPos()
self.preW,self.preH=self:GetSize()
self:SetPos(0,0)
self:SetSize(surface.ScreenWidth(),surface.ScreenHeight())
self.fs=true
 end
end

function Editor:GetMode()
local x,y=self:GetPos()
local w,h=self:GetSize()
local ix=gui.MouseX()- x
 local iy=gui.MouseY()- y

 if ix<0||ix>w||iy<0||iy>h then return end
 if iy<22 then
 return "drag"
end
 if iy>h - 10 then
 if ix>w - 20 then return "sizeBR"end
 return "sizeB"
end
 if ix>w - 10 then
 if iy>h - 20 then return "sizeBR"end
 return "sizeR"
end
end

function Editor:AddComponent(panel,x,y,w,h)
assert(!panel.Bounds)
panel.Bounds={x=x,y=y,w=w,h=h}
self.Components[#self.Components+1]=panel
 return panel
end

local function extractNameFromCode(str)
str=string.match(str,"%-%-@name[^\r\n]*")
if str==nil then return nil end
 return string.match(str,"%-%-@name%s+(.+)")
end

local function getPreferredTitles(Line,code)
local title
 local tabtext

 local str=Line
 if str&&str~=""then
 title=str
 tabtext=str
 end

 local str=extractNameFromCode(code)
if str&&str~=""then
 if!title then
 title=str
 end
 tabtext=str
 end

 return title,tabtext
end

function Editor:GetLastTab()return self.LastTab end

function Editor:SetLastTab(Tab)self.LastTab=Tab end

function Editor:GetActiveTab()
local tab=self.C.TabHolder:GetActiveTab()
if tab then return tab end
 self:CreateTab()
return self.C.TabHolder:GetActiveTab()
end

function Editor:GetNumTabs()return#self.C.TabHolder.Items end

function Editor:UpdateTabText(tab,title)

local ed=tab.content
 local _,text=getPreferredTitles(ed.chosenfile,ed.GetCode&&ed:GetCode()||"")

title=title||ed.DefaultTitle
 local tabtext=title||text
 tab:SetToolTip(ed.chosenfile)
tabtext=tabtext||"Generic"
if!ed:IsSaved()&&tabtext:sub(-1)~="*"then
 tabtext=tabtext.." *"
end

 if tab:GetText()~=tabtext then
 tab:SetText(tabtext)
self.C.TabHolder.tabScroller:InvalidateLayout()
end
end
function Editor:SetActiveTab(val)
if self:GetActiveTab()==val then
 self:RequestFocus()
val:GetPanel():RequestFocus()
return
 end
 self:SetLastTab(self:GetActiveTab())
if isnumber(val)then
 self.C.TabHolder:SetActiveTab(self.C.TabHolder.Items[val].Tab)
self:GetCurrentTabContent():RequestFocus()
elseif val&&val:IsValid()then
 self.C.TabHolder:SetActiveTab(val)
val:GetPanel():RequestFocus()
end
 self:Validate()


local title=getPreferredTitles(self:GetChosenFile(),self:GetCode())

if title then self:SubTitle("Editing: ".. title)else self:SubTitle()end
 self:UpdateTabText(self:GetActiveTab())
end

function Editor:GetActiveTabIndex()
local tab=self:GetActiveTab()
for k,v in pairs(self.C.TabHolder.Items)do
 if tab==v.Tab then
 return k
 end
 end
 return -1
end





function Editor:GetTabIndexByFilePath(filepath)
for i=1,self:GetNumTabs()do
 if self:GetTabContent(i).chosenfile==filepath then
 return i,true
 end
 end
 return -1,false
end

function Editor:SetActiveTabIndex(index)
if!self.C.TabHolder.Items[index]then return end
 local tab=self.C.TabHolder.Items[index].Tab

 if!tab then return end

 self:SetActiveTab(tab)
end

local old
function Editor:FixTabFadeTime()
if old~=nil then return end
 local old=self.C.TabHolder:GetFadeTime()
self.C.TabHolder:SetFadeTime(0)
timer.Simple(old,function()self.C.TabHolder:SetFadeTime(old)old=nil end)
end

function Editor:CreateTab(forcedTabHandler)
local th=GetTabHandler(forcedTabHandler)
local content=vgui.Create(th.ControlName)
content.parentpanel=self
 content.GetTabHandler=function()return th end
 content.IsSaved=function(self)return(!th.IsEditor)||self:GetCode()==self.savedCode||self:GetCode()==SF.DefaultCode()||self:GetCode()==""end
 local sheet=self.C.TabHolder:AddSheet("",content)
sheet.Tab.content=content

 sheet.Tab.Paint=function(button,w,h)

if button.Hovered then
 draw.RoundedBox(0,0,0,w-1,h,button.backgroundHoverCol||SF.Editor.colors.med)
else
 draw.RoundedBox(0,0,0,w-1,h,button.backgroundCol||SF.Editor.colors.meddark)
end

 end

 sheet.Tab.GetTabHeight=function()return 20 end

 content.DefaultTitle=th.DefaultTitle
 content.UpdateTitle=function(_,text)
return self:UpdateTabText(sheet.Tab,text)
end
 content.CloseTab=function(_,text)
return self:CloseTab(sheet.Tab,true)
end
 local _old=sheet.Tab.OnMousePressed
 sheet.Tab.OnMousePressed=function(pnl,keycode,...)
if keycode==MOUSE_MIDDLE then

 self:CloseTab(pnl)
return
 elseif keycode==MOUSE_RIGHT then
 local menu=DermaMenu()
menu:AddOption("Close",function()

self:CloseTab(pnl)
end)
menu:AddOption("Close all others",function()
self:FixTabFadeTime()
self:SetActiveTab(pnl)
for i=self:GetNumTabs(),1,-1 do
 if self.C.TabHolder.Items[i]~=sheet then
 self:CloseTab(i)
end
 end
 end)
if th.IsEditor then
 menu:AddSpacer()
menu:AddOption("Save",function()
self:FixTabFadeTime()
local old=self:GetLastTab()
local active=self:GetActiveTab()
self:SetActiveTab(pnl)
self:SaveFile(self:GetChosenFile(),false,false,function(strTextOut)
self:SetActiveTab(pnl)
self:SaveFile(strTextOut,false,false)
self:SetActiveTab(active)
self:SetLastTab(old)
end)
self:SetActiveTab(active)
self:SetLastTab(old)
end)
menu:AddOption("Save As",function()
self:FixTabFadeTime()
local old=self:GetLastTab()
local active=self:GetActiveTab()
self:SaveFile(self:GetChosenFile(),false,true,function(strTextOut)
self:SetActiveTab(pnl)
self:SaveFile(strTextOut,false,false)
self:SetActiveTab(active)
self:SetLastTab(old)
end)
end)
menu:AddOption("Reload",function()
self:FixTabFadeTime()
local old=self:GetLastTab()
local active=self:GetActiveTab()
self:SetActiveTab(pnl)
self:LoadFile(content.chosenfile,false)
self:SetActiveTab(active)
self:SetLastTab(old)
end)
menu:AddSpacer()
menu:AddOption("Copy file path to clipboard",function()
if content.chosenfile&&content.chosenfile~=""then
 SetClipboardText(content.chosenfile)
end
 end)
menu:AddOption("Copy all file paths to clipboard",function()
local str=""
for i=1,self:GetNumTabs()do
 local chosenfile=self:GetTabContent(i).chosenfile
 if chosenfile&&chosenfile~=""then
 str=str .. chosenfile .. ";"
end
 end
 str=str:sub(1,-2)
SetClipboardText(str)
end)
end
 menu:Open()
menu:AddSpacer()
if th.RegisterTabMenu then
 th:RegisterTabMenu(menu,content)
end
 return
 end
 _old(pnl,keycode,...)

self:SetActiveTab(pnl)
end
 if content.GetTabHandler().IsEditor then
 content.OnTextChanged=function()
self:UpdateTabText(sheet.Tab)
end
 content.OnShortcut=function(_,code,shift)
if code==KEY_S then
 self:SaveFile(self:GetChosenFile(),false,shift)
self:Validate()
end
 end
 end
 content:RequestFocus()

self:OnTabCreated(sheet)

return sheet
end

function Editor:OnTabCreated(sheet)end



function Editor:GetNextAvailableTab()
local activetab=self:GetActiveTab()
for k,v in pairs(self.C.TabHolder.Items)do
 if v.Tab&&v.Tab:IsValid()&&v.Tab~=activetab then
 return v.Tab
 end
 end
end

function Editor:NewTab()
self:OpenCode(nil,SF.DefaultCode(),nil,true)
end

function Editor:CloseTab(_tab,dontask)
local activetab,sheetindex
 if _tab then
 if isnumber(_tab)then
 local temp=self.C.TabHolder.Items[_tab]
if temp then
 activetab=temp.Tab
 sheetindex=_tab
 else
 return
 end
 else
 activetab=_tab

 for k,v in pairs(self.C.TabHolder.Items)do
 if activetab==v.Tab then
 sheetindex=k
 break
 end
 end
 end
 else
 activetab=self:GetActiveTab()

for k,v in pairs(self.C.TabHolder.Items)do
 if activetab==v.Tab then
 sheetindex=k
 break
 end
 end
 end

 if!IsValid(activetab)then return end

 local ed=activetab:GetPanel()
if!ed:IsSaved()&&!dontask&&!ed.IsOnline then

 local popup=self.closePopups[activetab]
if!IsValid(popup)then
 local newPopup=SF.Editor.Query("Unsaved changes!",string.format("Do you want to close <color=255,30,30>%q</color> ?",activetab:GetText()),"Close",function()
self:CloseTab(activetab,true)
self.closePopups[activetab]=nil
 end,"Cancel",function()
self.closePopups[activetab]=nil
 end)
self.closePopups[activetab]=newPopup
 end

 if IsValid(popup)then
 popup:Center()
popup:MakePopup()
end

 return
 end

 self:SaveTabs()


local tabscroller_sheetindex
 for k,v in pairs(self.C.TabHolder.tabScroller.Panels)do
 if v==activetab then
 tabscroller_sheetindex=k
 break
 end
 end

 self:FixTabFadeTime()

if activetab==self:GetActiveTab()then
 if self:GetLastTab()&&self:GetLastTab():IsValid()then
 if activetab==self:GetLastTab()then
 local othertab=self:GetNextAvailableTab()
if othertab&&othertab:IsValid()then
 self:SetActiveTab(othertab)
self:SetLastTab()
else
 self:NewTab()
end
 else
 self:SetActiveTab(self:GetLastTab())
self:SetLastTab()
end
 else
 local othertab=self:GetNextAvailableTab()
if othertab&&othertab:IsValid()then
 self:SetActiveTab(othertab)
else
 self.C.TabHolder:InvalidateLayout()
self:NewTab()
end
 end
 end

 self:OnTabClosed(activetab)

activetab:GetPanel():Remove()
activetab:Remove()
table.remove(self.C.TabHolder.Items,sheetindex)
table.remove(self.C.TabHolder.tabScroller.Panels,tabscroller_sheetindex)

self.C.TabHolder.tabScroller:InvalidateLayout()
local w,h=self.C.TabHolder:GetSize()
self.C.TabHolder:SetSize(w+1,h)
end

function Editor:OnTabClosed(sheet)end




function Editor:InitComponents()
self.Components={}
self.C={}

local function PaintFlatButton(panel,w,h)
if!(panel:IsHovered()||panel:IsDown())then return end
 derma.SkinHook("Paint","Button",panel,w,h)
end

 local DMenuButton=vgui.RegisterTable({
Init=function(panel)
panel:SetText("")
panel:SetSize(24,20)
panel:Dock(LEFT)
end,
Paint=PaintFlatButton,
DoClick=function(panel)
local name=panel:GetName()
local f=name&&name~=""&&self[name]||nil
 if f then f(self)end
 end
},"DButton")

self.C.ButtonHolder=self:AddComponent(vgui.Create("DPanel",self),-400-4,4,400,22)
self.C.ButtonHolder.Paint=function()end


 self.C.Close=vgui.Create("StarfallButton",self.C.ButtonHolder)



self.C.Divider=vgui.Create("DHorizontalDivider",self)

self.C.Browser=vgui.Create("StarfallFileBrowser",self.C.Divider)
self.C.Browser:Dock(NODOCK)

self.C.MainPane=vgui.Create("DPanel",self.C.Divider)
self.C.Menu=vgui.Create("DPanel",self.C.MainPane)
self.C.Val=vgui.Create("Button",self.C.MainPane)
self.C.TabHolder=vgui.Create("DPropertySheet",self.C.MainPane)
self.C.TabHolder.tabScroller:MakeDroppable("sf_tab")
self.C.TabHolder.tabScroller:SetUseLiveDrag(true)

self.C.TabHolder.Paint=DoNothing

 self.C.Btoggle=vgui.CreateFromTable(DMenuButton,self.C.Menu)
self.C.Sav=vgui.CreateFromTable(DMenuButton,self.C.Menu)
self.C.SavAs=vgui.CreateFromTable(DMenuButton,self.C.Menu)
self.C.NewTab=vgui.CreateFromTable(DMenuButton,self.C.Menu,"NewTab")
self.C.CloseTab=vgui.CreateFromTable(DMenuButton,self.C.Menu,"CloseTab")
self.C.Reload=vgui.CreateFromTable(DMenuButton,self.C.Menu)

self.C.Inf=vgui.CreateFromTable(DMenuButton,self.C.Menu)
self.C.ConBut=vgui.CreateFromTable(DMenuButton,self.C.Menu)

self.C.Credit=self:AddComponent(vgui.Create("DTextEntry",self),-160,52,150,200)


if Editor.LayoutVar:GetInt()==1 then
 self.C.Divider:SetRight(self.C.Browser)
self.C.Divider:SetLeft(self.C.MainPane)
else
 self.C.Divider:SetLeft(self.C.Browser)
self.C.Divider:SetRight(self.C.MainPane)
end
 self.C.Divider:Dock(FILL)
self.C.Divider:SetDividerWidth(4)
self.C.Divider:SetCookieName("sf_editor_divider")
self.C.Divider:SetLeftMin(0)

local DoNothing=function()end
 self.C.MainPane.Paint=DoNothing


 self.C.Menu:Dock(TOP)
self.C.TabHolder:Dock(FILL)
self.C.TabHolder.tabScroller:DockMargin(0,0,3,0)
self.C.TabHolder.tabScroller:SetOverlap(-1)
self.C.TabHolder:SetPadding(0)
self.C.Menu.Paint=function(_,w,h)
draw.RoundedBox(0,0,0,w,h,Color(234,234,234))
end
 self.C.TabHolder.tabScroller:SetPaintBackgroundEnabled(false)
self.C.TabHolder:SetPaintBackgroundEnabled(false)

self.C.Val:Dock(BOTTOM)

self.C.Menu:SetHeight(24)
self.C.Menu:DockPadding(2,2,2,2)
self.C.Val:SetHeight(22)

self.C.Close:SetText("Close")
self.C.Close:DockMargin(10,0,0,0)
self.C.Close:Dock(RIGHT)
self.C.Close.DoClick=function(btn)self:Close()end

 self.C.ConBut:SetImage("icon16/cog.png")
self.C.ConBut:Dock(RIGHT)
self.C.ConBut:SetText("")
self.C.ConBut.Paint=PaintFlatButton
 self.C.ConBut.DoClick=function()
self:OpenTabOnlyOnce("settings")
end

 self.C.Inf:SetImage("icon16/information.png")
self.C.Inf:Dock(RIGHT)
self.C.Inf.Paint=PaintFlatButton
 self.CreditCount=0
 self.C.Inf.DoClick=function(btn)
self.C.Credit:SetVisible(!self.C.Credit:IsVisible())
self.CreditCount=self.CreditCount+1

 if self.CreditCount==6 then

 http.Fetch("https://api.github.com/repos/thegrb93/StarfallEx/contributors",
function(body,len,headers,code)
local data=util.JSONToTable(body)

local awesomePeople="List of awesome people that contributed to StarfallEx:\n"
 for k,v in ipairs(data)do
 if v.login~="web-flow"then
 awesomePeople=awesomePeople .. "\n".. v.login
 end
 end
 awesomePeople=awesomePeople .. "\n \nThanks!"
SF.Editor.openWithCode("Awesome people!",awesomePeople)

end,
function(error)
end
)

end

 end

 self.C.Sav:SetImage("icon16/disk.png")
self.C.Sav.DoClick=function(button)self:SaveFile(self:GetChosenFile())end
 self.C.Sav:SetToolTip("Save")

self.C.SavAs:SetImage("icon16/disk_multiple.png")
self.C.SavAs:SetToolTip("Save As")
self.C.SavAs.DoClick=function(button)self:SaveFile(self:GetChosenFile(),false,true)end

 self.C.NewTab:SetImage("icon16/page_white_add.png")
self.C.NewTab.DoClick=function(button)self:NewTab()end
 self.C.NewTab:SetToolTip("New tab")

self.C.CloseTab:SetImage("icon16/page_white_delete.png")
self.C.CloseTab.DoClick=function(button)
self:CloseTab()
end
 self.C.CloseTab:SetToolTip("Close tab")

self.C.Reload:SetImage("icon16/page_refresh.png")
self.C.Reload:SetToolTip("Refresh file")
self.C.Reload.DoClick=function(button)
self:ReloadFile(self:GetChosenFile(),true)
end

 self.C.Browser.tree.OnNodeSelected=function(tree,node)
if node.FileURL then
 SF.AddNotify(LocalPlayer(),"Downloading example..","GENERIC",4,"DRIP2")
http.Fetch(node.FileURL,
function(body,len,headers,code)
self:Open(node:GetText(),body,false)
self:GetActiveTab():GetPanel().IsOnline=true
 end,
function(err)
SF.AddNotify(LocalPlayer(),"There was a problem in downloading example.","ERROR",7,"ERROR1")
end)
end
 if!node:GetFileName()||!(string.GetExtensionFromFilename(node:GetFileName())=="txt"||string.GetExtensionFromFilename(node:GetFileName())=="lua")then return end
 self:Open(node:GetFileName(),nil,false)
end

 self.C.Val:SetText(" Click to validate...")
self.C.Val.UpdateColours=function(button,skin)
return button:SetTextStyleColor(skin.Colours.Button.Down)
end
 self.C.Val.SetBGColor=function(button,r,g,b,a)
self.C.Val.bgcolor=Color(r,g,b,a)
end
 self.C.Val.bgcolor=Color(255,255,255)
self.C.Val.Paint=function(button)
local w,h=button:GetSize()
draw.RoundedBox(1,0,0,w,h,button.bgcolor)
if button.Hovered then draw.RoundedBox(0,1,1,w - 2,h - 2,Color(0,0,0,128))end
 end
 self.C.Val.OnMousePressed=function(panel,btn)
if btn==MOUSE_RIGHT then
 local menu=DermaMenu()
menu:AddOption("Copy to clipboard",function()
SetClipboardText(self.C.Val:GetValue():sub(4))
end)
menu:Open()
else
 self:Validate(true)
end
 end
 self.C.Btoggle:SetImage("icon16/application_side_contract.png")
function self.C.Btoggle.DoClick(button)
if button.hide then
 self.C.Divider:LoadCookies()
else
 self.C.Divider:SetLeftWidth(0)
end
 self.C.Divider:InvalidateLayout()
button:InvalidateLayout()
end

 local oldBtoggleLayout=self.C.Btoggle.PerformLayout
 function self.C.Btoggle.PerformLayout(button)
oldBtoggleLayout(button)
if self.C.Divider:GetLeftWidth()>0 then
 button.hide=false
 button:SetImage("icon16/application_side_contract.png")
else
 button.hide=true
 button:SetImage("icon16/application_side_expand.png")
end
 end

 self.C.Credit:SetTextColor(Color(0,0,0,255))
self.C.Credit:SetText("\t\tCREDITS\n\n\tEditor by: \tSyranide and Shandolum\n\n\tTabs (and more) added by Divran.\n\n\tFixed for GMod13 By Ninja101\n\n\tModified for starfall by D.ツ")
self.C.Credit:SetMultiline(true)
self.C.Credit:SetVisible(false)
self.C.Credit:SetEditable(false)
end

function Editor:GetSettings()

local categories={}
local function AddCategory(panel,name,icon,description)
if!name then return end
 categories[name]={
panel=panel,
icon=icon,
description=description
}
end


 local label
 local dlist=vgui.Create("DPanelList")
dlist.Paint=function()end
 dlist:EnableVerticalScrollbar(true)

label=vgui.Create("DLabel")
dlist:AddItem(label)
label:SetText("Current Editor:")
label:SizeToContents()

local box=vgui.Create("DComboBox")
dlist:AddItem(box)
box:SetValue(SF.Editor.CurrentTabHandler:GetString())
box.OnSelect=function(self,index,value,data)
value=value:gsub(" %b()","")
RunConsoleCommand("sf_editor_tab_editor",value)
RunConsoleCommand("sf_editor_restart")
end

 for k,v in pairs(SF.Editor.TabHandlers)do
 if v.IsEditor then
 local description=v.Description&&" ( "..v.Description.." )"||"Addon"
box:AddChoice(k..description)
end
 end


 label=vgui.Create("DLabel")
dlist:AddItem(label)
label:SetText("\nOther settings:")
label:SizeToContents()

local SaveTabsOnClose=vgui.Create("DCheckBoxLabel")
dlist:AddItem(SaveTabsOnClose)
SaveTabsOnClose:SetConVar("sf_editor_savetabs")
SaveTabsOnClose:SetText("Save tabs on close")
SaveTabsOnClose:SizeToContents()
SaveTabsOnClose:SetTooltip("Save the currently opened tab file paths on shutdown.\nOnly saves tabs whose files are saved.")

local OpenOldTabs=vgui.Create("DCheckBoxLabel")
dlist:AddItem(OpenOldTabs)
OpenOldTabs:SetConVar("sf_editor_openoldtabs")
OpenOldTabs:SetText("Open old tabs on load")
OpenOldTabs:SizeToContents()
OpenOldTabs:SetTooltip("Open the tabs from the last session on load.\nOnly tabs whose files were saved before disconnecting from the server are stored.")

local WorldClicker=vgui.Create("DCheckBoxLabel")
dlist:AddItem(WorldClicker)
WorldClicker:SetConVar("sf_editor_worldclicker")
WorldClicker:SetText("Enable Clicking Outside Editor")
WorldClicker:SizeToContents()
function WorldClicker.OnChange(pnl,bVal)
self:GetParent():SetWorldClicker(bVal)
end

 local UndockHelper=vgui.Create("DCheckBoxLabel")
dlist:AddItem(UndockHelper)
UndockHelper:SetConVar("sf_helper_startundocked")
UndockHelper:SetText("Undock helper on open")
UndockHelper:SizeToContents()

local EditorFileAutoReloadCheckbox=vgui.Create("DCheckBoxLabel")
dlist:AddItem(EditorFileAutoReloadCheckbox)
EditorFileAutoReloadCheckbox:SetConVar(Editor.EditorFileAutoReload:GetName())
EditorFileAutoReloadCheckbox:SetText("Auto reload files")
EditorFileAutoReloadCheckbox:SizeToContents()

AddCategory(dlist,"Editor","icon16/application_side_tree.png","Options for the editor itself.")


local perms=SF.Editor.createGlobalPermissionsPanel(true,false)
AddCategory(perms,"Permissions [Client]","icon16/tick.png","Permission settings.")


if LocalPlayer():IsSuperAdmin()then
 local perms=SF.Editor.createGlobalPermissionsPanel(false,true)
AddCategory(perms,"Permissions [Server]","icon16/tick.png","Permission settings.")
end

 local themesPanel=self:CreateThemesPanel()
themesPanel:Refresh()


AddCategory(themesPanel,"Themes","icon16/page_white_paintbrush.png","Theme settings.")


for k,v in pairs(SF.Editor.TabHandlers)do
 if v.RegisterSettings&&(!v.IsEditor||(v.IsEditor&&SF.Editor.CurrentTabHandler:GetString()==k))then
 AddCategory(v:RegisterSettings())
end
 end

 return categories
end

function Editor:CreateThemesPanel()


local panel=vgui.Create("DPanelList")
panel:Dock(FILL)
panel:DockMargin(4,8,4,4)
panel.Paint=function()end



 local label=vgui.Create("DLabel")
panel:AddItem(label)
label:DockMargin(0,0,0,0)
label:SetText("Starfall editor supports TextMate themes.\n"..
 "You can import them by pressing \"Add\" button.\n")
label:SetWrap(true)



local themeList=vgui.Create("DListView")
panel:AddItem(themeList)
themeList:SetMultiSelect(false)
themeList:AddColumn("Theme")
themeList:AddColumn("")
themeList:SetHeight(300)

function themeList:Populate()
themeList:Clear()

local curTheme=SF.Editor.Themes.ThemeConVar:GetString()

for k,v in pairs(SF.Editor.Themes.Themes)do
 local rowPanel=themeList:AddLine(v.Name,v.Version==SF.Editor.Themes.Version&&""||"Not compatible!")
rowPanel.theme=k

 if k==curTheme then
 themeList:SelectItem(rowPanel)
end
 end

 function themeList:OnRowSelected(index,rowPanel)
SF.Editor.Themes.SwitchTheme(rowPanel.theme)
end
 end

 themeList:Populate()



local btnPanel=vgui.Create("EditablePanel")
panel:AddItem(btnPanel)
btnPanel:SetHeight(24)



local addBtn=btnPanel:Add("StarfallButton")
addBtn:SetText("Add")
addBtn:Dock(LEFT)
addBtn:DockMargin(0,2,2,2)
function addBtn:DoClick()
local menu=DermaMenu()

menu:AddOption("From URL",function()
Derma_StringRequestNoBlur("Load theme from URL","Paste the URL to a TextMate theme to the text box",
"",function(text)
http.Fetch(text,function(body)
local parsed,strId,error=SF.Editor.Themes.ParseTextMate(body)

if!parsed then
 Derma_Message("A problem occurred during parsing the XML file: ".. error,"SF Themes","Close")
return
 end

 print("Added theme with id ".. strId)

SF.Editor.Themes.AddTheme(strId,parsed)

themeList:Populate()
end,function(err)
Derma_Message("Downloading the theme failed! Error: ".. err,"SF Themes","Close")
end)
end)
end)

menu:AddOption("From text",function()
local window=Derma_StringRequestNoBlur("Load theme from text","Paste the contents of a TextMate theme file below",
"",function(text)
local parsed,strId,error=SF.Editor.Themes.ParseTextMate(text)

if!parsed then
 Derma_Message("A problem occurred during parsing the XML file: ".. error,"SF Themes","Close")
return
 end

 print("Added theme with id ".. strId)

SF.Editor.Themes.AddTheme(strId,parsed)

themeList:Populate()
end)



for k1,v1 in pairs(window:GetChildren())do
 for k2,v2 in pairs(v1:GetChildren())do
 if v2:GetName()=="DTextEntry"then
 v2:SetMultiline(true)
v2:SetHeight(30)
break
 end
 end
 end
 end)

menu:Open()
end



 local removeBtn=btnPanel:Add("StarfallButton")
removeBtn:SetText("Remove")
removeBtn:Dock(FILL)
removeBtn:DockMargin(0,2,2,2)
function removeBtn:DoClick()
local lineId=themeList:GetSelectedLine()

if!lineId then
 return
 end

 local rowPanel=themeList:GetLine(lineId)

if rowPanel.theme=="default"then
 Derma_Message("You can't remove the default theme!","SF Themes","Close")
return
 end

 SF.Editor.Themes.RemoveTheme(rowPanel.theme)

themeList:Populate()
end

 function btnPanel:PerformLayout()
label:SizeToContents()
addBtn:SetWidth(btnPanel:GetWide()/ 2)
end

 local label=vgui.Create("DLabel")
panel:AddItem(label)
label:DockMargin(0,0,0,0)
label:SetFont("SFTitle")
label:SetColor(Color(255,32,32))
label:SetText("If your theme doesn't work or looks different than it should you can report it by clicking on this text.")
label:SetWrap(true)
label.DoClick=function()
gui.OpenURL("https://github.com/thegrb93/StarfallEx/issues/307")
end
 return panel
end


function Editor:TranslateValues(panel,x,y)
x=x - 0.5
 y=y - 0.5
 local angle=math.atan2(x,y)
local length=math.sqrt(x*x+y*y)
length=math.Clamp(length,0,0.5)
x=0.5+math.sin(angle)*length
 y=0.5+math.cos(angle)*length
 panel:SetHue(math.deg(angle)+270)
panel:SetSaturation(length*2)
panel:SetRGB(HSVToColor(panel:GetHue(),panel:GetSaturation(),1))
panel:SetFrameColor()
return x,y
end

function Editor:OpenCode(path,code,codeOnDisk,forcenewtab,checkFileExists)
code=SF.Editor.normalizeCode(code)

if path&&checkFileExists&&file.Exists("starfall/".. path,"DATA")then
 if codeOnDisk==nil then codeOnDisk=SF.Editor.normalizeCode(file.Read("starfall/".. path,"DATA")||"")end
 if code==codeOnDisk then return end
 end

 if!forcenewtab then
 for i=1,self:GetNumTabs()do
 if(path==nil||path==self:GetTabContent(i).chosenfile)&&self:GetTabContent(i):GetCode()==code then
 self:SetActiveTab(i)
return
 end
 end
 end

 local tab=self:CreateTab().Tab
 self:SetActiveTab(tab)
self:SetCode(code)
self:ChosenFile(path,codeOnDisk)
self:UpdateTabText(tab)

self:SaveTabs()
end

function Editor:InitShutdownHook()

hook.Add("ShutDown","sf_editor_shutdown",function()
if Editor.SaveTabsVar:GetBool()then
 self:SaveTabs()
end
 end)
end

function Editor:SaveTabs()
if!SF.Editor.initialized||!SF.Editor.editor then return end
 if!self.TabsLoaded then return end
 local tabs={}
local activeTab=self:GetActiveTabIndex()
tabs.selectedTab=activeTab
 for i=1,self:GetNumTabs()do
 local tabContent=SF.Editor.editor.C.TabHolder.tabScroller.Panels[i]:GetPanel()
if!tabContent:GetTabHandler().IsEditor then
 if tabs.selectedTab==i then
 tabs.selectedTab=1
 end
 continue
 end
 tabs[i]={}
local filename=tabContent.chosenfile
 local filedatapath="sf_filedata/"
if filename then
 if filename:sub(1,#filedatapath)==filedatapath then
 filename=nil
 else
 filename=filename:sub(#self.Location+2)
end
 end
 tabs[i].filename=filename
 tabs[i].code=tabContent:GetCode()
end

 file.Write("sf_tabs.txt",util.TableToJSON(tabs))
end

function Editor:OpenOldTabs()
local tabs=util.JSONToTable(file.Read("sf_tabs.txt")||"")

if istable(tabs)&&tabs[1]~=nil then

 self:FixTabFadeTime()

local tabsloaded=false
 for k,v in pairs(tabs)do
 if!(istable(v)&&isstring(v.code))then continue end
 if isstring(v.filename)then v.filename="starfall/"..v.filename else v.filename=nil end
 tabsloaded=true
 self:OpenCode(v.filename,v.code,nil,true)
end
 if tabsloaded then
 self:CloseTab(1,true)
self:SetActiveTabIndex(tabs.selectedTab||1)
end
 end

 self.TabsLoaded=true
end

function Editor:Validate(gotoerror)
if!self:GetCurrentTabContent():GetTabHandler().IsEditor then
 self:SetValidatorStatus("")
return
 end

 local code=self:GetCode()
if#code<1 then return true end
 local ok,err=pcall(function()
SF.PreprocessData("Validation",code):Preprocess()
end)
if ok then err=SF.CompileString(code,"Validation",false)end
 local success=!isstring(err)
local row,message
 if success then
 self:SetValidatorStatus("Validation successful!",0,110,20,255)
else
 row,message=err:match(":(%d+)[,:] (.+)$")
row=tonumber(row)||0
 message=message||"Unknown"
message="Line "..row..":"..message
 self.C.Val:SetBGColor(110,0,20,255)
self.C.Val:SetText(" ".. message)
end

 if self:GetCurrentTabContent().OnValidate then
 self:GetCurrentTabContent():OnValidate(success,row,message,gotoerror)
end
 return true
end

function Editor:SetValidatorStatus(text,r,g,b,a)
self.C.Val:SetBGColor(r||0,g||180,b||0,a||180)
self.C.Val:SetText(" ".. text)
end

function Editor:SubTitle(sub)
if!sub then self.subTitle=""
else self.subTitle=" - ".. sub
 end
end

function Editor:SetV(bool)
if bool then
 self:MakePopup()
self:InvalidateLayout(true)
end
 self:SetVisible(bool)
self:SetKeyBoardInputEnabled(bool)
self:GetParent():SetWorldClicker(Editor.WorldClickerVar:GetBool()&&bool)
end

function Editor:GetChosenFile()
return self:GetCurrentTabContent().chosenfile
end

function Editor:ChosenFile(Line,code)
if!Line&&code then
 Line=extractNameFromCode(code)
end
 self:GetCurrentTabContent().chosenfile=Line
 if Line&&!code then
 code=file.Read(Line)
if code then
 code=SF.Editor.normalizeCode(code)
end
 end
 self:GetCurrentTabContent().savedCode=code

 if Line then
 self:SubTitle("Editing: ".. Line)
else
 self:SubTitle()
end
end

function Editor:OnThemeChange(theme)
for i=1,self:GetNumTabs()do
 local ed=self:GetTabContent(i)
if ed.OnThemeChange then
 ed:OnThemeChange(theme)
end
 end
end


function Editor:OpenTabOnlyOnce(name)
local tab=nil
 for i=1,self:GetNumTabs()do
 local ed=self:GetTabContent(i)
if ed:GetTabHandler()==GetTabHandler(name)then
 tab=i
 end
 end
 if tab then
 self:SetActiveTabIndex(tab)
else
 local sheet=self:CreateTab(name)
self:SetActiveTab(sheet.Tab)
end
 return self:GetActiveTab()
end

function Editor:FindOpenFile(FilePath)
for i=1,self:GetNumTabs()do
 local ed=self:GetTabContent(i)
if ed.chosenfile==FilePath then
 return ed
 end
 end
end

function Editor:ExtractName()
local code=self:GetCode()
local name=extractNameFromCode(code)
if name&&name~=""then
 self.savefilefn=name
 else
 self.savefilefn="filename"
end
end

function Editor:SetCode(code)
self:GetCurrentTabContent():SetCode(code)
self:Validate()
self:ExtractName()
end

function Editor:PasteCode(code)
local content=self:GetCurrentTabContent()
if!content:GetTabHandler().IsEditor||!content.PasteCode then return end
 content:PasteCode(code)
end

function Editor:GetTabContent(n)
if self.C.TabHolder.Items[n]then
 return self.C.TabHolder.Items[n].Panel
 end
end





function Editor:GetTab(n)
if self.C.TabHolder.Items[n]then
 return self.C.TabHolder.Items[n].Tab
 end
end

function Editor:GetCurrentTabContent()
return self:GetActiveTab():GetPanel()
end

function Editor:GetCode()
if self:GetCurrentTabContent().GetCode then
 return self:GetCurrentTabContent():GetCode()||""
else
 return ""
end
end

function Editor:Open(Line,code,forcenewtab,checkFileExists)
if Line==nil&&code==nil&&self:IsVisible()then self:Close()return end

 timer.Create("sfautosave",5,0,function()self:SaveTabs()end)
self:SetV(true)

if code then
 self:OpenCode(Line,code,nil,forcenewtab,checkFileExists)
elseif Line then
 self:LoadFile(Line,forcenewtab)
end

 hook.Run("StarfallEditorOpen")
end

function Editor:SaveFile(path,close,SaveAs,Func)
self:ExtractName()

if!path||SaveAs||path==self.Location .. "/".. ".txt"then
 local str
 if self.C.Browser.File then
 str=self.C.Browser.File.FileDir
 if str&&str~=""then


 local n,_=str:find("/",1,true)
str=str:sub(n+1,-1)

if str&&str~=""then
 if str:Right(4)==".txt"then
 str=string.GetPathFromFilename(str):Left(-2)
if!str||str==""then
 str=nil
 end
 end
 else
 str=nil
 end
 else
 str=nil
 end
 end

 Derma_StringRequestNoBlur("Save to New File","",(str~=nil&&str .. "/"||"").. self.savefilefn,
function(strTextOut)
strTextOut=self.Location .. "/".. string.gsub(strTextOut,".",invalid_filename_chars)
if!string.match(strTextOut,"%.txt$")then strTextOut=strTextOut .. ".txt"end
 local function save()
if Func then
 Func(strTextOut)
else
 self:SaveFile(strTextOut,close)
end
 end

 if file.Exists(strTextOut,"DATA")then
 Derma_QueryNoBlur("File ".. strTextOut .. " already exists!","File exists!","Override",save,"Cancel")
else
 save()
end
 end)

return
 end

 path=SF.NormalizePath(path)
if SF.FileWrite(path,self:GetCode())then
 if path=="starfall/cl_url_whitelist.txt"then SF.ReloadUrlWhitelist()end

 local panel=self.C.Val
 timer.Simple(0,function()panel.SetText(panel," Saved as ".. path)end)
surface.PlaySound("ambient/water/drip3.wav")

self:ChosenFile(path,self:GetCode())
self:UpdateTabText(self:GetActiveTab())
if close then

 GAMEMODE:AddNotify("Source code saved as ".. path .. ".",NOTIFY_GENERIC,7)
self:Close()
end
 else
 SF.AddNotify(LocalPlayer(),"Failed to save ".. path,"ERROR",7,"ERROR1")
end
end

function Editor:LoadFile(Line,forcenewtab)
if!Line||file.IsDir(Line,"DATA")then return end

 local str=file.Read(Line,"DATA")
if str then
 str=SF.Editor.normalizeCode(str)
self:OpenCode(Line,str,str,forcenewtab)
else
 SF.AddNotify(LocalPlayer(),"Error opening file: ".. Line,"ERROR",7,"ERROR1")
end
end



function Editor:ShouldReloadBeforeUpload()
return self.autoReloadEnabled
end





function Editor:ReloadTab(tabIndex,interactive)
local activeTabIndex=self:GetActiveTabIndex()
local tab=self:GetTab(tabIndex)
local tabContent=self:GetTabContent(tabIndex)
if!tabContent:GetTabHandler().IsEditor then return end

 local filepath=tabContent.chosenfile
 if filepath==nil then


 return
 end

 local fileLastModified=file.Time(filepath,"DATA")
if fileLastModified==0 then return end



 if tabContent.autoReloadLastModified~=nil&&tabContent.autoReloadLastModified>=fileLastModified&&tabContent:IsSaved()then
 return
 end

 local executeReload=function()
local fileContent=file.Read(filepath)
if fileContent==nil then
 SF.AddNotify(LocalPlayer(),"Error while reloading, failed to read file: "..filepath,"ERROR",7,"ERROR1")
return
 end

 tabContent:SetCode(fileContent)
tabContent.savedCode=SF.Editor.normalizeCode(fileContent)
tabContent.autoReloadLastModified=fileLastModified
 self:UpdateTabText(tab)
if tabIndex==activeTabIndex then
 self:Validate()
end

 local mainfile=string.match(filepath,"starfall/(.*)")
hook.Run("StarfallEditorFileReload",mainfile)
end

 if tabContent:IsSaved()then
 executeReload()
elseif interactive then
 local popup=self.reloadPopups[tab]
if!IsValid(popup)then
 popup=SF.Editor.Query("Unsaved changes!",string.format("Do you want to reload <color=255,30,30>%q</color> ?",tab:GetText()),"Reload",function()
executeReload()
self.reloadPopups[tab]=nil
 end,"Cancel",function()
self.reloadPopups[tab]=nil
 end)
self.reloadPopups[tab]=popup
 end

 if IsValid(popup)then
 popup:Center()
popup:MakePopup()
end
 end
end




function Editor:ReloadFile(filepath,interactive)
local tabIndex,tabFound=self:GetTabIndexByFilePath(filepath)
if!tabFound then return end
 self:ReloadTab(tabIndex,interactive)
end



function Editor:ReloadTabs(interactive)
for i=1,self:GetNumTabs()do
 self:ReloadTab(i,interactive)
end
end




function Editor:setFileAutoReload(enabled)
self.autoReloadEnabled=enabled
 if enabled then
 timer.Create(Editor.EditorFileAutoReload:GetName(),self.autoReloadInterval,0,function(_,_,newValue)
if IsValid(self)then
 self:ReloadTabs(false)
end
 end)
else
 timer.Remove(Editor.EditorFileAutoReload:GetName())
end
end




function Editor:setFileAutoReloadInterval(interval)
self.autoReloadInterval=interval
 if self.autoReloadEnabled then
 self:setFileAutoReload(false)
self:setFileAutoReload(true)
end
end

function Editor:Close()
RunConsoleCommand("starfall_event","editor_close")
timer.Stop("sfautosave")
self:SaveTabs()

self:ExtractName()
self:SetV(false)

self:SaveEditorSettings()
local activeWep=LocalPlayer():GetActiveWeapon()
if activeWep:IsValid()&&activeWep:GetClass()=="gmod_tool"&&activeWep.Mode=="starfall_processor"then
 local model=nil
 local ppdata=SF.PreprocessData("",self:GetCode())
pcall(ppdata.Preprocess,ppdata)
RunConsoleCommand("starfall_processor_ScriptModel",ppdata.model||"")
end
 hook.Run("StarfallEditorClose")
end

function Editor:Setup(nTitle,nLocation,nEditorType)

self.Title=nTitle
 self.Location=nLocation
 self.EditorType=nEditorType
 self.C.Browser.tree:Setup(nLocation)

local SFHelp=vgui.Create("StarfallButton",self.C.ButtonHolder)
SFHelp:DockMargin(2,0,0,0)
SFHelp:Dock(RIGHT)
SFHelp:SetText("SFHelper")
SFHelp.DoClick=function()
local th=GetTabHandler("helper")
if th.htmldata then
 local sheet=self:CreateTab("helper")
self:SetActiveTab(sheet.Tab)
if Editor.StartHelperUndocked:GetBool()then
 sheet.Tab.content:Undock()
end
 else
 gui.OpenURL(SF.Editor.HelperURL:GetString())
end
 end
 self.C.SFHelp=SFHelp


 local SoundBrw=vgui.Create("StarfallButton",self.C.ButtonHolder)
SoundBrw:DockMargin(2,0,0,0)
SoundBrw:Dock(RIGHT)
SoundBrw:SetText("Sound Browser")
SoundBrw.DoClick=function()RunConsoleCommand("wire_sound_browser_open")end
 self.C.SoundBrw=SoundBrw


 local ModelViewer=vgui.Create("StarfallButton",self.C.ButtonHolder)
ModelViewer:DockMargin(2,0,0,0)
ModelViewer:Dock(RIGHT)
ModelViewer:SetText("Model Viewer")
ModelViewer.DoClick=function()
if SF.Editor.modelViewer:IsVisible()then
 SF.Editor.modelViewer:Close()
else
 SF.Editor.modelViewer:Open()
end
 end
 self.C.ModelViewer=ModelViewer


 local FontEditor=vgui.Create("StarfallButton",self.C.ButtonHolder)
FontEditor:DockMargin(2,0,0,0)
FontEditor:Dock(RIGHT)
FontEditor:SetText("Font Editor")
FontEditor.DoClick=function()
if self.fontEditor&&self.fontEditor:IsValid()then
 self.fontEditor:MakePopup()
return
 end

 self.fontEditor=vgui.Create("StarfallFontPicker")
self.fontEditor:SetTitle("Font Editor")
self.fontEditor:SetSizable(true)
self.fontEditor:SetDeleteOnClose(true)
self.fontEditor:Open()
end
 self.C.FontEditor=FontEditor


 self:NewTab()
if Editor.OpenOldTabsVar:GetBool()then
 self:OpenOldTabs()
end
 self:InvalidateLayout()

end

vgui.Register("StarfallEditorFrame",Editor,"DFrame")


local PANEL={}

function PANEL:GetPlayerCpu(ply)
local sv,cl=0,0
 for instance,_ in pairs(SF.playerInstances[ply]||{})do
 sv=sv+(instance.entity:IsValid()&&instance.entity:GetCPUus("CPUus")||0)
cl=cl+instance.perf.cpuAverage
 end
 return sv,cl
end


function PANEL:GetSortedPlayers(mode)
local sortedplayers={}
for ply in pairs(self.players)do
 local plyname=ply:GetName()
local sv,cl=self:GetPlayerCpu(ply)
sortedplayers[#sortedplayers+1]={ply=ply,name=plyname,namel=string.lower(plyname),sv=sv,cl=cl}
end
 table.sort(sortedplayers,function(a,b)
if mode=="sv"&&a.sv~=b.sv then return a.sv>b.sv end
 if mode=="cl"&&a.cl~=b.cl then return a.cl>b.cl end
 return a.namel<b.namel
 end)
return sortedplayers
end

function PANEL:UpdatePlayers(mode)
local sortedplayers=self:GetSortedPlayers(mode)
self.shownOrder={}
for i,tbl in ipairs(sortedplayers)do self.shownOrder[i]=tbl.ply end

 self.scrollPanel:Clear()

local totalHeader=vgui.Create("StarfallPanel")
totalHeader:DockMargin(0,5,0,0)
totalHeader:SetSize(0,32)
totalHeader:Dock(TOP)
totalHeader:SetBackgroundColor(Color(0,0,0,40))

local totalServerText=vgui.Create("DLabel",totalHeader)
totalServerText:SetFont("DermaDefault")
totalServerText:SetColor(Color(255,255,255))
totalServerText:DockMargin(5,0,5,0)
totalServerText:Dock(LEFT)
totalServerText:SetText("Total SV CPU: 0.0 us")
totalServerText:SetSize(150,13)

local totalClientText=vgui.Create("DLabel",totalHeader)
totalClientText:SetFont("DermaDefault")
totalClientText:SetColor(Color(255,255,255))
totalClientText:DockMargin(5,0,5,0)
totalClientText:Dock(LEFT)
totalClientText:SetText("Total CL CPU: 0.0 us")
totalClientText:SetSize(150,13)

local usersPanel=self
 local sortModes={
{label="Sort SV",mode="sv",tooltip="Sort by server CPU usage"},
{label="Sort CL",mode="cl",tooltip="Sort by client CPU usage"},
{label="Unsort",mode=nil,tooltip="Sort by name"},
}
for _,info in ipairs(sortModes)do
 local btn=vgui.Create("StarfallButton",totalHeader)
btn:SetText(info.label)
btn:DockMargin(0,0,3,0)
btn:SetSize(60,22)
btn:Dock(LEFT)
btn:SetTooltip(info.tooltip)
btn.DoClick=function()
usersPanel:UpdatePlayers(info.mode)
end
 end

 totalHeader.nextThink=0
 function totalHeader:Think()
local t=CurTime()
if t<self.nextThink then return end
 self.nextThink=t+0.1

 local svtotal=0
 local cltotal=0
 for ply in pairs(usersPanel.players)do
 local sv,cl=usersPanel:GetPlayerCpu(ply)
svtotal=svtotal+sv
 cltotal=cltotal+cl
 end
 totalServerText:SetText(string.format("Total SV CPU: %3.1f us",svtotal))
totalClientText:SetText(string.format("Total CL CPU: %3.1f us",cltotal*1e6))
end
 self.scrollPanel:AddItem(totalHeader)

for _,tbl in ipairs(sortedplayers)do
 local ply=tbl.ply
 local steamid=ply:SteamID()

local header=vgui.Create("StarfallPanel")
header:DockMargin(0,5,0,0)
header:SetSize(0,32)
header:Dock(TOP)
header:SetBackgroundColor(Color(0,0,0,20))
header:SetTooltip(tbl.name)

header:SetMouseInputEnabled(true)
function header:OnMousePressed(code)
if code~=MOUSE_RIGHT then return end
 local menu=DermaMenu()
menu:AddOption("Copy Name",function()SetClipboardText(ply:GetName())end):SetIcon("icon16/user.png")
menu:AddOption("Copy SteamID64",function()SetClipboardText(ply:SteamID64())end):SetIcon("icon16/vcard.png")
menu:AddOption("Copy SteamID",function()SetClipboardText(ply:SteamID())end):SetIcon("icon16/vcard.png")
menu:Open()
end

 local blocked=SF.BlockedUsers:contains(steamid)
local button=vgui.Create("StarfallButton",header)
button.active=blocked
 button:SetText(blocked&&"Unblock"||"Block")
button:DockMargin(0,0,3,0)
button:Dock(LEFT)

button.DoClick=function()
if blocked then
 SF.BlockedUsers:remove(steamid)
else
 SF.BlockedUsers:add(steamid)
end
 blocked=!blocked
 button:SetText(blocked&&"Unblock"||"Block")
end
 button:DockMargin(0,0,3,0)
button:Dock(LEFT)

local avatar=vgui.Create("AvatarImage",header)
avatar:SetPlayer(ply)
avatar:SetSize(32,32)
avatar:DockMargin(0,0,3,0)
avatar:Dock(LEFT)

local nametext=vgui.Create("DLabel",header)
nametext:SetFont("DermaDefault")
nametext:SetColor(Color(255,255,255))
nametext:SetText(tbl.name)
nametext:DockMargin(5,0,5,0)
nametext:Dock(LEFT)
nametext:SetSize(80,13)

local counters={}
for k,v in pairs(SF.ResourceCounters)do
 local counter=vgui.Create("StarfallPanel",header)
counter:DockMargin(3,0,0,0)
counter:SetSize(20,32)
counter:Dock(LEFT)
counter:SetBackgroundColor(Color(0,0,0,20))
counter:SetTooltip(k)

local icon=vgui.Create("DImage",counter)
icon:SetImage(v.icon)
icon:SetSize(20,20)
icon:Dock(TOP)

local count=vgui.Create("DLabel",counter)
count:SetFont("DermaDefault")
count:SetColor(Color(255,255,255))
count:Dock(BOTTOM)
count:SetSize(20,13)

counter.nextThink=0
 function counter:Think()
local t=CurTime()
if t<self.nextThink then return end
 self.nextThink=t+0.1

 if blocked then
 count:SetText("0")
else
 count:SetText(tostring(v.count(ply)))
end
 end
 end

 local cpuManager=vgui.Create("StarfallPanel",header)
cpuManager:DockMargin(15,0,0,0)
cpuManager:SetSize(160,32)
cpuManager:Dock(LEFT)
cpuManager:SetBackgroundColor(Color(0,0,0,20))

local cpuServer=vgui.Create("StarfallPanel",cpuManager)
cpuServer:SetSize(150,16)
cpuServer:Dock(TOP)
cpuServer:SetBackgroundColor(Color(0,0,0,20))

local cpuServerText=vgui.Create("DLabel",cpuServer)
cpuServerText:SetFont("DermaDefault")
cpuServerText:SetColor(Color(255,255,255))
cpuServerText:Dock(LEFT)
cpuServerText:SetText("SV CPU: 0.0 us")
cpuServerText:SetSize(100,16)

if LocalPlayer():IsAdmin()then
 local killserver=vgui.Create("StarfallButton",cpuServer)
killserver:SetText("Admin Kill")
killserver.DoClick=function()
RunConsoleCommand("sf_kill",steamid)
end
 killserver:Dock(LEFT)
end

 local cpuClient=vgui.Create("StarfallPanel",cpuManager)
cpuClient:SetSize(150,16)
cpuClient:Dock(TOP)
cpuClient:SetBackgroundColor(Color(0,0,0,20))

local cpuClientText=vgui.Create("DLabel",cpuClient)
cpuClientText:SetFont("DermaDefault")
cpuClientText:SetColor(Color(255,255,255))
cpuClientText:Dock(LEFT)
cpuClientText:SetText("CL CPU: 0.0 us")
cpuClientText:SetSize(100,16)

local killclient=vgui.Create("StarfallButton",cpuClient)
killclient:SetText("Kill all")
killclient.DoClick=function()
RunConsoleCommand("sf_kill_cl",steamid)
end
 killclient:Dock(LEFT)

header.nextThink=0
 function header:Think()
local t=CurTime()
if t<self.nextThink then return end
 self.nextThink=t+0.1

 local svtotal=0
 local cltotal=0
 for instance,_ in pairs(SF.playerInstances[ply])do
 svtotal=svtotal+(instance.entity:IsValid()&&instance.entity:GetCPUus("CPUus")||0)
cltotal=cltotal+instance.perf.cpuAverage
 end
 cpuServerText:SetText(string.format("SV CPU: %3.1f us",svtotal))
cpuClientText:SetText(string.format("CL CPU: %3.1f us",cltotal*1e6))
end

 self.scrollPanel:AddItem(header)
end

 self.scrollPanel:InvalidateChildren(true)
self.scrollPanel:InvalidateLayout(true)
end

function PANEL:CheckPlayersChanged()
local players={}
for k,v in pairs(player.GetAll())do
 if!table.IsEmpty(SF.playerInstances[v])||SF.BlockedUsers:contains(v:SteamID())then
 players[v]=true
 end
 end
 for v in pairs(self.players)do
 if!players[v]then
 self.players=players
 self:UpdatePlayers()
return
 end
 end
 for v in pairs(players)do
 if!self.players[v]then
 self.players=players
 self:UpdatePlayers()
return
 end
 end
end

function PANEL:Think()
self:CheckPlayersChanged()
end

function PANEL:Init()
self.players={}
self.shownOrder={}
self.scrollPanel=vgui.Create("DScrollPanel",self)
self.scrollPanel:Dock(FILL)
self.scrollPanel:SetPaintBackgroundEnabled(false)
end

vgui.Register("StarfallUsers",PANEL,"StarfallFrame")

local userPanel
list.Set("DesktopWindows","StarfallUsers",{

title="Starfall List",
icon="radon/starfall2",
width=520,
height=700,
onewindow=true,
init=function(icon,window)
window:Remove()
RunConsoleCommand("sf_userlist")
end
})

concommand.Add("sf_userlist",function()
if userPanel&&userPanel:IsValid()then return end

 userPanel=vgui.Create("StarfallUsers")
userPanel:SetTitle("Starfall List")
userPanel:SetSize(520,ScrH()*0.5)
userPanel:SetSizable(true)
userPanel:Center()
userPanel:SetDeleteOnClose(true)
userPanel:Open()
end)
