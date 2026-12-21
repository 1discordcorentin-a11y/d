-- oink.industries
-- lua source: lua/restvideo/cl_screen.lua
RestVideo = RestVideo or {}
RestVideo.Screen = RestVideo.Screen or class()
local Screen = RestVideo.Screen
local masterVolume = CreateClientConVar("restvideo_volume", "1", true, false, "Local RestVideo volume", 0, 1)
local resolution = CreateClientConVar("restvideo_resolution", "576", true, false, "RestVideo browser height in pixels", 144, 2160)
local gameVolume = GetConVar("volume")
local muteLoseFocus = GetConVar("snd_mute_losefocus")

local FPS_CAP = 60

function Screen:constructor(id, watchURL)
	self._id = id
	self._roomId = watchURL:match("/watch/([%w_-]+)$")
	self._capabilities = 0
	self._volume = 1
	self._spatialVolume = 0
	self._browser = vgui.Create("RestVideoPlayer")
	self:UpdateResolution()
	self._browser:SetPaintedManually(true)
	self._browser:SetKeyboardInputEnabled(false)
	self._browser:SetMouseInputEnabled(false)
	self._browser:SetWatchURL(watchURL)
	self._browser:SetVolume(0)
	self._browser:SetMuted(false)
	self._browser.OnDebugUpdated = function(_, text)
		if not self:IsValid() then return end

		self:OnDebugUpdated(text)
	end
	self._browser.OnRoomEnded = function(_, mediaId, position)
		if not self:IsValid() or RestVideo.GetScreen(self._id) ~= self or self:GetState().isLive == true then return end
		RestVideo.ReportEnded(self._id, mediaId, position)
	end
end

function Screen:OnDebugUpdated(text)
end

function Screen:GetId()
	return self._id
end

function Screen:GetRoomId()
	return self._roomId
end

function Screen:UpdateResolution()
	if not self:IsValid() then return end

	local height = math.Clamp(resolution:GetInt(), 144, 2160)
	local config = self._renderConfig
	local aspect = config and config.width / config.height or 16 / 9
	self._browser:SetSize(math.floor(height * aspect + .5), height)
end

cvars.AddChangeCallback("restvideo_resolution", function()
	for _, screen in pairs(RestVideo.Screens or {}) do screen:UpdateResolution() end
end, "RestVideoResolution")

function Screen:SetEntity(ent)
	self._browser:SetAudioEntity(ent)
	if self._entity ~= ent then
		self._entity = ent
		-- Preferences belong to the TV, not its disposable proximity browser.
		self:SetVolume(ent.restVideoVolume or self._volume)
		if ent.restVideoMuted ~= nil then self:SetMuted(ent.restVideoMuted) end
	end

	local config = ent.GetScreenConfig and ent:GetScreenConfig()
	if config and config ~= self._renderConfig then
		self._renderConfig = config
		self:UpdateResolution()
	end
end

function Screen:GetEntity()
	return self._entity
end

function Screen:ApplyState(active, capabilities, state)
	state = state or {}
	local previous = self:GetState()
	local previousId = previous.current and previous.current.id
	local currentId = state.current and state.current.id

	if previousId ~= currentId or state.status == "stopped" or state.status == "idle"
		or state.status == "ended" or state.status == "error" then
		if previousId then
			self._blockedMediaId = previous.mediaId
			if self._blockedMediaId == state.mediaId then self._blockedMediaId = nil end
		end

		self:_ClearPresentation()
	elseif self._presentedPosition and (previous.seekRevision ~= state.seekRevision or previous.mediaId ~= state.mediaId) then
		self._presentedPosition = state.position
	end

	self._stateReceivedAt = RealTime()
	if state.isLive == true then self._pendingSeek = nil end
	self._active = active
	self._capabilities = capabilities
	self._state = state
end

function Screen:GetState()
	return self._state or {}
end

function Screen:GetStateAge()
	if not self._stateReceivedAt then return nil end
	return math.max(0, RealTime() - self._stateReceivedAt)
end

function Screen:_ClearPresentation()
	self._presentedPosition = nil
	self._pendingSeek = nil
end

