-- oink.industries
-- lua source: gamemodes/darkrp/gamemode/modules/arena/cl_arena.lua
local team_labels = {}
local team_scrolls = {}
local ready_button
local base_url = "https://cloud-gaming.co.uk/darkrp/arena_ranks/"

local function GetRank(team)
	if team == LocalPlayer() then
		return Arena.GetRank(LocalPlayer())
	elseif LocalPlayer():GetGang() && team == LocalPlayer():GetGang() then
		return Arena.GetGangRank(LocalPlayer():GetGang())
	end
end

local function Lobby()
	team_labels = {}
	team_scrolls = {}
	local fr = vgui.Create("dank_ui.frame")
	fr:SetSize(650, 600)
	fr:Center()
	fr:SetTitle("Arena")
	Arena.LobbyFrame = fr
	local teams = net.ReadTable()
	local settings_data = net.ReadTable()
	local rules = net.ReadTable()
	local ready_teams = net.ReadTable()
	local other_team_rank = net.ReadString()
	local inv = vgui.Create("DButton", fr)
	inv:SetSize(100, 30)
	inv:SetPos(fr.btnClose.x - inv:GetWide(), 0)
	inv:SetText("Invite")
	local is_captain = teams[LocalPlayer()] || (teams[LocalPlayer():GetGang()] && Gangs.Permissions.HasPermission("a"))
	inv:SetEnabled(is_captain)
	inv.DoClick = function()
		fr:SetVisible(false)
		local entry = vgui.Create("dank_ui.entry")
		entry:SetSize(200, 50)
		entry:Center()
		entry:SetQuestion("Enter a steamid/online player below to continue...")
		entry:PlayerAutoComplete(player.GetAll())
		entry:SetManageClose(true)
		entry.OnYes = function(s, v)
			net.Start("Arena.Invite")
				net.WritePlayer(v)
			net.SendToServer()
			fr:SetVisible(true)
			entry:Close()
		end
	end

	local settings = vgui.Create("dank_ui.item_table", fr)
	settings:SetSize(fr:GetWide() - 10, fr:GetTall() * 0.2)
	settings:SetPos(5, 35)
	settings:SetItemsPerRow(3)
	settings:SetRowHeight(40)

	local tbl = {}

	for k, v in pairs(settings_data) do
		local btn = vgui.Create("DButton", settings)
		btn:SetSize(settings:GetWide() / 3, 40)
		btn:SetText(k .. ": " .. v)
		table.insert(tbl, btn)
	end

	for k, v in pairs(rules) do
		local btn = vgui.Create("DButton", settings)
		btn:SetSize(settings:GetWide() / 3, 40)
		btn:SetText(k .. ": " .. tostring(v))
		table.insert(tbl, btn)
	end

	settings:AddItems(tbl)

	local local_team
	local width = fr:GetWide() / 2
	count = 0
	for i=0, 1 do
		local k = table.GetKeys(teams)[i + 1] || "Unknown"
		local players = teams[k] || {}
		local rank = vgui.Create("DPanel", fr)
		rank:SetSize(60, 60)
		rank:SetPos(width * count + 5, settings.y + settings:GetTall() + 5)
		local team_1 = DankUI.CreateLabel(fr, (isentity(k) && k:Nick() || k) .. (ready_teams[k] && " (Ready)" || ""), "dank_ui.medium")
		team_1.Rank = GetRank(k) || other_team_rank
		local rank_name = DankUI.CreateLabel(fr, team_1.Rank == "" && "Waiting.." || team_1.Rank, "dank_ui.20")
		team_1:SetPos(rank.x + rank:GetWide() + 7.5, rank.y + rank:GetTall() / 2 - team_1:GetTall() / 2 - rank_name:GetTall() / 2)
		rank_name:SetPos(team_1.x, team_1.y + team_1:GetTall())
		rank.Paint = function(s, w, h)
			if !team_1.Rank || team_1.Rank == "" then
				draw.RoundedBox(6, 0, 0, w, h, DankUI.Panel)
			else
				if rank_name:GetText() != team_1.Rank then
					rank_name:SetText(team_1.Rank)
					rank_name:SizeToContents()
				end
				draw.WebImage(base_url .. team_1.Rank .. ".png", 0, 0, w, h, color_white)
			end
		end
		team_labels[k] = team_1
		local scroll = vgui.Create("dank_ui.scroll", fr)
		scroll:SetSize(width, fr:GetTall() - (30 + rank:GetTall()))
		scroll:SetPos(width * count, rank.y + rank:GetTall() + 5)
		scroll.PlayerButtons = {}
		team_scrolls[k] = scroll
		scroll.AddPlayer = function(s, v)
			local btn = vgui.Create("DButton", scroll)
			btn:SetHeight(30)
			if !IsValid(v) then
				btn:SetText("Disconnected")
			else
				btn:SetText(v:Nick())
			end
			btn.ply = v
			btn.DoClick = function()
				local menu = DermaMenu()
				if v != LocalPlayer() && is_captain then
					menu:AddOption("Kick", function()
						net.Start("Arena.Kick")
						net.WritePlayer(v)
						net.SendToServer()
					end)
				end
				menu:Open()
			end
			table.insert(scroll.PlayerButtons, btn)
			scroll:AddItem(btn)
		end
		for _, v in pairs(players) do
			if v == LocalPlayer() then
				local_team = k
			end
			scroll:AddPlayer(v)
		end
		count = count + 1
	end

	local btn = vgui.Create("DButton", fr)
	btn:SetSize(fr:GetWide() * 0.5 - 7.5, 40)
	btn:SetPos(5, fr:GetTall() - btn:GetTall() - 5)
	btn:SetText("Cancel/Leave")
	btn.DoClick = function()
		RunConsoleCommand("_cancel_arena")
		fr:Close()
	end	
	local start = vgui.Create("DButton", fr)
	start:SetSize(btn:GetSize())
	start:SetPos(btn.x + btn:GetWide() + 5, btn.y)
	start:SetText(ready_teams[local_team] && "Un-ready" || "Ready")
	start.DoClick = function()
		RunConsoleCommand("_ready_arena")
	end	
	ready_button = start
