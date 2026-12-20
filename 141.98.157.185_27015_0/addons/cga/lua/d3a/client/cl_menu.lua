-- oink.industries
-- lua source: addons/cga/lua/d3a/client/cl_menu.lua
local ranks
local commands
local cached = false

local selected_player
local selected_command
local selected

local last_x
local frame

local russian_roulette_block = nil
local recursion_errors = {
	"Uh oh, found a critical recursion error. did you mean to open the cga menu, from the cga menu? Shutting down...",
	"Recursion error detected. Closing menu to prevent infinite wisdom. Please don't do this again.",
	"Recursion detected. This incident will be reported to the developers. Closing menu...",
	"ERROR! CGA CGA CGA CGA CGA CGA CGA CGA CGA CGA CGA CGA",
	"Did you know? If you open the CGA menu from the CGA menu, it creates a recursion error which can cause crashes. Please don't do this.",
	"wilbot is mad that you opened the menu from the menu. YOu've been blocked from opening the menu for 60 seconds."
}

local function GetCommandsForFlag(flag)
	local cmds = {}
	for k, v in pairs(commands) do
		if flag == "" and v.f != "" then continue end
		if (flag == "am" and v.f == "a" or flag == "am+" and v.f == "+" or flag == "am+s" and v.f == "s") or string.match(v.f, flag) then
			cmds[k] = v
		end
	end
	return cmds
end

local function IsOnDuty(lowest_rankofd)
	if lowest_rankofd and LocalPlayer():HasAccess(lowest_rankofd) then
		return true
	end
    return LocalPlayer():Team() == TEAM_MOD || LocalPlayer():Team() == TEAM_ADMIN || LocalPlayer():IsSeniorAdmin()
end

