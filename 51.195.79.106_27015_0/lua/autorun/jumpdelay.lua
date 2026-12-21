-- oink.industries
-- lua source: lua/autorun/jumpdelay.lua
local jumpDelay = 0.01
local jumpLength = 0.1
local historySize = 128
local jumpState = util.PlayerCache()

hook.Remove("StartCommand", "JumpDelay")
hook.Add("SetupMove", "JumpDelay", function(pl, mv, cmd)
	local number = cmd:CommandNumber()
	if number == 0 then return end

	local history = jumpState[pl]
	if not history then
		history = {}
		jumpState[pl] = history
	end

	-- Prediction can rewind: start from the preceding command, not the last hook call.
	local prev = history[(number - 1) % historySize]
	if prev and prev.number ~= number - 1 then prev = nil end
	local grounded = pl:OnGround()
	local down = mv:KeyDown(IN_JUMP)
	local landed = prev and prev.landed
	local pressed = prev and prev.pressed
	local buffered = prev and prev.buffered
	if grounded and prev and not prev.grounded then
		landed = number
		buffered = nil
	end
	if not down then pressed = nil elseif not pressed then pressed = number end

	local interval = engine.TickInterval()
	local delaying = landed and (number - landed) * interval <= jumpDelay
	if delaying and pressed and pressed >= landed then
		buffered = number
		mv:SetButtons(bit.band(mv:GetButtons(), bit.bnot(IN_JUMP)))
	elseif not delaying and buffered and (number - buffered) * interval <= jumpDelay + jumpLength then
		mv:SetButtons(bit.bor(mv:GetButtons(), IN_JUMP))
	end

	local slot = number % historySize
	local state = history[slot] or {}
	state.number, state.grounded = number, grounded
	state.landed, state.pressed, state.buffered = landed, pressed, buffered
	history[slot] = state
end)