end

net.Receive("Arena.UpdateUI", function()
	if net.ReadBit() == 0 then -- player
		local og_t, rank = Arena.ReadTeam()
		local t = og_t
		local ply = net.ReadPlayer()
		if team_scrolls["Unknown"] && !IsValid(team_scrolls[t]) then
			t = "Unknown"
		end
		if !IsValid(team_scrolls[t]) then return end
		if net.ReadBool() then
			team_scrolls[t]:AddPlayer(ply)
			team_labels[t]:SetText(t)
			team_labels[t]:SizeToContents()
			team_labels[t].Rank = rank
			team_labels[og_t] = team_labels[t]
			DarkRP.NotifyWithName(ply:Nick() .. " joined.", "Arena")
		else
			for k, v in pairs(team_scrolls[t].PlayerButtons) do
				if v.ply == ply then
					v:Remove()
				end
			end
		end
	else
		local t = Arena.ReadTeam()
		local is_ready = net.ReadBool()	
		DarkRP.NotifyWithName((isentity(t) && t:Nick() || t) .. " is now " .. (is_ready && "ready!" || "no longer ready."), "Arena")
		if IsValid(team_labels[t]) then
			team_labels[t]:SetText((isentity(t) && t:Nick() || t) .. (is_ready && " (Ready)" || ""))
			team_labels[t]:SizeToContents()
			if t == LocalPlayer() || t == LocalPlayer():GetGang() then
				ready_button:SetText(is_ready && "Un-ready" || "Ready")
			end
		end
	end
end)

