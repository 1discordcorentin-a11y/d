-- oink.industries
-- lua source: lua/mediaplayer/services/odysee/shared.lua
















DEFINE_BASECLASS("mp_service_base")

SERVICE.Name="Odysee"
SERVICE.Id="odysee"
SERVICE.Base="browser"









local function ExtractOdyseePath(url)
if!url||url==""then return nil end


 local path=string.match(url,"odysee%.com(/[^%s?#]*)")
if!path||path==""||path=="/"then
 return nil
 end


 if string.sub(path,-1)=="/"&&#path>1 then
 path=string.sub(path,1,-2)
end

 return path
end


local function ParseOdyseeEmbedPath(path)
if!path then return nil end


 if string.StartWith(path,"/$")then
 return nil
 end


 local channel,claim=string.match(path,"^/(@[^/]+)/([^/]+)$")
if channel&&claim&&claim~=""then
 return channel .. "/".. claim
 end




 local claimOnly=string.match(path,"^/([^/]+)$")
if claimOnly&&claimOnly~=""then
 if string.StartWith(claimOnly,"@")then
 return nil
 end
 if string.StartWith(claimOnly,"$")then
 return nil
 end
 return claimOnly
 end

 return nil
end

function SERVICE:New(url)
local obj=BaseClass.New(self,url)
obj._data=obj:GetOdyseeEmbedPath()
return obj
end

function SERVICE:Match(url)
local path=ExtractOdyseePath(url)
return ParseOdyseeEmbedPath(path)~=nil
end


function SERVICE:GetOdyseeEmbedPath()
if self._odyseeEmbedPath~=nil then
 return self._odyseeEmbedPath
 end

 local path=self.urlinfo&&self.urlinfo.path
 if!path||path==""then
 path=ExtractOdyseePath(self.url)
end

 local embed=ParseOdyseeEmbedPath(path)
self._odyseeEmbedPath=embed||""
return self._odyseeEmbedPath
end


function SERVICE:GetOdyseeVideoId()
return self:GetOdyseeEmbedPath()
end

function SERVICE:GetOdyseeChannel()
local path=self.urlinfo&&self.urlinfo.path
 if!path||path==""then
 path=ExtractOdyseePath(self.url)
end
 if!path then return nil end
 return string.match(path,"^/(@[^/]+)/")
end

function SERVICE:IsTimed()
return self._metadata&&self._metadata.duration&&self._metadata.duration>0
end
