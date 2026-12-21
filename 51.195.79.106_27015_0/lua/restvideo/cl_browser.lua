-- oink.industries
-- lua source: lua/restvideo/cl_browser.lua
-- Browser-only control. Shared playback commands belong to the client player.
local debugScript = [[
(function () {
	function safeMessage(value) {
		return String(value || '').slice(0, 4096).replace(/[\x00-\x1f\x7f]/g, '')
			.replace(/[a-z][a-z0-9+.-]*:\/\/\S+|www\.\S+/gi, '[URL]').slice(0, 160);
	}
	var video = document.querySelector('video');
	var audio = window.restvideoAudioOutput || video;
	var message = document.getElementById('message');
	if (!video) {
		restvideo.debug('No video element', message ? safeMessage(message.textContent) : '');
		return;
	}
	var ranges = [];
	var bufferAhead = 0;
	for (var r = 0; r < video.buffered.length; r++) {
		var start = video.buffered.start(r), end = video.buffered.end(r);
		if (r < 4) ranges.push({start: start, end: end});
		if (start <= video.currentTime && video.currentTime <= end) bufferAhead = end - video.currentTime;
	}
	var metrics = {
		state: video.ended ? 'ended' : (video.paused ? 'paused' : 'playing'),
		time: isFinite(video.currentTime) ? video.currentTime : null,
		duration: isFinite(video.duration) ? video.duration : null,
		readyState: video.readyState, networkState: video.networkState,
		width: video.videoWidth, height: video.videoHeight,
		bufferAhead: bufferAhead, ranges: ranges, muted: audio.muted, volume: audio.volume,
		errorCode: video.error ? video.error.code : 0,
		errorMessage: safeMessage(video.error && video.error.message ? video.error.message : (message ? message.textContent : ''))
	};
	if (typeof video.getVideoPlaybackQuality === 'function') {
		var quality = video.getVideoPlaybackQuality();
		metrics.totalVideoFrames = quality.totalVideoFrames;
		metrics.droppedVideoFrames = quality.droppedVideoFrames;
	}
	restvideo.metrics(metrics);
	ranges = [];
	for (var i = 0; i < video.buffered.length && i < 4; i++) {
		ranges.push(video.buffered.start(i).toFixed(1) + '-' + video.buffered.end(i).toFixed(1));
	}
	restvideo.debug(
		(video.paused ? 'Paused' : 'Playing') + ' | time ' + video.currentTime.toFixed(1)
		+ ' / ' + (isFinite(video.duration) ? video.duration.toFixed(1) : '?')
		+ ' | ready ' + video.readyState + ' | network ' + video.networkState,
		'Buffer: ' + (ranges.join(', ') || 'empty') + ' | '
		+ video.videoWidth + 'x' + video.videoHeight
		+ ' | muted ' + audio.muted + ' | spatial ' + (audio.spatial ? audio.context : 'off')
		+ ' | error ' + (video.error ? video.error.code : 'none')
		+ ' | ' + (message ? safeMessage(message.textContent) : '')
	);
}());
]]

local PANEL = {}
local playbackNavigation = 0

local function safeText(value, limit)
	if not isstring(value) then return "" end

	value = string.sub(value, 1, 4096):gsub("[%c]", "")
	value = value:gsub("[%a][%w+%.%-]*://%S+", "[URL]"):gsub("[Ww][Ww][Ww]%.%S+", "[URL]")
	return string.sub(value, 1, limit or 160)
end

local function finiteNumber(value, minimum, maximum, integer)
	if not isnumber(value) or value ~= value or value < minimum or value > maximum then return nil end
	if integer and value ~= math.floor(value) then return nil end
	return value
end

function PANEL:_RecordDiagnostic(message)
	self._diagnosticLog = self._diagnosticLog or {}
	local entries = self._diagnosticLog
	table.insert(entries, {time = RealTime(), message = safeText(message)})
	if #entries > 32 then table.remove(entries, 1) end
end

function PANEL:_BindDiagnostics()
	if self._diagnosticsBound then return end
	self._diagnosticsBound = true
	self:AddFunction("restvideo", "metrics", function(value) self:_ReceiveDiagnostics(value) end)
end