local function NamePanel(pnl)
	local avatar = vgui.Create("AvatarImage", pnl)
	avatar:SetSize(64, 64)
	avatar:SetPos(5, 5)
	avatar:SetPlayer(LocalPlayer(), 64)
	local name = DankUI.CreateLabel(pnl, LocalPlayer():Nick(), "dank_ui.medium")
	name:SetPos(avatar.x + avatar:GetWide() + 5, avatar.y)
	local gang = DankUI.CreateLabel(pnl, LocalPlayer():GetGang() || "No Gang", "dank_ui.medium")
	gang:SetPos(name.x, name.y + name:GetTall())
	local divider = vgui.Create("dank_ui.divider", pnl)
	divider:SetPos(5, avatar.y + avatar:GetTall() + 5)
	local start_x = (pnl:GetWide() * 0.5) / 2 - 30
	local rank_str = Arena.GetRank(LocalPlayer())
	local rank_name = DankUI.CreateLabel(pnl, "Solo", "dank_ui.20")
	rank_name:SetPos(start_x + 60 - rank_name:GetWide() / 2, divider.y + divider:GetTall() + 5)
	local rank = vgui.Create("DPanel", pnl)
	rank:SetPos(start_x, rank_name.y + rank_name:GetTall() - 10)
	rank:SetSize(120, 120)
	rank.Paint = function(s, w, h)
		rank_str = Arena.GetRank(LocalPlayer())
		draw.WebImage(base_url .. rank_str .. ".png", 0, 0, w, h, color_white)
	end
	local elo_goal = Arena.GetNextRank(rank_str) || 1000
	local elo = DankUI.CreateLabel(pnl, (LocalPlayer():GetNetVar("elo") || 1000) .. "/" .. elo_goal, "dank_ui.small")
	elo:SetPos(start_x + 60 - elo:GetWide() / 2, rank.y + rank:GetTall() - 5)

	local gang_rank_str = "bronze" 
	local gang_elo = 1000
	local rank_name2 = DankUI.CreateLabel(pnl, "Gang", "dank_ui.20")
	if LocalPlayer():GetGang() then
		gang_rank_str = Arena.GetGangRank(LocalPlayer():GetGang())
		gang_elo = Gangs.Cache.GetElo(LocalPlayer():GetGang())
	end
	start_x = rank:GetWide() + rank.x +  pnl:GetWide() * 0.15
	start_x = (pnl:GetWide() * 0.5) + (pnl:GetWide() * 0.5) / 2 - 90
	rank_name2:SetPos(start_x + 60 - rank_name2:GetWide() / 2, rank_name.y)
	local rank2 = vgui.Create("DPanel", pnl)
	rank2:SetPos(start_x, rank.y)
	rank2:SetSize(120, 120)
	rank2.Paint = function(s, w, h)
		draw.WebImage(base_url .. gang_rank_str .. ".png", 0, 0, w, h, color_white)
	end
	local elo_goal2 = Arena.GetNextRank(gang_rank_str) || 1000
	local elo2 = DankUI.CreateLabel(pnl, gang_elo .. "/" .. elo_goal, "dank_ui.small")
	elo2:SetPos(start_x + 60 - elo2:GetWide() / 2, elo.y)
	return elo:GetTall() + elo.y
end

local function DrawMatches(scroll, invites, fr)
	for k, v in pairs(invites) do
		local ply = Cloud.FindPlayer(k)
		local btn = vgui.Create("DButton", scroll)
		btn:SetHeight(30)
		local start_str = (v.credit_wager && ("["..v.credit_wager .. "GC".."] ")) || (v.cash_wager && ("["..DarkRP.formatMoney(v.cash_wager).."] ")) || ""
		local elo_str = v.effects_elo == "yes" && "[Ranked] " || "[Casual] "
		btn:SetText(elo_str .. start_str .. ply:Nick() .. " | " .. v.map .. " | " .. v.gamemode)
		btn.DoClick = function()
			local menu = DermaMenu()
			menu:AddOption("Join", function()
				net.Start("Arena.Join")
					net.WritePlayer(ply)
				net.SendToServer()
				fr:Close()
			end)
			menu:Open()
		end
		scroll:AddItem(btn)
	end
end

local invites_scroll
local invites_btn
local invites_cache
local invites_active = true
local fr

local function InvitesPanel(invites_bg)
	invites_active = true
	local invites = net.ReadTable()
	invites_cache = invites
	local lbl = DankUI.CreateLabel(invites_bg, "Invites", "dank_ui.medium")
	lbl:SetPos(5, 0)
	local btn = vgui.Create("DButton", invites_bg)
	btn:SetSize(invites_bg:GetWide() - 10, 40)
	btn:SetPos(5, invites_bg:GetTall() - btn:GetTall() - 5)
	btn:SetText("Browse Matches")
	btn.DoClick = function()
		if invites_active then
			net.Start("Arena.Matches")
			net.SendToServer()
		else
			invites_scroll:Reset()
			invites_btn:SetText("Browse Matches")
			DrawMatches(invites_scroll, invites_cache, fr)
			invites_active = true
		end
	end
	invites_btn = btn
	local scroll = vgui.Create("dank_ui.scroll", invites_bg)
	scroll:SetSize(invites_bg:GetWide(), invites_bg:GetTall() - lbl:GetTall() - btn:GetTall())
	scroll:SetPos(0, lbl.y + lbl:GetTall())
	invites_scroll = scroll
	DrawMatches(scroll, invites, fr)
