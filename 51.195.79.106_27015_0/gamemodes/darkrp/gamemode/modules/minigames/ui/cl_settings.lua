-- oink.industries
-- lua source: gamemodes/darkrp/gamemode/modules/minigames/ui/cl_settings.lua
local PANEL = {}
local minigames = DarkRP.Minigames
local drafts = minigames.Drafts

function PANEL:Init()
	self.resetButton = self:Add("NxButton")
	self.resetButton:SetText(DarkRP.getPhrase("match_configuration_refresh"))
	self.resetButton:AutoSize()
	self.resetButton:Dock(RIGHT)
	self.resetButton.DoClick = function() self:Request(0) end

	self.applyButton = self:Add("NxButton")
	self.applyButton:Dock(BOTTOM)
	self.applyButton:SetTall(yscale(40))
	self.applyButton:SetText(DarkRP.getPhrase("match_settings_visual_apply"))
	self.applyButton:SetPrimaryMainColors()
	self.applyButton.DoClick = function() self:Request(self.clientDraft.levelEdited and 2 or 1) end

	self.status = self:Add("NxLabel")
	self.status:Dock(BOTTOM)
	self.status:SetWrap(true)
	self.status:SetAutoStretchVertical(true)
	self.status:SetText("")
	self.status:DockMargin(0, SmallMargin, 0, SmallMargin)

	self.form = self:Add("DScrollPanel")
	self.form:Dock(FILL)
	self.form:GetCanvas():DockPadding(0, 0, SmallMargin, SmallMargin)
	fixscrollbar(self.form)
	self.controls = {}
	self:UpdateControls()
end

function PANEL:OnRemove()
	if IsValid(self.resetButton) then self.resetButton:Remove() end
end

function PANEL:CanEdit()
	return self.ready and (self.future or self.contextValid and not self.readOnly and not self.contextReadOnly) or false
end

function PANEL:UpdateControls()
	local editable = self:CanEdit()
	self.applyButton:SetEnabled(editable and not self.pending)
	self.resetButton:SetEnabled(self.contextValid and not self.pending or false)
	for _, panel in ipairs(self.controls) do
		local enabled = editable and not panel.locked or false
		if panel:IsEnabled() ~= enabled then panel:SetEnabled(enabled) end
		local input = panel.Input
		-- Admin state is refreshed in the background; reapplying editability interrupts text input.
		if input and (input:IsKeyboardInputEnabled() ~= enabled or input:IsMouseInputEnabled() ~= enabled) then
			input:SetEditable(enabled)
		end
	end
end

function PANEL:UpdateContext(scenarioId, instanceId, state)
	if self.future then return end
	self.contextValid = self.scenarioId == scenarioId and self.instanceId == instanceId
	self.contextReadOnly = state ~= "" and state ~= "registration"
	if self.uploadToken and (not self.contextValid or self.contextReadOnly) then
		self.uploadToken, self.pending = nil, false
	end
	if not self.contextValid then
		self:SetStatus("match_settings_context_changed", true)
	elseif self.contextReadOnly then
		self:SetStatus("match_settings_readonly")
	end
	self:UpdateControls()
end

function PANEL:SetStatus(key, isError, detail)
	self.status:SetText(DarkRP.getPhrase(key, detail))
	self.status:SetTextColor(isError and Color(235, 112, 112) or Color(168, 183, 203))
end

local function heading(form, key)
	local label = form:Add("NxLabel")
	label:Dock(TOP)
	label:DockMargin(0, MediumMargin, 0, SmallMargin)
	label:SetFont("NxHeading")
	label:SetText(DarkRP.getPhrase(key))
	label:SizeToContentsY()
end

local function row(form, key)
	local panel = form:Add("EditablePanel")
	panel:Dock(TOP)
	panel:SetTall(yscale(36))
	panel:DockMargin(0, 0, 0, SmallMargin)
	if key then
		local label = panel:Add("NxLabel")
		label:Dock(LEFT)
		label:SetWide(yscale(190))
		label:SetText(DarkRP.getPhrase("match_settings_field_" .. key))
	end
	return panel
end

