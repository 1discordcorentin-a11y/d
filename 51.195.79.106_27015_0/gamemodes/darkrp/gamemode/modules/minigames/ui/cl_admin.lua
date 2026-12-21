-- oink.industries
-- lua source: gamemodes/darkrp/gamemode/modules/minigames/ui/cl_admin.lua
local PANEL = {}
local adminActions = {matchstart = 0, matchstop = 1, matchjoin = 2, matchleave = 3}

local function requestAdminState(open)
	net.Start("DarkRP.Minigames.OpenMenu")
	net.WriteBool(open)
	net.SendToServer()
end

concommand.Add("mg_open_admin", function()
	requestAdminState(true)
end)

function PANEL:Init()
	self:SetKeyboardInputEnabled(false)
	hook.Add("OnTextEntryGetFocus", self, function(window, entry)
		if not window:IsOurChild(entry) then return end

		window.focusedEntry = entry
		window.entryFocusFrame = FrameNumber()
		window:SetKeyboardInputEnabled(true)
	end)
	hook.Add("VGUIMousePressed", self, function(window, panel)
		local entry = window.focusedEntry
		if not IsValid(entry) or panel == entry or panel == entry:GetParent() or entry:IsOurChild(panel) then return end

		entry:KillFocus()
	end)

	self:AddTitle(DarkRP.getPhrase("minigames_admin_title"))
	self:SetSizeClamped(math.max(640, yscale(800)), yscale(680))
	local mainPage, mainSheet = self:NewSheet("MainScreen")
	self.mainTab = mainSheet.Tab
	mainPage.pageTitle = DarkRP.getPhrase("minigames_admin_title")
	self.nextStateRequest = RealTime() + 1
	local settingsControls = mainPage:Add("EditablePanel")
	self.settingsControls = settingsControls
	settingsControls:Dock(BOTTOM)
	settingsControls:SetTall(yscale(40))
	settingsControls:DockMargin(0, MediumMargin, 0, 0)
	self.settingsButton = settingsControls:Add("NxButton")
	self.settingsButton:SetText(DarkRP.getPhrase("match_settings_title"))
	self.settingsButton.DoClick = function()
		local scenarioId, instanceId = self:GetSettingsContext()
		if not scenarioId or scenarioId == "" then return end

		self:OpenSettings(scenarioId, instanceId)
	end

	local creation = mainPage:Add("EditablePanel")
	self.creation = creation
	creation:Dock(FILL)
	creation:SetVisible(false)

	local label = creation:Add("NxLabel")
	label:Dock(TOP)
	label:SetText(DarkRP.getPhrase("match_menu_scenario"))
	label:SizeToContents()
	label:DockMargin(0, 0, 0, SmallMargin)

	local scenario = creation:Add("NxComboBox")
	self.scenario = scenario
	scenario:Dock(TOP)
	scenario:DockMargin(0, 0, 0, LargeMargin)
	scenario:SetSortItems(false)

	local ids = {}
	for id in pairs(DarkRP.Minigames.scenarios) do table.insert(ids, id) end
	table.sort(ids)

	local selected = cookie.GetString("NxEventsAdmin.scenario", "")
	if not DarkRP.Minigames.scenarios[selected] then selected = DarkRP.Minigames.GetDefaultScenarioId() end

	for _, id in ipairs(ids) do
		local text = DarkRP.getPhrase("match_scenario_" .. id) or id
		scenario:AddChoice(text, id, id == selected)
	end

	scenario.OnSelect = function(_, _, _, id)
		self.uploadToken = nil
		cookie.Set("NxEventsAdmin.scenario", id)
		self:UpdateSettingsContext()
		self:FetchConfiguration()
	end

	local buttons = creation:Add("EditablePanel")
	buttons:Dock(TOP)
	buttons:SetTall(yscale(40))

	self.createButton = buttons:Add("NxButton")
	self.createButton:SetText(DarkRP.getPhrase("match_admin_create"))
	self.createButton:SetPrimaryMainColors()
	self.createButton.DoClick = function() self:RunAction("matchcreate") end

	self.testButton = buttons:Add("NxButton")
	self.testButton:SetText(DarkRP.getPhrase("match_admin_test"))
	self.testButton.DoClick = function() self:RunAction("matchtest") end
	self.configurationStatus = creation:Add("NxLabel")
	self.configurationStatus:Dock(TOP)
	self.configurationStatus:SetTall(yscale(48))
	self.configurationStatus:SetWrap(true)
	self.configurationStatus:SetText("")
	self.refreshConfiguration = creation:Add("NxButton")
	self.refreshConfiguration:Dock(TOP)
	self.refreshConfiguration:SetTall(yscale(32))
	self.refreshConfiguration:SetText(DarkRP.getPhrase("match_configuration_refresh"))
	self.refreshConfiguration.DoClick = function() self:FetchConfiguration(true) end
	self.refreshConfiguration:SetVisible(false) -- useless button?

	buttons.PerformLayout = function(_, w, h)
		local width = math.floor((w - MediumMargin) / 2)
		self.createButton:SetSize(width, h)
		self.testButton:SetPos(width + MediumMargin, 0)
		self.testButton:SetSize(w - width - MediumMargin, h)
	end

	local registration = mainPage:Add("EditablePanel")
	self.registration = registration
	registration:Dock(FILL)
	registration:SetVisible(false)

	local stateLabel = registration:Add("NxLabel")
	stateLabel:Dock(TOP)
	stateLabel:SetText(DarkRP.getPhrase("match_state_registration"))
	stateLabel:SizeToContents()
	stateLabel:DockMargin(0, 0, 0, LargeMargin)

	local controls = mainPage:Add("EditablePanel")
	self.registrationControls = controls
	controls:Dock(BOTTOM)
	controls:SetZPos(-1)
	controls:SetTall(yscale(40))
	controls:DockMargin(0, MediumMargin, 0, 0)
	controls:SetVisible(false)

	self.startButton = controls:Add("NxButton")
	self.startButton:SetText(DarkRP.getPhrase("match_admin_start"))
	self.startButton:SetPrimaryMainColors()
	self.startButton.DoClick = function() self:RunAction("matchstart") end

	self.cancelButton = controls:Add("NxButton")
	self.cancelButton:SetText(DarkRP.getPhrase("match_admin_cancel"))
	self.cancelButton.DoClick = function() self:RunAction("matchstop") end

	controls.PerformLayout = function(_, w, h)
		local width = math.floor((w - MediumMargin) / 2)
		self.startButton:SetSize(width, h)
		self.cancelButton:SetPos(width + MediumMargin, 0)
		self.cancelButton:SetSize(w - width - MediumMargin, h)
	end

	self.joinButton = settingsControls:Add("NxButton")
	self.joinButton:SetVisible(false)
	self.joinButton.DoClick = function() self:RunAction(self.joined and "matchleave" or "matchjoin") end
	settingsControls.PerformLayout = function(_, w, h)
		local width = self.state == "registration" and math.floor((w - MediumMargin) / 2) or w
		self.settingsButton:SetPos(0, 0)
		self.settingsButton:SetSize(width, h)
		self.joinButton:SetPos(width + MediumMargin, 0)
		self.joinButton:SetSize(math.max(0, w - width - MediumMargin), h)
	end

	self.slots = registration:Add("NxListView")
	self.slots:Dock(FILL)
	self.slots:SetMultiSelect(false)
	self.slots:AddColumn(DarkRP.getPhrase("match_admin_slot")):SetFixedWidth(yscale(52))
	self.slots:AddColumn(DarkRP.getPhrase("match_admin_player"))
	self.slots:AddColumn(DarkRP.getPhrase("match_admin_slot_status")):SetFixedWidth(yscale(150))

	self.running = mainPage:Add("EditablePanel")
	self.running:Dock(FILL)
	self.running:SetVisible(false)

	self.stopButton = self.running:Add("NxButton")
	self.stopButton:SetText(DarkRP.getPhrase("match_admin_stop"))
	self.stopButton:Dock(TOP)
	self.stopButton:SetTall(yscale(40))
	self.stopButton.DoClick = function() self:RunAction("matchstop") end
