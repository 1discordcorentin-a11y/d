-- oink.industries
-- lua source: lua/autorun/duckdelay.lua
local DuckDelay = 0.25

local DuckState = util.PlayerCache()
hook.Add("StartCommand", "DuckDelay", function(pl, cmd)
	local duck_want = cmd:KeyDown(IN_DUCK)

	local state = DuckState[pl]
	if not state then
		state = {state = duck_want, next = 0}
		DuckState[pl] = state
	elseif pl:OnGround() then
		state.state = duck_want
		state.next = 0
	elseif duck_want ~= state.state then
		if CurTime() >= state.next then
			state.state = duck_want
			state.next = CurTime() + DuckDelay
		else
			if state.state then
				cmd:AddKey(IN_DUCK)
			else
				cmd:RemoveKey(IN_DUCK)
			end
		end
	end
end)

-- hook.Add("HUDPaint", "DuckDelay", function()
-- 	if not LocalPlayer():IsAdmin() then return end
-- 	draw.RoundedBox(10, 200, 200, 60, 60, LocalPlayer():Crouching() and Color(0, 255, 0) or Color(0, 0, 255))
-- end)

