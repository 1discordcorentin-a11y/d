-- oink.industries
-- lua source: lua/restvideo/cl_menu.lua
local panel = {}
local panelMeta = FindMetaTable("Panel")
local ink = Color(235, 240, 243)
local secondary = Color(153, 170, 180)
local accent = Color(111, 199, 219)
local shade = Color(15, 23, 29, 170)
local iconAtlas = Material("mediaplayer/ui/spritesheet2015-10-7.png")
-- Pixel rectangles in the existing 24-pixel-cell atlas mounted by DarkRP.
local icons = {
	["mp-delete"] = {x = 48, y = 0, w = 15, h = 20},
	["mp-volume-mute"] = {x = 0, y = 24, w = 18, h = 17},
	["mp-volume"] = {x = 24, y = 24, w = 18, h = 17},
	["mp-skip"] = {x = 24, y = 48, w = 16, h = 16},
	["mp-plus"] = {x = 72, y = 48, w = 14, h = 14},
	["mp-lock"] = {x = 48, y = 72, w = 12, h = 16},
	["mp-lock-open"] = {x = 72, y = 72, w = 12, h = 16},
	["mp-play"] = {x = 72, y = 96, w = 19, h = 25},
	["mp-pause"] = {x = 96, y = 96, w = 22, h = 24},
}

local function finite(value)
	return type(value) == "number" and value == value and math.abs(value) < math.huge
end

local function target(frame, action)
	local screen = frame.screen
	if not screen or not screen:IsValid() or RestVideo.GetScreen(screen:GetId()) ~= screen then return end
	if action and not screen:CanControl(action) then return end
	return screen
end

local function text(label, value)
	value = tostring(value or "")
	if label:GetText() ~= value then label:SetText(value) end
end

local function label(parent, font, color)
	local control = parent:Add("DLabel")
	control:SetText("")
	control:SetFont(font)
	control:SetContentAlignment(4)
	control:SetTextColor(color or ink)
	control:SetMouseInputEnabled(false)
	return control
end

local function clock(seconds)
	if not finite(seconds) then return "--:--" end
	seconds = math.floor(math.max(0, seconds))
	return string.format("%d:%02d", math.floor(seconds / 60), seconds % 60)
end

local function rectangle(x, y, width, height, color)
	surface.SetDrawColor(color)
	surface.DrawRect(x, y, width, height)
end

local function iconButton(parent, icon, tooltip, callback)
	local button = parent:Add("NxButton")
	button:SetText("")
	button:SetTooltip(tooltip)
	button:SetKeyboardInputEnabled(false)
	button.icon = icon
	button.Paint = function(self, width, height)
		if self:IsEnabled() and self:IsHovered() then rectangle(0, 0, width, height, shade) end
		if self.caption then draw.SimpleText(self.caption, "DermaNotDefault", yscale(8), height / 2, accent, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER) end
		local icon = icons[self.icon]
		if not icon or iconAtlas:IsError() then return end

		local iconWidth, iconHeight = icon.w, icon.h
		local scale = math.min(yscale(20) / iconWidth, yscale(20) / iconHeight)
		iconWidth, iconHeight = iconWidth * scale, iconHeight * scale
		local iconX = self.caption and width - iconWidth - yscale(8) or (width - iconWidth) / 2
		local atlasWidth, atlasHeight = iconAtlas:Width(), iconAtlas:Height()
		surface.SetDrawColor(self:IsEnabled() and ink or secondary)
		surface.SetMaterial(iconAtlas)
		surface.DrawTexturedRectUV(iconX, (height - iconHeight) / 2, iconWidth, iconHeight,
			icon.x / atlasWidth, icon.y / atlasHeight,
			(icon.x + icon.w) / atlasWidth, (icon.y + icon.h) / atlasHeight)
	end
	button.DoClick = callback or function() end
	return button
end

