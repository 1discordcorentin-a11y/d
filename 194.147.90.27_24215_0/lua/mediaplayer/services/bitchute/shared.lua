-- oink.industries
-- lua source: lua/mediaplayer/services/bitchute/shared.lua
















DEFINE_BASECLASS("mp_service_base")

SERVICE.Name="BitChute"
SERVICE.Id="bitchute"
SERVICE.Base="browser"

function SERVICE:New(url)
local obj=BaseClass.New(self,url)
obj._data=obj:GetBitChuteVideoId()
return obj
end

function SERVICE:Match(url)
if!url then return false end
 if!string.find(url,"bitchute%.com")then
 return false
 end


 if string.match(url,"bitchute%.com/video/[%w%-_]+")then
 return true
 end
 if string.match(url,"bitchute%.com/embed/[%w%-_]+")then
 return true
 end

 return false
end

function SERVICE:GetBitChuteVideoId()
if self.videoId then
 return self.videoId
 end

 local path=self.urlinfo&&self.urlinfo.path
 if!path&&self.url then
 path=string.match(self.url,"bitchute%.com(/[^%s?#]*)")
end
 if!path then
 return nil
 end


 local videoId=string.match(path,"^/video/([%w%-_]+)")
||string.match(path,"^/embed/([%w%-_]+)")

if videoId then
 self.videoId=videoId
 end

 return videoId
end


function SERVICE:IsTimed()
if self._metadata~=nil&&self._metadata.duration~=nil then
 return tonumber(self._metadata.duration)>0
 end
 return true
end
