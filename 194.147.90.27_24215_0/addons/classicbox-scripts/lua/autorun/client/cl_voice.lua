-- oink.industries
-- lua source: addons/classicbox-scripts/lua/autorun/client/cl_voice.lua
local panel=vgui.GetControlTable("VoiceNotify")
local cbdraw=classicbox.cbdraw
local rndx=classicbox.rndx

cbdraw.CreateFont("VoiceNotify",{
font="Roboto",
size=21,
extended=true,
shadow=true
},1)

function panel:Init()
self.LabelName=vgui.Create("Panel",self)
self.LabelName:DockMargin(8,0,0,0)
self.LabelName:Dock(FILL)

self.Avatar=vgui.Create("AvatarImage",self)
self.Avatar:Dock(LEFT)
self.Avatar:SetSize(32,32)

self:SetSize(250,40)
self:DockPadding(4,4,4,4)
self:DockMargin(2,2,2,2)
self:Dock(BOTTOM)
end

function panel:Setup(ply,player_index)
self.ply=ply
 self.plyIndex=player_index
 self.LabelName.ply=ply
 self.Avatar:SetPlayer(ply)

function self.LabelName:Paint(w,h)
local ply=self.ply

 if ply:IsValid()then
 local nickname=ec_markup.CachePlayer("VoiceNotifyCache",ply,function()
return ec_markup.Parse(ply:RichNick(),nil,true,color_white,"VoiceNotify","VoiceNotify_Shadow")
end)

nickname:Draw(0,h/ 2 - nickname:GetTall()/ 2)
end
 end

 self:InvalidateLayout()
end

function panel:Paint(w,h)
local visible
 local ply=self.ply

 if ply:IsValid()then
 local active_weapon=LocalPlayer():GetActiveWeapon()
visible=!active_weapon:IsValid()||active_weapon:GetClass()~="gmod_camera"
end

 self.LabelName:SetVisible(visible)
self.Avatar:SetVisible(visible)

if visible then
 rndx.Draw(5,0,0,w,h,Color(0,ply:VoiceVolume()*255,0,240))
rndx.DrawOutlined(5,0,0,w,h,color_black,1)
end
end

function panel:Think()
if self.fadeAnim then
 self.fadeAnim:Run()
end
end
