-- oink.industries
-- lua source: lua/preinit/prof_sh.lua
Prof = Prof or {}
local Prof = Prof

Prof.timer_create = Prof.timer_create or timer.Create
function timer.Create(name, delay, rep, func)
	if not func then
		timer.Remove(name)
		return
	end

	local id = name .. " " .. delay .. " " .. rep
	return Prof.timer_create(name, delay, rep, function()
		Prof.start()
		func()
		Prof.finish("Timer", id)
	end)
end

Prof.timer_adjust = Prof.timer_adjust or timer.Adjust
function timer.Adjust(name, delay, rep, func)
	if not func then
		timer.Remove(name)
		return
	end

	local id = name .. " " .. delay .. " " .. rep
	return Prof.timer_adjust(name, delay, rep, function()
		Prof.start()
		func()
		Prof.finish("Timer", id)
	end)
end
