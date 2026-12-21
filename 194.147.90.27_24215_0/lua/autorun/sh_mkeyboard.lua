-- oink.industries
-- lua source: lua/autorun/sh_mkeyboard.lua
MKeyboard=MKeyboard||{}


MKeyboard.MIDI_CHANNEL_ID_MIN=0
MKeyboard.MIDI_CHANNEL_ID_MAX=15







MKeyboard.MAX_PROCESSING_DISTANCE=1200




MKeyboard.MAX_EMITTER_SOURCES=30




MKeyboard.MAX_ADDITIONAL_RELEASE_TIME=2.0


cleanup.Register("musical_keyboards")

CreateConVar(
"sbox_maxmusical_keyboards",
"3",FCVAR_ARCHIVE+FCVAR_NOTIFY+FCVAR_REPLICATED,
"Max. number of Musical Keyboards that one player can have",0
)

do
 local isDeveloperActive=cvars.Bool("developer")

function MKeyboard.GetDevMode()
return isDeveloperActive
 end

 cvars.AddChangeCallback("developer",function(_,_,newValue)
isDeveloperActive=tobool(newValue)
end)

local COLOR_TAG=Color(255,255,255)
local COLOR_SV=Color(3,169,244)
local COLOR_CL=Color(222,169,9)

function MKeyboard.Print(str,...)
if!isDeveloperActive then return end
 MsgC(COLOR_TAG,"[",SERVER&&COLOR_SV||COLOR_CL,"MKeyboard",COLOR_TAG,"] ",string.format(str,...),"\n")
end
end

function MKeyboard.ValidateNumber(v,min,max,default)
return math.Clamp(tonumber(v)||default,min,max)
end

function MKeyboard.SetNumber(t,k,v,min,max,default)
t[k]=MKeyboard.ValidateNumber(v,min,max,default)
end

function MKeyboard.JSONToTable(json)
if type(json)~="string"||json==""then
 return{}
end

 return util.JSONToTable(json)||{}
end

function MKeyboard.LoadDataFile(path)
MKeyboard.Print("Reading %s",path)
return file.Read(path,"DATA")
end

function MKeyboard.SaveDataFile(path,data)
MKeyboard.Print("Writing %s to %s",string.NiceSize(string.len(data)),path)
file.Write(path,data)
end

local function IncludeDir(dirPath,doInclude,doTransfer)
local files=file.Find(dirPath .. "*.lua","LUA")
local path

 for _,fileName in ipairs(files)do
 path=dirPath .. fileName

 if doInclude then
 MKeyboard.Print("Including %s",path)
include(path)
end

 if doTransfer then
 MKeyboard.Print("Adding %s to client Lua files",path)
AddCSLuaFile(path)
end
 end
end

















 do

 MKeyboard.URL_MIDI_GUIDE="https://steamcommunity.com/workshop/filedetails/discussion/2656563609/3199240042192880687/"

MKeyboard.NOTE_COLORS={
manual=Color(245,163,108),
automated=Color(196,0,226),
}


MKeyboard.instruments=MKeyboard.instruments||{}
MKeyboard.layouts=MKeyboard.layouts||{}
MKeyboard.sheets=MKeyboard.sheets||{}
MKeyboard.impulseResponses=MKeyboard.impulseResponses||{}

MKeyboard.Config=MKeyboard.Config||{}
MKeyboard.WebAudio=MKeyboard.WebAudio||{}


require("styled_theme")

StyledTheme.RegisterFont("MKeyboard_Large",0.022,{
font="Roboto",
weight=300,
})

StyledTheme.RegisterFont("MKeyboard_Small",0.015,{
font="Roboto",
weight=system.IsLinux()&&600||300,
})


IncludeDir("mkeyboard/",true,false)


IncludeDir("mkeyboard/client/",true,false)
IncludeDir("mkeyboard/client/vgui/",true,false)
IncludeDir("mkeyboard/client/autoload/",true,false)
end
