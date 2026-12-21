-- oink.industries
-- lua source: addons/easychat/lua/easychat/unicode_transliterator.lua
local LOOKUP_URL="https://raw.githubusercontent.com/Earu/EasyChat/master/external_data/transliteration_lookup.json"
local LOOKUP_PATH="easychat/transliteration_lookup.json"
local MAX_SUPPORTED_UNICODE=0xFFFF

local transliterator={}

transliterator.Lookup={}
transliterator.Ready=false

local function fail(err)
EasyChat.Print(true,err)
transliterator.Ready=false
end

local function load_lookup(json)
local global_lookup=util.JSONToTable(json)
transliterator.Lookup=global_lookup&&global_lookup.characters||{}
transliterator.Ready=true
end

if file.Exists(LOOKUP_PATH,"DATA")then
 local json=file.Read(LOOKUP_PATH,"DATA")
load_lookup(json)
else
 local function fetch_lookup(retries)
retries=retries||0

 local http_params={
url=LOOKUP_URL,
method="get",
headers={},
success=function(code,json)
if code~=200 then
 fail("Could not fetch transliteration lookup: ".. string.format("HTTP CODE %d",code))
return
 end

 if#json==0 then
 fail("Transliteration lookup is empty?!")
timer.Simple(retries*5,function()
fetch_lookup(retries+1)
end)

return
 end

 if!file.Exists("easychat","DATA")then
 file.CreateDir("easychat")
end

 file.Write(LOOKUP_PATH,json)
load_lookup(json)
end,
failed=function(err)
fail("Could not fetch transliteration lookup: ".. err)
timer.Simple(retries*5,function()
fetch_lookup(retries+1)
end)
end,
}

local success,err=pcall(HTTP,http_params)
if!success||(success&&err~=true)then
 fail("Could not fetch transliteration lookup: "..(err||"unsuccessfull"))
timer.Simple(retries*5,function()
fetch_lookup(retries+1)
end)
end
 end


 timer.Simple(0,function()
fetch_lookup()
end)
end

function transliterator:IsRenderable(input)
for _,code_point in utf8.codes(input)do
 if code_point>MAX_SUPPORTED_UNICODE then
 return false
 end
 end

 return true
end


function transliterator:Transliterate(input)
if!input then return ""end
 if#input==0 then return ""end

 input=utf8.force(input)


if self:IsRenderable(input)then return input end
 if!self.Ready then return input end

 local output=""
for _,code_point in utf8.codes(input)do
 if code_point<=MAX_SUPPORTED_UNICODE then
 output=output .. utf8.char(code_point)
else
 local high=bit.rshift(code_point,8)
local low=bit.band(code_point,0xff)
local transliteration=self.Lookup[high]
if transliteration then
 output=output .. transliteration[low+1]
end
 end
 end

 return output
end

return transliterator