local function slider(parent)
	local control = parent:Add("DSlider")
	control:SetSlideY(.5)
	control:SetLockY(.5)
	control:SetTrapInside(true)
	control:SetKeyboardInputEnabled(false)
	control.Knob:SetSize(yscale(10), yscale(14))
	control.Knob:SetKeyboardInputEnabled(false)
	control.Paint = function(self, width, height)
		local inset = self.Knob:GetWide() / 2
		local trackWidth = math.max(0, width - inset * 2)
		local thickness = yscale(4)
		rectangle(inset, (height - thickness) / 2, trackWidth, thickness, shade)
		rectangle(inset, (height - thickness) / 2, trackWidth * self:GetSlideX(), thickness, accent)
	end
	control.Knob.Paint = function(_, width, height)
		local inset = yscale(2)
		rectangle(inset, inset, width - inset * 2, height - inset * 2, ink)
	end
	return control
end

local function row(parent, height)
	local control = parent:Add("EditablePanel")
	control:Dock(TOP)
	control:SetTall(yscale(height))
	return control
end

function panel:MakePopup(...)
	panelMeta.MakePopup(self, ...)
	self:SetKeyboardInputEnabled(false)
	self:SetMouseInputEnabled(true)
	--if self.repeatButton then self.repeatButton:SetMouseInputEnabled(false) end
	--if self.shuffleButton then self.shuffleButton:SetMouseInputEnabled(false) end
end

