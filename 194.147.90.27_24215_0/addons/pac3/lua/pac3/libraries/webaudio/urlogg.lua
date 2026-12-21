-- oink.industries
-- lua source: addons/pac3/lua/pac3/libraries/webaudio/urlogg.lua


pac.webaudio=pac.webaudio||{}
local webaudio=pac.webaudio

webaudio.Debug=0

webaudio.SampleRate=nil

webaudio.SpeedOfSound=340.29

function webaudio.DebugPrint(str,...)
if webaudio.Debug==0 then return end

 if webaudio.Debug>=1 then
 if epoe then

 epoe.MsgC(Color(0,255,0),"[WebAudio] ")
epoe.MsgC(Color(255,255,255),str)
epoe.Print("")
end

 pac.Message(Color(0,255,0),"[WebAudio] ",Color(255,255,255),str,...)
end

 if webaudio.Debug>=2 then
 if easylua then
 easylua.PrintOnServer("[WebAudio] ".. str .. ' '.. table.concat({...},', '))
end
 end
end

function webaudio.GetSampleRate()
return webaudio.SampleRate
end

local volume=GetConVar("volume")
local snd_mute_losefocus=GetConVar("snd_mute_losefocus")

pac.AddHook("Think","webaudio",function()
if!webaudio.Browser.IsInitialized()then
 if!webaudio.Browser.IsInitializing()then
 webaudio.Browser.Initialize()
end
 return
 end


 if!system.HasFocus()&&snd_mute_losefocus:GetBool()then

 webaudio.Browser.SetVolume(0)
else
 webaudio.Browser.SetVolume(volume:GetFloat())
end

 webaudio.Streams.Think()
webaudio.Browser.Think()
end)