end

function PANEL:OpenSettings(scenarioId, instanceId, options)
	local settings = self.settings
	local future = options and options.future == true or false
	if IsValid(settings) and (settings.scenarioId ~= scenarioId or settings.instanceId ~= instanceId
		or (settings.future == true) ~= future) then
		self.sheet:CloseTab(self.settingsTab, true)
		settings = nil
	end

	if not IsValid(settings) then
		local settingsSheet
		settings, settingsSheet = self:NewSheet("Settings", "NxMatchSettings")
		self.settings = settings
		self.settingsTab = settingsSheet.Tab
		settings.pageTitle = DarkRP.getPhrase("match_settings_title")
		settings.window = self
		settings.resetButton:SetParent(self.Header)
		settings.resetButton:DockMargin(SmallMargin, yscale(8), 0, yscale(8))
		self.backButtonDocking:SetZPos(0)
		settings.resetButton:SetZPos(1)
		self.Title:SetZPos(2)
		DarkRP.Minigames.settingsMenu = settings
		settings:Set(scenarioId, instanceId, options)
	end

	settings:UpdateContext(scenarioId, instanceId, self.state)
	settings.resetButton:SetVisible(true)
	self.sheet:SetActiveTab(self.settingsTab)
end

function PANEL:OnBackPress()
	if self.sheet:GetActiveTab() == self.mainTab then return false end

	self.sheet:SetActiveTab(self.mainTab)
	if IsValid(self.settings) then self.settings.resetButton:SetVisible(false) end
	self:UpdateCreateControls()
	return true