function PANEL:AddField(parent, values, key, minimum, maximum, locked)
	local numeric = minimum ~= nil
	local field = parent:Add(numeric and "NxNumberEntry" or "NxTextEntry")
	field:Dock(FILL)
	field.locked = locked
	table.insert(self.controls, field)
	local rules = self.rules
	local function change(value)
		if self.rules ~= rules or locked or not self:CanEdit() or values[key] == value then return end
		values[key] = value
		drafts.SetRules(self.clientDraft, rules)
	end

	local input = field.Input
	function field:OnMousePressed(code)
		if code ~= MOUSE_LEFT or not self:IsEnabled() then return end

		input:OnGetFocus()
		input:RequestFocus()
	end

	if numeric then
		input:SetMinMax(minimum, maximum)
		input:SetDecimals(0)
		input:SetValue(values[key])
		input.OnValueChanged = function(_, value) change(math.Clamp(math.floor(tonumber(value) or 0), minimum, maximum)) end
		local loseFocus = input.OnLoseFocus
		input.OnLoseFocus = function(entry)
			if loseFocus then loseFocus(entry) end
			entry:SetValue(values[key])
		end
	else
		input:SetText(values[key])
		input.OnChange = function(entry) change(entry:GetText()) end
	end
end

function PANEL:AddScenarioField(key, minimum, maximum, label)
	self:AddField(row(self.form, label or key), self.rules.scenario, key, minimum, maximum)
end

function PANEL:AddScenarioList(key, minimum, maximum, label)
	local rules = self.rules
	local items = rules.scenario[key]
	local weaponChoices = key == "weaponClasses" and minigames.GetWeaponChoices()
	heading(self.form, "match_settings_field_" .. (label or key))
	local function edit(button, index)
		if self.rules ~= rules or not self:CanEdit() or button.locked then return end
		if index then table.remove(items, index) else table.insert(items, "") end
		drafts.SetRules(self.clientDraft, rules)
		self:BuildForm()
	end

	for index in ipairs(items) do
		local item = row(self.form)
		local remove = item:Add("NxButton")
		remove:Dock(RIGHT)
		remove:SetText(DarkRP.getPhrase("match_settings_remove"))
		remove:AutoSize()
		remove:DockMargin(SmallMargin, 0, 0, 0)
		remove.locked = #items <= minimum
		remove.DoClick = function(button) edit(button, index) end
		table.insert(self.controls, remove)
		if weaponChoices then
			local field = item:Add("NxOmnibox")
			field:Dock(FILL)
			field.Input:SetPlaceholderText(DarkRP.getPhrase("match_settings_weapon_search"))
			field.NoResultsText = DarkRP.getPhrase("match_settings_weapon_no_results")
			for _, choice in ipairs(weaponChoices) do field:AddChoice(choice.label, choice.value) end
			field:SetValue(field:GetOptionTextByData(items[index]))
			field.OnSelect = function(_, _, _, className)
				if self.rules ~= rules or not self:CanEdit() or items[index] == className then return end
				items[index] = className
				drafts.SetRules(self.clientDraft, rules)
			end
			table.insert(self.controls, field)
		else
			self:AddField(item, items, index)
		end
	end

	local add = row(self.form):Add("NxButton")
	add:Dock(FILL)
	add:SetText(DarkRP.getPhrase("match_settings_add"))
	add.locked = maximum ~= nil and #items >= maximum
	add.DoClick = function(button) edit(button) end
	table.insert(self.controls, add)
end

function PANEL:AddMusicSelector()
	local rules = self.rules
	local music = rules.common.music
	local combo = row(self.form, "music"):Add("NxComboBox")
	combo:Dock(FILL)
	combo:SetSortItems(false)
	table.insert(self.controls, combo)

	local selected
	local function add(path, label)
		if not label then return end
		local index = combo:AddChoice(label, path)
		if path == music then selected = index end
	end

	add("shuffle", DarkRP.getPhrase("match_music_shuffle"))
	local warsow = minigames.FindWarsowMusic()
	for _, path in ipairs(warsow) do add(path, minigames.GetMatchMusicLabel(path)) end
	for _, name in ipairs(file.Find("sound/music/*.mp3", "GAME") or {}) do
		local path = "sound/music/" .. name
		add(path, minigames.GetMatchMusicLabel(path))
	end

	if not selected then add(music, minigames.GetMatchMusicLabel(music)) end
	combo:ChooseOptionID(selected)
	combo.OnSelect = function(_, _, _, path)
		if self.rules ~= rules or not self:CanEdit() or path == rules.common.music then return end

		rules.common.music = path
		drafts.SetRules(self.clientDraft, rules)
	end
end

function PANEL:BuildForm()
	local draft = self.clientDraft
	local scroll = self.form:GetVBar():GetScroll()
	self.rules = table.Copy(draft.rules)
	self.controls = {}
	self.form:Clear()
	self:AddLevelSelector()
	local common = self.rules.common
	local scenario = minigames.scenarios[self.scenarioId]
	heading(self.form, "match_settings_field_common")
	self:AddField(row(self.form, "minPlayers"), common, "minPlayers", 1, 64)
	self:AddField(row(self.form, "maxPlayers"), common, "maxPlayers", 2, 64)
	self:AddField(row(self.form, "botCount"), common, "botCount", 0, 64, scenario and scenario.lockBotCountSetting)
	if common.music then self:AddMusicSelector() end

	if scenario and scenario.AddSettingsFields then
		heading(self.form, "match_settings_field_scenario")
		scenario:AddSettingsFields(self)
	end

	self.form:InvalidateLayout(true)
	self.form:GetVBar():SetScroll(scroll)
	self:UpdateControls()
