-- oink.industries
-- lua source: lua/mediaplayer/services/kick/shared.lua
















DEFINE_BASECLASS("mp_service_base")

SERVICE.Name="Kick"
SERVICE.Id="kick"
SERVICE.Base="browser"

local Ignored={
category=true,
browse=true,
videos=true,
}

function SERVICE:New(url)
local obj=BaseClass.New(self,url)
obj._data=obj:GetKickData()
return obj
end

function SERVICE:Match(url)
if!url||!string.find(url,"kick%.com")then
 return false
 end

 local path=string.match(url,"kick%.com(/[^%s?#]*)")||""


if string.match(path,"^/([%a%d-_]+)/videos/([%w%-]+)")then
 return true
 end


 local data=string.match(path,"^/([%a%d-_]+)/?$")
||string.match(path,"^/([%a%d-_]+)")
if data&&!Ignored[data]then
 return true
 end

 return false
end






function SERVICE:GetKickData()
if self._kickData then
 return self._kickData
 end

 local path=self.urlinfo&&self.urlinfo.path
 if!path&&self.url then
 path=string.match(self.url,"kick%.com(/[^%s?#]*)")
end
 if!path then return nil end

 local channel,uuid=string.match(path,"^/([%a%d-_]+)/videos/([%w%-]+)")
if channel&&uuid then
 self._kickData=channel .. "/videos/".. uuid
 self._kickVodId=uuid
 self._kickChannel=channel
 return self._kickData
 end

 local live=string.match(path,"^/([%a%d-_]+)")
if live&&!Ignored[live]then
 self._kickData=live
 self._kickChannel=live
 return live
 end

 return nil
end

function SERVICE:GetKickChannel()
if self._kickChannel then return self._kickChannel end
 self:GetKickData()
return self._kickChannel
end

function SERVICE:GetKickVodId()
if self._kickVodId then return self._kickVodId end
 self:GetKickData()
return self._kickVodId
end

function SERVICE:IsKickVOD()
return self:GetKickVodId()~=nil
end

function SERVICE:IsTimed()
return self:IsKickVOD()
end
