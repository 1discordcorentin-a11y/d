-- oink.industries
-- lua source: gamemodes/sandbox/gamemode/spawnmenu/contextmenu.lua

local PANEL={}

AccessorFunc(PANEL,"m_bHangOpen","HangOpen")

function PANEL:Init()





self:SetWorldClicker(true)

self.Canvas=vgui.Create("DCategoryList",self)
self:SetHangOpen(false)

self:Dock(FILL)

end

function PANEL:Open()

self:SetHangOpen(false)


if IsValid(g_SpawnMenu)&&g_SpawnMenu:IsVisible()then
 g_SpawnMenu:Close()
end

 if self:IsVisible()then return end

 CloseDermaMenus()

self:MakePopup()
self:SetVisible(true)
self:SetKeyboardInputEnabled(false)
self:SetMouseInputEnabled(true)

RestoreCursorPosition()

local bShouldShow=hook.Run("ContextMenuShowTool")
local bShow=bShouldShow==nil||bShouldShow


 if bShow&&IsValid(spawnmenu.ActiveControlPanel())then

 self.OldParent=spawnmenu.ActiveControlPanel():GetParent()
self.OldPosX,self.OldPosY=spawnmenu.ActiveControlPanel():GetPos()

spawnmenu.ActiveControlPanel():SetParent(self)

self.Canvas:Clear()
self.Canvas:AddItem(spawnmenu.ActiveControlPanel())
self.Canvas:Rebuild()
self.Canvas:SetVisible(true)

else

 self.Canvas:SetVisible(false)

end

 self:InvalidateLayout(true)

end

function PANEL:Close()

if self:GetHangOpen()then
 self:SetHangOpen(false)
return
 end

 RememberCursorPosition()

CloseDermaMenus()

self:SetKeyboardInputEnabled(false)
self:SetMouseInputEnabled(false)

self:SetAlpha(255)
self:SetVisible(false)
self:RestoreControlPanel()

end

function PANEL:PerformLayout()

if IsValid(spawnmenu.ActiveControlPanel())then

 spawnmenu.ActiveControlPanel():InvalidateLayout(true)

local Tall=math.min(spawnmenu.ActiveControlPanel():GetTall()+10,ScrH()*0.8)
if self.Canvas:GetTall()!=Tall then self.Canvas:SetTall(Tall)end
 if self.Canvas:GetWide()!=320 then self.Canvas:SetWide(320)end

 self.Canvas:SetPos(ScrW()- self.Canvas:GetWide()- 50,ScrH()- 50 - Tall)
self.Canvas:InvalidateLayout(true)

end

end

function PANEL:StartKeyFocus(pPanel)

self:SetKeyboardInputEnabled(true)
self:SetHangOpen(true)

end

function PANEL:EndKeyFocus(pPanel)

self:SetKeyboardInputEnabled(false)

end

function PANEL:RestoreControlPanel()


if!spawnmenu.ActiveControlPanel()then return end
 if!self.OldParent then return end

 spawnmenu.ActiveControlPanel():SetParent(self.OldParent)
spawnmenu.ActiveControlPanel():SetPos(self.OldPosX,self.OldPosY)

self.OldParent=nil

end






vgui.Register("ContextMenu",PANEL,"EditablePanel")

function CreateContextMenu()

if!hook.Run("ContextMenuEnabled")then return end

 if IsValid(g_ContextMenu)then
 g_ContextMenu:Remove()
g_ContextMenu=nil
 end

 g_ContextMenu=vgui.Create("ContextMenu")

if!IsValid(g_ContextMenu)then return end

 g_ContextMenu:SetVisible(false)





g_ContextMenu.OnMousePressed=function(p,code)
hook.Run("GUIMousePressed",code,gui.ScreenToVector(input.GetCursorPos()))
end
 g_ContextMenu.OnMouseReleased=function(p,code)
hook.Run("GUIMouseReleased",code,gui.ScreenToVector(input.GetCursorPos()))
end

 hook.Run("ContextMenuCreated",g_ContextMenu)

local IconLayout=g_ContextMenu:Add("DIconLayout")
IconLayout:SetBorder(8)
IconLayout:SetSpaceX(8)
IconLayout:SetSpaceY(8)
IconLayout:SetLayoutDir(LEFT)
IconLayout:SetWorldClicker(true)
IconLayout:SetStretchWidth(true)
IconLayout:SetStretchHeight(false)
IconLayout:Dock(LEFT)

g_ContextMenu.DesktopWidgets=IconLayout


 IconLayout.OnMousePressed=function(s,...)s:GetParent():OnMousePressed(...)end

 for k,wdgt in pairs(list.Get("DesktopWindows"))do

 local icon=IconLayout:Add("DButton")
icon:SetText("")
icon:SetSize(80,82)
icon.Paint=nil
 icon.WidgetClass=k

 local image=icon:Add("DImage")
image:SetImage(wdgt.icon)
image:SetSize(64,64)
image:Dock(TOP)
image:DockMargin(8,0,8,0)

local label=icon:Add("DLabel")
label:Dock(BOTTOM)
label:SetText(wdgt.title)
label:SetContentAlignment(5)
label:SetTextColor(color_white)
label:SetExpensiveShadow(1,Color(0,0,0,200))

icon.DoClick=function()


if IsValid(icon.Window)&&icon.Window:GetParent()!=g_ContextMenu then
 icon.Window:Remove()
end


 local newWdgt=list.GetEntry("DesktopWindows",k)

if newWdgt.onewindow&&IsValid(icon.Window)then
 icon.Window:Center()
return
 end


 icon.Window=g_ContextMenu:Add("DFrame")
icon.Window:SetSize(newWdgt.width,newWdgt.height)
icon.Window:SetTitle(newWdgt.title)
icon.Window:Center()

newWdgt.init(icon,icon.Window)

end

 end

end

local spawnmenu_toggle=GetConVar("spawnmenu_toggle")
local contextMenuLastOpen=0

function GM:OnContextMenuOpen()


if spawnmenu_toggle:GetBool()&&g_ContextMenu&&g_ContextMenu:IsVisible()then return end
 contextMenuLastOpen=SysTime()


if!hook.Call("ContextMenuOpen",self)then return end

 if IsValid(g_ContextMenu)&&!g_ContextMenu:IsVisible()then
 g_ContextMenu:Open()
menubar.ParentTo(g_ContextMenu)
end

 hook.Call("ContextMenuOpened",self)

end

function GM:OnContextMenuClose()

if spawnmenu_toggle:GetBool()&&SysTime()- contextMenuLastOpen<0.180 then return end

 if IsValid(g_ContextMenu)then g_ContextMenu:Close()end
 hook.Call("ContextMenuClosed",self)

end
