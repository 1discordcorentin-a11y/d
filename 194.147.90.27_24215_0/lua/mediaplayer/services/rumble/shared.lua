-- oink.industries
-- lua source: lua/mediaplayer/services/rumble/shared.lua
















DEFINE_BASECLASS("mp_service_base")

SERVICE.Name="Rumble"
SERVICE.Id="rumble"
SERVICE.Base="browser"

function SERVICE:New(url)
local obj=BaseClass.New(self,url)
obj._data=obj:GetRumbleVideoId()
return obj
end

function SERVICE:Match(url)
if!url||!string.find(url,"rumble%.com")then
 return false
 end


 if string.match(url,"rumble%.com/[^%s?#]+%.html")then
 return true
 end


 if string.match(url,"rumble%.com/shorts/[%w%-_]+")then
 return true
 end

 return false
end







function SERVICE:GetRumbleVideoId()
if self.videoId then
 return self.videoId
 end

 local path=self.urlinfo&&self.urlinfo.path
 if!path&&self.url then
 path=string.match(self.url,"rumble%.com(/[^%s?#]*)")
end
 if!path then
 return nil
 end

 local slug=string.match(path,"/([%w%p%-_]+)%.html")
if slug then
 self.videoId=slug
 self._rumbleIsShort=false
 return slug
 end


 local shortId=string.match(path,"^/shorts/([%w%-_]+)")
if shortId then
 self.videoId="shorts/".. shortId
 self._rumbleIsShort=true
 return self.videoId
 end

 return nil
end

function SERVICE:IsRumbleShort()
if self._rumbleIsShort~=nil then
 return self._rumbleIsShort
 end
 local id=self:GetRumbleVideoId()
return id&&string.StartWith(id,"shorts/")||false
end

function SERVICE:IsTimed()
if self._metadata&&self._metadata.duration then
 return self._metadata.duration>0
 end
 return true
end