end

local function readBspChoices(filename)
	local pk3 = minigames.PK3
	local size = file.Size(filename, "DATA")
	if not size or size <= 0 or size > pk3.MaxArchiveBytes then return end
	local bytes = file.Read(filename, "DATA")
	if not bytes or #bytes ~= size then return end
	local archive = pk3.Open(bytes)
	if not archive then return end
	local paths = {}
	for path in pairs(archive.entries) do
		if path:sub(-4) == ".bsp" then table.insert(paths, path) end
	end
	table.sort(paths)
	return paths
end

function PANEL:AddLevelSelector()
	local draft = self.clientDraft
	if not draft.source then return end
	heading(self.form, "match_level_title")
	local combo = row(self.form):Add("NxComboBox")
	combo:Dock(FILL)
	combo:SetSortItems(false)
	table.insert(self.controls, combo)
	local selected
	local levelScenarioId = minigames.Levels.GetLevelScenarioId(self.scenarioId)
	for _, entry in ipairs(draft.catalog or {}) do
		if entry.scenarioId == levelScenarioId and minigames.Levels.IsMapCompatible(entry.map, game.GetMap()) then
			local index = combo:AddChoice(entry.name .. " (" .. entry.id .. ")", {id = entry.id})
			if draft.source.kind == "builtin" and draft.source.id == entry.id then selected = index end
		end
	end
	for _, entry in ipairs(minigames.Levels.Storage.List(self.scenarioId)) do
		local index = combo:AddChoice(entry.name .. " (" .. DarkRP.getPhrase("match_level_saved_file", entry.filename) .. ")", {filename = entry.filename})
		if draft.source.kind == "upload" and draft.filename == entry.filename then selected = index end
	end
	if drafts.SupportsPK3(self.scenarioId) and minigames.PK3 then
		for _, name in ipairs(file.Find("event_levels/*.pk3", "DATA") or {}) do
			local filename = "event_levels/" .. name
			local index = combo:AddChoice(DarkRP.getPhrase("match_level_saved_file", name), {archive = filename})
			if draft.source.kind == "pk3" and draft.filename == filename then selected = index end
		end
	end
	if not selected then
		selected = combo:AddChoice(draft.source.id or draft.filename or draft.source.bspPath or DarkRP.getPhrase("match_level_uploaded"), {
			source = draft.source, document = draft.document, reason = draft.diagnostic, filename = draft.filename,
		})
	end
	combo:ChooseOptionID(selected)
	local rules = self.rules
	local function selectMap(filename, paths, path)
		drafts.SelectLevel(draft, {kind = "pk3", bspPath = path}, nil, nil, filename)
		draft.bspChoices = paths
		self:SetStatus("match_level_selected")
	end
	if draft.bspChoices then
		local maps = row(self.form, "pk3_map"):Add("NxComboBox")
		maps:Dock(FILL)
		maps:SetSortItems(false)
		for _, path in ipairs(draft.bspChoices) do maps:AddChoice(path, path, path == draft.source.bspPath) end
		maps.OnSelect = function(_, _, _, path)
			if self.rules == rules and self:CanEdit() then selectMap(draft.filename, draft.bspChoices, path) end
		end
		table.insert(self.controls, maps)
	end
	combo.OnSelect = function(_, _, _, choice)
		if self.rules ~= rules or not self:CanEdit() then return end
		if choice.archive then
			local paths = readBspChoices(choice.archive)
			if paths and paths[1] then selectMap(choice.archive, paths, paths[1]) end
			self:BuildForm()
			if not paths or not paths[1] then self:SetStatus("match_pk3_invalid", true) end
			return
		end
		local source, document, reason
		if choice.source then
			source, document, reason = choice.source, choice.document, choice.reason
		elseif choice.filename then
			document, reason = minigames.Levels.Storage.Read(choice.filename, self.scenarioId)
			if not document then
				self:BuildForm()
				self:SetStatus("match_settings_error", true, reason)
				return
			end
			source = {kind = "upload", document = document}
			reason = nil
		else
			source = {kind = "builtin", id = choice.id}
			local accepted = draft.level
			if accepted and accepted.provenance.kind == "builtin" and accepted.provenance.id == choice.id then
				document = accepted.document
			else
				document, reason = minigames.Levels.ResolveSource(self.scenarioId, source)
				if document then reason = nil end
			end
		end
		local hadMapSelector = draft.bspChoices ~= nil
		drafts.SelectLevel(draft, source, document, reason, choice.filename)
		if hadMapSelector then self:BuildForm() end
		self:SetStatus(reason and "match_settings_error" or "match_level_selected", reason ~= nil, reason)
	end
