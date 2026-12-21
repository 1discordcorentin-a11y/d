-- oink.industries
-- lua source: lua/mediaplayer/controls/dmediaplayerrequest.lua
















local PANEL={}
PANEL.HistoryWidth=300
PANEL.BackgroundColor=Color(22,22,22)

AccessorFunc(PANEL,"m_MediaPlayer","MediaPlayer")

function PANEL:Init()

self:SetPaintBackgroundEnabled(true)
self:SetFocusTopLevel(true)

local w=math.Clamp(ScrW()- 100,800,1152+self.HistoryWidth)
local h=ScrH()
if h>800 then
 h=h*3/ 4
 elseif h>600 then
 h=h*7/ 8
 end
 self:SetSize(w,h)




self.CloseButton=vgui.Create("DButton",self)
self.CloseButton:SetSize(32,32)
self.CloseButton:SetText("")
self.CloseButton:SetTooltip("Close")
self.CloseButton:SetCursor("hand")
self.CloseButton:SetZPos(100)
self.CloseButton:SetMouseInputEnabled(true)
self.CloseButton:SetKeyboardInputEnabled(false)
self.CloseButton.DoClick=function()
self:Close()
end
 self.CloseButton.Paint=function(btn,bw,bh)
local hovered=btn:IsHovered()
local bg=hovered&&Color(60,60,60,220)||Color(40,40,40,180)
draw.RoundedBox(4,0,0,bw,bh,bg)

surface.SetDrawColor(hovered&&Color(255,255,255,240)||Color(220,220,220,200))
local m=10
 surface.DrawLine(m,m,bw - m,bh - m)
surface.DrawLine(bw - m,m,m,bh - m)
end

 self.BrowserContainer=vgui.Create("DPanel",self)
self.BrowserContainer:Dock(FILL)

self.Browser=vgui.Create("DMediaPlayerHTML",self.BrowserContainer)
self.Browser:Dock(FILL)

self.Browser:AddFunction("gmod","requestUrl",function(url)
MediaPlayer.MenuRequest(url)
self:Close()
end)

self.Browser:AddFunction("gmod","openUrl",function(url)
gui.OpenURL(url)
end)

self.Browser:AddFunction("gmod","clickSound",function(click)
surface.PlaySound(click&&"garrysmod/ui_click.wav"||"garrysmod/ui_hover.wav")
end)

self.Browser:AddFunction("gmod","getServices",function()
local mp=self.m_MediaPlayer

 if mp then
 self:SendServices(mp)
end
 end)

local requestUrl=MediaPlayer.GetConfigValue("request.url")
local lang=MediaPlayer.i18n.GetLanguage()
self.Browser:OpenURL(requestUrl .. "#lang=".. lang)

self.Controls=vgui.Create("MPHTMLControls",self.BrowserContainer)
self.Controls:Dock(TOP)
self.Controls:DockPadding(0,0,32,0)
self.Controls:SetHTML(self.Browser)
self.Controls.BorderSize=0
 self.Browser._Controls=self.Controls
 self.Controls.BorderSize=0

 hook.Add("GUIMousePressed",self,self.OnGUIMousePressed)
hook.Add("VGUIMousePressed",self.Browser,self.OnVGUIMousePressed)



hook.Add("PlayerButtonDown",self,self.OnPlayerButtonDown)

end

function PANEL:SetMediaPlayer(mp)
self.m_MediaPlayer=mp
end

function PANEL:Paint(w,h)

surface.SetDrawColor(self.BackgroundColor)
surface.DrawRect(0,0,w,h)

return true

end

function PANEL:OnRemove()
hook.Remove("GUIMousePressed",self)
hook.Remove("VGUIMousePressed",self.Browser)
hook.Remove("PlayerButtonDown",self)
end

function PANEL:Close()
if!IsValid(self)then return end

 if IsValid(self.Browser)then
 self.Browser:Remove()
end

 self:OnClose()
self:Remove()
end

function PANEL:OnClose()

end

function PANEL:CheckClose()

local x,y=self:CursorPos()

if!(gui.IsGameUIVisible()||gui.IsConsoleVisible())&&
(x<0||x>self:GetWide()||y<0||y>self:GetTall())then
 self:Close()
end

end

function PANEL:PerformLayout(w,h)

if!IsValid(self.CloseButton)then return end

 self.CloseButton:SetPos(w - 36,2)
self.CloseButton:MoveToFront()

end

function PANEL:OnGUIMousePressed(key)

if key==MOUSE_LEFT then
 self:CheckClose()
end

end

function PANEL:OnVGUIMousePressed(pnl,key)
if!IsValid(pnl)then return end

 local controls=self.Controls
 if!IsValid(controls)then return end

 if key==MOUSE_4 then
 controls.Navigating=true
 controls:HTMLBack()
elseif key==MOUSE_5 then
 controls.Navigating=true
 controls:HTMLForward()
end

end

function PANEL:OnKeyCodePressed(key)
if key==KEY_ESCAPE then
 self:Close()
end
end

function PANEL:OnPlayerButtonDown(ply,button)
if ply~=LocalPlayer()then return end
 if button~=KEY_ESCAPE then return end
 if!IsValid(self)then return end

 self:Close()
end

vgui.Register("MPRequestFrame",PANEL,"EditablePanel")
