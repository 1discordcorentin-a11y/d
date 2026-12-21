-- oink.industries
-- lua source: lua/mediaplayer/services/base/shared.lua
















local string=string
local urllib=url

local FormatSeconds=MediaPlayerUtils.FormatSeconds

SERVICE.Name="Base Service"
SERVICE.Id="base"
SERVICE.Abstract=true


EventEmitter:new(SERVICE)

local OwnerInfoPattern="%s [%s]"
local MaxTitleLength=128

function SERVICE:New(url)
local obj=setmetatable({},{
__index=self,
__tostring=self.__tostring
})

obj.url=url

 local success,urlinfo=pcall(urllib.parse2,url)
obj.urlinfo=success&&urlinfo||{}

do
 obj._playing=false
 obj._volume=0.33
 end

 return obj
end

function SERVICE:__tostring()
return string.format("%s, %s, %s",
self:Title(),
FormatSeconds(self:Duration()),
self:OwnerName())
end






function SERVICE:IsValid()
return true
end







function SERVICE:Match(url)
return false
end







function SERVICE:Data()
return self._data
end

function SERVICE:Owner()
return self._Owner
end

SERVICE.GetOwner=SERVICE.Owner

function SERVICE:OwnerName()
return self._OwnerName||""
end

function SERVICE:OwnerSteamID()
return self._OwnerSteamID||""
end

function SERVICE:OwnerInfo()
return OwnerInfoPattern:format(self:OwnerName(),self:OwnerSteamID())
end

function SERVICE:IsOwner(ply)
return ply==self:GetOwner()||
ply:SteamID()==self:OwnerSteamID()
end

function SERVICE:Title()
return self._metadata&&self._metadata.title||"Unknown"
end

function SERVICE:Duration(duration)
if duration then
 self._metadata=self._metadata||{}
self._metadata.duration=duration
 end

 return self._metadata&&self._metadata.duration||-1
end






function SERVICE:IsTimed()
return true
end

function SERVICE:Url()
return self.url
end

function SERVICE:Thumbnail()
return self._metadata&&self._metadata.thumbnail||nil
end

SERVICE.URL=SERVICE.Url

function SERVICE:SetMetadata(metadata,new)
self._metadata=metadata

 if new then
 local title=self._metadata.title||"Unknown"
title=title:sub(1,MaxTitleLength)


title=title:gsub("%%%a","%%%%")

self._metadata.title=title
 end
end

function SERVICE:SetMetadataValue(key,value)
if!self._metadata then
 self._metadata={}
end

 self._metadata[key]=value
end

function SERVICE:GetMetadataValue(key)
return self._metadata&&self._metadata[key]
end

function SERVICE:UniqueID()
if!self._id then
 local data=self:Data()
if!data then
 data=util.CRC(self.url)
end


 self._id=string.format("%s-%s",self.Id,data)
end

 return self._id
end





function SERVICE:StartTime(seconds)
if isnumber(seconds)then
 if self._PauseTime then
 self._PauseTime=RealTime()
end

 self._StartTime=seconds
 end

 if self._PauseTime then
 local diff=self._PauseTime - self._StartTime
 return RealTime()- diff
 else
 return self._StartTime
 end
end

function SERVICE:CurrentTime()
if self._StartTime then
 if self._PauseTime then
 return self._PauseTime - self._StartTime
 else
 return RealTime()- self._StartTime
 end
 else
 return -1
 end
end

function SERVICE:ResetTime()
self._StartTime=nil
 self._PauseTime=nil
end

function SERVICE:IsPlaying()
return self._playing
end

function SERVICE:Play()
if self._PauseTime then

 self._StartTime=RealTime()-(self._PauseTime - self._StartTime)
self._PauseTime=nil
 end

 self._playing=true

 do
 self:emit("play")
end
end

function SERVICE:Pause()
self._PauseTime=RealTime()
self._playing=false

 do
 self:emit("pause")
end
end
