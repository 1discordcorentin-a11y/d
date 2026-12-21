-- oink.industries
-- lua source: lua/mediaplayer/services/mega/shared.lua
















DEFINE_BASECLASS("mp_service_base")

SERVICE.Name="MEGA"
SERVICE.Id="mega"
SERVICE.Base="browser"

SERVICE.PrefetchMetadata=true

local ValidTypes={
embed=true,
file=true,
}

function SERVICE:New(url)
local obj=BaseClass.New(self,url)
obj._data=obj:GetMegaFileKey()
return obj
end

function SERVICE:Match(url)
return string.find(url,"mega%.nz")~=nil
end

function SERVICE:GetMegaFileKey()
if self.megaKey then
 return self.megaKey
 end


 local path,data,key=string.match(self.url||"",
"mega%.nz/(%a+)/([%a%d-_]+)#([%a%d-_]+)")

if path&&ValidTypes[path]&&key then
 self.megaKey=data .. "#".. key
 return self.megaKey
 end

 return nil
end

function SERVICE:IsTimed()
if self._istimed==nil then
 self._istimed=self:Duration()>0
 end
 return self._istimed
end
