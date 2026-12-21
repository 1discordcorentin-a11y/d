-- oink.industries
-- lua source: addons/utime_improved/lua/autorun/sh_utime.lua
local meta=FindMetaTable("Player")







function meta:GetUTime()
return self:GetCBInt("TotalUTime")
end

function meta:GetUTimeSessionTime()
return CurTime()- self:GetCreationTime()
end

function meta:GetUTimeTotalTime()
return self:GetUTime()+CurTime()- self:GetCreationTime()
end