local function DrawSelected()
	local args, name, desc, adminmode = selected_command.args, selected_command.name, selected_command.desc, selected_command.adminmode
	if selected then selected:Remove() end
	selected = vgui.Create("dank_ui.scroll", frame)
	selected:SetSize(frame:GetWide() / 3 + 1, frame:GetTall() - 29)
	selected:SetPos(last_x - 1, 29)
	local commandlbl = vgui.Create("DLabel", selected)
	commandlbl:SetText(name)
	commandlbl:SetTextColor(Color(162, 241, 255))
	commandlbl:SetFont("tokens_button3")
	commandlbl:SizeToContents()
	commandlbl:SetTall(commandlbl:GetTall() + 20)
	commandlbl:SetContentAlignment(5)
	selected:AddItem(commandlbl)
	
	if adminmode and !IsOnDuty(selected_command.lowestofd) then
	local ondutylbl = vgui.Create("DLabel", selected)
		ondutylbl:SetText("You need to be on duty in order\n      to execute this command")
		ondutylbl:SetColor(Color(150, 0, 0))
		ondutylbl:SetFont("tokens_button2")
		ondutylbl:SetSize(selected:GetWide() - 10, 30)
		ondutylbl:SetContentAlignment(8)
		ondutylbl:SetTall(ondutylbl:GetTall() + 20)
		selected:AddItem(ondutylbl)
	end

	local desclbl = vgui.Create("DLabel", selected)
	desclbl:SetText(desc)
	desclbl:SetFont("tokens_button2")
	desclbl:SetSize(selected:GetWide() - 10, 0)
	desclbl:SetWrap(true)
	desclbl:SetAutoStretchVertical(true)
	selected:AddItem(desclbl)

	local playerlbl = vgui.Create("DLabel", selected)
	local nick = IsValid(selected_player) and selected_player:Nick() or "N/A"
	playerlbl:SetText("Selected Player: " .. nick)
	playerlbl:SetTextColor(nick == "N/A" and Color(120, 120, 120) or Color(162, 241, 255))
	playerlbl:SetFont("tokens_button2")
	playerlbl:SizeToContents()
	playerlbl:SetTall(playerlbl:GetTall() + 20)
	playerlbl:SetContentAlignment(5)
	selected:AddItem(playerlbl)

	local y = playerlbl.y + playerlbl:GetTall() + 10
	local set_args = {[1] = name}
	for k, v in ipairs(args) do
		local name = vgui.Create("DLabel", selected)
		name:SetFont("tokens_button2")
		name:SetText(v[2] .. ":")
		name:SizeToContents()
		name:SetPos(selected:GetWide() / 2 - name:GetWide() / 2, y)
		selected:AddItem(name)

		local entry = vgui.Create("DTextEntry", selected)
		entry:SetSize(selected:GetWide() - 10, 25)
		if v[2] == "Name/SteamID" and IsValid(selected_player) then
			entry:SetValue(selected_player:SteamID())
			set_args[k + 1] = selected_player:SteamID()
		end
		entry.OnValueChange = function(self, value)
			set_args[k + 1] = value
		end
		entry:SetUpdateOnType(true)
		y = y + name:GetTall()
		entry:SetPos(5, y)
		y = y + entry:GetTall() + 5
		selected:AddItem(entry)
	end
	local submit = vgui.Create("DButton", selected)
	submit:SetSize(selected:GetWide() - 10, 30)
	submit:SetPos(5, y)
	submit:SetText("Submit")
	submit.DoClick = function()
		if selected_command.name == "cga" then
			local random_error = math.random(1, #recursion_errors)
			local chosen_error = recursion_errors[random_error]
			Cloud.Notify(chosen_error)
			if random_error == 6 then
				russian_roulette_block = CurTime() + (Cloud.TestMode and 5 or 60)
			end
			frame:Close()
			return
		end
		RunConsoleCommand("cga", unpack(set_args))
	end
	selected:AddItem(submit)
end

local function DrawRanks(frame)
	local cat_list = vgui.Create("dank_ui.categorylist", frame)
	cat_list:SetSize(frame:GetWide() / 3, frame:GetTall() - 30)
	cat_list:SetPos(0, 30)
	if !cached then
		ranks = net.ReadTable()
		commands = net.ReadTable()
		cached = true
	end
	local weight = LocalPlayer():GetGroupWeight()
	local commands_added = {}

	local commands_per_rank = {}
	-- Remove command duplication and sort commands by lowest rank weight
	for rank, data in SortedPairsByMemberValue(ranks, "w") do
		commands_per_rank[rank] = {}
		for name, command in pairs(GetCommandsForFlag(data.f)) do
			if commands_added[name] then continue end
			commands_per_rank[rank][name] = command
			commands_added[name] = true
		end
	end

	for rank, data in SortedPairsByMemberValue(ranks, "w", true) do
		if data.w > weight then continue end
		local category = cat_list:Add(rank)
		category:SetSize(frame:GetWide() / 3, 200)
		category:SetHeaderHeight(30)

		local commandsList = vgui.Create("DIconLayout", category)
		for name, command in SortedPairs(commands_per_rank[rank]) do
			local btn = vgui.Create("DButton")
			btn:SetSkin("tokens")
			btn:SetHeight(25)
			btn:SetWide(category:GetWide() / 2)
			btn:SetText(name)
			if command.o and !IsOnDuty(command.l) then
				btn.PaintOver = function(s, w, h)
					draw.RoundedBox(0, 0, 0, w, h, Color(120, 0, 0, 100))
				end
			end
			commandsList:Add(btn)
			btn.DoClick = function()
				selected_command = {name = name, args = command.a, desc = command.d, adminmode = command.o, lowestofd = command.l}
				DrawSelected()
			end
		end
		category:SetContents(commandsList)
	end
	return cat_list:GetWide() + cat_list.x
end

local function DrawPlayers(frame, x)
	local scroll = vgui.Create("dank_ui.scroll", frame)
	scroll:SetSize(frame:GetWide() / 3, frame:GetTall() - 30)
	scroll:SetPos(x, 30)
	scroll:SetPadding(-1)
	for k, v in pairs(player.GetAll()) do
		local panel = vgui.Create("DPanel", scroll)
		panel:SetSize(frame:GetWide(), 25)
		panel:SetCursor("hand")
		scroll:AddItem(panel)
		panel.Style = function(self, w, h, col)
			draw.RightGradient(self, scroll, w, h, Color(100, 50, 50, col.a))
		end
		panel.OnMousePressed = function()
			local menu = DermaMenu()
			menu:AddOption("View Data", function()
				net.Start("CGA.PlayerMenu")
					net.WritePlayer(v)
				net.SendToServer()
			end)
			menu:AddOption("Select", function()
				selected_player = v
				if selected_command then
					DrawSelected()
				end
			end)
			menu:Open()
		end

		local name = vgui.Create("DLabel", panel)
		name:SetFont("cg.font.20")
		name:SetText(v:Nick())
		name:SizeToContents()
		name:SetPos(scroll:GetWide() / 2 - name:GetWide() / 2, 1)
	end
	return scroll:GetWide() + scroll.x
end

local max_reward = 100
local rewards = {
	[15] = 15,
	[30] = 20,
	[45] = 25,
	[60] = 30
}
net.Receive("CGA.ODMenu", function()
	local time = net.ReadUInt(32)
	local lastReward = net.ReadUInt(4)
	local hours = math.Round(time / 60)
	local prog = max_reward / hours
	local frame2 = Cloud.CreateFrame(720, 125, "OD Times")
	local progress = vgui.Create("DPanel", frame2)
	progress:SetSize(frame2:GetWide() - 10, 40)
	progress:SetPos(5, 40)
	progress.Paint = function(s, w, h)
		draw.RoundedBox(6, 0, 0, w, h, Color(60, 60, 60))
		draw.RoundedBox(6, 0, 0, w / prog, h, Color(100, 100, 200))
		draw.SimpleText(hours .. "/" .. max_reward .. " hours", "DermaLarge", w/2, h/2, Color(255, 255, 255), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
	end
	local count = 0
	for k, v in SortedPairsByValue(rewards) do
		local btn = vgui.Create("DButton", frame2)
		local width = (progress:GetWide() - (2.5 * 3)) / 4
		btn:SetSize(width, 30)
		btn:SetPos(5 + count * (width + 2.5), progress.y + progress:GetTall() + 5)
		btn:SetText(k .. " hours (" .. v .. "TKN)")
		local rewardID = count + 1
		btn:SetEnabled(hours >= k and lastReward < rewardID)
		btn.DoClick = function()
			btn:SetEnabled(false)
			RunConsoleCommand("_cga_od_claim_reward", rewardID)
		end
		count = count + 1
	end
end)

local scroll
net.Receive("CGA.Players", function()
	if IsValid(scroll) then
		scroll:Reset()
		local plys = net.ReadTable()
		for k, v in pairs(plys) do
			local pnl = vgui.Create("DPanel", scroll)
			pnl:SetHeight(30)
			scroll:AddItem(pnl)
			local name = DankUI.CreateLabel(pnl, v.SteamName .. " (" .. v.SteamID .. ")", "dank_ui.small")
			name:SetPos(5, pnl:GetTall() / 2 - name:GetTall() / 2)
			local last_seen = tonumber(v.LastSeen)
			if last_seen and last_seen > 0 then
				local seen = DankUI.CreateLabel(pnl, " | Last seen: " .. os.date("%H:%M:%S - %d/%m/%Y", last_seen), "dank_ui.small")
				seen:SetPos(name.x + name:GetWide(), pnl:GetTall() / 2 - name:GetTall() / 2)
			end
			local copy_steamid = vgui.Create("DButton", pnl)
			copy_steamid:SetSize(pnl:GetWide() * 0.25, pnl:GetTall() - 10)
			copy_steamid:SetPos(pnl:GetWide() - copy_steamid:GetWide() - 5, 5)
			copy_steamid:SetText("Copy SteamID")
			copy_steamid.DoClick = function()
				SetClipboardText(v.SteamID)
			end
		end
	end
end)

local function ViewAllStaff()
	local fr = Cloud.CreateFrame(math.Clamp(ScrW() * 0.5, 720, 1920), 500, "Staff                          ")
	local last
	local w = fr:GetWide() / (table.Count(ranks) - 3)
	for k, v in SortedPairsByMemberValue(ranks, "w", true) do
		if k == "user" or k == "vip" or k == "ultimatevip" then continue end
		local rank = vgui.Create("DButton", fr)
		rank:SetSize(w, 30)
		rank:SetPos(last and last.x + w or 0, 30)
		rank:SetText(k)
		rank.DoClick = function()
			net.Start("CGA.Menu")
				net.WriteString(k)
			net.SendToServer()
			fr:SetTitle(k .. "'s")
		end
		last = rank
	end
	scroll = vgui.Create("dank_ui.scroll", fr)
	scroll:SetSize(fr:GetWide(), fr:GetTall() - 60)
	scroll:SetPos(0, 60)
end

local function OpenMenu()
	if russian_roulette_block and CurTime() < russian_roulette_block then
		Cloud.Notify("You are temporarily banned from opening the menu.")
		return
	end
	if frame and IsValid(frame) then
		frame:Close()
	end
	frame = Cloud.CreateFrame(math.Clamp(ScrW() * 0.5, 720, 1920), 500, "CGA")
	local od_times = vgui.Create("DButton", frame)
	od_times:SetSize(120, 30)
	od_times:SetPos(frame.btnClose.x - od_times:GetWide(), 0)
	od_times:SetText("OD Rewards")
	od_times.DoClick = function() RunConsoleCommand("_cga_od_menu") end
	local staff = vgui.Create("DButton", frame)
	staff:SetSize(120, 30)
	staff:SetPos(od_times.x - staff:GetWide(), 0)
	staff:SetText("View All Staff")
	staff.DoClick = function() frame:Close() ViewAllStaff() end
	local shop = vgui.Create("DButton", frame)
	shop:SetSize(120, 30)
	shop:SetPos(staff.x - staff:GetWide(), 0)
	shop:SetText("Shop")
	shop.DoClick = function()  
		frame:Close()
		net.Start("CGA.Shop")
		net.SendToServer()
	end
	local x = DrawRanks(frame)
	last_x = DrawPlayers(frame, x)
end
net.Receive("CGA.Menu", OpenMenu)