end

function PANEL:GetSettingsContext()
	if self.hasMatch then return self.scenarioId, self.instanceId end

	local _, id = self.scenario:GetSelected()
	return id, 0
end

function PANEL:UpdateSettingsContext()
	local scenarioId, instanceId = self:GetSettingsContext()
	self.settingsButton:SetEnabled(scenarioId ~= nil and scenarioId ~= "")
	if IsValid(self.settings) then
		self.settings:UpdateContext(scenarioId, instanceId, self.state)
	end
end

function PANEL:SetState(state, joined, instanceId, limit, pendingBots, roster, scenarioId)
	local hasMatch = state ~= ""
	local changed = self.state ~= state or self.instanceId ~= instanceId
	if changed then self.uploadToken = nil end
	self.state = state
	self.hasMatch = hasMatch
	self.joined = joined
	self.instanceId = instanceId
	self.scenarioId = scenarioId
	self:UpdateSettingsContext()
	self.creation:SetVisible(not hasMatch)
	self.registration:SetVisible(state == "registration")
	self.registrationControls:SetVisible(state == "registration")
	self.running:SetVisible(state == "running")
	self.pending = false
	if changed and not hasMatch then self:FetchConfiguration() end
	self:UpdateCreateControls()
	self.startButton:SetEnabled(state == "registration")
	self.cancelButton:SetEnabled(state == "registration")
	self.stopButton:SetEnabled(state == "running")
	self.joinButton:SetText(DarkRP.getPhrase(joined and "match_admin_leave" or "match_admin_join"))
	self.joinButton:SetEnabled(state == "registration")
	self.joinButton:SetVisible(state == "registration")
	self.settingsControls:InvalidateLayout(true)
	if state == "registration" then self:UpdateSlots(roster, limit, pendingBots) end
end

function PANEL:UpdateCreateControls()
	local _, id = self.scenario:GetSelected()
	local draft = id and DarkRP.Minigames.GetConfigurationDraft(id)
	local enabled = not self.hasMatch and not self.createPending and not self.configurationPending and not self.uploadToken
		and draft and draft.ready and draft.observedInstanceId == 0 and not DarkRP.Minigames.HasUncertainCreate()
	self.createButton:SetEnabled(enabled == true)
	self.testButton:SetEnabled(enabled == true)
end