end

net.Receive("Arena.Matches", function()
	local tbl = net.ReadTable()
	if IsValid(invites_scroll) then
		invites_scroll:Reset()
		DrawMatches(invites_scroll, tbl, fr)
		invites_btn:SetText("Browse Invites")
		invites_active = false
	end
end)
local preset_dir = "cloud_gaming/arena_presets"

local function EnsurePresetDir()
	if !file.Exists("cloud_gaming", "DATA") then
		file.CreateDir("cloud_gaming")
	end
	if !file.Exists(preset_dir, "DATA") then
		file.CreateDir(preset_dir)
	end
end

local function SanitizePresetName(name)
	name = string.Trim(name || "")
	name = string.gsub(name, "[^%w_%-]", "_")
	if name == "" then name = "preset" end
	return string.sub(name, 1, 32)
end

local function ListPresets()
	EnsurePresetDir()
	local files = file.Find(preset_dir .. "/*.txt", "DATA") || {}
	local names = {}
	for _, fileName in ipairs(files) do
		table.insert(names, string.StripExtension(fileName))
	end
	table.sort(names)
	return names
end

local function SavePreset(name, settings)
	EnsurePresetDir()
	local safeName = SanitizePresetName(name)
	file.Write(preset_dir .. "/" .. safeName .. ".txt", util.TableToJSON(settings))
	return safeName
end

local function LoadPreset(name)
	local path = preset_dir .. "/" .. SanitizePresetName(name) .. ".txt"
	if !file.Exists(path, "DATA") then return end
	return util.JSONToTable(file.Read(path, "DATA") || "")
end

local function DeletePreset(name)
	file.Delete(preset_dir .. "/" .. SanitizePresetName(name) .. ".txt")
end

