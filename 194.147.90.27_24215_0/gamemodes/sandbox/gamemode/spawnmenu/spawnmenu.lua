-- oink.industries
-- lua source: gamemodes/sandbox/gamemode/spawnmenu/spawnmenu.lua

local spawnmenu_border=CreateConVar("spawnmenu_border","0.1",{FCVAR_ARCHIVE},"Amount of empty space around the Sandbox spawn menu.")
local spawnmenu_toggle=CreateConVar("spawnmenu_toggle","0",{FCVAR_ARCHIVE},"Tapping Q or C will toggle spawnmenu or contextmenu on and off, without having to hold the button.")

include("toolmenu.lua")
include("contextmenu.lua")
include("creationmenu.lua")

local PANEL={}

AccessorFunc(PANEL,"m_bHangOpen","HangOpen")


PANEL.HangOpen=PANEL.SetHangOpen
PANEL.HangingOpen=PANEL.GetHangOpen

function PANEL:Init()

self:Dock(FILL)

self.HorizontalDivider=vgui.Create("DHorizontalDivider",self)
self.HorizontalDivider:Dock(FILL)
self.HorizontalDivider:SetLeftWidth(ScrW())
self.HorizontalDivider:SetDividerWidth(6)
self.HorizontalDivider:SetCookieName("SpawnMenuDiv")
self.HorizontalDivider:SetRightMin(300)
if ScrW()>=1024 then self.HorizontalDivider:SetRightMin(460)end

 self.ToolMenu=vgui.Create("ToolMenu",self.HorizontalDivider)
self.HorizontalDivider:SetRight(self.ToolMenu)

self.CreateMenu=vgui.Create("CreationMenu",self.HorizontalDivider)
self.HorizontalDivider:SetLeft(self.CreateMenu)

self:SetHangOpen(false)

self:SetMouseInputEnabled(true)

self.ToolToggle=vgui.Create("DImageButton",self)
self.ToolToggle:SetImage("gui/spawnmenu_toggle")
self.ToolToggle:SetSize(16,16)
self.ToolToggle.DoClick=function()

self.ToolMenu:SetVisible(!self.ToolMenu:IsVisible())
self:InvalidateLayout()

if self.ToolMenu:IsVisible()then
 self.ToolToggle:SetImage("gui/spawnmenu_toggle")
self.CreateMenu:Dock(NODOCK)
self.HorizontalDivider:SetRight(self.ToolMenu)
self.HorizontalDivider:SetLeft(self.CreateMenu)
else
 self.ToolToggle:SetImage("gui/spawnmenu_toggle_back")
self.HorizontalDivider:SetRight(nil)
self.HorizontalDivider:SetLeft(nil)
self.CreateMenu:SetParent(self.HorizontalDivider)
self.CreateMenu:Dock(FILL)
end

 end

end

function PANEL:OpenCreationMenuTab(name)

self.CreateMenu:SwitchToName(name)

end

function PANEL:GetToolMenu()

return self.ToolMenu

end

function PANEL:GetCreationMenu()

return self.CreateMenu

end

function PANEL:OnMousePressed()

self:Close()

end

function PANEL:Open()

RestoreCursorPosition()

self:SetHangOpen(false)


if IsValid(g_ContextMenu)&&g_ContextMenu:IsVisible()then
 g_ContextMenu:Close()
end

 if self:IsVisible()then return end

 CloseDermaMenus()

self:MakePopup()
self:SetVisible(true)
self:SetKeyboardInputEnabled(false)
self:SetMouseInputEnabled(true)
self:SetAlpha(255)

achievements.SpawnMenuOpen()

if IsValid(self.StartupTool)&&self.StartupTool.Name then
 self.StartupTool:SetSelected(true)
spawnmenu.ActivateTool(self.StartupTool.Name,true)
self.StartupTool=nil
 end

end

function PANEL:Close()

if self:GetHangOpen()then
 self:SetHangOpen(false)
return
 end

 if self:IsVisible()then RememberCursorPosition()end

 CloseDermaMenus()

self:SetKeyboardInputEnabled(false)
self:SetMouseInputEnabled(false)
self:SetVisible(false)

end

function PANEL:PerformLayout()

local MarginX=math.Clamp((ScrW()- 1024)*spawnmenu_border:GetFloat(),25,256)
local MarginY=math.Clamp((ScrH()- 768)*spawnmenu_border:GetFloat(),25,256)


if ScrW()<1024||ScrH()<768 then
 MarginX=0
 MarginY=0
 end

 self:DockPadding(0,0,0,0)
self.HorizontalDivider:DockMargin(MarginX,MarginY,MarginX,MarginY)
self.HorizontalDivider:SetLeftMin(self.HorizontalDivider:GetWide()/ 3)

self.ToolToggle:AlignRight(6)
self.ToolToggle:AlignTop(6)

end

function PANEL:StartKeyFocus(pPanel)

self.m_pKeyFocus=pPanel
 self:SetKeyboardInputEnabled(true)
self:SetHangOpen(true)

end

function PANEL:EndKeyFocus(pPanel)

if self.m_pKeyFocus!=pPanel then return end
 self:SetKeyboardInputEnabled(false)

end

function PANEL:OnSizeChanged(newW,newH)
local divW=self.HorizontalDivider:GetWide()
local divL=self.HorizontalDivider:GetLeftWidth()
self:InvalidateLayout(true)
local divWnew=self.HorizontalDivider:GetWide()

