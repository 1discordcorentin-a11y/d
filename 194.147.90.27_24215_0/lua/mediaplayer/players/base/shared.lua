-- oink.industries
-- lua source: lua/mediaplayer/players/base/shared.lua
















local MediaPlayer=MediaPlayer

local Audio3DCvar=MediaPlayer.Cvars.Audio3D
local ProximityMinCvar=MediaPlayer.Cvars.ProximityMin
local ProximityMaxCvar=MediaPlayer.Cvars.ProximityMax

local HasFocus=system.HasFocus
local MuteUnfocused=MediaPlayer.Cvars.MuteUnfocused
local CeilPower2=MediaPlayerUtils.CeilPower2
local math_Clamp=math.Clamp





local MEDIAPLAYER=MEDIAPLAYER
MEDIAPLAYER.__index=MEDIAPLAYER


EventEmitter:new(MEDIAPLAYER)

MEDIAPLAYER.Name="base"
MEDIAPLAYER.IsMediaPlayer=true
MEDIAPLAYER.NoMedia="\4"


MP_STATE_ENDED=0
MP_STATE_PLAYING=1
MP_STATE_PAUSED=2
NUM_MP_STATE=3

include "sh_snapshot.lua"



function MEDIAPLAYER:Init(params)
self._Queue={}
self._Media=nil
 self._Owner=nil

 self._State=MP_STATE_ENDED

 self._QueueRepeat=false
 self._QueueShuffle=false
 self._QueueLocked=false








 do

 self._LastMediaUpdate=0
 self._isFullscreen=false
 inputhook.Add(KEY_Q,self,self.OnQueueKeyPressed)
inputhook.Add(KEY_C,self,self.OnQueueKeyPressed)

end

end






function MEDIAPLAYER:IsValid()
if self._removed then
 return false
 end

 return true
end






function MEDIAPLAYER:__tostring()
return self:GetId()
end






function MEDIAPLAYER:GetId()
return self.id
end






function MEDIAPLAYER:GetType()
return self.Name
end

function MEDIAPLAYER:GetPlayerState()
return self._State
end

function MEDIAPLAYER:SetPlayerState(state)
local current=self._State
 self._State=state

 if MediaPlayer.DEBUG then
 print("MEDIAPLAYER.SetPlayerState",state)
end

 if current~=state then
 self:OnPlayerStateChanged(current,state)
end
end

function MEDIAPLAYER:OnPlayerStateChanged(old,new)
local media=self:GetMedia()
local validMedia=IsValid(media)

if MediaPlayer.DEBUG then
 print("MEDIAPLAYER.OnPlayerStateChanged",old .. " => ".. new)
end

 if new==MP_STATE_PLAYING then
 if validMedia&&!media:IsPlaying()then
 media:Play()
end
 elseif new==MP_STATE_PAUSED then
 if validMedia&&media:IsPlaying()then
 media:Pause()
end
 end

 self:emit(MP.EVENTS.PLAYER_STATE_CHANGED,new,old)
end






function MEDIAPLAYER:IsPlaying()
return self._State==MP_STATE_PLAYING
end






function MEDIAPLAYER:GetPos()
if!self._pos then
 self._pos=Vector(0,0,0)
end
 return self._pos
end

function MEDIAPLAYER:GetOwner()
return self._Owner
end

function MEDIAPLAYER:SetOwner(ply)
self._Owner=ply
end





function MEDIAPLAYER:IsPlayerPrivileged(ply)
return ply==self:GetOwner()||
MediaPlayer.PlayerHasPrivilege(ply,"MediaPlayer_Admin")||
hook.Run("MediaPlayerIsPlayerPrivileged",self,ply)
end




function MEDIAPLAYER:Think()





local media=self:GetMedia()
local validMedia=IsValid(media)

























if CLIENT&&validMedia then


 if media~=self._cachedVolumeMedia then
 self._cachedVolumeMedia=media
 self._cachedVolume=nil
 self._nextSyncTime=nil
 end

 local now=RealTime()
if!self._nextSyncTime||now>=self._nextSyncTime then
 media:Sync()
