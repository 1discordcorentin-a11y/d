-- oink.industries
-- lua source: lua/mp_menu/sidebar.lua
















include "icons.lua"
include "common.lua"
include "sidebar_tabs.lua"
include "volume_control.lua"
include "playback.lua"
include "queue.lua"
include "horizontal_list.lua"
include "settings.lua"






local PANEL={}

local SLIDE_DURATION=0.15
local SLIDE_EASE=-1


function PANEL:Init()
self:SetName("MediaPlayerSidebar")
self:SetPaintBackgroundEnabled(true)
self:SetPaintBorderEnabled(false)
self:SetZPos(-99)
self:SetSize(385,580)

self.Tabs=vgui.Create("MP.SidebarTabs",self)
self.Tabs:Dock(FILL)

local curplaytab=vgui.Create("MP.CurrentlyPlayingTab")
self.Tabs:AddSheet(MediaPlayer.L("mp.ui.currently_playing"),curplaytab,nil,false,false)

local settingstab=vgui.Create("MP.SettingsTab")
self.Tabs:AddSheet(MediaPlayer.L("mp.settings.title"),settingstab,nil,false,false)

self.VolumeControls=vgui.Create("MP.VolumeControl",self)
self.VolumeControls:Dock(BOTTOM)
self.VolumeControls:SetHeight(48)



self.CloseButton=vgui.Create("DButton",self)
self.CloseButton:SetSize(28,28)
self.CloseButton:SetText("")
self.CloseButton:SetTooltip("Close")
self.CloseButton:SetCursor("hand")
self.CloseButton:SetZPos(100)
self.CloseButton:SetMouseInputEnabled(true)
self.CloseButton:SetKeyboardInputEnabled(false)
self.CloseButton.DoClick=function()
MediaPlayer.HideSidebar()
end
 self.CloseButton.Paint=function(btn,bw,bh)
local hovered=btn:IsHovered()
local bg=hovered&&Color(60,60,60,200)||Color(30,30,30,160)
draw.RoundedBox(4,0,0,bw,bh,bg)

surface.SetDrawColor(hovered&&Color(255,255,255,240)||Color(220,220,220,200))
local m=8
 surface.DrawLine(m,m,bw - m,bh - m)
surface.DrawLine(bw - m,m,m,bh - m)
end

 self:InvalidateLayout(true)


self._sliding=true
 local targetX,targetY=self:GetPos()
self:SetPos(-self:GetWide(),targetY)
self:MoveTo(targetX,targetY,SLIDE_DURATION,0,SLIDE_EASE,function()
self._sliding=false
 end)
end

function PANEL:Paint(w,h)

surface.SetDrawColor(0,0,0,140)
surface.DrawRect(0,0,w,h)

end

function PANEL:PerformLayout()
if!self._sliding then
 self:CenterVertical()
self:AlignLeft(10)
end
 self.Tabs:SizeToContentWidth()

if IsValid(self.CloseButton)then
 self.CloseButton:SetPos(self:GetWide()- 32,6)
self.CloseButton:MoveToFront()
end
end

function PANEL:Think()
if self._sliding then return end
 if!vgui.CursorVisible()then return end

 local cx,cy=input.GetCursorPos()
local px,py=self:LocalToScreen(0,0)
local pw,ph=self:GetSize()

if cx>=px&&cx<=px+pw&&cy>=py&&cy<=py+ph then
 self:MakePopup()
self:SetMouseInputEnabled(true)
end
end

function PANEL:SlideOut(callback)
self._sliding=true
 local _,y=self:GetPos()
self:MoveTo(-self:GetWide(),y,SLIDE_DURATION,0,SLIDE_EASE,function()
if callback then callback()end
 end)
end

local MP_SIDEBAR=vgui.RegisterTable(PANEL,"EditablePanel")













local SidebarPresenter={
hooks={},
_state="CLOSED",
_transactionId=0,
_pendingShow=nil,
}

AccessorFunc(SidebarPresenter,"m_Media","Media")

function SidebarPresenter:RegisterHook(hookname,callback)

table.insert(self.hooks,hookname)

hook.Add(hookname,"MP.SidebarPresenter",function(...)
if MediaPlayer.DEBUG then
 print("MP.EVENTS.UI",hookname)
PrintTable({...})
end

 return callback(...)
end)

end

function SidebarPresenter:SetupEvents()

local mp=self:GetMedia()

self:RegisterHook(MP.EVENTS.UI.OPEN_REQUEST_MENU,function()

MediaPlayer.OpenRequestMenu(mp)
SidebarPresenter:HideSidebar()
end)

self:RegisterHook(MP.EVENTS.UI.REMOVE_MEDIA,function(media)
if!media then return end
 MediaPlayer.RequestRemove(mp,media:UniqueID())
end)