end

function PANEL:RefreshObservedRules(draft)
	if self.clientDraft ~= draft or self.instanceId ~= 0 or self.future or self.pending or not self.contextValid or not self.ready then return end
	self.revision = draft.revision
	self:BuildForm()
end

function PANEL:Set(scenarioId, instanceId, options)
	self.scenarioId = scenarioId
	self.instanceId = instanceId
	self.future = options and options.future == true
	self.contextValid = true
	self.clientDraft = (instanceId == 0 or self.future) and minigames.GetConfigurationDraft(scenarioId) or {}
	self:Request(0)
end

function PANEL:Request(operation, prepared)
	if self.pending or not self.contextValid and not self.future then return false end
	local draft = self.clientDraft
	local payload
	if operation ~= 0 then
		if not self:CanEdit() then return false end
		local rules, reason = minigames.ValidateSettings(self.scenarioId, draft.rules)
		if not rules then self:SetStatus("match_settings_error", true, reason) return false end
		if self.future or self.instanceId == 0 then
			self:SetStatus("match_level_draft_saved")
			return true
		end
		payload = {rules = rules}
		if operation == 2 then
			if draft.source.kind == "pk3" and not drafts.SupportsPK3(self.scenarioId) then return false end
			if draft.source.kind == "pk3" and draft.filename and not prepared then
				local token = {}
				self.uploadToken, self.pending = token, true
				self:SetStatus("match_pk3_uploading")
				self:UpdateControls()
				drafts.UploadPK3(draft, self.scenarioId, function(source, errorKey, detail)
					if not IsValid(self) or minigames.settingsMenu ~= self or self.uploadToken ~= token then return end
					self.uploadToken, self.pending = nil, false
					self:UpdateControls()
					if self.clientDraft ~= draft or not self:CanEdit() then return end
					if not source then return self:SetStatus(errorKey, true, detail) end
					self:Request(operation, source)
				end)
				return true
			end
			payload.source = drafts.CopyLevel(prepared or draft.source)
		end
	end

	local scenarioId, instanceId = self.scenarioId, self.instanceId
	local sourceGeneration, rulesGeneration = draft.sourceGeneration or 0, draft.rulesGeneration or 0
	self.pending = true
	self:SetStatus("match_settings_loading")
	self:UpdateControls()
	local requestId, reason = minigames.RequestConfiguration(operation, scenarioId, instanceId, self.revision or 0, payload, function(result)
		if not IsValid(self) or minigames.settingsMenu ~= self or not self.pending or self.requestId ~= result.requestId then return end
		if result.operation ~= operation or result.scenarioId ~= scenarioId or result.instanceId ~= instanceId then return end
		self.pending = false
		local future = self.future and instanceId ~= 0
		local observed = minigames.ObserveConfiguration(draft, result, sourceGeneration, future, rulesGeneration)
		if observed ~= false then self.readOnly = result.readOnly end
		if not future then self.revision = draft.revision end
		if result.success then
			self.ready = true
			self:SetStatus(self.future and "match_level_future_hint" or (self.readOnly or self.contextReadOnly) and "match_settings_readonly" or "match_settings_loaded")
		else
			self:SetStatus("match_settings_error", true, result.reason)
		end
		if not self.contextValid and not self.future then self:SetStatus("match_settings_context_changed", true) end
		if draft.rules and self.ready then self:BuildForm() else self:UpdateControls() end

		local window = self.window
		if result.success and operation ~= 0 and self.contextValid and IsValid(window)
			and window.state == "registration" then
			window:OnBackPress()
		end
	end)
	self.requestId = requestId
	if not requestId then
		self.pending = false
		self:SetStatus(reason == "settings_too_large" and "match_settings_too_large" or "match_settings_error", true, reason)
		self:UpdateControls()
	end
	return requestId ~= nil, reason
end

derma.DefineControl("NxMatchSettings", "", PANEL, "EditablePanel")

function minigames.OpenSettings(scenarioId, instanceId, options)
	local menu = minigames.adminMenu
	if not IsValid(menu) then
		menu = vgui.Create("NxMinigamesAdmin")
		minigames.adminMenu = menu
	end
	menu:OpenSettings(scenarioId, instanceId, options)
	menu:SetVisible(true)
	menu:MakePopup()
	menu:SetKeyboardInputEnabled(false)
end