if divW>divL&&divW<divWnew then
 local ratio=divL/ divW
 self.HorizontalDivider:SetLeftWidth(ratio*divWnew)
end
end

vgui.Register("SpawnMenu",PANEL,"EditablePanel")




local function CreateSpawnMenu()

if!hook.Run("SpawnMenuEnabled")then return end


 if IsValid(g_SpawnMenu)then
 g_SpawnMenu:Remove()
g_SpawnMenu=nil
 end

 hook.Run("PreReloadToolsMenu")


spawnmenu.ClearToolMenus()




hook.Run("AddGamemodeToolMenuTabs")




hook.Run("AddToolMenuTabs")




hook.Run("AddGamemodeToolMenuCategories")
hook.Run("AddToolMenuCategories")



hook.Run("PopulateToolMenu")

g_SpawnMenu=vgui.Create("SpawnMenu")

if IsValid(g_SpawnMenu)then
 g_SpawnMenu:SetVisible(false)
hook.Run("SpawnMenuCreated",g_SpawnMenu)
end

 CreateContextMenu()

hook.Run("PostReloadToolsMenu")

end

hook.Add("OnGamemodeLoaded","CreateSpawnMenu",CreateSpawnMenu)
concommand.Add("spawnmenu_reload",CreateSpawnMenu)

local spawnMenuLastOpen=0

function GM:OnSpawnMenuOpen()


if spawnmenu_toggle:GetBool()&&g_SpawnMenu&&g_SpawnMenu:IsVisible()then return end
 spawnMenuLastOpen=SysTime()


if!hook.Call("SpawnMenuOpen",self)then return end

 if IsValid(g_SpawnMenu)then
 g_SpawnMenu:Open()
menubar.ParentTo(g_SpawnMenu)
end

 hook.Call("SpawnMenuOpened",self)

end

function GM:OnSpawnMenuClose()

if spawnmenu_toggle:GetBool()&&SysTime()- spawnMenuLastOpen<0.180 then return end

 if IsValid(g_SpawnMenu)then g_SpawnMenu:Close()end
 hook.Call("SpawnMenuClosed",self)

end





local function SpawnMenuKeyboardFocusOn(pnl)

if IsValid(g_SpawnMenu)&&IsValid(pnl)&&pnl:HasParent(g_SpawnMenu)then
 g_SpawnMenu:StartKeyFocus(pnl)
end
 if IsValid(g_ContextMenu)&&IsValid(pnl)&&pnl:HasParent(g_ContextMenu)then
 g_ContextMenu:StartKeyFocus(pnl)
end

end
hook.Add("OnTextEntryGetFocus","SpawnMenuKeyboardFocusOn",SpawnMenuKeyboardFocusOn)





local function SpawnMenuKeyboardFocusOff(pnl)

if IsValid(g_SpawnMenu)&&IsValid(pnl)&&pnl:HasParent(g_SpawnMenu)then
 g_SpawnMenu:EndKeyFocus(pnl)
end

 if IsValid(g_ContextMenu)&&IsValid(pnl)&&pnl:HasParent(g_ContextMenu)then
 g_ContextMenu:EndKeyFocus(pnl)
end

end
hook.Add("OnTextEntryLoseFocus","SpawnMenuKeyboardFocusOff",SpawnMenuKeyboardFocusOff)





local function SpawnMenuOpenGUIMousePressed()

if!IsValid(g_SpawnMenu)then return end
 if!g_SpawnMenu:IsVisible()then return end

 return true

end
hook.Add("GUIMousePressed","SpawnMenuOpenGUIMousePressed",SpawnMenuOpenGUIMousePressed)





local function SpawnMenuOpenGUIMouseReleased()

if!IsValid(g_SpawnMenu)then return end
 if!g_SpawnMenu:IsVisible()then return end

 g_SpawnMenu:Close()

return true

end

hook.Add("GUIMouseReleased","SpawnMenuOpenGUIMouseReleased",SpawnMenuOpenGUIMouseReleased)













local function SpawnMenuLanguageChanged()
if!IsValid(g_SpawnMenu)then return end

 if g_SpawnMenu.m_UnsavedModifications||g_SpawnMenu:IsVisible()then

 g_SpawnMenu.m_NeedsLanguageRefresh=true
 else

 CreateSpawnMenu()
end
end

cvars.AddChangeCallback("gmod_language",SpawnMenuLanguageChanged,"spawnmenu_reload")

local function ProtectSpawnMenuChanges()
if!IsValid(g_SpawnMenu)then return end


 g_SpawnMenu.m_UnsavedModifications=true
end
hook.Add("SpawnlistContentChanged","ProtectSpawnMenuChanges",ProtectSpawnMenuChanges)

local function SpawnMenuChangesFinished()
if!IsValid(g_SpawnMenu)then return end


 g_SpawnMenu.m_UnsavedModifications=nil
end
hook.Add("OnRevertSpawnlist","SpawnMenuChangesFinished",SpawnMenuChangesFinished)
hook.Add("OnSaveSpawnlist","SpawnMenuChangesFinished",SpawnMenuChangesFinished)

local function SpawnMenuLanguageRefresh()
if!IsValid(g_SpawnMenu)then return end


 if!g_SpawnMenu.m_UnsavedModifications&&g_SpawnMenu.m_NeedsLanguageRefresh then
 g_SpawnMenu.m_NeedsLanguageRefresh=nil
 CreateSpawnMenu()
end
end
hook.Add("OnSpawnMenuClose","SpawnMenuLanguageRefresh",SpawnMenuLanguageRefresh)