function PANEL:_ReceiveDiagnostics(value)
	if not istable(value) then return end
	if value.state ~= "playing" and value.state ~= "paused" and value.state ~= "ended" then return end
	if not isbool(value.muted) then return end

	local snapshot = {
		state = value.state,
		time = finiteNumber(value.time, 0, 1e12),
		duration = finiteNumber(value.duration, 0, 1e12),
		readyState = finiteNumber(value.readyState, 0, 4, true),
		networkState = finiteNumber(value.networkState, 0, 3, true),
		width = finiteNumber(value.width, 0, 65535, true),
		height = finiteNumber(value.height, 0, 65535, true),
		bufferAhead = finiteNumber(value.bufferAhead, 0, 1e12),
		ranges = {},
		muted = value.muted,
		volume = finiteNumber(value.volume, 0, 1),
		errorCode = finiteNumber(value.errorCode, 0, 4, true),
		errorMessage = safeText(value.errorMessage),
		totalVideoFrames = finiteNumber(value.totalVideoFrames, 0, 9007199254740991, true),
		droppedVideoFrames = finiteNumber(value.droppedVideoFrames, 0, 9007199254740991, true),
		sampledAt = RealTime()
	}

	if not snapshot.readyState or not snapshot.networkState or not snapshot.errorCode then return end

	if istable(value.ranges) then
		for index = 1, 4 do
			local range = value.ranges[index]
			if not istable(range) then break end
			local startTime = finiteNumber(range.start, 0, 1e12)
			local endTime = finiteNumber(range["end"], 0, 1e12)

			if startTime and endTime and endTime >= startTime then
				table.insert(snapshot.ranges, {start = startTime, ["end"] = endTime})
			end
		end
	end

	local previous = self._diagnostics
	for _, key in ipairs({"state", "readyState", "networkState", "errorCode"}) do
		if not previous or previous[key] ~= snapshot[key] then
			self:_RecordDiagnostic(key .. ": " .. tostring(snapshot[key]))
		end
	end

	if snapshot.errorCode > 0 and snapshot.errorMessage ~= ""
		and (not previous or previous.errorCode ~= snapshot.errorCode or previous.errorMessage ~= snapshot.errorMessage) then
		self:_RecordDiagnostic("errorMessage: " .. snapshot.errorMessage)
	end

	self._diagnostics = snapshot
end

function PANEL:_ReceivePlayback(value)
	if not IsValid(self) or not istable(value) or value.token ~= self._playbackToken then return end
	if not self.watchURL or value.room ~= self.watchURL:match("/watch/([%w_-]+)") then return end
	if not isstring(value.mediaId) or #value.mediaId > 64 or (value.mediaId ~= "" and not value.mediaId:match("^[%w_-]+$")) then return end
	if not isbool(value.advancing) then return end
	if value.isLive ~= nil and not isbool(value.isLive) then return end
	if value.state ~= "playing" and value.state ~= "paused" and value.state ~= "buffering"
		and value.state ~= "seeking" and value.state ~= "ended" and value.state ~= "idle" then return end

	local position = finiteNumber(value.position, 0, 1e12)
	local revision = finiteNumber(value.revision, 0, 9007199254740991, true)
	local seekRevision = finiteNumber(value.seekRevision, 0, 9007199254740991, true)
	local sequence = finiteNumber(value.sequence, 1, 9007199254740991, true)
	local rate = finiteNumber(value.rate, 0, 16)
	local availableFrom = finiteNumber(value.availableFrom, 0, 1e12)
	local availableUntil = finiteNumber(value.availableUntil, 0, 1e12)
	if value.availableFrom ~= nil and not availableFrom then return end
	if value.availableUntil ~= nil and not availableUntil then return end
	if availableFrom and availableUntil and availableUntil < availableFrom then return end
	if not position or not revision or not seekRevision or not sequence or not rate then return end
	if self._playback and sequence <= self._playback.sequence then return end

	self._playback = {
		token = value.token, room = value.room, mediaId = value.mediaId,
		revision = revision, seekRevision = seekRevision, sequence = sequence,
		position = position, duration = value.isLive ~= true and finiteNumber(value.duration, 0, 1e12) or nil,
		isLive = value.isLive == true, availableFrom = availableFrom, availableUntil = availableUntil,
		cycleDuration = value.isLive ~= true and finiteNumber(value.cycleDuration, .001, 1e12) or nil, rate = rate,
		advancing = value.advancing and value.state == "playing", state = value.state, sampledAt = RealTime()
	}
end

function PANEL:GetPlaybackSample()
	return self._playback
end

function PANEL:Init()
	self.muted = true
	self.volume = 1
	self.debugEnabled = false
	self.debugText = "Waiting for browser diagnostics..."
	self.nextDebug = 0
	self._diagnosticLog = {}
	self:AddFunction("restvideo", "debug", function(state, details)
		self.debugText = safeText(state, 240) .. "\n" .. safeText(details, 400)
		self:OnDebugUpdated(self.debugText)
	end)
	self:_BindDiagnostics()
	self:AddFunction("gmodRestVideo", "playback", function(value) self:_ReceivePlayback(value) end)
	self:AddFunction("gmodRestVideo", "roomEnded", function(mediaId, position)
		if not IsValid(self) or not isstring(mediaId) or #mediaId > 64 then return end
		if not mediaId:match("^[%w_-]+$") then return end
		if not isnumber(position) or position ~= position or position < 0 or position == math.huge then return end
		self:OnRoomEnded(mediaId, position)
	end)

	-- Initialize CEF before navigating; its first direct HTTP navigation can stall.
	self:OpenURL("about:blank")
