-- oink.industries
-- lua source: lua/mediaplayer/services/audiofile/shared.lua
















local urllib=url

SERVICE.Name="Audio file"
SERVICE.Id="af"

SERVICE.PrefetchMetadata=true

local SupportedEncodings={
"([^/]+%.mp3)",
"([^/]+%.wav)",
"([^/]+%.ogg)"
}

function SERVICE:Match(url)
url=string.lower(url||"")


for _,encoding in pairs(SupportedEncodings)do
 if url:find(encoding)then
 return true
 end
 end

 return false
end
