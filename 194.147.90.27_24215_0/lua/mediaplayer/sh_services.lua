-- oink.industries
-- lua source: lua/mediaplayer/sh_services.lua
















MediaPlayer.Services={}

function MediaPlayer.RegisterService(service)

local base

 if service.Base then
 base=MediaPlayer.Services[service.Base]
elseif MediaPlayer.Services.base then
 base=MediaPlayer.Services.base
 end


 setmetatable(service,{__index=base})


local classname="mp_service_".. service.Id
 local _,BaseClassTable=debug.getupvalue(baseclass.Get,1)
if BaseClassTable[classname]then
 BaseClassTable[classname]=nil
 end


 baseclass.Set(classname,service)


MediaPlayer.Services[ service.Id]=service

 if MediaPlayer.DEBUG then
 print("MediaPlayer.RegisterService",service.Name)
end

end

function MediaPlayer.GetValidServiceNames(whitelist)
local tbl={}

for _,service in pairs(MediaPlayer.Services)do
 if!rawget(service,"Abstract")then
 if whitelist then
 if table.HasValue(whitelist,service.Id)then
 table.insert(tbl,service.Name)
end
 else
 table.insert(tbl,service.Name)
end
 end
 end

 return tbl
end

function MediaPlayer.GetSupportedServiceIDs()
local tbl={}

for _,service in pairs(MediaPlayer.Services)do
 if!rawget(service,"Abstract")then
 table.insert(tbl,service.Id)
end
 end

 return tbl
end

function MediaPlayer.ValidUrl(url)

for id,service in pairs(MediaPlayer.Services)do
 if service:Match(url)then
 return true
 end
 end

 return false

end

function MediaPlayer.GetServiceByUrl(url)

local service

 for id,s in pairs(MediaPlayer.Services)do
 if s:Match(url)then
 service=s
 break
 end
 end

 return service

end

function MediaPlayer.GetMediaForUrl(url,webpageFallback)

local service

 for id,s in pairs(MediaPlayer.Services)do
 if s:Match(url)then
 service=s
 break
 end
 end

 if!service then
 if webpageFallback then
 service=MediaPlayer.Services.www
 else
 service=MediaPlayer.Services.base
 end
 end

 return service:New(url)

end


do
 local path="services/"

local fullpath="mediaplayer/".. path

 local services={
"base",


"browser",
"youtube",
"bilibili",
"soundcloud",
"twitch",
"dailymotion",
"archive",
"gdrive",
"odysee",
"rumble",
"kick",
"ok",
"vk",
"mega",
"bitchute",


"resource",
"directmedia",
"webpage",


"audiofile",
"shoutcast",
}

for _,name in ipairs(services)do
 local clfile=path .. name .. "/cl_init.lua"
local svfile=path .. name .. "/init.lua"
local shfile=fullpath .. name .. ".lua"

if file.Exists(shfile,"LUA")then
 clfile=shfile
 svfile=shfile
 end

 SERVICE={}




do
 include(clfile)
end

 MediaPlayer.RegisterService(SERVICE)
SERVICE=nil
 end
end