self._nextSyncTime=now+0.3
 end

 local volume



 if hook.Run("MediaPlayerShouldMute",self,media)then
 volume=0
 elseif!HasFocus()&&MuteUnfocused:GetBool()then
 volume=0
 else
 local baseVolume=MediaPlayer.Volume()

if Audio3DCvar:GetBool()then
 local localPlayer=LocalPlayer()

local playerPos=localPlayer:GetPos()
local entityPos=self:GetPos()
local distance=playerPos:Distance(entityPos)

local minDistance=ProximityMinCvar:GetFloat()
local maxDistance=ProximityMaxCvar:GetFloat()

if minDistance>=maxDistance then
 maxDistance=minDistance+1
 end

 local falloff=1 -((distance - minDistance)/(maxDistance - minDistance))
volume=math_Clamp(baseVolume*falloff,0,1)
else
 volume=baseVolume
 end
 end


 if volume~=self._cachedVolume then
 media:Volume(volume)
self._cachedVolume=volume
 end
 end

end






function MEDIAPLAYER:GetMedia()
return self._Media
end

MEDIAPLAYER.CurrentMedia=MEDIAPLAYER.GetMedia






function MEDIAPLAYER:SetMedia(media)
self._Media=media
 self:OnMediaStarted(media)


self:emit(MP.EVENTS.MEDIA_CHANGED,media)
end






function MEDIAPLAYER:GetMediaQueue()
return self._Queue
end




function MEDIAPLAYER:ClearMediaQueue()
self._Queue={}



end






function MEDIAPLAYER:IsQueueEmpty()
return#self._Queue==0
end

function MEDIAPLAYER:GetQueueLimit(bNetLength)
local limit=MediaPlayer.Cvars.QueueLimit:GetInt()

if bNetLength then
 limit=math.max(CeilPower2(limit)/ 2,2)
end

 return limit
end

function MEDIAPLAYER:GetQueueRepeat()
return self._QueueRepeat
end

function MEDIAPLAYER:SetQueueRepeat(shouldRepeat)
self._QueueRepeat=shouldRepeat
end

function MEDIAPLAYER:GetQueueShuffle()
return self._QueueShuffle
end

function MEDIAPLAYER:SetQueueShuffle(shouldShuffle)
self._QueueShuffle=shouldShuffle








end

function MEDIAPLAYER:GetQueueLocked()
return self._QueueLocked
end

function MEDIAPLAYER:SetQueueLocked(locked)
self._QueueLocked=locked
end




function MEDIAPLAYER:QueueUpdated()




self:emit(MP.EVENTS.QUEUE_CHANGED,self._Queue)
end






function MEDIAPLAYER:AddMedia(media)
if!media then return end






 table.insert(self._Queue,media)
end






function MEDIAPLAYER:OnMediaStarted(media)

media=media||self:CurrentMedia()

if MediaPlayer.DEBUG then
 print("MEDIAPLAYER.OnMediaStarted",media)
end

 if IsValid(media)then












 do
 self._LastMediaUpdate=RealTime()
end





 self:emit("mediaStarted",media)



end

end







function MEDIAPLAYER:OnMediaFinished(media)

media=media||self:CurrentMedia()

if MediaPlayer.DEBUG then
 print("MEDIAPLAYER.OnMediaFinished",media)
end








 self._Media=nil

 if CLIENT&&IsValid(media)then
 media:Stop()
end

 self:emit("mediaFinished",media)










end




function MEDIAPLAYER:Remove()
MediaPlayer.Destroy(self)
self._removed=true



















 do


 if self._isFullscreen then
 self._isFullscreen=false
 local media=self:CurrentMedia()
if IsValid(media)&&IsValid(media.Browser)then
 media.Browser:SetSize(nil,nil,false)
end
 end

 local media=self:CurrentMedia()

if IsValid(media)then
 media:Stop()
end

 end
end

function MEDIAPLAYER:GetSupportedServiceIDs()

local serviceIDs=table.Copy(MediaPlayer.GetSupportedServiceIDs())

if self.ServiceWhitelist then
 local tbl={}

for _,id in ipairs(serviceIDs)do
 if table.HasValue(self.ServiceWhitelist,id)then
 table.insert(tbl,id)
end
 end

 serviceIDs=tbl
 end

 return serviceIDs

end
