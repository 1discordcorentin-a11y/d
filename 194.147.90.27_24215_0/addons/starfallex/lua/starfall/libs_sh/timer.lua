-- oink.industries
-- lua source: addons/starfallex/lua/starfall/libs_sh/timer.lua

local checkluatype=SF.CheckLuaType
local timer=timer

local timer_count=SF.LimitObject("timer","timer",200,"The number of concurrent starfall timers")






SF.RegisterLibrary("timer")


return function(instance)

local timers={}

instance:AddHook("deinitialize",function()
for name,_ in pairs(timers)do
 timer.Remove(name)
timer_count:free(instance.player,1)
end
end)


local timer_library=instance.Libraries.timer









timer_library.curtime=CurTime







timer_library.realtime=RealTime






timer_library.systime=SysTime






timer_library.frametime=FrameTime



local function mangle_timer_name(name)
return "sftimer_"..tostring(instance).."_"..name
end

local simple_int=0
local function mangle_simpletimer_name()
simple_int=simple_int+1
 return "sftimersimple_"..tostring(instance).."_"..simple_int
end

local function createTimer(name,delay,reps,func,simple)
local timername
 if simple then
 timername=mangle_simpletimer_name()
else
 timername=mangle_timer_name(name)
end

 if!timers[timername]then
 timer_count:use(instance.player,1)
end

 local timerdata={reps=reps,func=func}
timers[timername]=timerdata

 timer.Create(timername,delay,reps,function()
if timerdata.reps~=0 then
 timerdata.reps=timerdata.reps - 1
 if timerdata.reps<=0 then
 timers[timername]=nil
 timer_count:free(instance.player,1)
end
 end
 instance:runFunction(timerdata.func)
end)
end






function timer_library.create(name,delay,reps,func)
checkluatype(name,TYPE_STRING)
checkluatype(delay,TYPE_NUMBER)
checkluatype(reps,TYPE_NUMBER)
checkluatype(func,TYPE_FUNCTION)

name=string.sub(name,1,512)
delay=math.max(delay,0.001)
reps=math.max(reps,0)

createTimer(name,delay,reps,func,false)
end




function timer_library.simple(delay,func)
checkluatype(delay,TYPE_NUMBER)
checkluatype(func,TYPE_FUNCTION)

delay=math.max(delay,0.001)

createTimer("",delay,1,func,true)
end



function timer_library.remove(name)
checkluatype(name,TYPE_STRING)

local timername=mangle_timer_name(name)
if timers[timername]then
 timer_count:free(instance.player,1)
timers[timername]=nil
 timer.Remove(timername)
end
end




function timer_library.exists(name)
checkluatype(name,TYPE_STRING)
return timer.Exists(mangle_timer_name(name))
end




function timer_library.stop(name)
checkluatype(name,TYPE_STRING)
return timer.Stop(mangle_timer_name(name))
end




function timer_library.start(name)
checkluatype(name,TYPE_STRING)

return timer.Start(mangle_timer_name(name))
end







function timer_library.adjust(name,delay,reps,func)
checkluatype(name,TYPE_STRING)
checkluatype(delay,TYPE_NUMBER)

local timername=mangle_timer_name(name)
local data=timers[timername]

if data then
 delay=math.max(delay,0.001)
if reps~=nil then checkluatype(reps,TYPE_NUMBER)reps=math.max(reps,0)data.reps=reps end
 if func~=nil then checkluatype(func,TYPE_FUNCTION)data.func=func end
 return timer.Adjust(timername,delay,reps)
else
 return false
 end
end




function timer_library.pause(name)
checkluatype(name,TYPE_STRING)

return timer.Pause(mangle_timer_name(name))
end




function timer_library.unpause(name)
checkluatype(name,TYPE_STRING)

return timer.UnPause(mangle_timer_name(name))
end




function timer_library.toggle(name)
checkluatype(name,TYPE_STRING)

return timer.Toggle(mangle_timer_name(name))
end




function timer_library.timeleft(name)
checkluatype(name,TYPE_STRING)

return timer.TimeLeft(mangle_timer_name(name))
end




function timer_library.repsleft(name)
checkluatype(name,TYPE_STRING)

return timer.RepsLeft(mangle_timer_name(name))
end



function timer_library.getTimersLeft()
return timer_count:check(instance.player)
end

end
