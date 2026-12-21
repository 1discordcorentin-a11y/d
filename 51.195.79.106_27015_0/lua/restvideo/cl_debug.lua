-- oink.industries
-- lua source: lua/restvideo/cl_debug.lua
-- A presentation host only: Screen retains its decoder, subscription and audio.
local panel
local PANEL = {}
local colors = {
	card = Color(10, 26, 40, 220), border = Color(99, 137, 168, 100),
	text = Color(229, 239, 251), muted = Color(152, 179, 204), accent = Color(53, 164, 244),
	green = Color(107, 230, 143), yellow = Color(245, 200, 105), red = Color(244, 124, 124),
}
for name, size in pairs({Title = 40, Heading = 26, Body = 18, Small = 14, Value = 22}) do
	surface.CreateFont("RestVideo." .. name, {font = "Roboto", size = size, weight = name == "Small" and 400 or 600, extended = true})
end

local function safeText(value, limit)
	return tostring(value or ""):gsub("%a[%w+.-]*://%S+", ""):gsub("[%z\1-\31\127]", " "):sub(1, limit)
end

local function timeText(value)
	if not isnumber(value) or value ~= value or value == math.huge or value < 0 then return "--:--" end
	value = math.floor(value)
	return string.format("%d:%02d", math.floor(value / 60), value % 60)
end

local function numberText(value, suffix)
	if not isnumber(value) then return "-" end
	return string.format("%.1f%s", value, suffix or "")
end

local function paintCard(_, width, height)
	draw.RoundedBox(7, 0, 0, width, height, colors.border)
	draw.RoundedBox(7, 1, 1, width - 2, height - 2, colors.card)
end

local function addLabel(parent, font, color)
	local label = parent:Add("DLabel")
	label:SetFont("RestVideo." .. (font or "Body"))
	label:SetTextColor(color or colors.text)
	label:SetText("")
	return label
end

local function setRect(control, x, y, width, height)
	control:SetPos(x, y)
	control:SetSize(width, height)
end

function PANEL:GetScreen()
	local screen = self._screenId and RestVideo.GetScreen(self._screenId)
	if screen and screen:IsValid() then return screen end
end

function PANEL:SetScreenID(id)
	if self._screenId ~= id then self:_ReleaseDiagnostics() end
	self._screenId = id
	self._screenLabel:SetText("Screen " .. safeText(id, 48))
	self._screenLabel:SetTooltip(id)
	self:UpdateScreen()
end

function PANEL:_TrackControl(control, action)
	table.insert(self._controls, {control = control, action = action})
end

function PANEL:_AddAction(parent, text, action, callback)
	local button = parent:Add("NxButton")
	button:SetText(text)
	button:SetFont("RestVideo.Body")
	button.DoClick = function()
		local screen = self:GetScreen()
		if not screen or (action and not screen:CanControl(action)) then return end
		callback(screen)
	end
	self:_TrackControl(button, action)
	return button
end

