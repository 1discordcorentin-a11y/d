-- oink.industries
-- lua source: lua/mediaplayer/players/base/cl_fullscreen.lua
















local pcall=pcall
local RealTime=RealTime
local ScrW=ScrW
local ScrH=ScrH
local IsValid=IsValid

local FullscreenCvar=MediaPlayer.Cvars.Fullscreen





local function OnFullscreenConVarChanged(name,old,new)

new=tobool(new)
old=tobool(old)

if new~=old then
 print("=====================================")
print("MediaPlayer Fullscreen - Updated Behavior")
print("=====================================")
print("")
print("The 'mediaplayer_fullscreen' ConVar is no longer used.")
print("")
print("NEW INSTRUCTIONS:")
print("  • Look directly at a media player screen")
print("  • Press F11 to toggle fullscreen for that specific screen")
print("  • Only the targeted screen will enter fullscreen mode")
print("  • Other screens will continue playing normally")
print("")
print("=====================================")
end

end
cvars.AddChangeCallback(FullscreenCvar:GetName(),OnFullscreenConVarChanged)





function MediaPlayer.ToggleFullscreen(targetMP)
if!targetMP then

 for _,mp in pairs(MediaPlayer.List)do
 if mp._isFullscreen then
 targetMP=mp
 break
 end
 end


 if!targetMP then
 MediaPlayer.DispatchScreenTrace(function(mp,x,y)
if!targetMP then
 targetMP=mp
 end
 end)
end


 if!targetMP then
 return false
 end
 else


 for _,mp in pairs(MediaPlayer.List)do
 if mp._isFullscreen&&mp~=targetMP then
 MediaPlayer.ToggleFullscreen(mp)
break
 end
 end
 end


 targetMP._isFullscreen=!targetMP._isFullscreen
 targetMP._LastMediaUpdate=RealTime()


local media=targetMP:CurrentMedia()
if IsValid(media)&&IsValid(media.Browser)then
 local w,h=targetMP._isFullscreen&&ScrW()||nil,targetMP._isFullscreen&&ScrH()||nil
 media.Browser:SetSize(w,h,targetMP._isFullscreen)
end

 hook.Run(MP.EVENTS.FULLSCREEN_STATE_CHANGED,targetMP._isFullscreen,!targetMP._isFullscreen)

return true
end





inputhook.AddKeyPress(KEY_F11,"Toggle MediaPlayer Fullscreen",function()
MediaPlayer.ToggleFullscreen()
end)






function MEDIAPLAYER:DrawFullscreen()


if!self._isFullscreen then return end


 self._hudPaintFired=true

 local w,h=ScrW(),ScrH()
local media=self:CurrentMedia()

if IsValid(media)then


 if media.Draw then
 media:Draw(w,h)
else
 draw.SimpleText(MediaPlayer.L("mp.ui.unsupported_media"),"DermaDefault",w/ 2,h/ 2,color_white,TEXT_ALIGN_CENTER,TEXT_ALIGN_CENTER)
end


 local succ,err=pcall(self.DrawMediaInfo,self,media,w,h)
if!succ then
 print(err)
end

 else

 local browser=MediaPlayer.GetIdlescreen()

if IsValid(browser)then
 self:DrawHTML(browser,w,h)
end

 end

end