function panel:Init()
	if IsValid(self.backButtonDocking) then self.backButtonDocking:Remove() end
	esc.panels[self] = nil
	table.iRemoveByValue(esc.history, self)
	self:DockPadding(yscale(3), yscale(3), yscale(3), yscale(3))
	self:SetSize(math.min(yscale(385), ScrW() - yscale(20)), math.min(yscale(580), ScrH() - yscale(20)))
	self:AlignLeft(yscale(10))
	self:CenterVertical()
	self:SetKeyboardInputEnabled(false)
	self:SetMouseInputEnabled(true)
	self.header = label(self, "DermaNotDefault", accent)
	self.header:Dock(TOP)
	self.header:SetTall(yscale(43))
	self.header:DockMargin(yscale(12), 0, yscale(12), 0)
	self.header:SetZPos(0)
	text(self.header, "CURRENTLY PLAYING")
	self.playback = row(self, 76)
	self.playback:SetZPos(1)
	self.playback:DockPadding(yscale(10), 0, yscale(10), 0)
	self.title = label(self.playback, "DermaNotDefault")
	self.title:Dock(TOP)
	self.title:SetTall(yscale(22))
	self.requesterRow = row(self.playback, 24)
	self.requester = label(self.requesterRow, "RobotoC16", secondary)
	self.requester:Dock(FILL)
	self.requester:SetZPos(1)
	self.timeline = self.playback:Add("EditablePanel")
	self.timeline:Dock(FILL)
	self.timeline:DockPadding(0, yscale(2), 0, yscale(2))
	self.time = label(self.timeline, "RobotoC16", secondary)
	self.time:Dock(RIGHT)
	self.time:SetWide(yscale(116))
	self.time:SetZPos(1)
	self.time:DockMargin(yscale(8), 0, 0, 0)
	self.playButton = iconButton(self.timeline, "mp-play", "Resume / pause", function()
		local screen = target(self)
		if not screen or not screen:GetState().current or screen:GetState().isLive == true then return end

		local action = screen:GetState().status == "paused" and "resume" or "pause"
		if not screen:CanControl(action) then return end
		if action == "resume" then screen:Resume() else screen:Pause() end
	end)
	self.playButton:Dock(LEFT)
	self.playButton:SetWide(yscale(28))
	self.playButton:SetZPos(2)
	self.skipButton = iconButton(self.timeline, "mp-skip", "Skip", function()
		local screen = target(self, "skip")
		if screen and screen:GetState().current then screen:Skip() end
	end)
	self.skipButton:Dock(RIGHT)
	self.skipButton:SetWide(yscale(34))
	self.skipButton:SetZPos(0)
	self.seek = slider(self.timeline)
	self.seek:Dock(FILL)
	self.seek:SetZPos(3)
	self.seek:DockMargin(yscale(5), 0, 0, 0)

	-- A gesture belongs to one registered Screen and one request, never a later snapshot.
	for _, control in ipairs({self.seek, self.seek.Knob}) do
		local pressed, released = control.OnMousePressed, control.OnMouseReleased
		control.OnMousePressed = function(mousePanel, button)
			local screen = target(self, "seek")
			local state = screen and screen:GetState()
			if button ~= MOUSE_LEFT or not state or state.isLive == true or not state.current or not state.current.id then return end
			if not finite(state.duration) or state.duration <= 0 then return end

			self.seekGesture = {screen = screen, id = state.current.id}
			pressed(mousePanel, button)
		end
		control.OnMouseReleased = function(mousePanel, button)
			released(mousePanel, button)
			if button ~= MOUSE_LEFT then return end

			local gesture = self.seekGesture
			self.seekGesture = nil
			local screen = target(self, "seek")
			if not gesture or screen ~= gesture.screen then return end

			local state = screen:GetState()
			if state.isLive == true or not state.current or state.current.id ~= gesture.id then return end
			if not finite(state.duration) or state.duration <= 0 then return end

			local fraction = self.seek:GetSlideX()
			if finite(fraction) then screen:Seek(math.Clamp(fraction, 0, 1) * state.duration) end
		end
	end

	self.queueHeader = row(self, 36)
	self.queueHeader:SetZPos(2)
	self.queueHeader:DockPadding(yscale(10), yscale(3), yscale(10), yscale(3))
	self.queueLabel = label(self.queueHeader, "DermaNotDefault", secondary)
	self.queueLabel:Dock(FILL)
	self.queueLabel:SetZPos(1)
	text(self.queueLabel, "QUEUE")
	self.addButton = iconButton(self.queueHeader, "mp-plus", "Add media", function()
		local screen = target(self, "play")
		if screen then RestVideo.RequestMedia(screen) end
	end)
	self.addButton:Dock(RIGHT)
	surface.SetFont("DermaNotDefault")
	self.addButton:SetWide(surface.GetTextSize("ADD MEDIA") + yscale(44))
	self.addButton:SetZPos(0)
	self.addButton.caption = "ADD MEDIA"
	self.queue = self:Add("DScrollPanel")
	self.queue:Dock(FILL)
	self.queue:SetZPos(5)
	self.footer = self:Add("EditablePanel")
	self.footer:Dock(BOTTOM)
	self.footer:SetTall(yscale(48))
	self.footer:SetZPos(4)
	self.footer:DockPadding(yscale(5), yscale(8), yscale(6), yscale(8))
	self.footer.Paint = function(_, width, height) rectangle(0, 0, width, height, shade) end
	self.muteButton = iconButton(self.footer, "mp-volume", "Mute / unmute locally", function()
		local screen = target(self)
		if screen then screen:SetMuted(not screen:GetMuted()) end
	end)
	self.muteButton:Dock(LEFT)
	self.muteButton:SetWide(yscale(32))
	self.muteButton:DockMargin(0, 0, yscale(7), 0)
	self.modeButtons = self.footer:Add("EditablePanel")
	self.modeButtons:Dock(RIGHT)
	--self.modeButtons:SetWide((yscale(32) + yscale(4)) * 3)
	self.modeButtons:SetWide((yscale(32) + yscale(4)) * 1)
	self.volume = slider(self.footer)
	self.volume:Dock(FILL)
	self.volume:DockMargin(0, yscale(5), yscale(10), yscale(5))
	self.volume.TranslateValues = function(_, x, y)
		local screen = target(self)

		if screen and finite(x) then
			screen:SetVolume(math.Clamp(x, 0, 1))
			if screen:GetMuted() then screen:SetMuted(false) end
		end

		return x, y
	end
	--[[
	self.repeatButton = iconButton(self.modeButtons, "mp-repeat", "Repeat is not supported")
	self.shuffleButton = iconButton(self.modeButtons, "mp-shuffle", "Shuffle is not supported")
	self.repeatButton:SetEnabled(false)
	self.shuffleButton:SetEnabled(false)
	self.repeatButton:SetMouseInputEnabled(false)
	self.shuffleButton:SetMouseInputEnabled(false)
	]]
	self.lockButton = iconButton(self.modeButtons, "mp-lock-open", "Lock / unlock requests", function()
		local screen = target(self, "lock")
		if screen then screen:SetLocked(not screen:IsLocked()) end
	end)
	for _, button in ipairs({--[[self.repeatButton, self.shuffleButton,]] self.lockButton}) do
		button:Dock(LEFT)
		button:SetWide(yscale(32))
		button:DockMargin(0, 0, yscale(4), 0)
	end

	self.voteButton = self:Add("NxButton")
	self.voteButton:Dock(BOTTOM)
	self.voteButton:SetTall(yscale(48))
	self.voteButton:SetZPos(3)
	self.voteButton:SetFont("DermaNotDefault")
	self.voteButton:SetKeyboardInputEnabled(false)
	self.voteButton.DoClick = function()
		local screen = target(self, "vote")
		if screen and screen:IsCinema() then screen:VoteSkip(not screen:GetState().hasVoted) end
	end
	self.queueSnapshot = {}
	self:UpdateScreen()
