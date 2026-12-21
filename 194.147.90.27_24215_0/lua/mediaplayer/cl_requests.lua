-- oink.industries
-- lua source: lua/mediaplayer/cl_requests.lua
















local function GetMediaPlayerId(obj)
local mpId


 if isentity(obj)&&obj.IsMediaPlayerEntity then
 mpId=obj:GetMediaPlayerID()



elseif istable(obj)&&obj.IsMediaPlayer then
 mpId=obj:GetId()
elseif isstring(obj)then
 mpId=obj
 else
 return false
 end

 return mpId
end






function MediaPlayer.RequestListen(obj)

local mpId=GetMediaPlayerId(obj)
if!mpId then return end

 net.Start("MEDIAPLAYER.RequestListen")
net.WriteString(mpId)
net.SendToServer()

end






function MediaPlayer.RequestUpdate(obj)

local mpId=GetMediaPlayerId(obj)
if!mpId then return end

 net.Start("MEDIAPLAYER.RequestUpdate")
net.WriteString(mpId)
net.SendToServer()

end







function MediaPlayer.Request(obj,url)

local mpId=GetMediaPlayerId(obj)
if!mpId then return end

 if MediaPlayer.DEBUG then
 print("MEDIAPLAYER.Request:",url,mpId)
end

 local mp=MediaPlayer.GetById(mpId)

local allowWebpage=MediaPlayer.Cvars.AllowWebpages:GetBool()


if!MediaPlayer.ValidUrl(url)&&!allowWebpage then
 MediaPlayer.ChatError(MediaPlayer.L("mp.error.invalid_url"))
return false
 end

 local media=MediaPlayer.GetMediaForUrl(url,allowWebpage)

local function request(err)
if err then
 MediaPlayer.ChatError(MediaPlayer.L("mp.error.request_failed",err))
return
 end

 if!IsValid(mp)then


 return
 end

 net.Start("MEDIAPLAYER.RequestMedia")
net.WriteString(mpId)
net.WriteString(url)
media:NetWriteRequest()
net.SendToServer()

if MediaPlayer.DEBUG then
 print("MEDIAPLAYER.Request sent to server")
end
 end


 if media.PrefetchMetadata then
 media:PreRequest(request)
else
 request()
end

end

function MediaPlayer.Pause(mp)

local mpId=GetMediaPlayerId(mp)
if!mpId then return end

 net.Start("MEDIAPLAYER.RequestPause")
net.WriteString(mpId)
net.SendToServer()

end

function MediaPlayer.Skip(mp)

local mpId=GetMediaPlayerId(mp)
if!mpId then return end

 net.Start("MEDIAPLAYER.RequestSkip")
net.WriteString(mpId)
net.SendToServer()

end







function MediaPlayer.Seek(mp,time)

local mpId=GetMediaPlayerId(mp)
if!mpId then return end


 if isstring(time)then
 time=MediaPlayerUtils.ParseHHMMSS(time)||0
 end

 net.Start("MEDIAPLAYER.RequestSeek")
net.WriteString(mpId)
net.WriteInt(time,32)
net.SendToServer()

end







function MediaPlayer.RequestRemove(mp,mediaUID)

local mpId=GetMediaPlayerId(mp)
if!mpId then return end

 net.Start("MEDIAPLAYER.RequestRemove")
net.WriteString(mpId)
net.WriteString(mediaUID)
net.SendToServer()

end

function MediaPlayer.RequestRepeat(mp)

local mpId=GetMediaPlayerId(mp)
if!mpId then return end

 net.Start("MEDIAPLAYER.RequestRepeat")
net.WriteString(mpId)
net.SendToServer()

end

function MediaPlayer.RequestShuffle(mp)

local mpId=GetMediaPlayerId(mp)
if!mpId then return end

 net.Start("MEDIAPLAYER.RequestShuffle")
net.WriteString(mpId)
net.SendToServer()

end

function MediaPlayer.RequestLock(mp)

local mpId=GetMediaPlayerId(mp)
if!mpId then return end

 net.Start("MEDIAPLAYER.RequestLock")
net.WriteString(mpId)
net.SendToServer()

end
