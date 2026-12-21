-- oink.industries
-- lua source: lua/mediaplayer/services/archive/shared.lua
















DEFINE_BASECLASS("mp_service_base")

SERVICE.Name="Internet Archive"
SERVICE.Id="ia"
SERVICE.Base="browser"

local urllib=url

function SERVICE:New(url)
local obj=BaseClass.New(self,url)
obj._data=obj:GetArchiveVideoId()
return obj
end

local function parseURL(url)
local success,urlinfo=pcall(urllib.parse2,url)
if!success then return false end

 return urlinfo
end

function SERVICE:Match(url)

local info=parseURL(url)
if info then
 if info.host&&info.host:match("archive%.org")&&
info.path&&info.path:match("^/details/(.+)$")then
 return true
 end
 end


 return false
end

function SERVICE:GetArchiveVideoId()

local videoId

 if self.videoId then

 videoId=self.videoId

 elseif self.urlinfo then

 local url=self.urlinfo


 local identifier=url.path:match("^/details/([^/]+)")
if identifier then


 local file=url.path:match("^/details/[^/]+/(.+)$")


if file then
 local success,decoded=pcall(urllib.unescape,file)
if success then
 file=decoded
 end
 end

 self.videoId=identifier ..(file&&",".. file||"")
end

 end

 return videoId

end