function Screen:GetPlaybackPosition()
	local state = self:GetState()
	local sample = self:IsValid() and self._browser.GetPlaybackSample and self._browser:GetPlaybackSample()
	local terminal = state.status == "stopped" or state.status == "idle" or state.status == "ended" or state.status == "error"
	local revision, seekRevision = state.revision or 0, state.seekRevision or 0

	local matches = sample and state.current and not terminal and sample.room == self._roomId
		and sample.mediaId ~= "" and sample.state ~= "idle"
		and sample.mediaId ~= self._blockedMediaId and sample.revision >= revision and sample.seekRevision >= seekRevision
		and (sample.mediaId == state.mediaId or sample.revision > revision)
	local pending = self._pendingSeek

	if pending then
		local confirmed = matches and (sample.seekRevision > pending.seekRevision
			or (sample.mediaId ~= pending.mediaId and sample.revision > pending.revision))
		if not confirmed and RealTime() < pending.expiresAt then return pending.position end
		self._pendingSeek = nil
	end

	if matches then
		local position = sample.position
		local isLive = state.isLive == true or sample.isLive == true
		local age = math.max(0, RealTime() - sample.sampledAt)
		local advancing = sample.advancing and sample.state == "playing"
			and (state.status == "playing" or sample.revision > revision)
		if advancing then position = position + math.min(age, .15) * sample.rate end
		if not isLive and sample.cycleDuration and sample.cycleDuration > 0 then position = position % sample.cycleDuration end
		if not isLive and sample.duration and sample.duration > 0 then position = math.min(position, sample.duration) end
		self._presentedPosition = position
		return position
	end

	-- Once the decoder has spoken, a missing/stale sample must not resume the server clock.
	if self._presentedPosition then return self._presentedPosition end

	local position = state.position
	if not isnumber(position) or position ~= position or position == math.huge or position < 0 then return 0 end

	if state.status == "playing" and state.current then position = position + (self:GetStateAge() or 0) end

	local duration = state.duration
	if state.isLive ~= true and isnumber(duration) and duration == duration and duration > 0 and duration < math.huge then position = math.min(position, duration) end
	return position
end

function Screen:IsLocked()
	return self:GetState().locked == true
end

function Screen:IsCinema()
	return self:GetState().cinema == true
end

function Screen:IsActive()
	return self._active == true
end

local permissions = {play = 1, pause = 2, resume = 4, seek = 8, stop = 16, lock = 32, skip = 64, remove = 128, vote = 256}

function Screen:CanControl(action)
	if self:GetState().isLive == true and (action == "pause" or action == "resume" or action == "seek") then return false end
	return bit.band(self._capabilities, permissions[action] or 0) ~= 0
end

-- Hosts share one browser/decoder per subscribed screen, not one per render target.
function Screen:GetPanel()
	return self._browser
end

function Screen:IsValid()
	return IsValid(self._browser)
end

function Screen:Remove()
	self:_ClearPresentation()
	self._blockedMediaId = nil
	if IsValid(self._browser) then self._browser:Remove() end
end

local validSource = include("restvideo/sh_source.lua")

function Screen:Play(url, codec)
	if not self:IsValid() or not self:CanControl("play") or not isstring(url) then return end

	url = string.Trim(url)
	codec = codec or "vp8"
	if not validSource(url) then return end
	if codec ~= "vp8" and codec ~= "vp9" then return end

	RunConsoleCommand("restvideo_request", self._id, url, codec)
end

function Screen:Pause()
	if self:IsValid() and self:CanControl("pause") then RunConsoleCommand("restvideo_pause", self._id) end
end

function Screen:Resume()
	if self:IsValid() and self:CanControl("resume") then RunConsoleCommand("restvideo_resume", self._id) end
end

function Screen:Stop()
	if self:IsValid() and self:CanControl("stop") then RunConsoleCommand("restvideo_stop", self._id) end
end

