-- oink.industries
-- lua source: gamemodes/darkrp/gamemode/modules/gametables/riichi/cl_riichi_audio.lua
local warned = {}

local function current(game)
	return not game.removed and IsValid(game.ent) and game.ent.game == game
end

local function seated(game)
	local snapshot = game.snapshot
	return snapshot and type(snapshot.seat) == "number" and snapshot.seat >= 1
		and snapshot.seat <= 4 and snapshot.seat % 1 == 0 and game:isSeated()
end

local function promptAvailable(game)
	local snapshot = game.snapshot
	if snapshot.phase ~= "response" or snapshot.paused or game.pendingAt then return false end

	for _, action in ipairs(snapshot.actions or {}) do
		if action.id == "chi" or action.id == "pon" or action.id == "kan" then return true end
	end

	return false
end

local function position(game, event, seat)
	local pos
	if RiichiAudio.calls[event] then
		pos = Vector(0, -RiichiWorld.seatRadius, 48)
	elseif event == "discard" then
		pos = Vector(0, -16, 33)
	else
		pos = Vector(0, -37, 33)
	end

	pos:Rotate(Angle(0, 90 * (seat - 1), 0))
	return game.ent:LocalToWorld(pos)
end

function RiichiAudio.stop(game)
	local state = game.riichiAudio
	if not state then return end

	state.generation = state.generation + 1
	for _, entry in ipairs(state.channels) do
		if IsValid(entry.channel) then entry.channel:Stop() end
	end

	state.channels = {}
	state.joined = false
	state.ownTurn = false
	state.responseWindow = false
	state.prompted = false
	state.canPrompt = false
	state.promptGeneration = (state.promptGeneration or 0) + 1
	state.localGeneration = state.localGeneration + 1
end

local function getState(game)
	local state = game.riichiAudio
	if state and state.session == game.session then
		-- Lua refresh can retain a playing table's state from before call prompts existed.
		state.promptGeneration = state.promptGeneration or 0
		return state
	end
	if state then RiichiAudio.stop(game) end

	state = {session = game.session, generation = 0, localGeneration = 0, promptGeneration = 0, channels = {}}
	game.riichiAudio = state
	return state
end

function RiichiAudio.play(game, event, seat, voice)
	local path = RiichiAudio.getFile(event, voice)
	if not path or not current(game) then return end

	local localCue = event == "turn" or event == "join" or event == "prompt"
	if localCue and not seated(game) then return end
	if event == "prompt" and not promptAvailable(game) then return end
	if event == "turn" and (game.snapshot.paused or game.snapshot.phase ~= "discard"
		or game.snapshot.turn ~= game.snapshot.seat) then return end
	if not localCue and (type(seat) ~= "number" or seat < 1 or seat > 4 or seat % 1 ~= 0) then return end

	local pos = not localCue and position(game, event, seat)
	if pos and EyePos():DistToSqr(pos) > 512 * 512 then return end

	local state = getState(game)
	local generation, session = state.generation, game.session
	local localGeneration = state.localGeneration
	local promptGeneration = state.promptGeneration
	sound.PlayFile("sound/" .. path, localCue and "noplay" or "3d mono noplay", function(channel)
		if not IsValid(channel) then
			if not warned[path] then
				warned[path] = true
				ErrorNoHalt("Riichi audio: could not load " .. path .. "\n")
			end
			return
		end

		if not current(game) or game.session ~= session or game.riichiAudio ~= state
			or state.generation ~= generation
			or localCue and (state.localGeneration ~= localGeneration or not seated(game)) then
			channel:Stop()
			return
		end

		if event == "prompt" and (state.promptGeneration ~= promptGeneration or not promptAvailable(game)) then
			channel:Stop()
			return
		end

		if event == "turn" and (game.snapshot.paused or game.snapshot.phase ~= "discard"
			or game.snapshot.turn ~= game.snapshot.seat) then
			channel:Stop()
			return
		end

		if not localCue then
			pos = position(game, event, seat)
			if EyePos():DistToSqr(pos) > 512 * 512 then channel:Stop() return end

			channel:Set3DFadeDistance(64, 512)
			channel:SetPos(pos)
		end

		channel:SetVolume(localCue and .6 or RiichiAudio.calls[event] and .8 or .5)
		table.insert(state.channels, {channel = channel, event = event, seat = seat, localCue = localCue})
		channel:Play()
	end)
end

function RiichiAudio.update(game)
	if not current(game) then RiichiAudio.stop(game) return end

	local state = getState(game)
	local joined = seated(game) and true or false
	local snapshot = game.snapshot
	local ownTurn = joined and snapshot.phase == "discard" and snapshot.turn == snapshot.seat
	local wasJoined, wasOwnTurn = state.joined, state.ownTurn
	if joined ~= state.joined then state.localGeneration = state.localGeneration + 1 end

	local responseWindow = joined and snapshot.phase == "response"
	local canPrompt = responseWindow and promptAvailable(game) or false
	if responseWindow ~= state.responseWindow then state.prompted = false end

	if responseWindow ~= state.responseWindow or canPrompt ~= state.canPrompt then
		state.promptGeneration = state.promptGeneration + 1
	end

	state.responseWindow, state.canPrompt = responseWindow, canPrompt
	-- A paused call window is consumed, even when the server hides its actions.
	if responseWindow and snapshot.paused then state.prompted = true end

	state.joined, state.ownTurn = joined, ownTurn
	for index, entry in backipairs(state.channels) do
		local channel = entry.channel
		local valid = IsValid(channel)
		local pos = valid and not entry.localCue and position(game, entry.event, entry.seat)
		if not valid or channel:GetState() == GMOD_CHANNEL_STOPPED
			or entry.event == "prompt" and not canPrompt
			or entry.localCue and not joined or pos and EyePos():DistToSqr(pos) > 512 * 512 then
			if valid then channel:Stop() end
			table.remove(state.channels, index)
		elseif pos then
			channel:SetPos(pos)
		end
	end

	if joined and not wasJoined then RiichiAudio.play(game, "join") end
	-- Pausing does not end a turn: latch it even when its cue must be suppressed.
	if ownTurn and not wasOwnTurn and not snapshot.paused then RiichiAudio.play(game, "turn") end
	if canPrompt and not state.prompted then
		state.prompted = true
		RiichiAudio.play(game, "prompt")
	end
end

