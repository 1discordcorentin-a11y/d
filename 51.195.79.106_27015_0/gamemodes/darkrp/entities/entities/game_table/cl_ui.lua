-- oink.industries
-- lua source: gamemodes/darkrp/entities/entities/game_table/cl_ui.lua
local PANEL = {}

function PANEL:Init()
	self.gameButtons = {}
	self:AddTitle(DarkRP.getPhrase("gametable_title"))

	self.body = self:Add("DScrollPanel")
	self.body:Dock(FILL)
	self.body:SetZPos(1)
	fixscrollbar(self.body)

	self:CreateSettings()
	self:CreateApplyButton()
	self:CreateWarning()
end

function PANEL:CreateLabel(parent, text, heading)
	local label = parent:Add("NxLabel")
	label:Dock(TOP)
	label:DockMargin(0, 0, 0, MediumMargin)
	label:SetFont(heading and "NxHeading" or "NxBody")
	if heading then label:SetTextColor(color_white) end
	label:SetText(text)
	label:SetTall(yscale(24))
	label:SetWrap(true)
	label:SetAutoStretchVertical(true)
	return label
end

function PANEL:GetGameName(gameID)
	return DarkRP.getPhrase("gametable_game_" .. gameID) or TableGames[gameID].name
end

function PANEL:CreateSettings()
	self.settings = self.body:Add("EditablePanel")
	self.settings:Dock(TOP)
	self.settings:DockPadding(0, 0, 0, SmallMargin)
	self.settings.PerformLayout = function(panel) panel:SizeToChildren(false, true) end
	self:CreateLabel(self.settings, DarkRP.getPhrase("gametable_new_game"), true)

	self.choices = self.settings:Add("EditablePanel")
	self.choices:Dock(TOP)
	self.choices:DockMargin(0, 0, 0, MediumMargin)
	self.choices:SetTall(yscale(76))
	self.choices.PerformLayout = function(_, width) self:LayoutChoices(width) end

	self.bots = self.settings:Add("NxCheckBoxLabel")
	self.bots:Dock(TOP)
	self.bots:SetTall(yscale(36))
	self.bots:SetText(DarkRP.getPhrase("gametable_bots"))
	self.bots:SetEnabled(false)
	self.botHint = self:CreateLabel(self.settings, DarkRP.getPhrase("gametable_choose_hint"))

	for gameID, definition in SortedPairs(TableGames) do
		self:CreateGameButton(gameID, definition)
	end
end

function PANEL:CreateGameButton(gameID, definition)
	local button = self.choices:Add("NxButton")
	button.gameID = gameID
	button:SetText("")
	button:DockPadding(yscale(8), yscale(12), yscale(8), yscale(8))
	button.DoClick = function() self:SelectGame(gameID) end

	local name = self:CreateLabel(button, self:GetGameName(gameID))
	name:SetTextColor(color_white)
	name:SetContentAlignment(5)
	name:DockMargin(0, 0, 0, SmallMargin)
	name:SetMouseInputEnabled(false)

	local count = self:CreateLabel(button, DarkRP.getPhrase("gametable_players", definition.playerCount))
	count:SetContentAlignment(5)
	count:DockMargin(0, 0, 0, 0)
	count:SetMouseInputEnabled(false)
	table.insert(self.gameButtons, button)
end

function PANEL:CreateApplyButton()
	self.apply = self:Add("NxButton")
	self.apply:Dock(BOTTOM)
	self.apply:DockMargin(0, MediumMargin, 0, 0)
	self.apply:SetTall(yscale(42))
	self.apply:SetPrimaryMainColors()
	self.apply:SetText(DarkRP.getPhrase("gametable_start"))
	self.apply:SetEnabled(false)
	self.apply.DoClick = function() self:ConfigureGame() end
end

