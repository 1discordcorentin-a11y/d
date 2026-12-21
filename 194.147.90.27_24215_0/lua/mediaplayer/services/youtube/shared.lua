-- oink.industries
-- lua source: lua/mediaplayer/services/youtube/shared.lua
















DEFINE_BASECLASS("mp_service_base")

SERVICE.Name="YouTube"
SERVICE.Id="yt"
SERVICE.Base="browser"




SERVICE.PrefetchMetadata=true



SERVICE.ForceHTMLScraping=false

local YtVideoIdPattern="[%a%d-_]+"
local UrlSchemes={
"youtube%.com/watch%?v=".. YtVideoIdPattern,
"youtube%.com/shorts/".. YtVideoIdPattern,
"youtu%.be/".. YtVideoIdPattern,
}

function SERVICE:New(url)
local obj=BaseClass.New(self,url)
obj._data=obj:GetYouTubeVideoId()
return obj
end

function SERVICE:Match(url)
for _,pattern in pairs(UrlSchemes)do
 if string.find(url,pattern)then
 return true
 end
 end

 return false
end

function SERVICE:IsTimed()
if self._istimed==nil then

 self._istimed=self:Duration()>0
 end

 return self._istimed
end

function SERVICE:GetYouTubeVideoId()

local videoId

 if self.videoId then

 videoId=self.videoId

 elseif self.urlinfo then

 local url=self.urlinfo


 if url.query&&url.query.v&&#url.query.v>0 then
 videoId=url.query.v


 elseif url.path&&string.match(url.path,"^/shorts/([%a%d-_]+)")then
 videoId=string.match(url.path,"^/shorts/([%a%d-_]+)")


elseif string.match(url.host,"youtu.be")&&
url.path&&string.match(url.path,"^/([%a%d-_]+)$")then

 videoId=string.match(url.path,"^/([%a%d-_]+)$")
end

 self.videoId=videoId

 end

 return videoId

end