function Screen:Seek(seconds)
	if not self:IsValid() or not self:CanControl("seek") then return end

	seconds = tonumber(seconds)
	if not seconds or seconds ~= seconds or seconds < 0 or seconds == math.huge then return end

	local state = self:GetState()
	if state.current then
		local sample = self._browser.GetPlaybackSample and self._browser:GetPlaybackSample()
		local position = seconds
		if isnumber(state.duration) and state.duration > 0 then position = math.min(position, state.duration) end
		self._pendingSeek = {position = position, expiresAt = RealTime() + 5,
			seekRevision = math.max(state.seekRevision or 0, sample and sample.seekRevision or 0),
			revision = math.max(state.revision or 0, sample and sample.revision or 0),
			mediaId = sample and sample.mediaId or state.mediaId}
	end

	RunConsoleCommand("restvideo_seek", self._id, tostring(seconds))
end

function Screen:SetLocked(locked)
	if self:IsValid() and self:CanControl("lock") then RunConsoleCommand("restvideo_lock", self._id, locked and "1" or "0") end
end

function Screen:Skip()
	if self:IsValid() and self:CanControl("skip") then RunConsoleCommand("restvideo_skip", self._id) end
end

function Screen:VoteSkip(enabled)
	if self:IsValid() and self:CanControl("vote") then RunConsoleCommand("restvideo_vote", self._id, enabled and "1" or "0") end
end

function Screen:RemoveRequest(id)
	if not self:IsValid() or not self:CanControl("remove") then return end
	if not isnumber(id) or id < 1 or id ~= math.floor(id) or id > 4294967295 then return end
	RunConsoleCommand("restvideo_remove", self._id, tostring(id))
end

function Screen:GetWatchURL()
	return self._browser:GetWatchURL()
end

function Screen:Reload()
	self:_ClearPresentation()
	if self:IsValid() then self._browser:ReloadPlayer() end
end

function Screen:SetVolume(volume)
	if not isnumber(volume) or volume ~= volume then return end
	self._volume = math.Clamp(volume, 0, 1)
	if IsValid(self._entity) then self._entity.restVideoVolume = self._volume end
	self:_ApplyVolume()
end

function Screen:GetVolume()
	return self._volume
end

function Screen:SetSpatialVolume(volume)
	self._spatialVolume = math.Clamp(volume, 0, 1)
	self:_ApplyVolume()
end

function Screen:_ApplyVolume()
	local volume = self._volume * self._spatialVolume * math.Clamp(masterVolume:GetFloat(), 0, 1)
		* math.Clamp(gameVolume:GetFloat(), 0, 1)
	if muteLoseFocus:GetBool() and not system.HasFocus() then volume = 0 end
	if not self:IsValid() or volume == self._appliedVolume then return end
	self._appliedVolume = volume
	self._browser:SetVolume(volume)
end

function Screen:SetMuted(muted)
	if IsValid(self._entity) then self._entity.restVideoMuted = tobool(muted) end
	if self:IsValid() then self._browser:SetMuted(muted) end
end

function Screen:GetMuted()
	return self._browser:GetMuted()
end

function Screen:SetDebugEnabled(enabled)
	if self:IsValid() then self._browser:SetDebugEnabled(enabled) end
end

function Screen:GetDebugEnabled()
	return self._browser:GetDebugEnabled()
end

function Screen:GetDebugText()
	return self._browser:GetDebugText()
end

function Screen:GetDiagnostics()
	if not self:IsValid() then return nil end
	return self._browser:GetDiagnostics()
end

function Screen:GetDiagnosticLog()
	if not self:IsValid() then return {} end
	return self._browser:GetDiagnosticLog()
end

function Screen:GetVideoMaterial()
	if not self:IsValid() then return nil end
	local now = RealTime()
	if now >= (self._nextTextureUpdate or 0) then
		self._browser:UpdateHTMLTexture()
		self._nextTextureUpdate = now + 1 / FPS_CAP
	end

	return self._browser:GetHTMLMaterial()
end

function Screen:Draw(width, height)
	local material = self:GetVideoMaterial()
	if not material then return false end
	local texture = material:GetTexture("$basetexture")
	if not texture then return false end
	local panelWidth, panelHeight = self._browser:GetSize()

	surface.SetDrawColor(255, 255, 255)
	surface.SetMaterial(material)
	surface.DrawTexturedRectUV(0, 0, width, height, 0, 0, panelWidth / texture:Width(), panelHeight / texture:Height())
	return true
end

return Screen

