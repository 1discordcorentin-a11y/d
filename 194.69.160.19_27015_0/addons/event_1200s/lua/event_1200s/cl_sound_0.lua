-- oink.industries
-- lua source: addons/event_1200s/lua/event_1200s/cl_sound.lua
local E = PPEvent1200
local VOLUME = CreateClientConVar("pp_event1200_volume", "0.9", true, false, "Volume de L’Heure Morte.", 0, 1)
local CHECK_PERIOD = 0.08
local MAX_DRIFT = 0.24
local RETRY = 2
local TRACKS = {
	[E.OUT] = "sound/event_1200s/aller.wav",
	[E.BACK] = "sound/event_1200s/retour.wav",
}

function E.StopSound(s)
	s.loading = nil
	local channel = s.audio
	s.audio = nil
	if IsValid(channel) then channel:Stop() end
end

local function play(s, channel, offset)
	channel:SetVolume(VOLUME:GetFloat())
	channel:SetTime(offset, true)
	channel:Play()
	s.lastAudioTime = offset
	s.stalled = nil
end

local function open(s, now)
	local path = TRACKS[s.mode]
	s.openAfter = now + RETRY
	if not file.Exists(path, "GAME") then return end
	local ticket = {}
	s.loading = ticket
	s.openAfter = now + 5
	sound.PlayFile(path, "noplay noblock", function(channel)
		local ready = s == E.Session and s.loading == ticket
		local offset = SysTime() - s.start
		if not ready or offset >= E.AUDIO_END or VOLUME:GetFloat() <= 0 then
			if ready then s.loading, s.openAfter = nil, SysTime() end
			if IsValid(channel) then channel:Stop() end

			return
		end
		s.loading = nil
		if not IsValid(channel) then
			s.openAfter = SysTime() + RETRY

			return
		end
		-- Un ancien paquet monté peut encore contenir la version courte.
		-- BASS ne doit jamais boucler sur le prologue pendant le carton.
		local length = channel:GetLength()
		if length > 0 then s.audioUntil = math.min(length, E.AUDIO_END) end
		if offset >= (s.audioUntil or E.AUDIO_END) then
			channel:Stop()

			return
		end
		s.audio = channel
		s.openAfter = SysTime() + 0.35
		play(s, channel, math.max(0, offset))
	end)
end

function E.UpdateSound(s, now)
	if s.t >= (s.audioUntil or E.AUDIO_END) or VOLUME:GetFloat() <= 0 then
		if s.audio or s.loading then
			E.StopSound(s)
			s.openAfter = now
		end

		return
	end
	if now < s.checkSound then return end
	s.checkSound = now + CHECK_PERIOD
	local channel = s.audio
	if not IsValid(channel) then
		s.audio = nil
		if now >= s.openAfter then open(s, now) end

		return
	end

	-- Surveiller uniquement notre piste BASS. Un arrêt réflexe ne doit ni couper le récit,
	-- ni relancer le début du film, ni modifier la console ou le volume général du joueur.
	local status = channel:GetState()
	local position = channel:GetTime()
	if status ~= GMOD_CHANNEL_PLAYING or position <= s.lastAudioTime + 0.001 then
		s.stalled = s.stalled or now
		if now - s.stalled > 0.65 then
			E.StopSound(s)
			s.openAfter = now + CHECK_PERIOD
		elseif status ~= GMOD_CHANNEL_STALLED then
			channel:SetTime(s.t, true)
			channel:Play()
		end

		return
	end
	s.stalled = nil
	s.lastAudioTime = position
	channel:SetVolume(VOLUME:GetFloat())
	if math.abs(s.t - position) > MAX_DRIFT then channel:SetTime(s.t, true) end
end

