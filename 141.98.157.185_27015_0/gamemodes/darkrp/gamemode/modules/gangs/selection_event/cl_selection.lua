-- oink.industries
-- lua source: gamemodes/darkrp/gamemode/modules/gangs/selection_event/cl_selection.lua
local function Draw(members, num)
	local fr = vgui.Create("dank_ui.frame")
	fr:SetSize(400, 700)
	fr:SetTitle("Team Selection (0/" .. num .. ")")
	fr:Center()

	local selected = {}

	local scroll = vgui.Create("dank_ui.scroll", fr)
	scroll:SetPos(0, 30)
	scroll:SetSize(fr:GetWide(), fr:GetTall() - 60)
	scroll:SetPadding(-1)

	for k, v in pairs(members) do
		if not IsValid(k) or not k:IsPlayer() then continue end

		local btn = vgui.Create("DButton", scroll)
		btn:SetSize(scroll:GetWide(), 50)
		btn:SetText('')
		btn:SetFont("dank_ui.medium")
		btn.Paint = function(self, w, h)
			local col = self:IsHovered() and Color(50, 50, 50, 255) or Color(45, 45, 45, 255)
			surface.SetDrawColor(col)
			surface.DrawRect(0, 0, w, h)
			surface.SetDrawColor(30, 30, 30, 255)
			surface.DrawOutlinedRect(0, 0, w, h)

			if self.MemberSelected then
				surface.SetDrawColor(0, 255, 0, 10)
				surface.DrawRect(0, 0, w, h)
			end

			draw.SimpleText(k:Nick(), "dank_ui.20", btn:GetWide() / 2, btn:GetTall() / 2, color_white, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
		end
		scroll:AddItem(btn)

		btn.DoClick = function()
			if btn.MemberSelected then
				btn.MemberSelected = false
				selected[k] = nil
			else
				if table.Count(selected) >= num then
					return
				end

				selected[k] = true
				btn.MemberSelected = true
			end
			fr:SetTitle("Team Selection (" .. table.Count(selected) .. "/" .. num .. ")")
		end
	end

	local start_time = CurTime()

	local submit = vgui.Create("DButton", fr)
	submit:SetSize(fr:GetWide(), 50)
	submit:SetPos(0, fr:GetTall() - 50)
	submit:SetText("")
	submit.Paint = function(s)
		local col = s:IsHovered() and Color(50, 50, 50, 255) or Color(45, 45, 45, 255)
		surface.SetDrawColor(col)
		surface.DrawRect(0, 0, submit:GetWide(), submit:GetTall())
		surface.SetDrawColor(30, 30, 30, 255)
		surface.DrawOutlinedRect(0, 0, submit:GetWide(), submit:GetTall())
		local time_left = math.max(0, Gangs.TeamSelectionTime - (CurTime() - start_time))
		if time_left <= 0 then
			fr:Close()
		end
		local txt = 'Submit (' .. math.Round(time_left) .. ')'
		draw.SimpleText(txt, "dank_ui.20", submit:GetWide() / 2, submit:GetTall() / 2, color_white, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
	end
	submit.DoClick = function()
		if table.Count(selected) != num then
			LocalPlayer():ChatPrint("Not enough members selected. You need " .. num .. " members.")
			return
		end

		net.Start("Turf.Event.Selection")
			for k, v in pairs(selected) do
				net.WritePlayer(k)
			end
		net.SendToServer()

		fr:Close()
	end
end

Dev.Command("selection_ui", function()
	local plys = {}
	for k, v in pairs(player.GetAll()) do
		plys[v] = true
	end
	Draw(plys, 3)
end)

net.Receive("Turf.Event.Selection", function(len, ply)
	local members = net.ReadTable()
	local num = net.ReadUInt(4)

	Draw(members, num)
end)

if Cloud.TestMode then
	local MAP_STREAM_ACTION = 3
	local STREAM_CHUNK_DELAY = 0.15

	local function NormalizeMapFileName(name)
		if not name or name == "" then return nil end
		if not string.EndsWith(string.lower(name), ".dat") then
			name = name .. ".dat"
		end
		return name
	end

	local function ReadLocalMapFile(fileName)
		local path = "cloud_events/maps/" .. fileName
		if not file.Exists(path, "DATA") then
			Cloud.Events.Notify("Map file not found: " .. fileName)
			return nil
		end
		local json = file.Read(path, "DATA")
		if not json or json == "" then
			Cloud.Events.Notify("Map file is empty: " .. fileName)
			return nil
		end
		return util.JSONToTable(json)
	end

	local function StreamLocalMap(mapData, onStreamed)
		local props = Event.Custom.PartitionData(mapData.props or {})
		local props_count = table.Count(props)
		Event.Custom.SendMap(mapData.entities or {}, props, props_count, MAP_STREAM_ACTION)
		local waitSeconds = math.max(0.2, props_count * STREAM_CHUNK_DELAY + 0.25)
		timer.Simple(waitSeconds, onStreamed)
	end

	local function SendTurfEventStart(fileName, width, height, eventReward, spawnOnly)
		net.Start("Gangs.QA.TurfEventStart")
			net.WriteString(fileName)
			net.WriteUInt(width, 4)
			net.WriteUInt(height, 4)
			net.WriteUInt(eventReward or 0, 8)
			net.WriteBool(spawnOnly)
		net.SendToServer()
	end

	local function DefaultSizeForMap(fileName)
		local width, height = Gangs.InferTurfMapSize(fileName)
		if width and height then
			return width .. "x" .. height, false
		end
		return "Custom", true
	end

	local function ParseSizeLabel(label, customText)
		if label == "Custom" then
			return Gangs.ParseTurfMapSizeInput(customText)
		end
		return Gangs.ParseTurfMapSizeInput(label)
	end

	function Gangs.OpenQATurfEventMapMenu()
		local files = file.Find("cloud_events/maps/*.dat", "DATA")
		if not files or #files == 0 then
			Cloud.Events.Notify("No .dat maps found in garrysmod/data/cloud_events/maps/")
			return
		end

		local fr = vgui.Create("dank_ui.frame")
		fr:SetSize(440, 220)
		fr:SetTitle("QA turf event - local map")
		fr:Center()

		local y = 35
		local pad = 10
		local rowH = 24
		local fullW = fr:GetWide() - pad * 2

		DankUI.CreateLabel(fr, "Map file", "dank_ui.small"):SetPos(pad, y)
		y = y + 18

		local mapCombo = vgui.Create("DComboBox", fr)
		mapCombo:SetPos(pad, y)
		mapCombo:SetSize(fullW, rowH)
		local mapFiles = {}
		for _, mapFile in SortedPairs(files) do
			table.insert(mapFiles, mapFile)
			mapCombo:AddChoice(mapFile)
		end
		local selectedMapFile = mapFiles[1]
		if mapCombo:GetOptionText(1) then
			mapCombo:ChooseOptionID(1)
		end
		y = y + rowH + 8

		local function GetSelectedMapFile()
			local value = mapCombo:GetSelected()
			if value and value != "" then return value end
			local id = mapCombo:GetSelectedID()
			if id and id > 0 then return mapCombo:GetOptionText(id) end
			return selectedMapFile
		end

		DankUI.CreateLabel(fr, "Arena size", "dank_ui.small"):SetPos(pad, y)
		y = y + 18

		local sizeCombo = vgui.Create("DComboBox", fr)
		sizeCombo:SetPos(pad, y)
		sizeCombo:SetSize(fullW, rowH)
		sizeCombo:AddChoice("1x1")
		sizeCombo:AddChoice("2x2")
		sizeCombo:AddChoice("Custom")
		y = y + rowH + 4

		local customSize = vgui.Create("DTextEntry", fr)
		customSize:SetPos(pad, y)
		customSize:SetSize(fullW, rowH)
		customSize:SetPlaceholderText("Custom size (e.g. 3x3)")
		customSize:SetVisible(false)
		y = y + rowH + 8

		local function RefreshSizeFromMap()
			local mapFile = GetSelectedMapFile()
			if not mapFile then return end
			local label, needsCustom = DefaultSizeForMap(mapFile)
			sizeCombo:SetValue(label)
			customSize:SetVisible(needsCustom)
		end

		mapCombo.OnSelect = function(_, _, value)
			selectedMapFile = value
			RefreshSizeFromMap()
		end

		sizeCombo.OnSelect = function(_, _, value)
			customSize:SetVisible(value == "Custom")
		end

		RefreshSizeFromMap()
		y = y + 4

		local rewardLabel = DankUI.CreateLabel(fr, "Gang credit reward (optional)", "dank_ui.small")
		rewardLabel:SetPos(pad, y)
		y = y + 18

		local rewardEntry = vgui.Create("DTextEntry", fr)
		rewardEntry:SetPos(pad, y)
		rewardEntry:SetSize(fullW, rowH)
		rewardEntry:SetPlaceholderText("Default 2")
		rewardEntry:SetNumeric(true)
		y = y + rowH + 8

		local startBtn

		local spawnOnlyCheck = vgui.Create("DCheckBoxLabel", fr)
		spawnOnlyCheck:SetPos(pad, y)
		spawnOnlyCheck:SetSize(fullW, rowH)
		spawnOnlyCheck:SetText("No event, just spawn map")
		spawnOnlyCheck:SetFont("dank_ui.small")
		spawnOnlyCheck:SetTextColor(DankUI.TextColor)
		y = y + rowH + 10

		local function RefreshSpawnOnlyUI()
			local spawnOnly = spawnOnlyCheck:GetChecked()
			rewardLabel:SetVisible(not spawnOnly)
			rewardEntry:SetVisible(not spawnOnly)
			startBtn:SetText(spawnOnly and "Spawn map" or "Start turf event")
		end

		spawnOnlyCheck.OnChange = function()
			RefreshSpawnOnlyUI()
		end

		startBtn = vgui.Create("DButton", fr)
		startBtn:SetPos(pad, y)
		startBtn:SetSize(fullW, 32)
		startBtn:SetText("Start turf event")
		startBtn:SetFont("dank_ui.small")
		RefreshSpawnOnlyUI()
		startBtn.DoClick = function()
			local mapFile = GetSelectedMapFile()
			if not mapFile or mapFile == "" then
				Cloud.Events.Notify("Select a map file.")
				return
			end

			mapFile = NormalizeMapFileName(mapFile)
			local mapData = ReadLocalMapFile(mapFile)
			if not mapData then return end

			local sizeLabel = sizeCombo:GetValue()
			local width, height = ParseSizeLabel(sizeLabel, customSize:GetValue())
			if not width or not height then
				Cloud.Events.Notify("Invalid arena size. Use 1x1, 2x2, or a custom WxH value.")
				return
			end

			local spawnOnly = spawnOnlyCheck:GetChecked()
			local reward = spawnOnly and 0 or (tonumber(rewardEntry:GetValue()) or 0)
			startBtn:SetEnabled(false)
			Cloud.Events.Notify("Streaming map to server...")

			StreamLocalMap(mapData, function()
				SendTurfEventStart(mapFile, width, height, reward, spawnOnly)
				if IsValid(fr) then
					fr:Close()
				end
			end)
		end

		fr:SetTall(y + 42)
	end

	net.Receive("Gangs.QA.StartTurfEventMap", function()
		Gangs.OpenQATurfEventMapMenu()
	end)
end