end

function panel:SetScreen(screen)
	self.screen = screen
	self.seekGesture = nil
	self.queueSnapshot = nil
	self:UpdateScreen()
end

function panel:GetScreen()
	return self.screen
end

local function canRemoveOthers(screen)
	return screen ~= nil and screen:GetState().canRemoveOthers == true
end

local function updateQueue(frame, screen, queue)
	local canRemove = screen and screen:CanControl("remove") or false
	local privileged = canRemoveOthers(screen)
	local previous = frame.queueSnapshot
	local changed = not previous or frame.queueCanRemove ~= canRemove or frame.queuePrivileged ~= privileged or #previous ~= #queue

	for index, request in ipairs(queue) do
		local old = previous and previous[index]
		if not old or old.id ~= request.id or old.title ~= request.title or old.duration ~= request.duration
			or old.isLive ~= request.isLive or old.requester ~= request.requester or old.own ~= request.own then changed = true end
	end

	if not changed then return end

	local scroll = frame.queue:GetVBar():GetScroll()
	frame.queue:Clear()
	frame.queueSnapshot = {}
	frame.queueCanRemove = canRemove
	frame.queuePrivileged = privileged

	for _, request in ipairs(queue) do
		local id = request.id
		table.insert(frame.queueSnapshot, {id = id, title = request.title, duration = request.duration, isLive = request.isLive, requester = request.requester, own = request.own})
		local row = frame.queue:Add("EditablePanel")
		row:Dock(TOP)
		row:SetTall(yscale(48))
		row:DockMargin(0, 0, 0, yscale(2))
		row:DockPadding(yscale(10), yscale(5), yscale(4), yscale(5))
		row.Paint = function(_, width, height) rectangle(0, 0, width, height, shade) end
		local details = row:Add("EditablePanel")
		details:Dock(FILL)
		details:SetZPos(1)
		local titleRow = details:Add("EditablePanel")
		titleRow:Dock(TOP)
		titleRow:SetTall(yscale(20))
		row.title = label(titleRow, "DermaNotDefault")
		row.title:Dock(FILL)
		row.title:SetZPos(1)
		text(row.title, request.title or "Untitled media")
		row.duration = label(titleRow, "RobotoC16", secondary)
		row.duration:Dock(RIGHT)
		row.duration:SetZPos(0)
		row.duration:SetContentAlignment(6)
		local durationText = request.isLive == true and "LIVE" or (finite(request.duration) and request.duration > 0 and clock(request.duration) or "--:--")
		text(row.duration, durationText)
		surface.SetFont("RobotoC16")
		row.duration:SetWide(surface.GetTextSize(durationText) + yscale(8))
		row.requester = label(details, "RobotoC16", secondary)
		row.requester:Dock(FILL)
		text(row.requester, request.requester or "Unknown requester")
		row.remove = iconButton(row, "mp-delete", "Remove request", function()
			local currentScreen = target(frame, "remove")
			if not currentScreen or currentScreen ~= screen then return end

			for _, current in ipairs(currentScreen:GetState().queue or {}) do
				if current.id == id and (current.own or canRemoveOthers(currentScreen)) then
					currentScreen:RemoveRequest(id)
					return
				end
			end
		end)
		row.remove:Dock(RIGHT)
		row.remove:SetWide(yscale(30))
		row.remove:SetZPos(0)
		row.remove:DockMargin(yscale(4), yscale(3), 0, yscale(3))
		local eligible = request.own == true or privileged
		row.remove:SetEnabled(canRemove and eligible)
		row.remove:SetVisible(eligible)
	end

	frame.queue:GetVBar():SetScroll(scroll)