local next_notify = CurTime() + 1
local function MatchPanel(pnl, fr)
	local eventName
	local btn = vgui.Create("DButton", pnl)
	local lbl = DankUI.CreateLabel(pnl, "New Match", "dank_ui.medium")
	lbl:SetPos(5, 0)
	local scroll = vgui.Create("dank_ui.scroll", pnl)
	scroll:SetSize(pnl:GetWide(), pnl:GetTall() - lbl:GetTall() - 85)
	scroll:SetPos(0, lbl.y + lbl:GetTall())
	local settings = {}
	local blocking_settings = {}
	local controls = {}
	for k, v in pairs(Arena.Settings) do
		local bg = vgui.Create("DPanel", scroll)
		bg:SetWide(pnl:GetWide())
		local lbl = DankUI.CreateLabel(bg, k, "dank_ui.20")
		lbl:SetPos(5, 0)
		if !v.max then
			local select = vgui.Create("DComboBox", bg)
			select:SetPos(5, lbl.y + lbl:GetTall())
			select:SetSize(bg:GetWide() - 10, 30)
			for _, i in ipairs(v) do
				if string.StartWith(i, "turf") then
					continue
				end

				select:AddChoice(i)
			end
			select.OnSelect = function( panel, index, value )
				settings[k] = value
			end
			controls[k] = select
		else
			local entry = vgui.Create("DTextEntry", bg)
			entry:SetPos(5, lbl.y + lbl:GetTall())
			entry:SetSize(bg:GetWide() - 10, 30)
			entry:SetNumeric(true)
			entry:SetUpdateOnType(true)
			local text = v.format && (v.format(v.min) .. " - " .. v.format(v.max)) || (v.min .. " - " .. v.max)
			entry:SetPlaceholderText(text)
			entry.OnValueChange = function(s, value)
				local num = value && value != "" && tonumber(value)
				local format = v.format || function(x) return x end
				if num && (num < v.min || num > v.max) then
					if next_notify < CurTime() then
						DarkRP.NotifyWithName("Number must be between " .. format(v.min) .. " and " .. format(v.max) .. "!", "Arena")
						next_notify = CurTime() + 4
					end
					btn:SetEnabled(false)
					blocking_settings[k] = true
					return
				end
				if blocking_settings[k] then
					blocking_settings[k] = nil
					if table.Count(blocking_settings) <= 0 then
						btn:SetEnabled(true)
					end
				end
				if !num then
					settings[k] = nil
				else
					settings[k] = num
				end
			end
			controls[k] = entry
		end
		bg:SetHeight(lbl:GetTall() + 30 + 5)
		scroll:AddItem(bg)
	end

	local function ApplyPreset(preset)
		for k, v in pairs(preset) do
			local cfg = Arena.Settings[k]
			local control = controls[k]
			if !cfg || !IsValid(control) then continue end
			if cfg.max then
				local num = tonumber(v)
				if num && num >= cfg.min && num <= cfg.max then
					control:SetValue(tostring(num))
					settings[k] = num
				end
			elseif isstring(v) && table.HasValue(cfg, v) && !string.StartWith(v, "turf") then
				control:SetValue(v)
				settings[k] = v
			end
		end
	end

	local preset_y = pnl:GetTall() - 80
	local uw = pnl:GetWide() - 10
	local nameEntry = vgui.Create("DTextEntry", pnl)
	nameEntry:SetPos(5, preset_y)
	nameEntry:SetSize(uw * 0.28, 30)
	nameEntry:SetPlaceholderText("Preset name")
	local saveBtn = vgui.Create("DButton", pnl)
	saveBtn:SetPos(5 + uw * 0.28 + 4, preset_y)
	saveBtn:SetSize(uw * 0.14 - 4, 30)
	saveBtn:SetText("Save")
	local presetCombo = vgui.Create("DComboBox", pnl)
	presetCombo:SetPos(5 + uw * 0.42 + 4, preset_y)
	presetCombo:SetSize(uw * 0.30 - 4, 30)
	presetCombo:SetValue("Presets")
	local loadBtn = vgui.Create("DButton", pnl)
	loadBtn:SetPos(5 + uw * 0.72 + 4, preset_y)
	loadBtn:SetSize(uw * 0.14 - 4, 30)
	loadBtn:SetText("Load")
	local delBtn = vgui.Create("DButton", pnl)
	delBtn:SetPos(5 + uw * 0.86 + 4, preset_y)
	delBtn:SetSize(uw * 0.14 - 4, 30)
	delBtn:SetText("Delete")

	local function refreshPresetList(selectName)
		presetCombo:Clear()
		presetCombo:SetValue(selectName || "Presets")
		for _, presetName in ipairs(ListPresets()) do
			presetCombo:AddChoice(presetName)
		end
	end
	refreshPresetList()

	saveBtn.DoClick = function()
		if table.Count(settings) <= 0 then
			DarkRP.NotifyWithName("Pick some match settings before saving a preset.", "Arena")
			return
		end
		local savedName = SavePreset(nameEntry:GetValue(), settings)
		nameEntry:SetValue(savedName)
		refreshPresetList(savedName)
		DarkRP.NotifyWithName("Saved preset '" .. savedName .. "'.", "Arena")
	end

	loadBtn.DoClick = function()
		local selected = presetCombo:GetValue()
		if !selected || selected == "Presets" then
			DarkRP.NotifyWithName("Choose a preset to load.", "Arena")
			return
		end
		local preset = LoadPreset(selected)
		if !preset then
			DarkRP.NotifyWithName("Could not load preset.", "Arena")
			return
		end
		ApplyPreset(preset)
		DarkRP.NotifyWithName("Loaded preset '" .. selected .. "'.", "Arena")
	end

	delBtn.DoClick = function()
		local selected = presetCombo:GetValue()
		if !selected || selected == "Presets" then
			DarkRP.NotifyWithName("Choose a preset to delete.", "Arena")
			return
		end
		DeletePreset(selected)
		refreshPresetList()
		DarkRP.NotifyWithName("Deleted preset '" .. selected .. "'.", "Arena")
	end

	btn:SetSize(pnl:GetWide() - 10, 40)
	btn:SetPos(5, pnl:GetTall() - btn:GetTall() - 5)
	btn:SetText("Create Match")
	btn.DoClick = function()
		net.Start("Arena.Create")
		net.WriteTable(settings)
		net.SendToServer()
		fr:Close()
	end
