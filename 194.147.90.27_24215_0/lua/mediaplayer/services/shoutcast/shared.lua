-- oink.industries
-- lua source: lua/mediaplayer/services/shoutcast/shared.lua
















DEFINE_BASECLASS("mp_service_af")

SERVICE.Name="SHOUTcast Radio"
SERVICE.Id="scr"
SERVICE.Base="af"

SERVICE.PrefetchMetadata=true

function SERVICE:Match(url)
url=string.lower(url||"")



if url:find("shoutcast%.com/sbin/tunein%-station")&&url:find("[?&]id=%d+")then
 return true
 end


 if url:find("%.pls")then
 return true
 end


 if url:find("%.m3u")&&!url:find("%.m3u8")then
 return true
 end

 return false
end


function SERVICE:IsTimed()
return false
end
