-- oink.industries
-- lua source: addons/starfallex/lua/starfall/libs_sh/coroutine.lua

local checkluatype=SF.CheckLuaType
local coroutine=coroutine





SF.RegisterLibrary("coroutine")

SF.RegisterType("thread",true,false)


return function(instance)


local coroutine_library=instance.Libraries.coroutine
local thread_meta,wrap,unwrap=instance.Types.thread,instance.Types.thread.Wrap,instance.Types.thread.Unwrap


local coroutines={}
local coroutineStackLevels={}

local function cleanupThread(thread)
local unwrapped=unwrap(coroutines[thread])
coroutineStackLevels[unwrapped.thread]=nil
 coroutineStackLevels[unwrapped.func]=nil
 unwrapped.thread=nil
 unwrapped.func=nil
 coroutines[thread]=nil
end

instance:AddHook("deinitialize",function()
for thread in pairs(coroutines)do
 cleanupThread(thread)
end
end)
instance.canyield=true


local function createCoroutine(func)

local curthread=coroutine.running()
local stacklevel=math.max(
curthread&&coroutineStackLevels[curthread]&&coroutineStackLevels[curthread]+1||0,
coroutineStackLevels[func]&&coroutineStackLevels[func]+1||0
)
if stacklevel==128 then SF.Throw("Coroutine stack overflow!",3)end



 local wrappedFunc=coroutine.wrap(function()
local thread=coroutine.running()
local function cleanup(...)cleanupThread(thread)return ...end
 return cleanup(func(coroutine.yield(thread)))
end)

local thread=wrappedFunc()

local wrappedThread=wrap({thread=thread,func=wrappedFunc})

coroutines[thread]=wrappedThread
 coroutineStackLevels[thread]=stacklevel
 coroutineStackLevels[wrappedFunc]=stacklevel

 return wrappedFunc,wrappedThread
end




function coroutine_library.create(func)
checkluatype(func,TYPE_FUNCTION)
local wrappedFunc,wrappedThread=createCoroutine(func)
return wrappedThread
end




function coroutine_library.wrap(func)
checkluatype(func,TYPE_FUNCTION)
local wrappedFunc,wrappedThread=createCoroutine(func)
return wrappedFunc
end





function coroutine_library.resume(thread,...)
local func=unwrap(thread).func
 if func==nil then SF.Throw("cannot resume dead coroutine",2)end
 return func(...)
end




function coroutine_library.yield(...)
local thread=coroutine.running()
if thread&&coroutines[thread]&&instance.canyield then
 return coroutine.yield(...)
else
 SF.Throw("attempt to yield across C-call boundary",2)
end
end




function coroutine_library.status(thread)
local thread=unwrap(thread).thread
 if thread==nil then return "dead"end
 return coroutine.status(thread)
end



function coroutine_library.running()
local thread=coroutine.running()
return coroutines[thread]
end



function coroutine_library.wait(time)
local thread=coroutine.running()
if thread&&coroutines[thread]then
 checkluatype(time,TYPE_NUMBER)
coroutine.wait(time)
else
 SF.Throw("attempt to yield across C-call boundary",2)
end
end

end