end

local function GetRecent(cback, gang)
	local id 
	if gang then
		if !LocalPlayer():GetGang() then
			cback({})
			return
		end
		id = Gangs.Cache.GetID(LocalPlayer():GetGang())
	else
		id = LocalPlayer():SteamID64()
	end
	http.Fetch('https://cloud-gaming.co.uk/darkrp/arena_matches.php?search='..id, function(body)
		local tbl = body && util.JSONToTable(body)
		if !tbl then 
			cback({})
			return
		end
		cback(tbl)
	end)
end

local function AddMatches(scroll, gang)
	GetRecent(function(recents)
		for k, v in pairs(recents) do
			if !IsValid(scroll) then return end
			local ply
			local ply2
			if tonumber(v.gang_match) == 1 then
				ply = Gangs.Cache.GetName(tonumber(v.team_a))
				ply2 = Gangs.Cache.GetName(tonumber(v.team_b))
				if !ply then ply = "Unknown Gang" end
				if !ply2 then ply2 = "Unknown Gang" end
			else
				ply = Cloud.FindPlayer(v.team_a)
				ply2 = Cloud.FindPlayer(v.team_b)
				if IsValid(ply) then ply = ply:Nick() end
				if IsValid(ply2) then ply2 = ply2:Nick() end
			end
			local team_a, team_b = ply || v.team_a, ply2 || v.team_b
			local btn = vgui.Create("DButton", scroll)
			btn:SetHeight(30)
			btn:SetText(v.gamemode .. " | " .. team_a .. " (" .. (v.change_a || 0) .. ") | VS " .. team_b .. " (" .. (v.change_b || 0) .. ")")
			scroll:AddItem(btn)
		end
	end, gang)
end

local function RecentPanel(pnl)
	local lbl = DankUI.CreateLabel(pnl, "Recents", "dank_ui.medium")
	lbl:SetPos(5, 0)
	local switch = vgui.Create("DButton", pnl)
	switch:SetSize(100, 32)
	switch:SetPos(pnl:GetWide() - switch:GetWide(), 0)
	switch:SetText("Gang")
	local scroll = vgui.Create("dank_ui.scroll", pnl)
	scroll:SetSize(pnl:GetWide(), pnl:GetTall() - lbl:GetTall())
	scroll:SetPos(0, lbl.y + lbl:GetTall())
	switch.DoClick = function()
		scroll:Reset()
		if switch:GetText() == "Gang" then
			AddMatches(scroll, true)
			switch:SetText("Player")
		else
			AddMatches(scroll)
			switch:SetText("Gang")
		end
	end
	AddMatches(scroll)
end

local function Home()
	fr = vgui.Create("dank_ui.frame")
	fr:SetSize(math.Clamp(ScrW() * 0.6, 600, 1150), math.Clamp(ScrH() * 0.6, 600, 1000))
	fr:Center()
	fr:SetTitle("Arena")
	local name_bg = vgui.Create("DPanel", fr)
	name_bg:SetPos(0, 30)
	name_bg:SetSize(fr:GetWide() * 0.5, fr:GetTall() * 0.4)
	local y = NamePanel(name_bg)
	name_bg:SetTall(y + 10)
	local invites_bg = vgui.Create("DPanel", fr)
	invites_bg:SetPos(fr:GetWide() * 0.5, 30)
	invites_bg:SetSize(fr:GetWide() * 0.5, name_bg:GetTall())
	InvitesPanel(invites_bg, fr)
	local match_bg = vgui.Create("DPanel", fr)
	match_bg:SetSize(fr:GetWide() * 0.5, fr:GetTall() * 0.6 - 30)
	match_bg:SetPos(invites_bg.x, invites_bg.y + invites_bg:GetTall())
	MatchPanel(match_bg, fr)
	local recent_bg = vgui.Create("DPanel", fr)
	recent_bg:SetSize(match_bg:GetSize())
	recent_bg:SetPos(0, match_bg.y)
	RecentPanel(recent_bg)
	fr:SetTall(recent_bg.y + recent_bg:GetTall())
	fr:Center()
end

local function Menu()
	if LocalPlayer():GetNetVar("inArena") then
		Lobby()
	else
		Home()
	end
end
net.Receive("Arena.Create", Menu)
