-- oink.industries
-- lua source: lua/mediaplayer/services/vk/shared.lua
















DEFINE_BASECLASS("mp_service_base")

SERVICE.Name="VK Video"
SERVICE.Id="vk"
SERVICE.Base="browser"

SERVICE.PrefetchMetadata=true

function SERVICE:New(url)
local obj=BaseClass.New(self,url)
obj._data=obj:GetVKVideoId()
return obj
end

function SERVICE:Match(url)
if!url||!string.find(url,"vkvideo%.ru")then
 return false
 end


 if string.find(url,"video%-%d+_%d+")||string.find(url,"live%-%d+_%d+")then
 return true
 end

 return false
end

function SERVICE:GetVKVideoId()
if self.videoId then
 return self.videoId
 end

 local path=self.urlinfo&&self.urlinfo.path
 local query=self.urlinfo&&self.urlinfo.query

 if!path&&self.url then
 path=string.match(self.url,"vkvideo%.ru(/[^%s?#]*)")||""
end

 local function tryExtract(str)
if!str then return nil end
 return string.match(str,"(video%-%d+_%d+)")
||string.match(str,"(live%-%d+_%d+)")
end

 if path then
 local full=tryExtract(path)
if full then
 self.videoId=full
 return full
 end
 end

 if query&&query.z then
 local full=tryExtract(query.z)
if full then
 self.videoId=full
 return full
 end
 end

 if self.url then
 local full=string.match(self.url,"[?&]z=(video%-%d+_%d+)")
||string.match(self.url,"[?&]z=(live%-%d+_%d+)")
if full then
 self.videoId=full
 return full
 end
 end

 return nil
end

function SERVICE:GetVKEmbedParts()
local data=self:GetVKVideoId()
if!data then return nil,nil end

 local oid,id=string.match(data,"video%-(%d+)_(%d+)")
if!oid then
 oid,id=string.match(data,"live%-(%d+)_(%d+)")
end
 return oid,id
end

function SERVICE:IsVKLive()
local data=self:GetVKVideoId()
return data&&string.StartWith(data,"live-")||false
end

function SERVICE:IsTimed()
if self:IsVKLive()then
 return false
 end
 if self._istimed==nil then
 self._istimed=self:Duration()>0
 end
 return self._istimed
end
