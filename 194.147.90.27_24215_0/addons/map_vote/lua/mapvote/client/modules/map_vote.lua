-- oink.industries
-- lua source: addons/map_vote/lua/mapvote/client/modules/map_vote.lua
function MapVote.FinishVote(mapIndex)
if!IsValid(MapVote.Panel)then return end
 MapVote.Panel:SetMinimized(false)
MapVote.Panel:SetVisible(true)
MapVote.Panel.voteArea:Flash(mapIndex)
end

function MapVote.CancelVote()
if IsValid(MapVote.Panel)then MapVote.Panel:Remove()end
 hook.Run("MapVote_VoteCancelled")
end




function MapVote.ChangeVote(ply,mapIndex,voteMult)
if!IsValid(ply)then return end
 if!IsValid(MapVote.Panel)then return end


 local identifier=ply:SteamID64()
if ply:IsBot()then

 identifier=ply
 end

 MapVote.Panel.voteArea:SetVote(identifier,mapIndex,voteMult)
end

function MapVote.StartVote(maps,endTime)
MapVote.EndTime=endTime
 if IsValid(MapVote.Panel)then MapVote.Panel:Remove()end

 local frame=vgui.Create("MapVote_VoteFrame")
frame:SetSize(ScrW()*0.8,ScrH()*0.85)
frame:Center()
frame:MakePopup()
frame:SetKeyboardInputEnabled(false)
frame:SetTitle("")
frame:SetHideOnClose(true)
frame:DockPadding(5,24+5,5,5)


frame.OnMinimizedChangeStart=function(self,v)
if v then return end
 self.voteArea:SetVisible(true)
self.titleLabel:SetText("Выберите новую карту!")

hook.Run("MapVote_VotePanelOpened")
end


 frame.OnMinimizedChangeFinish=function(self,v)
if!v then return end
 self.voteArea:SetVisible(false)
self.titleLabel:SetText("Голосуйте за следующую карту! (F3)")
self.titleLabel:SetWide(700)

hook.Run("MapVote_VotePanelClosed")
end

 local infoRow=vgui.Create("Panel",frame)
infoRow:Dock(TOP)
infoRow:SetTall(40)

local titleLabel=vgui.Create("DLabel",infoRow)
titleLabel:SetColor(MapVote.style.colorTextPrimary)
titleLabel:SetText("Выберите новую карту!")
titleLabel:Dock(LEFT)
titleLabel:SetWide(500)
titleLabel:DockMargin(10,5,5,5)
titleLabel:SetFont(MapVote.style.mapVoteTitleFont)
frame.titleLabel=titleLabel

 local countdownLabel=vgui.Create("DLabel",infoRow)
countdownLabel:SetColor(MapVote.style.colorTextPrimary)
countdownLabel:SetText("00:45")
countdownLabel:Dock(RIGHT)
countdownLabel:SetWide(80)
countdownLabel:DockMargin(5,5,5,5)
countdownLabel:SetFont(MapVote.style.mapVoteTitleFont)
timer.Create("MapVoteCountdown",0.1,0,function()
if!IsValid(countdownLabel)then
 timer.Remove("MapVoteCountdown")
return
 end
 local timeLeft=math.ceil(math.Clamp(endTime - CurTime(),0,math.huge))

countdownLabel:SetText(string.FormattedTime(timeLeft||0,"%02i:%02i"))
end)
local voteArea=vgui.Create("MapVote_VoteArea",frame)
local margin=5
 voteArea:Dock(FILL)
voteArea:DockMargin(margin,margin,margin,margin)
voteArea:InvalidateLayout(true)
voteArea:InvalidateParent(true)
voteArea:SetMaps(maps)

local pad_l,pad_t,pad_r,pad_b=frame:GetDockPadding()
frame:SetTall(pad_t+pad_b+infoRow:GetTall()+margin*2+voteArea:GetTotalRowHeight())
frame:SetWide(pad_l+pad_r+margin*2+voteArea:GetTotalRowWidth())
voteArea:InvalidateLayout(true)
frame:Center()

local lastClicked=CurTime()

voteArea.OnMapClicked=function(_,index,_)

if CurTime()- lastClicked>0.4 then
 MapVote.Net.changeVote(index)
end
 end

 frame.voteArea=voteArea
 MapVote.ThumbDownloader:RequestWorkshopIDs()

MapVote.Panel=frame

 hook.Run("MapVote_VoteStarted")
hook.Run("MapVote_VotePanelOpened")
end

hook.Add("InitPostEntity","MapVote_RequestState",function()
timer.Simple(5,function()
MapVote.Net.requestState()
end)
end)

gameevent.Listen("player_disconnect")
hook.Add("player_disconnect","MapVote_RemoveVote",function(data)
if!IsValid(MapVote.Panel)then return end

 if data.networkid=="BOT"then
 MapVote.Panel.voteArea:RemoveInvalidVotes()
else
 MapVote.Panel.voteArea:RemoveVote(util.SteamIDTo64(data.networkid))
end
end)
