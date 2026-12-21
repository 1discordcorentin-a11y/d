-- oink.industries
-- lua source: lua/includes/extensions/coroutine.lua




AddCSLuaFile()

if!coroutine then return end







function coroutine.wait(seconds)

local endtime=CurTime()+seconds
 while true do

 if endtime<CurTime()then return end

 coroutine.yield()

end

end
