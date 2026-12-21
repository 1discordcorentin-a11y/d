-- oink.industries
-- lua source: gamemodes/darkrp/gamemode/modules/minigames/presentation/cl_music.lua
local minigames = DarkRP.Minigames
local warsow, postmatch
local playback, owner, queue, lastTrack, failedTracks

local function stop()
	if not playback then return end

	local channel = playback.channel
	playback = nil
	if IsValid(channel) then channel:Stop() end
end

if minigames.StopMatchMusic then minigames.StopMatchMusic() end
minigames.StopMatchMusic = stop

local function isCurrent(match, instance)
	return match and match.serverInstanceId == instance and match.state == "running" and match:IsActive()
end

local function play(match, path, looping, outro)
	local request = {outro = outro, loading = true}
	playback = request
	local instance = match.serverInstanceId
	sound.PlayFile(path, "noplay noblock", function(channel, _, errorName)
		local pl = LocalPlayer()
		local currentId = IsValid(pl) and pl:GetNWInt("match_instance")
		local allowed = outro and (currentId == 0 or currentId == instance)
			or not outro and isCurrent(match, currentId)
		if playback ~= request or not allowed then
			if playback == request then playback = nil end
			if IsValid(channel) then channel:Stop() end
			return
		end

		request.loading = nil
		if not IsValid(channel) then
			if not outro then failedTracks[path] = true end
			ErrorNoHalt("[Minigames] Could not play " .. path .. ": " .. tostring(errorName) .. "\n")
			return
		end

		request.channel = channel
		channel:EnableLooping(looping)
		channel:SetVolume(.5)
		channel:Play()
	end)
end

local function nextWarsowTrack()
	if #queue == 0 then
		for _, track in ipairs(warsow) do
			if not failedTracks[track] then table.insert(queue, track) end
		end

		table.Shuffle(queue)
		local count = #queue
		if count > 1 and queue[count] == lastTrack then queue[1], queue[count] = queue[count], queue[1] end
	end

	lastTrack = table.remove(queue)
	return lastTrack
end

hook.Add("Think", "DarkRP.Minigames.Music", function()
	local pl = LocalPlayer()

	if not IsValid(pl) then
		stop()
		owner = nil
		return
	end

	local instance = pl:GetNWInt("match_instance")
	if playback and playback.outro then
		-- Let the one-shot finish after RP is restored, but never carry it into another match.
		if instance ~= 0 and instance ~= minigames.musicCompletedInstance then
			stop()
		elseif not playback.loading and (not IsValid(playback.channel) or playback.channel:GetState() == GMOD_CHANNEL_STOPPED) then
			stop()
		end
	end

	local match = minigames.GetActive()
	local music = match and match.settings and match.settings.common.music
	if not music or not isCurrent(match, instance) then
		if playback and not playback.outro then stop() end
		owner = nil
		return
	end

	if minigames.musicCompletedInstance == instance then return end

	if not warsow then warsow, postmatch = minigames.FindWarsowMusic() end
	local racerFinished = match.scenarioId == "race" and pl:GetNWFloat("match_race_finish_time") > 0
	if pl:GetNWBool("match_round_ending") or racerFinished then
		minigames.musicCompletedInstance = instance
		stop()
		if #postmatch > 0 then play(match, table.iRandom(postmatch), false, true) end
		return
	end

	if owner ~= match then
		stop()
		owner, queue, lastTrack, failedTracks = match, {}, nil, {}
	end

	if playback then
		if playback.loading then return end
		if IsValid(playback.channel) and playback.channel:GetState() ~= GMOD_CHANNEL_STOPPED then return end
		stop()
	end

	local path = music ~= "shuffle" and not failedTracks[music] and music or nextWarsowTrack()
	local looping = path == music
	if not path then
		-- Keep the shipped HL2 background when no Warsow tracks are available.
		path = match.scenarioId == "race" and "sound/music/hl2_song14.mp3" or "sound/music/hl2_song29.mp3"
		looping = true
	end

	if not failedTracks[path] then play(match, path, looping) end
end)

