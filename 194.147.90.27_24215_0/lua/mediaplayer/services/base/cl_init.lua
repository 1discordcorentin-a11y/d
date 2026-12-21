-- oink.industries
-- lua source: lua/mediaplayer/services/base/cl_init.lua
















include "shared.lua"

function SERVICE:Volume(volume)
if volume then
 self._volume=tonumber(volume)||self._volume
 end
 return self._volume
end

function SERVICE:IsPaused()
return self._PauseTime~=nil
end

function SERVICE:Stop()
self._playing=false
 self:emit("stop")
end

function SERVICE:PlayPause()
if self:IsPlaying()then
 self:Pause()
else
 self:Play()
end
end

function SERVICE:Sync()

end

function SERVICE:NetWriteRequest()

end

function SERVICE:OnMousePressed(x,y)
end

function SERVICE:OnMouseWheeled(scrollDelta)
end

function SERVICE:IsMouseInputEnabled()
return false
end
