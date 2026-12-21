-- oink.industries
-- lua source: lua/mediaplayer/services/resource/shared.lua
















SERVICE.Name="Resource"
SERVICE.Id="res"
SERVICE.Base="browser"
SERVICE.Abstract=true

SERVICE.FileExtensions={}

local urllib=url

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
 return false
 end


 local ext=info["file"]&&info["file"]["ext"]||false
 if ext then
 for _,ext2 in pairs(self.FileExtensions)do
 if ext==ext2 then
 return true
 end
 end
 end
 end


 return false
end

function SERVICE:IsTimed()
return false
end