self:RegisterHook(MP.EVENTS.UI.SKIP_MEDIA,function()
MediaPlayer.Skip(mp)
end)

self:RegisterHook(MP.EVENTS.UI.TOGGLE_LOCK,function()
MediaPlayer.RequestLock(mp)
end)

self:RegisterHook(MP.EVENTS.UI.TOGGLE_PAUSE,function()
MediaPlayer.Pause(mp)
end)

self:RegisterHook(MP.EVENTS.UI.TOGGLE_REPEAT,function()
MediaPlayer.RequestRepeat(mp)
end)

self:RegisterHook(MP.EVENTS.UI.TOGGLE_SHUFFLE,function()
MediaPlayer.RequestShuffle(mp)
end)

self:RegisterHook(MP.EVENTS.UI.SEEK,function(seekTime)
MediaPlayer.Seek(mp,seekTime)
end)

self:RegisterHook(MP.EVENTS.UI.PRIVILEGED_PLAYER,function(action)
local ply=LocalPlayer()


if mp:IsPlayerPrivileged(ply)then return true end


 if!action then
 return MediaPlayer.PlayerHasAnyMediaPrivilege(ply)
end


 local privilegeMap={
pause="MediaPlayer_Pause",
seek="MediaPlayer_Seek",
skip="MediaPlayer_Skip",
remove="MediaPlayer_Remove",
queue_control="MediaPlayer_QueueControl",
}

local privilege=privilegeMap[action]
if privilege then
 return MediaPlayer.PlayerHasPrivilege(ply,privilege)
end

 return false
 end)

end

function SidebarPresenter:ClearEvents()

for _,hookname in ipairs(self.hooks)do
 hook.Remove(hookname,"MP.SidebarPresenter")
end

 self.hooks={}

end



function SidebarPresenter:_ForceRemovePanel()
timer.Remove("MP.SidebarPresenter.OpenTx")

if IsValid(self.Sidebar)then
 self.Sidebar:Remove()
end

 self.Sidebar=nil
 self._state="CLOSED"
end

function SidebarPresenter:ShowSidebar(mp)

self:SetMedia(mp)


if self._state=="CLOSING"then
 self._pendingShow=mp
 return
 end



 if self._state=="OPEN"||self._state=="OPENING"then
 self:ClearEvents()
self:_ForceRemovePanel()
end


 self._transactionId=self._transactionId+1
 local txId=self._transactionId

 self._state="OPENING"
self._pendingShow=nil

 self:SetupEvents()


hook.Run(MP.EVENTS.UI.SETUP_SIDEBAR,self,mp)

local sidebar=vgui.CreateFromTable(MP_SIDEBAR)
sidebar:MakePopup()
sidebar:SetMouseInputEnabled(true)

hook.Run(MP.EVENTS.UI.MEDIA_PLAYER_CHANGED,mp)

self.Sidebar=sidebar


 timer.Create("MP.SidebarPresenter.OpenTx",SLIDE_DURATION+0.01,1,function()
if self._transactionId==txId&&self._state=="OPENING"then
 self._state="OPEN"
end
 end)

end

function SidebarPresenter:HideSidebar()


if self._state=="CLOSED"||self._state=="CLOSING"then
 return
 end


 self._pendingShow=nil


 timer.Remove("MP.SidebarPresenter.OpenTx")


self:ClearEvents()


self._transactionId=self._transactionId+1
 local txId=self._transactionId


 if!IsValid(self.Sidebar)then
 self.Sidebar=nil
 self._state="CLOSED"
return
 end

 self._state="CLOSING"



local oldSidebar=self.Sidebar
 self.Sidebar=nil

 oldSidebar:SlideOut(function()


if self._transactionId~=txId then
 if IsValid(oldSidebar)then
 oldSidebar:Remove()
end
 return
 end

 if IsValid(oldSidebar)then
 oldSidebar:Remove()
end

 self._state="CLOSED"


if self._pendingShow then
 local queuedMp=self._pendingShow
 self._pendingShow=nil
 self:ShowSidebar(queuedMp)
end
 end)

end






function MediaPlayer.ShowSidebar(mp)






if!mp then
 local ent=LocalPlayer():GetEyeTrace().Entity
 if IsValid(ent)then
 mp=MediaPlayer.GetByObject(ent)
end
 end


 if!mp then
 mp=hook.Run("GetMediaPlayer")
end


 if!IsValid(mp)then return end

 SidebarPresenter:ShowSidebar(mp)

end

function MediaPlayer.HideSidebar()

timer.Remove("MP.SidebarPresenter.OpenTx")
SidebarPresenter:HideSidebar()

end

hook.Add("OnContextMenuOpen","MP.ShowSidebar",function()
MediaPlayer.ShowSidebar()
end)
hook.Add("OnContextMenuClose","MP.HideSidebar",function()
MediaPlayer.HideSidebar()
end)
