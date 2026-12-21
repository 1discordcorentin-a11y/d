-- oink.industries
-- lua source: lua/autorun/stopwatch.lua











STOPWATCH_STOPPED,STOPWATCH_PLAYING,STOPWATCH_PAUSED=0,1,2










local Stopwatch={}
Stopwatch.__index=Stopwatch

local timer_now=RealTime





function Stopwatch.new(duration,callback)
assert(duration,"bad argument #1 to 'Stopwatch.new' (number expected)")
assert(callback,"bad argument #2 to 'Stopwatch.new' (function expected)")

local self=setmetatable({},Stopwatch)
self.playback_rate=1
 self.playback_now=timer_now()
self.playback_elapsed=0
 self.playback_duration=duration

 self.delay=duration
 self.state=STOPWATCH_STOPPED

 local mangled=string.format("stopwatch_%p",self)
timer.Create(mangled,duration,1,function()
if self.looping then

 self.playback_now=timer_now()
self.playback_elapsed=0
 self.playback_duration=duration
 self.delay=duration
 self:SetRate(self.playback_rate)
else

 self.playback_elapsed=self.playback_duration
 self.state=STOPWATCH_STOPPED
 end
 callback(self)
end)
timer.Stop(mangled)

self.timerid=mangled

 return self
end


setmetatable(Stopwatch,{
__call=function(self,...)
return self.new(...)
end
})


function Stopwatch:Pause()
if self.state==STOPWATCH_PLAYING then
 self.state=STOPWATCH_PAUSED
 timer.Pause(self.timerid)
end
end


function Stopwatch:Play()
if self.state==STOPWATCH_PAUSED then
 self.playback_now=timer_now()
self.state=STOPWATCH_PLAYING
 timer.UnPause(self.timerid)
end
end


function Stopwatch:UpdateTime()
if self.state==STOPWATCH_PLAYING then
 local now=timer_now()
local elapsed=(now - self.playback_now)*self.playback_rate

 self.playback_elapsed=self.playback_elapsed+elapsed
 self.playback_now=now
 end
end



function Stopwatch:Stop()
if self.state~=STOPWATCH_STOPPED then
 self:UpdateTime()
self.state=STOPWATCH_STOPPED
 timer.Stop(self.timerid)
end
end


function Stopwatch:Start()
if self.state==STOPWATCH_STOPPED then
 self.playback_now=timer_now()
self.state=STOPWATCH_PLAYING
 timer.Start(self.timerid)
end
 return self
end



function Stopwatch:GetDuration()
return self.playback_duration
end




function Stopwatch:SetDuration(duration)
self.playback_duration=duration
 self.delay=duration
 timer.Adjust(self.timerid,duration,nil,nil)
if self.playback_elapsed>duration then
 self:Stop()
end
 return self
end




function Stopwatch:SetRate(speed)
self:UpdateTime()
self.playback_rate=speed

 self.delay=(self.playback_duration/ speed)- self.playback_elapsed
 timer.Adjust(self.timerid,self.delay,nil,nil)
return self
end



function Stopwatch:GetRate()
return self.playback_rate
end




function Stopwatch:SetTime(n)
self.playback_now=timer_now()
self.playback_elapsed=n
 self.delay=(self.playback_duration - n)/ self.playback_rate

 timer.Adjust(self.timerid,self.delay,nil,nil)
return self
end



function Stopwatch:GetTime()
self:UpdateTime()
return self.playback_elapsed
end



function Stopwatch:GetState()
return self.state
end




function Stopwatch:SetLooping(loop)
if self.looping~=loop then
 self.looping=loop
 timer.Adjust(self.timerid,self.delay,0,nil)
end
 return self
end



function Stopwatch:GetLooping()
return self.looping
end

_G.StopWatch=Stopwatch
_G.Stopwatch=Stopwatch

return Stopwatch
