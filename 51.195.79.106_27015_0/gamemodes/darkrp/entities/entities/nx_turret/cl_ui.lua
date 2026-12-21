-- oink.industries
-- lua source: gamemodes/darkrp/entities/entities/nx_turret/cl_ui.lua
local relations = {
	{id = 2, phrase = "friend", color = Color(101, 211, 145)},
	{id = 3, phrase = "neutral", color = Color(241, 184, 93)},
	{id = 1, phrase = "enemy", color = Color(239, 111, 111)},
}
local relationColors = {}

for _, relation in ipairs(relations) do
	relationColors[relation.id] = relation.color
end

local PANEL = {}

function PANEL:Init()
	self:AddTitle(DarkRP.getPhrase("turret_control"))
	self:RegisterGamePanel()
	self:SetKeyboardInputEnabled(false)
	self.rows = {}
	self.defaultButtons = {}
	self.buttonWidth = yscale(96)

	for _, relation in ipairs(relations) do
		surface.SetFont("NxBody")
		self.buttonWidth = math.max(self.buttonWidth,
			surface.GetTextSize(DarkRP.getPhrase(relation.phrase)) + MediumMargin * 2)
	end

	local settings = self:Add("EditablePanel")
	settings:Dock(BOTTOM)
	settings:DockMargin(0, MediumMargin, 0, 0)
	settings:SetTall(yscale(100) + SmallMargin)

	local friends = settings:Add("EditablePanel")
	friends:Dock(TOP)
	friends:SetTall(yscale(48))

	local steamFriends = friends:Add("NxButton")
	steamFriends:Dock(RIGHT)
	steamFriends:SetText(DarkRP.getPhrase("steam_friends"))
	steamFriends:AutoSize()
	steamFriends:SetWide(math.max(steamFriends:GetWide() + MediumMargin, self.buttonWidth * 2 + SmallMargin))
	steamFriends.DoClick = function() self:AddSteamFriends() end
	self.steamFriends = steamFriends

	local groupFriends = friends:Add("NxCheckBoxLabel")
	groupFriends:Dock(FILL)
	groupFriends:DockMargin(0, 0, MediumMargin, 0)
	groupFriends:SetText(DarkRP.getPhrase("gang_or_police"))
	groupFriends.OnChange = function(_, state) self:SetGroupFriends(state) end
	self.groupFriends = groupFriends

	local defaults = settings:Add("EditablePanel")
	defaults:Dock(BOTTOM)
	defaults:SetTall(yscale(44))

	for _, relation in ipairs(relations) do
		if relation.id ~= 2 then
			local button = self:AddRelationButton(defaults, relation)
			button.DoClick = function() self:SetDefaultRelation(relation.id) end
			self.defaultButtons[relation.id] = button
		end
	end

	local label = defaults:Add("NxLabel")
	label:Dock(FILL)
	label:SetText(DarkRP.getPhrase("turret_default"))

	local scroll = self:Add("DScrollPanel")
	scroll:Dock(FILL)
	fixscrollbar(scroll)
	self.scroll = scroll
end

function PANEL:AddRelationButton(parent, relation)
	local button = parent:Add("NxButton")
	button:Dock(RIGHT)
	button:DockMargin(SmallMargin, SmallMargin, 0, SmallMargin)
	button:SetWide(self.buttonWidth)
	button:SetText(DarkRP.getPhrase(relation.phrase))
	button:SetTextColor(relation.color)
	return button
end