end

function panel:UpdateScreen()
	local screen = target(self)
	local state = screen and screen:GetState() or {}
	local current = state.current
	local isLive = state.isLive == true
	if self.seekGesture and (isLive or self.seekGesture.screen ~= screen or not current or current.id ~= self.seekGesture.id) then self.seekGesture = nil end

	local hasMedia = current ~= nil

	if self.playback:IsVisible() ~= hasMedia then
		self.header:SetVisible(hasMedia)
		self.playback:SetVisible(hasMedia)
		self:InvalidateLayout(true)
	end

	text(self.title, (current and current.title) or state.title or "Nothing playing")
	text(self.header, isLive and "CURRENTLY PLAYING  [LIVE]" or "CURRENTLY PLAYING")
	text(self.requester, current and current.requester or "")
	local knownDuration = not isLive and finite(state.duration) and state.duration > 0
	local position = screen and screen:GetPlaybackPosition() or 0
	if not finite(position) then position = 0 end
	if knownDuration and self.seekGesture then position = self.seek:GetSlideX() * state.duration end
	text(self.time, isLive and "LIVE" or (clock(position) .. " / " .. (knownDuration and clock(state.duration) or "--:--")))
	local canSeek = not isLive and screen ~= nil and screen:CanControl("seek") and knownDuration and current ~= nil and current.id ~= nil
	self.seek:SetEnabled(canSeek)
	self.seek:SetMouseInputEnabled(canSeek)
	self.seek.Knob:SetMouseInputEnabled(canSeek)

	if isLive or (not self.seekGesture and not self.seek:IsEditing()) then
		self.seek:SetSlideX(knownDuration and math.Clamp(position / state.duration, 0, 1) or 0)
	end

	local playAction = state.status == "paused" and "resume" or "pause"
	self.playButton.icon = playAction == "resume" and "mp-play" or "mp-pause"
	self.playButton:SetEnabled(not isLive and hasMedia and screen:CanControl(playAction))
	self.skipButton:SetEnabled(hasMedia and screen:CanControl("skip"))
	self.addButton:SetEnabled(screen ~= nil and screen:CanControl("play"))
	self.lockButton:SetEnabled(screen ~= nil and screen:CanControl("lock"))
	self.lockButton.icon = screen and screen:IsLocked() and "mp-lock" or "mp-lock-open"
	self.muteButton:SetEnabled(screen ~= nil)
	self.muteButton.icon = screen and screen:GetMuted() and "mp-volume-mute" or "mp-volume"
	self.volume:SetEnabled(screen ~= nil)

	if not self.volume:IsEditing() then self.volume:SetSlideX(screen and screen:GetVolume() or 0) end

	local showVote = hasMedia and screen:IsCinema() and screen:CanControl("vote")
	if self.voteButton:IsVisible() ~= showVote then
		self.voteButton:SetVisible(showVote)
		self:InvalidateLayout(true)
	end

	text(self.voteButton, string.format("SKIP (%s/%s)%s", tostring(state.votes or 0), tostring(state.requiredVotes or 0), state.hasVoted and "  [VOTED]" or ""))
	self.voteButton:SetEnabled(showVote)
	updateQueue(self, screen, state.queue or {})
end

function panel:Think()
	self:UpdateScreen()
end

function panel:PerformLayout()
	self:AlignLeft(yscale(10))
	self:CenterVertical()
end

derma.DefineControl("RestVideoControls", "RestVideo screen controls", panel, "NxGenericFrame")

