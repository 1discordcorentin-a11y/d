-- oink.industries
-- lua source: gamemodes/base/gamemode/cl_scoreboard.lua

surface.CreateFont("ScoreboardDefault",{
font="Helvetica",
size=22,
weight=800
})

surface.CreateFont("ScoreboardDefaultTitle",{
font="Helvetica",
size=32,
weight=800
})

local mWheelMat=Material("gui/mwheel.png")






local PLAYER_LINE={
Init=function(self)

self.AvatarButton=self:Add("DButton")
self.AvatarButton:Dock(LEFT)
self.AvatarButton:SetSize(32,32)
self.AvatarButton.DoClick=function()self.Player:ShowProfile()end

 self.Avatar=vgui.Create("AvatarImage",self.AvatarButton)
self.Avatar:SetSize(32,32)
self.Avatar:SetMouseInputEnabled(false)

self.Name=self:Add("DLabel")
self.Name:Dock(FILL)
self.Name:SetFont("ScoreboardDefault")
self.Name:SetTextColor(Color(93,93,93))
self.Name:DockMargin(8,0,0,0)

self.Mute=self:Add("DImageButton")
self.Mute:SetSize(32,32)
self.Mute:Dock(RIGHT)
self.Mute.OnMouseWheeled=function(s,delta)

local oldValue=math.floor(self.Player:GetVoiceVolumeScale()*100)
oldValue=math.Round(oldValue/ 5)*5

 self.Player:SetVoiceVolumeScale((oldValue+(delta*5))/ 100)
s.LastWheelTick=CurTime()
end
 self.Mute:NoClipping(true)
self.Mute.PaintOver=function(s,w,h)
if!IsValid(self.Player)then return end

 if s.Hovered then s.LastWheelTick=CurTime()end

 local time=math.Clamp(CurTime()-(s.LastWheelTick||0),0,0.75)/ 0.75

 local bgAlpha=255 - time*255
 if bgAlpha<=0 then return end

 local x=w+8
 w=w*1.5

 draw.RoundedBox(4,x,0,w,h,Color(0,0,0,bgAlpha*0.8))
draw.SimpleText(math.Round(self.Player:GetVoiceVolumeScale()*100).. "%","DermaDefault",
x+(w/ 2)+5,h*0.5,Color(255,255,255,bgAlpha),TEXT_ALIGN_CENTER,TEXT_ALIGN_CENTER)

surface.SetMaterial(mWheelMat)
surface.SetDrawColor(255,255,255,bgAlpha)
surface.DrawTexturedRect(x,(h/ 2 - 8),16,16)
end

 self.Ping=self:Add("DLabel")
self.Ping:Dock(RIGHT)
self.Ping:SetWidth(50)
self.Ping:SetFont("ScoreboardDefault")
self.Ping:SetTextColor(Color(93,93,93))
self.Ping:SetContentAlignment(5)

self.Deaths=self:Add("DLabel")
self.Deaths:Dock(RIGHT)
self.Deaths:SetWidth(50)
self.Deaths:SetFont("ScoreboardDefault")
self.Deaths:SetTextColor(Color(93,93,93))
self.Deaths:SetContentAlignment(5)

self.Kills=self:Add("DLabel")
self.Kills:Dock(RIGHT)
self.Kills:SetWidth(50)
self.Kills:SetFont("ScoreboardDefault")
self.Kills:SetTextColor(Color(93,93,93))
self.Kills:SetContentAlignment(5)

self:Dock(TOP)
self:DockPadding(3,3,3,3)
self:SetHeight(32+3*2)
self:DockMargin(2,0,2,2)

end,

Setup=function(self,pl)

self.Player=pl

 self.Avatar:SetPlayer(pl)

self:Think(self)




end,

Think=function(self)

if!IsValid(self.Player)then
 self:SetZPos(9999)
self:Remove()
return
 end

 if self.PName==nil||self.PName!=self.Player:Nick()then
 self.PName=self.Player:Nick()
self.Name:SetText(self.PName)
end

 if self.NumKills==nil||self.NumKills!=self.Player:Frags()then
 self.NumKills=self.Player:Frags()
self.Kills:SetText(self.NumKills)
end

 if self.NumDeaths==nil||self.NumDeaths!=self.Player:Deaths()then
 self.NumDeaths=self.Player:Deaths()
self.Deaths:SetText(self.NumDeaths)
end

 if self.NumPing==nil||self.NumPing!=self.Player:Ping()then
 self.NumPing=self.Player:Ping()
self.Ping:SetText(self.NumPing)
end




 if self.Muted==nil||self.Muted!=self.Player:IsMuted()then

 self.Muted=self.Player:IsMuted()
if self.Muted then
 self.Mute:SetImage("icon32/muted.png")
else
 self.Mute:SetImage("icon32/unmuted.png")
end

 self.Mute.DoClick=function(s)self.Player:SetMuted(!self.Muted)end

 end




 if self.Player:Team()==TEAM_CONNECTING then
 self:SetZPos(2000+self.Player:EntIndex())
return
 end






 self:SetZPos((self.NumKills*-50)+self.NumDeaths+self.Player:EntIndex())

end,

Paint=function(self,w,h)

if!IsValid(self.Player)then return end

 draw.RoundedBox(4,0,0,w,h,self:GetLineColor())

end,

GetLineColor=function(self)



if!IsValid(self.Player)then
 return Color(230,230,230,255)
end

 if self.Player:Team()==TEAM_CONNECTING then
 return Color(200,200,200,200)
end

 if!self.Player:Alive()then
 return Color(230,200,200,255)
end

 if self.Player:IsAdmin()then
 return Color(230,255,230,255)
end

 return Color(230,230,230,255)

end
}




PLAYER_LINE=vgui.RegisterTable(PLAYER_LINE,"DPanel")





local SCORE_BOARD={
Init=function(self)

self.Header=self:Add("Panel")
self.Header:Dock(TOP)
self.Header:SetHeight(100)

self.Name=self.Header:Add("DLabel")
self.Name:SetFont("ScoreboardDefaultTitle")
self.Name:SetTextColor(color_white)
self.Name:Dock(TOP)
self.Name:SetHeight(40)
self.Name:SetContentAlignment(5)
self.Name:SetExpensiveShadow(2,Color(0,0,0,200))








self.Scores=self:Add("DScrollPanel")
self.Scores:Dock(FILL)

end,

PerformLayout=function(self)

self:SetSize(700,ScrH()- 200)
self:SetPos(ScrW()/ 2 - 350,100)

end,

Paint=function(self,w,h)



end,

Think=function(self,w,h)

self.Name:SetText(GetHostName())





for id,pl in player.Iterator()do

 if IsValid(pl.ScoreEntry)then continue end

 pl.ScoreEntry=vgui.CreateFromTable(PLAYER_LINE,pl.ScoreEntry)
pl.ScoreEntry:Setup(pl)

self.Scores:AddItem(pl.ScoreEntry)

end

 end
}

SCORE_BOARD=vgui.RegisterTable(SCORE_BOARD,"EditablePanel")





function GM:ScoreboardShow()

if!IsValid(g_Scoreboard)then
 g_Scoreboard=vgui.CreateFromTable(SCORE_BOARD)
end

 if IsValid(g_Scoreboard)then
 g_Scoreboard:Show()
g_Scoreboard:MakePopup()
g_Scoreboard:SetKeyboardInputEnabled(false)
end

end





function GM:ScoreboardHide()

if IsValid(g_Scoreboard)then
 g_Scoreboard:Hide()
end

end





function GM:HUDDrawScoreBoard()
end
