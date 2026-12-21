-- oink.industries
-- lua source: lua/mediaplayer/cl_init.lua
















if MediaPlayer then
 if MediaPlayer.__refresh then
 MediaPlayer.__refresh=nil
 else
 return
 end
end

include "controls/dmediaplayerhtml.lua"
include "controls/dhtmlcontrols.lua"
include "controls/dmediaplayerrequest.lua"
include "shared.lua"
include "cl_chromeerror.lua"
include "cl_requests.lua"
include "cl_idlescreen.lua"
include "cl_screen.lua"

function MediaPlayer.Volume(volume)

local cur=MediaPlayer.Cvars.Volume:GetFloat()

if volume then


 volume=volume>1&&volume/ 100||volume


 RunConsoleCommand("mediaplayer_volume",volume)

hook.Run(MP.EVENTS.VOLUME_CHANGED,volume,cur)

cur=volume

 end

 return cur

end

local muted=false
local previousVolume
function MediaPlayer.ToggleMute()
if!muted then
 previousVolume=MediaPlayer.Volume()
end

 local vol=muted&&previousVolume||0
 MediaPlayer.Volume(vol)
muted=!muted
end

function MediaPlayer.Resolution(resolution)

if resolution then
 resolution=math.Clamp(resolution,16,4096)
RunConsoleCommand("mediaplayer_resolution",resolution)
end

 return MediaPlayer.Cvars.Resolution:GetFloat()

end






function MediaPlayer.SetBrowserSize(browser,w,h,mp)

local fullscreen=IsValid(mp)&&mp._isFullscreen

 if fullscreen then
 w,h=ScrW(),ScrH()
end

 browser:SetSize(w,h,fullscreen)
end

function MediaPlayer.OpenRequestMenu(mp)

if IsValid(MediaPlayer._RequestMenu)then
 return
 end

 mp=MediaPlayer.GetByObject(mp)

if!mp then
 Error("MediaPlayer.OpenRequestMenu: Invalid media player.\n")
return
 end

 local req=vgui.Create("MPRequestFrame")
req:SetMediaPlayer(mp)
req:MakePopup()
req:Center()

req.OnClose=function()
MediaPlayer._RequestMenu=nil
 end

 MediaPlayer._RequestMenu=req

end

function MediaPlayer.MenuRequest(url)

local menu=MediaPlayer._RequestMenu

 if!IsValid(menu)then
 return
 end

 local mp=menu:GetMediaPlayer()

menu:Close()

MediaPlayer.Request(mp,url)

end





local COLOR_PREFIX=Color(52,152,219)
local COLOR_ERROR=Color(255,80,80)
local COLOR_SUCCESS=Color(80,255,80)
local COLOR_TEXT=Color(255,255,255)

local MessageTypes={
["error"]={color=COLOR_ERROR,sound="buttons/button10.wav"},
["success"]={color=COLOR_SUCCESS,sound="buttons/button15.wav"},
["info"]={color=COLOR_PREFIX,sound=nil},
}

function MediaPlayer.ChatPrint(message,messageType)
local mt=MessageTypes[messageType||"info"]||MessageTypes["info"]

chat.AddText(
mt.color,"[Media Player] ",
COLOR_TEXT,tostring(message)
)

if mt.sound then
 surface.PlaySound(mt.sound)
end
end

function MediaPlayer.ChatError(message)
MediaPlayer.ChatPrint(message,"error")
end

function MediaPlayer.ChatSuccess(message)
MediaPlayer.ChatPrint(message,"success")
end





local common={
font="Roboto Medium",
antialias=true,
extended=true,
weight=400
}

surface.CreateFont("MediaTitle",table.Merge(common,{size=72}))
surface.CreateFont("MediaRequestButton",table.Merge(common,{size=26}))
