-- oink.industries
-- lua source: addons/script_dev/lua/autorun/client/cl_garbage.lua
local timer_Remove = timer.Remove

local gc = collectgarbage
local SysTime = SysTime
local limit, die = 1 / 300, 0, 0
local create, yield, resume = coroutine.create, coroutine.yield, coroutine.resume
local timerCreate = timer.Create
local running = false

local tag = "CollectGarbage"

local function _gc()
	while gc("step", 1) do
		if SysTime() > die then
			yield()
		end
	end
end

timerCreate(tag, 60, 0, function()
	if running then
		return
	end

	running = true
	local co = create(_gc)

	timerCreate(tag .. " Process", 0, 0, function()
		die = SysTime() + limit
		if co == nil or not resume(co) then
			timer_Remove(tag .. " Process")
			running = false
		end
	end)
end)

gc("stop")
