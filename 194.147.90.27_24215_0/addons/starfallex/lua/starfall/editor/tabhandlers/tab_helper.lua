-- oink.industries
-- lua source: addons/starfallex/lua/starfall/editor/tabhandlers/tab_helper.lua
local TabHandler={
ControlName="sf_helper",
IsEditor=false,
}
local PANEL={}





function TabHandler:Init()
http.Fetch(SF.Editor.HelperURL:GetString(),function(data)
self.htmldata=data
 self:RefreshHelper()
end)
end

function TabHandler:RefreshHelper()
if self.htmldata&&SF.Docs then
 local editor=SF.Editor.editor
 for i=1,editor:GetNumTabs()do
 local tab=editor:GetTabContent(i)
if tab.RefreshHelper then
 tab:RefreshHelper(theme)
end
 end
 end
end
TabHandler.DocsFinished=TabHandler.RefreshHelper

function TabHandler:RegisterSettings()

end

local function htmlSetup(old,new)
if old then
 if new.html&&new.html:IsValid()then
 new.html:Remove()
end
 new.html=old.html
 end
 local html=new.html


 html:SetParent(new)
html.OnChangeTitle=function(_,title)
if!(new&&new:IsValid())then return end
 new:UpdateTitle(title||"SF Helper")
end

 html.OnDocumentReady=function(_,url)
if!(new&&new:IsValid())then return end
 _.loaded=true
 new.url=url
 if SF.Docs then html:RunJavascript([[SF_DOC.BuildPages(]]..util.TableToJSON(SF.Docs)..[[);]])end
 end
end

function TabHandler:RegisterTabMenu(menu,content)
menu:AddOption("Undock",function()


content:Undock()
end)
end

function TabHandler:Cleanup()
end




function PANEL:Init()
local html=vgui.Create("DHTML",self)
self.html=html

 local backButton=vgui.Create("StarfallButton",html)
backButton:SetText("")
backButton:SetImage("icon16/control_rewind_blue.png")
backButton:SetTooltip("Back")
backButton:SetSize(16,16)
backButton:SetPos(0,0)

local forwButton=vgui.Create("StarfallButton",html)
forwButton:SetText("")
forwButton:SetImage("icon16/control_fastforward_blue.png")
forwButton:SetTooltip("Forward")
forwButton:SetSize(16,16)
forwButton:SetPos(16,0)


backButton.DoClick=function()
html:GoBack()
end
 forwButton.DoClick=function()
html:GoForward()
end

 html:Dock(FILL)
html:DockMargin(0,0,0,0)
html:DockPadding(0,0,0,0)
html:SetKeyboardInputEnabled(true)
html:SetMouseInputEnabled(true)
if TabHandler.htmldata then html:SetHTML(TabHandler.htmldata)end
 htmlSetup(nil,self)
end

function PANEL:RefreshHelper()
if self.html then
 self.html:SetHTML(TabHandler.htmldata)
end
end

function PANEL:Undock()
local helper=vgui.Create("StarfallFrame")
helper:SetSize(1280,615)
helper:Center()
helper:SetTitle("SF Helper")
helper.UpdateTitle=helper.SetTitle
 htmlSetup(self,helper)

local _mpressed=helper.OnMousePressed
 helper.OnMousePressed=function(pnl,keycode,...)
if keycode==MOUSE_RIGHT then
 local menu=DermaMenu()
menu:AddOption("Dock",function()
local editor=SF.Editor.editor
 local sheet=editor:CreateTab("helper")
local content=sheet.Tab.content
 editor:SetActiveTab(sheet.Tab)
htmlSetup(helper,content)
helper:Remove()
end)
menu:AddOption("Close",function()helper:Remove()end)
menu:Open()
end
 _mpressed(pnl,keycode,...)
end
 helper:Open()
self:CloseTab()
end

function PANEL:GetCode()
return "--@name "..(self.title||"StarfallEx Reference")
end

function PANEL:SetCode()

end

function PANEL:OnFocusChanged(gained)

end

function PANEL:Validate(movecarret)

end



vgui.Register(TabHandler.ControlName,PANEL,"DPanel")
return TabHandler