end

function PANEL:OnRoomEnded(mediaId, position)
end

-- URL of the room's public watch page, not the upstream media source.
function PANEL:SetWatchURL(url)
	if not isstring(url) or #url > 2048 or not string.match(url, "^https?://") then return end

	self.watchURL = url
	self._playback = nil
	playbackNavigation = playbackNavigation + 1
	self._playbackToken = string.format("%.6f-%d", RealTime(), playbackNavigation)
	if not self.browserReady then return end

	local navigationURL = url .. (url:find("?", 1, true) and "&" or "?")
		.. "host=gmod&presentation=" .. self._playbackToken
	self:RunJavascript("window.location.replace(" .. util.TableToJSON({navigationURL}) .. "[0]);")
end

function PANEL:GetWatchURL()
	return self.watchURL
end

function PANEL:ReloadPlayer()
	if not self.watchURL then return end

	self:_RecordDiagnostic("Local player reload requested")
	self._diagnostics = nil
	self:SetWatchURL(self.watchURL)
end

function PANEL:ApplyAudio()
	self:RunJavascript(
		"window.restvideoAudio = {volume: " .. self.volume .. ", muted: " .. tostring(self.muted) .. "}; "
		.. "if (window.restvideoApplyAudio) { window.restvideoApplyAudio(); } else { "
		.. "var v = document.querySelector('video'); if (v) { v.volume = " .. self.volume
		.. "; v.muted = " .. tostring(self.muted) .. "; } }"
	)
end

function PANEL:SetAudioEntity(ent)
	self.audioEntity = ent
end

function PANEL:UpdateSpatialAudio()
	if not self.browserReady or not IsValid(self.audioEntity) then return end
	if RealTime() < (self.nextSpatialAudio or 0) then return end

	self.nextSpatialAudio = RealTime() + .05
	local delta = self.audioEntity:WorldSpaceCenter() - EyePos()
	local angles = EyeAngles()
	local position = string.format("{x: %.4f, y: %.4f, z: %.4f}",
		delta:Dot(angles:Right()) * .0254,
		delta:Dot(angles:Up()) * .0254,
		-delta:Dot(angles:Forward()) * .0254
	)

	if position == self.lastSpatialPosition then return end
	self.lastSpatialPosition = position
	self:RunJavascript(
		"window.restvideoSpatial = " .. position
		.. "; if (window.restvideoSetSpatialAudio) window.restvideoSetSpatialAudio(window.restvideoSpatial);"
	)
end

function PANEL:SetMuted(muted)
	self.muted = tobool(muted)
	self:ApplyAudio()
end

function PANEL:GetMuted()
	return self.muted
end

-- Normalized local volume, independent of the host's slider scale.
function PANEL:SetVolume(volume)
	if not isnumber(volume) or volume ~= volume then return end

	self.volume = math.Clamp(volume, 0, 1)
	self:ApplyAudio()
end

function PANEL:GetVolume()
	return self.volume
end

function PANEL:SetDebugEnabled(enabled)
	self.debugEnabled = tobool(enabled)
	if self.debugEnabled then self:_BindDiagnostics() end
	self.nextDebug = 0
end

function PANEL:GetDebugEnabled()
	return self.debugEnabled
end

function PANEL:GetDebugText()
	return self.debugText
end

function PANEL:GetDiagnostics()
	return self._diagnostics
end

function PANEL:GetDiagnosticLog()
	return self._diagnosticLog or {}
end

function PANEL:OnDebugUpdated(text)
end

function PANEL:Think()
	self.BaseClass.Think(self)
	self:UpdateSpatialAudio()
	if not self.debugEnabled or not self.browserReady or RealTime() < self.nextDebug then return end

	self.nextDebug = RealTime() + 1
	self:RunJavascript(debugScript)
end

function PANEL:OnDocumentReady(documentURL)
	self._diagnostics = nil
	self:_RecordDiagnostic("Browser document ready")
	if documentURL == "about:blank" then
		if self.browserReady then return end

		self.browserReady = true
		if self.watchURL then self:SetWatchURL(self.watchURL) end
		return
	end

	self:ApplyAudio()
	self.nextSpatialAudio = 0
	self.lastSpatialPosition = nil
	self:UpdateSpatialAudio()
end

derma.DefineControl("RestVideoPlayer", "Reusable shared video browser", PANEL, "DHTML")

