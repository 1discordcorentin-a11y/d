-- oink.industries
-- lua source: lua/mediaplayer/players/mimic/shared.lua
















DEFINE_BASECLASS("mp_entity")

local MEDIAPLAYER=MEDIAPLAYER
MEDIAPLAYER.Name="mimic"
MEDIAPLAYER.Base="entity"

function MEDIAPLAYER:Init(...)
BaseClass.Init(self,...)
self._SourceMPId=nil




end

function MEDIAPLAYER:SetSourceId(id)
self._SourceMPId=id
end

function MEDIAPLAYER:GetSourceId()
return self._SourceMPId
end

function MEDIAPLAYER:GetSourceMediaPlayer()
if!self._SourceMPId then return nil end
 return MediaPlayer.GetById(self._SourceMPId)
end

function MEDIAPLAYER:AddMedia(media)

end

function MEDIAPLAYER:RequestMedia(media,ply)
if IsValid(ply)then
 ply:ChatPrint("This is a mimic player — request media on the source screen instead.")
end
end

function MEDIAPLAYER:Think()
BaseClass.Think(self)














end

function MEDIAPLAYER:GetSnapshot()
local snap=BaseClass.GetSnapshot(self)
snap.sourceMPId=self._SourceMPId
 return snap
end

function MEDIAPLAYER:RestoreSnapshot(snapshot)
self._Queue={}
self:SetQueueRepeat(snapshot.queueRepeat||false)
self:SetQueueShuffle(snapshot.queueShuffle||false)
self:SetQueueLocked(snapshot.queueLocked||false)
self._SourceMPId=snapshot.sourceMPId
end
