-- oink.industries
-- lua source: lua/autorun/mediaplayer.lua
















local basepath="mediaplayer/"

local playerTypes={
["entity"]=true,
["spatial"]=true,
["mimic"]=true,
}

local function IncludeMP(filepath)
include(basepath .. filepath)
end

local function PreLoadMediaPlayer()

if MediaPlayer then
 MediaPlayer.__refresh=true


 local _,BaseClassTable=debug.getupvalue(baseclass.Get,1)
for classname,_ in pairs(BaseClassTable)do
 if classname:find("mp_")then
 BaseClassTable[classname]=nil
 end
 end
 end
end

local function PostLoadMediaPlayer()

























end

local function LoadMediaPlayer()
print("Loading 'mediaplayer' addon...")

PreLoadMediaPlayer()


IncludeCS "includes/extensions/sh_url.lua"
IncludeCS "includes/modules/EventEmitter.lua"













do

 include "includes/modules/browserpool.lua"
include "includes/modules/inputhook.lua"
include "includes/modules/htmlmaterial.lua"
include "includes/modules/spritesheet.lua"


IncludeMP "cl_init.lua"
end








 do
 include "menubar/mp_options.lua"
include "properties/mediaplayer.lua"
include "sandbox/mediaplayer_dupe.lua"
end








 do
 include "mp_menu/cl_init.lua"
end

 PostLoadMediaPlayer()
end


LoadMediaPlayer()