function PANEL:Set(dispositions, defaultRelation, groupFriends)
	self.dispositions = dispositions
	self.defaultRelation = defaultRelation
	self.useGroupFriends = groupFriends
	self.groupFriends:SetChecked(groupFriends)
	local pl = LocalPlayer()
	self.groupFriends:SetDisabled(not (pl:isCP() or getgroup and getgroup(pl)))

	self.scroll:Clear()
	self.rows = {}
	local players = player.GetAll()
	table.sort(players, function(first, second) return ray.Sort(first:Name(), second:Name()) end)

	for _, target in ipairs(players) do
		local row = self.scroll:Add("EditablePanel")
		row:Dock(TOP)
		row:DockMargin(0, 0, SmallMargin, SmallMargin)
		row:SetTall(yscale(48))
		row:DockPadding(SmallMargin, 0, SmallMargin, 0)
		row.pl = target
		row.userID = target:UserID()
		row.buttons = {}

		local indicator = row:Add("Panel")
		indicator:Dock(RIGHT)
		indicator:DockMargin(MediumMargin, 0, SmallMargin, 0)
		indicator:SetWide(yscale(10))
		indicator.Paint = function(_, w, h)
			draw.RoundedBox(w / 2, 0, (h - w) / 2, w, w, relationColors[row.effectiveRelation])
		end

		for _, relation in ipairs(relations) do
			local button = self:AddRelationButton(row, relation)
			button.DoClick = function() self:SetPlayerRelation(row, relation.id) end
			row.buttons[relation.id] = button
		end

		local label = row:Add("NxLabel")
		label:Dock(FILL)
		label:DockMargin(0, 0, MediumMargin, 0)
		label:SetText(target:Name())
		label:SetTooltip(target:Name())
		row.Think = function()
			if not IsValid(target) then row:Remove() return end
			label:SetTextColor(target:getJobTable().color)
		end
		table.insert(self.rows, row)
	end

	self:UpdateRelations()
	self:SetContentSize(math.max(yscale(700), self.buttonWidth * 3 + yscale(260)),
		math.Clamp(#players, 3, 8) * (yscale(48) + SmallMargin) + yscale(100) + SmallMargin + MediumMargin)
end

function PANEL:UpdateRelations()
	local pl = LocalPlayer()
	local group = getgroup and getgroup(pl)

	for _, row in ipairs(self.rows) do
		if IsValid(row) and IsValid(row.pl) then
			local disposition = self.dispositions[row.userID]
			local ally = self.useGroupFriends and (pl:isCP() and row.pl:isCP()
				or group and group == getgroup(row.pl))
			row.effectiveRelation = disposition or ally and 2 or self.defaultRelation

			for relationID, button in pairs(row.buttons) do
				button:SetSelected(disposition == relationID)
			end
		end
	end

	for relationID, button in pairs(self.defaultButtons) do
		button:SetSelected(self.defaultRelation == relationID)
	end
end

function PANEL:SetPlayerRelation(row, relationID)
	if not IsValid(row.pl) then return end
	self.dispositions[row.userID] = self.dispositions[row.userID] ~= relationID and relationID or nil
	self:UpdateRelations()

	net.Start("nx_turret")
	net.WriteUInt(2, 2)
	net.WriteUInt(self.dispositions[row.userID] or 0, 2)
	net.WriteBool(true)
	net.WriteUInt(row.userID, 16)
	net.SendToServer()
end

function PANEL:SetDefaultRelation(relationID)
	self.defaultRelation = relationID
	self:UpdateRelations()

	net.Start("nx_turret")
	net.WriteUInt(2, 2)
	net.WriteUInt(relationID, 2)
	net.WriteBool(false)
	net.SendToServer()
end

function PANEL:SetGroupFriends(state)
	self.useGroupFriends = state
	self:UpdateRelations()

	net.Start("nx_turret")
	net.WriteUInt(2, 2)
	net.WriteUInt(2, 2)
	net.WriteBool(false)
	net.WriteBool(false)
	net.WriteBool(state)
	net.SendToServer()
end

function PANEL:AddSteamFriends()
	local friends = {}

	for _, pl in ipairs(player.GetAll()) do
		if pl:GetFriendStatus() == "friend" then
			self.dispositions[pl:UserID()] = 2
			table.insert(friends, pl:UserID())
		end
	end

	self:UpdateRelations()
	if #friends == 0 then return end

	net.Start("nx_turret")
	net.WriteUInt(2, 2)
	net.WriteUInt(2, 2)
	net.WriteBool(false)
	ray.WriteList(friends)
	net.SendToServer()
end

derma.DefineControl("NxTurretMenu", "", PANEL, "NxGenericFrame")