function PANEL:Init()
	self._controls, self._queueRows = {}, {}
	self._queueSnapshot = ""
	self._inspectorExpanded = false
	self._inspectorTab = "Playback"
	self:SetSize(math.min(ScrW() - 32, 1440), math.min(ScrH() - 32, 980))
	self:Center()
	self:DockPadding(0, 0, 0, 0)
	self.backButtonDocking:SetVisible(false)

	self._header = self:Add("EditablePanel")
	self._logo = self._header:Add("EditablePanel")
	self._logo.Paint = function(_, width, height)
		draw.RoundedBox(7, 0, 0, width, height, Color(37, 83, 117))
		draw.NoTexture()
		surface.SetDrawColor(colors.text)
		surface.DrawPoly({{x = width * .32, y = height * .22}, {x = width * .78, y = height * .5}, {x = width * .32, y = height * .78}})
	end
	self._heading = addLabel(self._header, "Title")
	self._heading:SetText("RestVideo")
	self._screenLabel = addLabel(self._header, "Body", colors.muted)
	self.BackButton:SetParent(self._header)
	self.BackButton:Dock(NODOCK)
	self.BackButton:SetText("X")
	self.BackButton:SetTooltip("Close (Esc)")

	self._body = self:Add("DScrollPanel")
	self._content = self._body:Add("EditablePanel")
	self._playback = self._content:Add("EditablePanel")
	self._playback.Paint = paintCard
	self._nowPlaying = addLabel(self._playback, "Small", colors.accent)
	self._nowPlaying:SetText("NOW PLAYING")
	self._current = addLabel(self._playback, "Heading")
	self._requester = addLabel(self._playback, "Body", colors.muted)
	self._preview = self._playback:Add("EditablePanel")
	self._preview.Paint = function(_, width, height)
		surface.SetDrawColor(0, 0, 0, 255)
		surface.DrawRect(0, 0, width, height)
		if self:GetScreen() then return end
		draw.SimpleText("Waiting for local subscription", "RestVideo.Body", width / 2, height / 2, colors.muted, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
	end
	self._video = self._preview:Add("EditablePanel")
	self._video:SetMouseInputEnabled(false)
	self._video.Paint = function(_, width, height)
		local screen = self:GetScreen()
		if screen then screen:Draw(width, height) end
	end
	self._timeline = self._playback:Add("DSlider")
	self._timeline:SetSlideX(0)
	self._timeline:SetTrapInside(true)
	self._timeline:SetTooltip("Seek: release to apply to the shared room")
	local timelinePress, timelineRelease = self._timeline.OnMousePressed, self._timeline.OnMouseReleased
	self._timeline.OnMousePressed = function(slider, button)
		if button ~= MOUSE_LEFT or not self:_BeginSeek() then return end
		timelinePress(slider, button)
	end
	self._timeline.OnMouseReleased = function(slider, button)
		if button ~= MOUSE_LEFT then return end
		timelineRelease(slider, button)
		self:_CommitSeek()
	end
	local knob = self._timeline.Knob
	local knobPress, knobRelease = knob.OnMousePressed, knob.OnMouseReleased
	knob.OnMousePressed = function(control, button)
		if button ~= MOUSE_LEFT or not self:_BeginSeek() then return end
		knobPress(control, button)
	end
	knob.OnMouseReleased = function(control, button)
		if button ~= MOUSE_LEFT then return end
		knobRelease(control, button)
		self:_CommitSeek()
	end
	self._timeline.Paint = function(slider, width, height)
		draw.RoundedBox(3, 0, height / 2 - 3, width, 6, colors.border)
		draw.RoundedBox(3, 0, height / 2 - 3, width * slider:GetSlideX(), 6, colors.accent)
	end
	self:_TrackControl(self._timeline, "seek")
	self._status = addLabel(self._playback, "Small", colors.muted)
	self._playPause = self:_AddAction(self._playback, "Pause", nil, function(screen)
		if screen:GetState().isLive == true then return end
		if screen:GetState().status == "paused" then screen:Resume() else screen:Pause() end
	end)
	self._mute = self:_AddAction(self._playback, "Mute", nil, function(screen)
		screen:SetMuted(not screen:GetMuted())
		self:UpdateScreen()
	end)
	self._skip = self:_AddAction(self._playback, "Skip", "skip", function(screen) screen:Skip() end)
	self._volume = self._playback:Add("NxNumSlider")
	self._volume:SetText("Volume")
	self._volume:SetMinMax(0, 100)
	self._volume:SetDecimals(0)
	self._volume.Label:SetWide(58)
	self._volume.Label:SetFont("RestVideo.Small")
	self._volume.TextArea:SetFont("RestVideo.Small")
	self._volume.OnValueChanged = function(_, value)
		if self._updatingVolume then return end
		local screen = self:GetScreen()
		if screen then screen:SetVolume(value / 100) end
	end
	self:_TrackControl(self._volume)

	self._sidebar = self._content:Add("EditablePanel")
	self._queueSection = self._sidebar:Add("EditablePanel")
	self._queueSection.Paint = paintCard
	self._queueLabel = addLabel(self._queueSection, "Value")
	self._queueList = self._queueSection:Add("DScrollPanel")
	self._addSection = self._sidebar:Add("EditablePanel")
	self._addSection.Paint = paintCard
	self._addLabel = addLabel(self._addSection, "Value")
	self._addLabel:SetText("+  ADD VIDEO")
	self._source = self._addSection:Add("DTextEntry")
	self._source:SetFont("RestVideo.Body")
	self._source:SetDrawLanguageID(false)
	self._source:SetPlaceholderText("Source URL (add to queue)")
	self._source.Paint = nxui_DTextEntry_Paint
	self:_TrackControl(self._source, "play")
	self._codec = self._addSection:Add("DComboBox")
	self._codec:SetFont("RestVideo.Body")
	self._codec:AddChoice("vp8 (WebM)", "vp8", true)
	self._codec:AddChoice("vp9 (WebM)", "vp9")
	self:_TrackControl(self._codec, "play")
	self._enqueue = self:_AddAction(self._addSection, "Add to Queue", "play", function(screen)
		local _, codec = self._codec:GetSelected()
		screen:Play(self._source:GetValue(), codec or "vp8")
	end)
	self._enqueue:SetPrimaryMainColors()
	self._source.OnEnter = self._enqueue.DoClick
	self._admission = addLabel(self._addSection, "Small", colors.muted)
	self._lock = self:_AddAction(self._addSection, "Close requests", "lock", function(screen) screen:SetLocked(not screen:IsLocked()) end)
	self._stop = self:_AddAction(self._addSection, "Stop", "stop", function(screen) screen:Stop() end)
	self._reload = self:_AddAction(self._addSection, "Reload", nil, function(screen) screen:Reload() end)
	self._vote = self:_AddAction(self._addSection, "Vote skip", "vote", function(screen) screen:VoteSkip(not screen:GetState().hasVoted) end)

	self._inspector = self:Add("EditablePanel")
	self._inspector.Paint = paintCard
	self._inspectorToggle = self._inspector:Add("NxButton")
	self._inspectorToggle:SetText(">  DEBUG INSPECTOR")
	self._inspectorToggle:SetContentAlignment(4)
	self._inspectorToggle:SetTextInset(16, 0)
	self._inspectorToggle.DoClick = function() self:_SetInspectorExpanded(not self._inspectorExpanded) end
	self._inspectorHint = addLabel(self._inspector, "Small", colors.muted)
	self._inspectorHint:SetText("Expand to sample the local player")
	self._tabs, self._metrics = {}, {}
	for _, name in ipairs({"Playback", "Network", "Buffer", "Logs"}) do
		local tab = self._inspector:Add("NxButton")
		tab:SetText(name)
		tab.DoClick = function() self._inspectorTab = name self:_UpdateInspector() end
		self._tabs[name] = tab
	end
	self._metricPanel = self._inspector:Add("EditablePanel")
	self._metricPanel.Paint = paintCard
	for index = 1, 6 do
		self._metrics[index] = {
			label = addLabel(self._metricPanel, "Small", colors.muted),
			value = addLabel(self._metricPanel, "Value"),
		}
	end
	self._logPanel = self._inspector:Add("DScrollPanel")
	self._logText = addLabel(self._logPanel, "Small", colors.muted)
	self._logText:SetWrap(true)
	self._logText:SetPos(8, 6)
	self:UpdateScreen()
end

function PANEL:_ReleaseDiagnostics()
	if self._debugScreen and self._debugScreen:IsValid() then self._debugScreen:SetDebugEnabled(self._previousDebugEnabled) end
	self._debugScreen, self._previousDebugEnabled = nil, nil
end

function PANEL:_BindDiagnostics(screen)
	if not self._inspectorExpanded then self:_ReleaseDiagnostics() return end
	if self._debugScreen == screen then return end
	self:_ReleaseDiagnostics()
	if not screen then return end
	self._debugScreen = screen
	self._previousDebugEnabled = screen:GetDebugEnabled()
	screen:SetDebugEnabled(true)
end

function PANEL:_SetInspectorExpanded(expanded)
	self._inspectorExpanded = expanded == true
	local screen = self:GetScreen()
	self:_BindDiagnostics(screen)
	self._inspectorToggle:SetText(self._inspectorExpanded and "v  DEBUG INSPECTOR" or ">  DEBUG INSPECTOR")
	self._inspectorHint:SetText(self._inspectorExpanded and "Local diagnostics | 1 s samples" or "Expand to sample the local player")
	self:_UpdateInspector()
	self:InvalidateLayout(true)
end

function PANEL:OnRemove()
	self:_ReleaseDiagnostics()
end

function PANEL:_LayoutPlayback(width, height)
	local inner = width - 32
	setRect(self._nowPlaying, 16, 12, inner, 18)
	setRect(self._current, 16, 32, inner, 32)
	setRect(self._requester, 16, 67, inner, 24)
	local previewHeight = math.max(height - 218, 40)
	setRect(self._preview, 16, 99, inner, previewHeight)
	local screen = self:GetScreen()
	local browser = screen and screen:GetPanel()
	local aspect = 16 / 9
	if IsValid(browser) then
		local browserWidth, browserHeight = browser:GetSize()
		if browserHeight > 0 then aspect = browserWidth / browserHeight end
	end

	local videoWidth = math.min(inner, previewHeight * aspect)
	local videoHeight = videoWidth / aspect
	setRect(self._video, (inner - videoWidth) / 2, (previewHeight - videoHeight) / 2, videoWidth, videoHeight)
	setRect(self._timeline, 16, height - 108, inner, 22)
	setRect(self._status, 16, height - 82, inner, 24)
	local y = height - 48
	local buttonWidth = math.Clamp(inner * .16, 70, 108)
	setRect(self._playPause, 16, y, buttonWidth, 34)
	setRect(self._mute, 24 + buttonWidth, y, buttonWidth, 34)
	setRect(self._skip, width - 16 - buttonWidth, y, buttonWidth, 34)
	setRect(self._volume, 32 + buttonWidth * 2, y, math.max(inner - buttonWidth * 3 - 24, 70), 34)
end

function PANEL:_LayoutSidebar(width, height)
	local addHeight = 300
	local queueHeight = height - addHeight - 12
	setRect(self._queueSection, 0, 0, width, queueHeight)
	setRect(self._queueLabel, 16, 12, width - 32, 30)
	setRect(self._queueList, 12, 52, width - 24, queueHeight - 64)
	setRect(self._addSection, 0, queueHeight + 12, width, addHeight)
	local inner = width - 32
	setRect(self._addLabel, 16, 12, inner, 28)
	setRect(self._source, 16, 54, inner, 38)
	local codecWidth = math.floor(inner * .4)
	setRect(self._codec, 16, 104, codecWidth, 34)
	setRect(self._enqueue, 24 + codecWidth, 104, inner - codecWidth - 8, 34)
	setRect(self._admission, 16, 146, inner, 22)
	setRect(self._lock, 16, 178, inner, 30)
	setRect(self._stop, 16, 216, (inner - 8) / 2, 30)
	setRect(self._reload, 24 + (inner - 8) / 2, 216, (inner - 8) / 2, 30)
	setRect(self._vote, 16, 254, inner, 30)
end

function PANEL:_LayoutInspector(width, height)
	setRect(self._inspectorToggle, 1, 1, width - 2, 38)
	setRect(self._inspectorHint, math.max(width - 310, 240), 9, math.min(280, width - 250), 22)
	self._inspectorHint:SetMouseInputEnabled(false)
	local names = {"Playback", "Network", "Buffer", "Logs"}
	for index, name in ipairs(names) do
		setRect(self._tabs[name], 14 + (index - 1) * (width - 28) / 4, 49, (width - 28) / 4 - 5, 30)
	end

	local rows = width < 900 and 2 or 1
	local columns = 6 / rows
	local cellWidth = (width - 44) / columns
	local cellHeight = math.max((height - 94) / rows, 24)
	setRect(self._metricPanel, 14, 86, width - 28, math.max(height - 96, 0))
	for index, metric in ipairs(self._metrics) do
		local x = ((index - 1) % columns) * cellWidth + 8
		local y = math.floor((index - 1) / columns) * cellHeight
		local groupY = y + math.max((cellHeight - 54) / 2, 0)
		setRect(metric.label, x, groupY, cellWidth - 16, 18)
		setRect(metric.value, x, groupY + 22, cellWidth - 16, math.min(30, math.max(cellHeight - 22, 22)))
	end

	setRect(self._logPanel, 14, 86, width - 28, math.max(height - 96, 0))
	self._logText:SetWide(math.max(width - 64, 80))
end

function PANEL:_Layout(width, height)
	local margin, gap = 14, 12
	local inner = width - margin * 2
	setRect(self._header, margin, 10, inner, 66)
	setRect(self._logo, 0, 0, 58, 58)
	setRect(self._heading, 74, 0, inner - 240, 44)
	setRect(self._screenLabel, 74, 42, inner - 120, 22)
	setRect(self.BackButton, inner - 34, 4, 34, 34)
	local inspectorHeight = self._inspectorExpanded and math.min(220, math.floor(height * .4)) or 40
	local bodyY = 88
	local bodyHeight = height - margin - inspectorHeight - gap - bodyY
	setRect(self._body, margin, bodyY, inner, math.max(bodyHeight, 60))
	setRect(self._inspector, margin, height - margin - inspectorHeight, inner, inspectorHeight)
	local contentWidth = math.max(inner - 16, 200)
	local compact = inner < 900
	local leftWidth, rightWidth, leftHeight, rightHeight
	if compact then
		leftWidth, rightWidth = contentWidth, contentWidth
		leftHeight = math.floor((leftWidth - 32) * 9 / 16) + 218
		rightHeight = 544
		self._content:SetSize(contentWidth, leftHeight + gap + rightHeight)
		setRect(self._playback, 0, 0, leftWidth, leftHeight)
		setRect(self._sidebar, 0, leftHeight + gap, rightWidth, rightHeight)
	else
		rightWidth = math.Clamp(math.floor(contentWidth * .34), 300, 440)
		leftWidth = contentWidth - rightWidth - gap
		leftHeight, rightHeight = math.max(bodyHeight, 460), math.max(bodyHeight, 460)
		self._content:SetSize(contentWidth, leftHeight)
		setRect(self._playback, 0, 0, leftWidth, leftHeight)
		setRect(self._sidebar, leftWidth + gap, 0, rightWidth, rightHeight)
	end

	self:_LayoutPlayback(leftWidth, leftHeight)
	self:_LayoutSidebar(rightWidth, rightHeight)
	self:_LayoutInspector(inner, inspectorHeight)
end

function PANEL:PerformLayout(width, height)
	self:_Layout(width or self:GetWide(), height or self:GetTall())
end

function PANEL:UpdateQueue(screen, state)
	local queue = state.queue or {}
	local canRemove = screen and screen:CanControl("remove") or false
	local signature = util.TableToJSON({id = self._screenId, removable = canRemove, queue = queue})
	if signature == self._queueSnapshot then return end
	self._queueSnapshot = signature
	self._queueLabel:SetText("QUEUE (" .. #queue .. ")")
	self._queueList:Clear()
	self._queueRows = {}
	for index = 1, math.min(#queue, 20) do
		local request = queue[index]
		local row = self._queueList:Add("EditablePanel")
		row:Dock(TOP)
		row:SetTall(86)
		row:DockMargin(0, 0, 0, 8)
		row.Paint = paintCard
		row._requestId = request.id
		row._badge = addLabel(row, "Value", colors.muted)
		row._badge:SetText("#" .. safeText(request.id, 10))
		row._title = addLabel(row, "Value")
		row._title:SetText((request.isLive == true and "[LIVE] " or "") .. safeText(request.title, 160))
		row._title:SetTooltip(safeText(request.title, 256))
		row._requester = addLabel(row, "Small", colors.muted)
		row._requester:SetText("By " .. safeText(request.requester, 64) .. (request.own and " (you)" or ""))
		row._remove = row:Add("NxButton")
		row._remove:SetText("Remove")
		row._remove:SetEnabled(canRemove)
		row._remove:SetTooltip("Remove request #" .. safeText(request.id, 10))
		row._remove.DoClick = function()
			local currentScreen = self:GetScreen()
			if currentScreen and currentScreen:CanControl("remove") then currentScreen:RemoveRequest(request.id) end
		end
		row.PerformLayout = function(_, width)
			setRect(row._badge, 12, 18, 42, 42)
			setRect(row._title, 62, 12, math.max(width - 158, 40), 28)
			setRect(row._requester, 62, 43, math.max(width - 158, 40), 24)
			setRect(row._remove, width - 90, 27, 78, 32)
		end
		table.insert(self._queueRows, row)
	end

	if #queue == 0 then
		local empty = addLabel(self._queueList, "Body", colors.muted)
		empty:Dock(TOP)
		empty:SetTall(50)
		empty:SetText("The queue is empty")
	end
end

function PANEL:UpdateScreen()
	local screen = self:GetScreen()
	local state = screen and screen:GetState() or {}
	self:_BindDiagnostics(screen)
	for _, item in ipairs(self._controls) do
		item.control:SetEnabled(screen ~= nil and (not item.action or screen:CanControl(item.action)))
	end

	local current = state.current
	self._nowPlaying:SetText(state.isLive == true and "NOW PLAYING  [LIVE]" or "NOW PLAYING")
	local ent = screen and screen:GetEntity()
	if IsValid(ent) and ent.EntIndex then self._screenLabel:SetText("Screen #" .. ent:EntIndex()) end
	self._current:SetText(current and safeText(state.title or current.title, 256) or "No current request")
	self._current:SetTooltip(current and safeText(state.title or current.title, 256) or "")
	self._requester:SetText(current and ("Requested by " .. safeText(current.requester, 64)) or "")
	local paused = state.status == "paused"
	self._playPause:SetText(paused and "Resume" or "Pause")
	self._playPause:SetEnabled(state.isLive ~= true and screen ~= nil and screen:CanControl(paused and "resume" or "pause"))
	self._mute:SetText(screen and screen:GetMuted() and "Unmute" or "Mute")
	self._lock:SetText(screen and screen:IsLocked() and "Open requests" or "Close requests")
	self._admission:SetText(screen and (screen:IsLocked() and "Requests closed" or "Requests open") or "Not subscribed locally")
	self._vote:SetText((state.hasVoted and "Unvote skip" or "Vote skip") .. " (" .. tostring(state.votes or 0) .. "/" .. tostring(state.requiredVotes or 0) .. ")")
	self._vote:SetVisible(screen ~= nil and screen:IsCinema())
	self._vote:SetEnabled(screen ~= nil and screen:IsCinema() and screen:CanControl("vote"))
	self:_UpdateTimeline()
	self._updatingVolume = true
	self._volume:SetValue(screen and screen:GetVolume() * 100 or 100)
	self._updatingVolume = false
	self:UpdateQueue(screen, state)
	self:_UpdateInspector()
	self:InvalidateLayout(true)
end

function PANEL:_UpdateTimeline()
	local screen = self:GetScreen()
	local state = screen and screen:GetState() or {}
	if state.isLive == true then
		self._seekPending, self._seekContext, self._seekDuration = false, nil, nil
		self._timeline:SetEnabled(false)
		self._timeline:SetSlideX(0)
		self._timelineStatus = "LIVE   |   " .. safeText(state.status or "unavailable", 24):upper()
		self._status:SetText(self._timelineStatus)
		return
	end

	local duration = tonumber(state.duration) or 0
	self._timeline:SetEnabled(screen ~= nil and screen:CanControl("seek") and duration > 0)
	if self._timeline:IsEditing() or self._seekPending then
		self._timelineStatus = nil
		return
	end

	local position = screen and screen:GetPlaybackPosition() or 0
	self._timeline:SetSlideX(math.Clamp(position / math.max(duration, 1), 0, 1))
	local status = timeText(position) .. " / " .. timeText(duration > 0 and duration or nil)
		.. "   |   " .. safeText(state.status or "unavailable", 24):upper()
	if status == self._timelineStatus then return end
	self._timelineStatus = status
	self._status:SetText(status)
end

function PANEL:_BeginSeek()
	local screen = self:GetScreen()
	local state = screen and screen:GetState() or {}
	if not screen or state.isLive == true or not screen:CanControl("seek") or not state.current or (tonumber(state.duration) or 0) <= 0 then return false end
	self._seekContext = state.current.id
	self._seekDuration = state.duration
	self._seekPending = true
	return true
end

function PANEL:_CommitSeek()
	if not self._seekPending then return end
	self._seekPending = false
	local screen = self:GetScreen()
	local state = screen and screen:GetState() or {}
	local currentId = state.current and state.current.id
	if screen and state.isLive ~= true and screen:CanControl("seek") and currentId == self._seekContext and self._seekDuration and self._seekDuration > 0 then
		local target = math.min(self._timeline:GetSlideX() * self._seekDuration, math.max(self._seekDuration - .25, 0))
		screen:Seek(target)
	end

	self._seekContext, self._seekDuration = nil, nil
end

function PANEL:_InspectorValues(screen, data)
	local state = screen and screen:GetState() or {}
	data = data or {}
	if self._inspectorTab == "Network" then
		return {
			{"ROOM STATE", safeText(state.status, 24):upper()}, {"STATE AGE", numberText(screen and screen:GetStateAge(), " s")},
			{"NETWORK STATE", tostring(data.networkState or "-")}, {"READY STATE", tostring(data.readyState or "-")},
			{"LOCAL MUTE", data.muted == nil and "-" or (data.muted and "YES" or "NO")},
			{"APPLIED VOLUME", data.volume and numberText(data.volume * 100, "%") or "-"},
		}
	elseif self._inspectorTab == "Buffer" then
		local ranges = {}
		for _, range in ipairs(data.ranges or {}) do table.insert(ranges, numberText(range.start) .. "-" .. numberText(range["end"])) end
		return {
			{"BUFFER RANGES", #ranges > 0 and table.concat(ranges, " | ") or "-"}, {"BUFFER AHEAD", numberText(data.bufferAhead, " s")},
			{"LOCAL TIME", timeText(data.time)}, {"DECODED FRAMES", tostring(data.totalVideoFrames or "-")},
			{"DROPPED FRAMES", tostring(data.droppedVideoFrames or "-")}, {"SAMPLE AGE", data.sampledAt and numberText(RealTime() - data.sampledAt, " s") or "-"},
		}
	end

	return {
		{"STATUS", (state.isLive == true and "LIVE / " or "") .. (data.state and data.state:upper() or "-"), not data.state and colors.muted or (data.state == "playing" and colors.green or colors.yellow)},
		{"READY STATE", tostring(data.readyState or "-")}, {"NETWORK STATE", tostring(data.networkState or "-")},
		{"VIDEO SIZE", data.width and data.height and (data.width .. " x " .. data.height) or "-"},
		{"BUFFER AHEAD", numberText(data.bufferAhead, " s"), data.bufferAhead and colors.green or colors.muted},
		{"ERROR CODE", tostring(data.errorCode or "-"), data.errorCode == nil and colors.muted or (data.errorCode == 0 and colors.green or colors.red)},
	}
end

function PANEL:_UpdateInspector()
	local screen = self:GetScreen()
	for name, tab in pairs(self._tabs) do
		tab:SetVisible(self._inspectorExpanded)
		if name == self._inspectorTab then tab:SetPrimaryMainColors() else tab:SetDefaultColors() end
	end

	local logs = self._inspectorExpanded and self._inspectorTab == "Logs"
	self._metricPanel:SetVisible(self._inspectorExpanded and not logs)
	self._logPanel:SetVisible(logs)
	if not self._inspectorExpanded then return end
	local data = screen and screen:GetDiagnostics()
	local values = self:_InspectorValues(screen, data)
	for index, metric in ipairs(self._metrics) do
		metric.label:SetText(values[index][1])
		metric.value:SetText(values[index][2])
		metric.value:SetTooltip(values[index][2])
		metric.value:SetTextColor(values[index][3] or colors.text)
	end

	if logs then
		local lines = {}
		for _, entry in ipairs(screen and screen:GetDiagnosticLog() or {}) do
			table.insert(lines, timeText(entry.time) .. "  " .. safeText(entry.message, 180))
		end

		self._logText:SetText(#lines > 0 and table.concat(lines, "\n") or "No local decoder events yet.")
		self._logText:SetTall(math.max(#lines * 20, 30))
	end
end

function PANEL:Think()
	local editing = self._timeline:IsEditing()
	if editing and not self._wasSeeking then
		if not self._seekPending then self:_BeginSeek() end
	elseif self._wasSeeking and not editing then
		self:_CommitSeek()
	end
	self._wasSeeking = editing
	if editing and self._seekDuration then self._status:SetText("Seek to " .. timeText(self._timeline:GetSlideX() * self._seekDuration)) end
	self:_UpdateTimeline()
	if not self._inspectorExpanded or RealTime() < (self._nextInspectorUpdate or 0) then return end
	self._nextInspectorUpdate = RealTime() + .25
	self:_UpdateInspector()
end

derma.DefineControl("RestVideoDebug", "", PANEL, "NxGenericFrame")

function RestVideo.OpenDebug(id)
	if not isstring(id) or #id > 48 or not id:match("^[%w_-]+$") then return end
	if not IsValid(panel) then panel = vgui.Create("RestVideoDebug") end
	panel:SetScreenID(id)
	return panel
end

hook.Add("RestVideoScreenUpdated", "RestVideoDebugState", function(screen)
	if IsValid(panel) and panel._screenId == screen:GetId() then panel:UpdateScreen() end
end)
hook.Add("RestVideoScreenRemoved", "RestVideoDebugState", function(id)
	if IsValid(panel) and panel._screenId == id then panel:UpdateScreen() end
end)

concommand.Add("restvideo_debug", function(_, _, args)
	local id = args[1]
	if not id then
		local pl = LocalPlayer()
		if not IsValid(pl) then return end
		local ent = pl:GetEyeTrace().Entity
		if IsValid(ent) and ent.IsRestVideoEntity then id = ent:GetScreenID() end
	end

	RestVideo.OpenDebug(id)
end)
concommand.Add("restvideo_debug_close", function()
	if IsValid(panel) then panel:Remove() end
end)

