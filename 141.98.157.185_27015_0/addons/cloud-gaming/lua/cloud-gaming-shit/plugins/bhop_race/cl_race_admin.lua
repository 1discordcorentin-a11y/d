-- oink.industries
-- lua source: addons/cloud-gaming/lua/cloud-gaming-shit/plugins/bhop_race/cl_race_admin.lua
local Admin = {races = {}, currentMap = "", filter = "", search = "", selectedId = nil, changePending = false}

local disabledText = Color(120, 120, 120, 180)
local selectedRowTint = Color(0, 80, 140, 60)
local mapLineText = Color(200, 210, 220)

local function formatDate(timestamp)
	timestamp = tonumber(timestamp) or 0
	if timestamp <= 0 then return "Unknown" end
	return os.date("%Y-%m-%d", timestamp)
end

local function setEnabled(button, enabled)
	button:SetEnabled(enabled)
	if not enabled then
		button:SetTextColor(disabledText)
	end
end

local function findRace(id)
	for _, race in ipairs(Admin.races) do
		if race.id == id then return race end
	end
end

local function racesOnMap(map)
	local races = {}
	for _, race in ipairs(Admin.races) do
		if map == "" or race.map == map then
			races[#races + 1] = race
		end
	end
	table.sort(races, function(a, b)
		if a.map ~= b.map then return a.map < b.map end
		return a.name:lower() < b.name:lower()
	end)
	return races
end

local function knownMaps()
	local maps, counts = {}, {}
	for _, race in ipairs(Admin.races) do
		if not counts[race.map] then
			maps[#maps + 1] = race.map
		end
		counts[race.map] = (counts[race.map] or 0) + 1
	end
	if Admin.currentMap ~= "" and not counts[Admin.currentMap] then
		maps[#maps + 1] = Admin.currentMap
		counts[Admin.currentMap] = 0
	end
	table.sort(maps)
	return maps, counts
end

local function confirmThen(question, onYes)
	local confirm = vgui.Create("dank_ui.confirm")
	confirm:SetQuestion(question)
	confirm.OnYes = function()
		onYes()
		confirm:Remove()
	end
end

local function openAdminMenu()
	if IsValid(Admin.Frame) then
		Admin.Frame:Remove()
	end

	local frame = vgui.Create("dank_ui.frame")
	frame:SetTitle("BHOP Race Admin")
	frame:SetSize(ScrW() * 0.42, ScrH() * 0.62)
	frame:Center()
	frame:MakePopup()
	Admin.Frame = frame

	local leftWidth = math.floor(frame:GetWide() * 0.40)
	local rightWidth = frame:GetWide() - leftWidth - 30

	local mapFilter = vgui.Create("DComboBox", frame)
	mapFilter:SetPos(10, 40)
	mapFilter:SetSize(leftWidth, 26)

	local deleteMapButton = vgui.Create("DButton", frame)
	deleteMapButton:SetText("Delete all races on this map")
	deleteMapButton:SetSize(leftWidth, 26)
	deleteMapButton:SetPos(10, frame:GetTall() - 36)
	deleteMapButton:SetSkin("material_dark")

	local moveButton = vgui.Create("DButton", frame)
	moveButton:SetText("Move all")
	moveButton:SetSize(90, 26)
	moveButton:SetPos(10 + leftWidth - 90, deleteMapButton.y - 32)
	moveButton:SetSkin("material_dark")

	local moveEntry = vgui.Create("DTextEntry", frame)
	moveEntry:SetPos(10, moveButton.y)
	moveEntry:SetSize(leftWidth - 96, 26)
	moveEntry:SetPlaceholderText("Move to map...")

	local searchEntry = vgui.Create("DTextEntry", frame)
	searchEntry:SetPos(10, 72)
	searchEntry:SetSize(leftWidth, 26)
	searchEntry:SetPlaceholderText("Search map or race name...")
	searchEntry:SetValue(Admin.search)

	local raceList = vgui.Create("dank_ui.scroll", frame)
	raceList:SetPos(10, 104)
	raceList:SetSize(leftWidth, moveButton.y - 110)

	local detailsPanel = vgui.Create("DPanel", frame)
	detailsPanel:SetPos(20 + leftWidth, 40)
	detailsPanel:SetSize(rightWidth, frame:GetTall() - 50)
	detailsPanel.Paint = function(_, w, h)
		draw.RoundedBox(0, 0, 0, w, h, DankUI.Panel)
		surface.SetDrawColor(DankUI.Outline)
		surface.DrawOutlinedRect(0, 0, w, h)
	end

	local titleLabel = DankUI.CreateLabel(detailsPanel, "Select a race", "dank_ui.medium")
	titleLabel:SetPos(10, 8)

	local y = 16 + titleLabel:GetTall()
	local checkpointsLabel = DankUI.CreateLabel(detailsPanel, "", "dank_ui.small")
	checkpointsLabel:SetPos(10, y)
	y = y + checkpointsLabel:GetTall() + 4
	local madeByLabel = DankUI.CreateLabel(detailsPanel, "", "dank_ui.small")
	madeByLabel:SetPos(10, y)
	y = y + madeByLabel:GetTall() + 4
	local savedAtLabel = DankUI.CreateLabel(detailsPanel, "", "dank_ui.small")
	savedAtLabel:SetPos(10, y)
	y = y + savedAtLabel:GetTall() + 16

	local nameLabel = DankUI.CreateLabel(detailsPanel, "Name", "dank_ui.small")
	nameLabel:SetPos(10, y)
	y = y + nameLabel:GetTall() + 4
	local nameEntry = vgui.Create("DTextEntry", detailsPanel)
	nameEntry:SetPos(10, y)
	nameEntry:SetSize(rightWidth - 20, 26)
	y = y + 36

	local mapLabel = DankUI.CreateLabel(detailsPanel, "Map", "dank_ui.small")
	mapLabel:SetPos(10, y)
	y = y + mapLabel:GetTall() + 4
	local mapPicker = vgui.Create("DComboBox", detailsPanel)
	mapPicker:SetSize(150, 26)
	mapPicker:SetPos(rightWidth - 160, y)
	local mapEntry = vgui.Create("DTextEntry", detailsPanel)
	mapEntry:SetPos(10, y)
	mapEntry:SetSize(rightWidth - 176, 26)
	mapPicker.OnSelect = function(_, _, value)
		mapEntry:SetValue(value)
	end

	local saveButton = vgui.Create("DButton", detailsPanel)
	saveButton:SetText("Save changes")
	saveButton:SetSize(120, 26)
	saveButton:SetPos(10, detailsPanel:GetTall() - 36)
	saveButton:SetSkin("material_dark")

	local deleteButton = vgui.Create("DButton", detailsPanel)
	deleteButton:SetText("Delete race")
	deleteButton:SetSize(120, 26)
	deleteButton:SetPos(rightWidth - 130, detailsPanel:GetTall() - 36)
	deleteButton:SetSkin("material_dark")

	local detailPanels = {checkpointsLabel, madeByLabel, savedAtLabel, nameLabel, nameEntry, mapLabel, mapPicker, mapEntry, saveButton, deleteButton}

	local function refreshButtons()
		local racesOnFilteredMap = Admin.filter ~= "" and #racesOnMap(Admin.filter) or 0
		setEnabled(moveButton, racesOnFilteredMap > 0 and not Admin.changePending)
		setEnabled(deleteMapButton, racesOnFilteredMap > 0 and not Admin.changePending)
		setEnabled(saveButton, not Admin.changePending)
		setEnabled(deleteButton, not Admin.changePending)
	end

	local function markChangeSent()
		Admin.changePending = true
		refreshButtons()
	end

	local function refreshDetails()
		local race = findRace(Admin.selectedId)
		for _, panel in ipairs(detailPanels) do
			panel:SetVisible(race ~= nil)
		end

		titleLabel:SetText(race and race.name or "Select a race")
		titleLabel:SizeToContents()
		if not race then return end

		checkpointsLabel:SetText("Checkpoints: " .. race.checkpoints)
		checkpointsLabel:SizeToContents()
		madeByLabel:SetText("Made by: " .. (race.created_by ~= "" and race.created_by or "Unknown"))
		madeByLabel:SizeToContents()
		savedAtLabel:SetText("Last saved: " .. formatDate(race.created_at))
		savedAtLabel:SizeToContents()

		nameEntry:SetValue(race.name)
		mapEntry:SetValue(race.map)
		mapPicker:Clear()
		for _, map in ipairs((knownMaps())) do
			mapPicker:AddChoice(map)
		end
		mapPicker:SetValue("Pick a map")
	end

	local function rebuildMapFilter()
		local maps, counts = knownMaps()
		mapFilter:Clear()
		mapFilter:AddChoice(("All maps (%d)"):format(#Admin.races), "")
		for _, map in ipairs(maps) do
			mapFilter:AddChoice(("%s (%d)"):format(map, counts[map]), map)
		end
		mapFilter:SetValue(Admin.filter == "" and ("All maps (%d)"):format(#Admin.races) or ("%s (%d)"):format(Admin.filter, counts[Admin.filter] or 0))
	end

	local function rebuildList()
		local canvas = raceList:GetCanvas()
		for _, child in ipairs(canvas:GetChildren() or {}) do
			child:Remove()
		end

		local searchTerm = string.Trim(Admin.search):lower()
		local races = {}
		for _, race in ipairs(racesOnMap(Admin.filter)) do
			if searchTerm == "" or race.map:lower():find(searchTerm, 1, true) or race.name:lower():find(searchTerm, 1, true) then
				races[#races + 1] = race
			end
		end

		if #races == 0 then
			local emptyRow = vgui.Create("DPanel")
			emptyRow:SetTall(32)
			emptyRow.Paint = function(_, w, h)
				draw.RoundedBox(0, 0, 0, w, h, DankUI.Panel)
				surface.SetDrawColor(DankUI.Outline)
				surface.DrawOutlinedRect(0, 0, w, h)
			end
			local emptyLabel = DankUI.CreateLabel(emptyRow, searchTerm ~= "" and "No races match your search." or "No races saved on this map.", "dank_ui.small")
			emptyLabel:SetPos(8, 8)
			raceList:AddItem(emptyRow)
			return
		end

		for _, race in ipairs(races) do
			local row = vgui.Create("DButton")
			row:SetText("")
			row.Paint = function(_, w, h)
				draw.RoundedBox(0, 0, 0, w, h, DankUI.Panel)
				if Admin.selectedId == race.id then
					draw.RoundedBox(0, 0, 0, w, h, selectedRowTint)
				end
				surface.SetDrawColor(DankUI.Outline)
				surface.DrawOutlinedRect(0, 0, w, h)
			end

			local nameLine = DankUI.CreateLabel(row, ("%s  (%d)"):format(race.name, race.checkpoints), "dank_ui.small")
			nameLine:SetPos(8, 8)
			local rowHeight = nameLine:GetTall() + 16
			if Admin.filter == "" then
				local mapLine = DankUI.CreateLabel(row, race.map, "dank_ui.small")
				mapLine:SetPos(8, 8 + nameLine:GetTall())
				mapLine:SetTextColor(mapLineText)
				rowHeight = rowHeight + mapLine:GetTall()
			end
			row:SetTall(rowHeight)

			row.DoClick = function()
				Admin.selectedId = race.id
				refreshDetails()
			end
			raceList:AddItem(row)
		end
	end

	Admin.Refresh = function()
		local selected = findRace(Admin.selectedId)
		if not selected then
			Admin.selectedId = nil
		elseif Admin.filter ~= "" and selected.map ~= Admin.filter then
			Admin.filter = selected.map
		end

		local _, counts = knownMaps()
		if Admin.filter ~= "" and not counts[Admin.filter] then
			Admin.filter = ""
		end

		rebuildMapFilter()
		rebuildList()
		refreshButtons()
		refreshDetails()
	end

	searchEntry.OnChange = function(entry)
		Admin.search = entry:GetValue()
		rebuildList()
	end

	mapFilter.OnSelect = function(_, _, _, data)
		Admin.filter = data or ""
		Admin.selectedId = nil
		moveEntry:SetValue(Admin.filter ~= Admin.currentMap and Admin.currentMap or "")
		Admin.Refresh()
	end

	moveButton.DoClick = function()
		if Admin.changePending then return end

		local fromMap = Admin.filter
		local toMap = string.Trim(moveEntry:GetValue())
		local raceCount = #racesOnMap(fromMap)
		if fromMap == "" or raceCount == 0 then return end
		if toMap == "" or toMap == fromMap then
			Cloud.Message.Show(Cloud.BHopRace.MessageID, "Type the map to move these races to.")
			return
		end

		confirmThen(("Move all %d races on %s to %s? Their checkpoints and times move with them."):format(raceCount, fromMap, toMap), function()
			net.Start("BHopRace.Admin.MoveMap")
				net.WriteString(fromMap)
				net.WriteString(toMap)
			net.SendToServer()
			markChangeSent()
		end)
	end

	deleteMapButton.DoClick = function()
		if Admin.changePending then return end

		local map = Admin.filter
		local raceCount = #racesOnMap(map)
		if map == "" or raceCount == 0 then return end

		confirmThen(("Delete all %d races on %s? Their checkpoints and all their times are deleted too."):format(raceCount, map), function()
			net.Start("BHopRace.Admin.DeleteMap")
				net.WriteString(map)
			net.SendToServer()
			markChangeSent()
		end)
	end

	saveButton.DoClick = function()
		if Admin.changePending then return end

		local race = findRace(Admin.selectedId)
		if not race then return end

		local name = string.Trim(nameEntry:GetValue())
		local map = string.Trim(mapEntry:GetValue())
		if name == "" or map == "" then
			Cloud.Message.Show(Cloud.BHopRace.MessageID, "Name and map can't be empty.")
			return
		end

		local changes = {}
		if name ~= race.name then
			changes[#changes + 1] = ("rename it to '%s'"):format(name)
		end
		if map ~= race.map then
			changes[#changes + 1] = ("move it from %s to %s (its checkpoints and times move with it)"):format(race.map, map)
		end
		if #changes == 0 then
			Cloud.Message.Show(Cloud.BHopRace.MessageID, "Nothing changed.")
			return
		end

		confirmThen(("Save changes to '%s': %s?"):format(race.name, table.concat(changes, " and ")), function()
			net.Start("BHopRace.Admin.Edit")
				net.WriteUInt(race.id, 32)
				net.WriteString(name)
				net.WriteString(map)
			net.SendToServer()
			markChangeSent()
		end)
	end

	deleteButton.DoClick = function()
		if Admin.changePending then return end

		local race = findRace(Admin.selectedId)
		if not race then return end

		confirmThen(("Delete '%s' on %s? Its checkpoints and all its times are deleted too."):format(race.name, race.map), function()
			net.Start("BHopRace.Admin.Delete")
				net.WriteUInt(race.id, 32)
			net.SendToServer()
			markChangeSent()
		end)
	end

	moveEntry:SetValue(Admin.filter ~= Admin.currentMap and Admin.currentMap or "")
	Admin.Refresh()
end

net.Receive("BHopRace.Admin.Open", function()
	local shouldOpen = net.ReadBool()
	Admin.currentMap = net.ReadString()
	Admin.races = net.ReadTable() or {}
	Admin.changePending = false

	if IsValid(Admin.Frame) then
		Admin.Refresh()
	elseif shouldOpen then
		openAdminMenu()
	end
end)