function PANEL:FetchConfiguration(manual)
	if self.hasMatch or self.createPending then return end
	if DarkRP.Minigames.HasUncertainCreate() and not manual then return end
	local _, id = self.scenario:GetSelected()
	if not id then return end
	if self.configurationPending and self.configurationScenario == id then return end
	self.uploadToken = nil
	local draft = DarkRP.Minigames.GetConfigurationDraft(id)
	local token = {}
	self.configurationToken = token
	self.configurationScenario = id
	self.configurationPending = true
	draft.ready = false
	self:UpdateCreateControls()
	local requestId, reason = DarkRP.Minigames.RequestConfiguration(0, id, 0, 0, nil, function(result)
		if not IsValid(self) or DarkRP.Minigames.adminMenu ~= self or self.configurationToken ~= token then return end
		if self.configurationRequestId ~= result.requestId then return end
		if result.operation ~= 0 or result.scenarioId ~= id or result.instanceId ~= 0 then return end
		self.configurationPending = false
		local observed = DarkRP.Minigames.ObserveConfiguration(draft, result)
		local settings = DarkRP.Minigames.settingsMenu
		if observed and result.success and IsValid(settings) then settings:RefreshObservedRules(draft) end
		self.configurationStatus:SetText(DarkRP.getPhrase(result.success and "match_configuration_ready" or "match_settings_error", result.reason))
		self:UpdateCreateControls()
	end)
	self.configurationRequestId = requestId
	if not requestId then
		self.configurationPending = false
		self.configurationStatus:SetText(DarkRP.getPhrase("match_settings_error", reason))
		self:UpdateCreateControls()
	end
end

function PANEL:CreateConfiguration(test, prepared)
	if self.hasMatch or self.createPending or self.configurationPending or self.uploadToken or DarkRP.Minigames.HasUncertainCreate() then return end
	local _, id = self.scenario:GetSelected()
	if not id then return end
	local draft = DarkRP.Minigames.GetConfigurationDraft(id)
	if not draft.ready or draft.observedInstanceId ~= 0 then return end
	if draft.source and draft.source.kind == "pk3" and draft.filename and not prepared then
		local token = {}
		self.uploadToken = token
		self:UpdateCreateControls()
		self.configurationStatus:SetText(DarkRP.getPhrase("match_pk3_uploading"))
		DarkRP.Minigames.Drafts.UploadPK3(draft, id, function(source, errorKey, detail)
			if not IsValid(self) or DarkRP.Minigames.adminMenu ~= self or self.uploadToken ~= token then return end
			self.uploadToken = nil
			self:UpdateCreateControls()
			local _, selected = self.scenario:GetSelected()
			if selected ~= id or DarkRP.Minigames.GetConfigurationDraft(id) ~= draft then return end
			if not source then return self.configurationStatus:SetText(DarkRP.getPhrase(errorKey, detail)) end
			self:CreateConfiguration(test, source)
		end)
		return
	end
	local payload, invalidReason = DarkRP.Minigames.Drafts.BuildRequest(draft, prepared)
	if not payload then
		self.configurationStatus:SetText(DarkRP.getPhrase("match_settings_error", invalidReason))
		return
	end
	self.createPending = true
	self:UpdateCreateControls()
	local token = {}
	self.createToken = token
	local requestId, reason = DarkRP.Minigames.RequestConfiguration(3, id, 0, draft.revision,
		payload, function(result)
			if not IsValid(self) or DarkRP.Minigames.adminMenu ~= self or self.createToken ~= token or self.createRequestId ~= result.requestId then return end
			if result.operation ~= 3 or result.scenarioId ~= id or result.instanceId ~= 0 then return end
			self.createPending = false
			draft.ready = false
			local reason = result.reason
			if reason and reason:match("^registration_") then reason = DarkRP.getPhrase("match_reason_" .. reason) or reason end
			self.configurationStatus:SetText(DarkRP.getPhrase(result.success and "match_configuration_created"
				or DarkRP.Minigames.HasUncertainCreate() and "match_configuration_uncertain" or "match_settings_error", reason))
			self:UpdateCreateControls()
			self.nextStateRequest = RealTime()
		end, test == true)
	self.createRequestId = requestId
	if not requestId then
		self.createPending = false
		self.configurationStatus:SetText(DarkRP.getPhrase(reason == "settings_too_large" and "match_settings_too_large" or "match_settings_error", reason))
		self:UpdateCreateControls()
	end