function PANEL:CreateWarning()
	self.warning = self:Add("NxWarning")
	self.warning:Dock(BOTTOM)
	self.warning:DockMargin(0, MediumMargin, 0, 0)
	self.warningHint = self.warning:Add("NxLabel")
	self.warningHint:SetFont("NxBody")
	self.warningHint:SetWrap(true)
	self.warningHint:SetText(DarkRP.getPhrase("gametable_reset_hint"))
	self.warning.PerformLayout = function(_, width) self:LayoutWarning(width) end
end

function PANEL:Set(ent, canConfigure, seats)
	self.ent = ent
	self.session = ent.clientSession
	self.canConfigure = canConfigure
	self.seats = seats
	self.selectedGame = nil
	self:SetContentSize(yscale(480), yscale(canConfigure and 440 or 70))

	self.settings:SetVisible(canConfigure)
	self.apply:SetVisible(canConfigure)
	self.warning:SetVisible(canConfigure)
	self.bots:SetEnabled(false)
	self.bots:SetValue(false)
	self.botHint:SetText(DarkRP.getPhrase("gametable_choose_hint"))
	for _, button in ipairs(self.gameButtons) do button:SetDefaultColors() end
	if canConfigure and TableGames[ent.clientGameID] then self:SelectGame(ent.clientGameID) end
	self:UpdateApplyButton()
end

function PANEL:SelectGame(gameID)
	self.selectedGame = gameID
	local supportsBots = #TableGames[gameID].botSeats > 0
	self.bots:SetEnabled(supportsBots)
	self.bots:SetValue(supportsBots and self.ent.clientBotsEnabled or false)
	self.botHint:SetText(DarkRP.getPhrase(supportsBots and "gametable_bots_hint" or "gametable_no_bots"))

	for _, button in ipairs(self.gameButtons) do
		if button.gameID == gameID then button:SetPrimaryMainColors() else button:SetDefaultColors() end
	end
end

function PANEL:LayoutChoices(width)
	local gap = SmallMargin
	local count = #self.gameButtons
	local columns = math.max(1, math.min(count, math.floor((width + gap) / (yscale(180) + gap))))
	local buttonWidth = math.floor((width - gap * (columns - 1)) / columns)
	local buttonHeight = yscale(76)
	self.choices:SetTall(math.ceil(count / columns) * (buttonHeight + gap) - gap)

	for buttonNum, button in ipairs(self.gameButtons) do
		button:SetPos((buttonNum - 1) % columns * (buttonWidth + gap),
			math.floor((buttonNum - 1) / columns) * (buttonHeight + gap))
		button:SetSize(buttonWidth, buttonHeight)
	end
end

function PANEL:LayoutWarning(width)
	local left, top, right, bottom = self.warning:GetDockPadding()
	self.warningHint:SetPos(left, top)
	self.warningHint:SetWide(math.max(1, width - left - right))
	self.warningHint:SizeToContentsY()
	self.warning:SetTall(top + self.warningHint:GetTall() + bottom)
end

function PANEL:UpdateApplyButton()
	local occupied = false

	for _, seat in ipairs(self.seats) do
		if IsValid(seat) and IsValid(seat:GetDriver()) then occupied = true break end
	end

	self.apply:SetEnabled(self.canConfigure and self.selectedGame ~= nil and not occupied)
	self.apply:SetText(DarkRP.getPhrase(occupied and "gametable_occupied" or "gametable_start"))
end

function PANEL:Think()
	if not self.ent then return end

	if not IsValid(self.ent) or self.ent.clientSession ~= self.session then
		self:Close()
		return
	end

	self:UpdateApplyButton()
end

function PANEL:ConfigureGame()
	if not IsValid(self.ent) or not self.canConfigure or not self.selectedGame then return end

	net.Start("TableGameConfigure")
		net.WriteEntity(self.ent)
		net.WriteUInt(self.session, 32)
		net.WriteString(self.selectedGame)
		net.WriteBool(self.bots:GetChecked())
	net.SendToServer()
	self:Close()
end

derma.DefineControl("GameTableMenu", "", PANEL, "NxGenericFrame")