end

function PANEL:UpdateSlots(roster, limit, pendingBots)
	local rows = {}
	for _, participant in ipairs(roster) do
		table.insert(rows, {participant.name, DarkRP.getPhrase(participant.bot and "match_admin_slot_bot" or "match_admin_slot_player")})
	end

	for _ = 1, pendingBots do table.insert(rows, {"", DarkRP.getPhrase("match_admin_slot_pending_bot")}) end
	for _ = #rows + 1, limit do table.insert(rows, {"", DarkRP.getPhrase("match_admin_slot_free")}) end

	local lines = self.slots:GetLines()
	local changed = #lines ~= #rows
	if not changed then
		for index, row in ipairs(rows) do
			if lines[index]:GetColumnText(2) ~= row[1] or lines[index]:GetColumnText(3) ~= row[2] then
				changed = true
				break
			end
		end
	end

	if not changed then return end

	self.slots:Clear()
	for index, row in ipairs(rows) do self.slots:AddLine(index, row[1], row[2]) end
end

function PANEL:RunAction(command)
	if command == "matchcreate" or command == "matchtest" then return self:CreateConfiguration(command == "matchtest") end
	if self.pending or not self.instanceId or self.instanceId == 0 then return end
	local action = adminActions[command]
	if action == nil then return end

	if command == "matchstart" then
		if self.state ~= "registration" then return end
	elseif command == "matchstop" then
		if self.state ~= "registration" and self.state ~= "running" then return end
	elseif command == "matchjoin" or command == "matchleave" then
		if self.state ~= "registration" then return end
		if command == "matchjoin" and self.joined then return end
		if command == "matchleave" and not self.joined then return end
	end

	self.pending = true
	self.createButton:SetEnabled(false)
	self.testButton:SetEnabled(false)
	self.startButton:SetEnabled(false)
	self.cancelButton:SetEnabled(false)
	self.stopButton:SetEnabled(false)
	self.joinButton:SetEnabled(false)
	net.Start("DarkRP.Minigames.AdminAction")
	net.WriteUInt(action, 2)
	net.WriteUInt(self.instanceId, 32)
	net.SendToServer()
	self.nextStateRequest = RealTime() + .5
end

function PANEL:Think()
	-- Let native focus settle before disabling keyboard input, including when a child menu opens.
	local entry = self.focusedEntry
	if entry and (not IsValid(entry) or not entry:IsKeyboardInputEnabled()
		or (FrameNumber() > self.entryFocusFrame + 1 and vgui.GetKeyboardFocus() ~= entry)) then
		self.focusedEntry = nil
		self:SetKeyboardInputEnabled(false)
	end

	if not self:IsVisible() or RealTime() < self.nextStateRequest then return end

	self.nextStateRequest = RealTime() + 1
	requestAdminState(false)
end

derma.DefineControl("NxMinigamesAdmin", "", PANEL, "NxGenericFramePaged")

net.Receive("DarkRP.Minigames.OpenMenu", function()
	local open = net.ReadBool()
	local state = net.ReadString()
	local joined = net.ReadBool()
	local instanceId = net.ReadUInt(32)
	local limit = net.ReadUInt(16)
	local pendingBots = net.ReadUInt(16)
	local roster = {}
	for _ = 1, net.ReadUInt(16) do
		table.insert(roster, {name = net.ReadString(), bot = net.ReadBool()})
	end
	local scenarioId = net.ReadString()

	local menu = DarkRP.Minigames.adminMenu
	if not open and not IsValid(menu) then return end

	if open then
		if IsValid(menu) then menu:Remove() end

		menu = vgui.Create("NxMinigamesAdmin")
		DarkRP.Minigames.adminMenu = menu
	end

	menu:SetState(state, joined, instanceId, limit, pendingBots, roster, scenarioId)
end)

