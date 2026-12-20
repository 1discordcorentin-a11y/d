-- oink.industries
-- lua source: addons/cga/lua/d3a/plugins/reports/cl_report.lua
local suggestions

local function ReadReport()
	local report = {}
	if net.ReadBit() == 1 then //has who
		if net.ReadBit() == 1 then // has player
			report.who = net.ReadPlayer()
			if IsValid(report.who) then
				report.whoNick = report.who:Nick()
				report.whoSteamID = report.who:SteamID()
			else
				LocalPlayer():ChatPrint("Tried to read an invalid player please. Let wilton know. Check console and send it to him.")
				PrintTable(report)
			end
		else
			report.whoNick = net.ReadString()
			report.whoSteamID = net.ReadString()
		end
	end
	report.reporter = net.ReadPlayer()
	report.what = net.ReadUInt(5)
	report.time = net.ReadUInt(17)
	if net.ReadBit() == 1 then
		report.admin = net.ReadPlayer()
	end
	report.hasLogData = net.ReadBool()
	return report
end

local function MinutesAgo(seconds)
	local since = CurTime() - seconds
	if since < 60 then
		return math.Round(since) .. " sec"
	end
	return math.Round(since / 60) .. " min"
end

local function ReadReports()
	local count = net.ReadUInt(8)
	local reports = {}
	if count > 0 then
		for i=1, count do
			local id = net.ReadUInt(16)
			reports[id] = ReadReport()
		end
	end
	return reports
end

local NextCommand = 0

local function DrawMenu()
	local fr = vgui.Create("dank_ui.frame")
	fr:SetSize(500, 500)
	fr:Center()
	fr:SetTitle("Report")
	fr.OnClose = function() 
		if IsValid(suggestions) then
			suggestions:Remove()
			suggestions = nil
		end
	end

	local reports = ReadReports()

	local report = vgui.Create("DPanel", fr)
	report:SetSize(fr:GetWide() - 20, fr:GetTall() * 0.5)
	report:SetPos(10, 40)

	local scroll = vgui.Create("dank_ui.scroll", report)
	scroll:SetSize(report:GetSize())

	local x = {}
	for typ, res in pairs(CGA.Incidents) do
		for _, v in SortedPairsByMemberValue(res, "time", true) do
			v.typ = typ
			table.insert(x, v)
		end
	end

	local who = DankUI.CreateLabel(report, "Who (if present)", "dank_ui.20")
	who:SetPos(report:GetWide() / 2 - who:GetWide() / 2, 50)
	who:SetVisible(false)

	local entry = vgui.Create("DTextEntry", report)
	entry:SetSize(250, 20)
	entry:SetPos(report:GetWide() / 2 - entry:GetWide() / 2, who.y + who:GetTall() + 5)
	entry:SetUpdateOnType(true)
	entry.OnValueChange = function(self)
		local text = self:GetText()
		if string.len(text) > 45 then return end
		local plys = Cloud.FindPlayers(text, nil, player.GetAll()) or {}
		self:RequestFocus()
		if #plys == 0 then return end
		if IsValid(suggestions) then
			suggestions:Remove()
		end
		suggestions = vgui.Create("dank_ui.scroll")
		suggestions:SetSize(self:GetWide(), 200)
		suggestions:SetPos(fr:GetWide() + fr.x, fr.y)
		for k, v in pairs(plys) do
			if v == LocalPlayer() then return end
			local btn = vgui.Create("DButton", suggestions)
			btn:SetSkin("material_dark")
			btn:SetText(v:Nick())
			btn.DoClick = function()
				suggestions:Remove()
				entry.InputValue = v
				entry:SetText(v:Nick())
				entry:SetCaretPos(v:Nick():len())
				entry:RequestFocus()
			end
			suggestions:AddItem(btn)
		end
	end
	entry:SetVisible(false)

	local whatLbl = DankUI.CreateLabel(report, "What", "dank_ui.20")
	whatLbl:SetPos(report:GetWide() / 2 - whatLbl:GetWide() / 2, entry.y + entry:GetTall() + 10)
	whatLbl:SetVisible(false)

	local what = vgui.Create("DComboBox", report)
	what:SetSize(250, 20)
	what:SetPos(report:GetWide() / 2 - what:GetWide() / 2, whatLbl.y + whatLbl:GetTall() + 5)
	for k, v in ipairs(CGA.ReportOptions) do
		what:AddChoice(v)
	end
	what:SetVisible(false)

	local last_y = 0
	for k, v in SortedPairsByMemberValue(x, "time", true) do
		local seconds_since = math.Round(CurTime() - v.time)
		local how_long_ago = seconds_since < 60 && (seconds_since .. " seconds ago") || (math.Round(seconds_since / 60) .. " minutes ago")
		local btn = vgui.Create("DButton", scroll)
		btn:SetSize(scroll:GetWide(), 40)
		btn:SetText(Incidents.Types[v.typ].name .. " | " .. v.name .. " " .. how_long_ago)
		btn.DoClick = function()
			entry.InputValue = IsValid(v.ply) && v.ply || v.steamid
			entry:SetText(v.name)
			entry:SetCaretPos(v.name:len())
			entry:RequestFocus()
			what:ChooseOptionID(Incidents.Types[v.typ].report_option)
			scroll:SetVisible(false)
			what:SetVisible(true)
			whatLbl:SetVisible(true)
			entry:SetVisible(true)
			who:SetVisible(true)
		end
		scroll:AddItem(btn)
	end

	local other = vgui.Create("DButton", fr)
	other:SetSize(fr:GetWide() / 2 - 15, 50)
	other:SetPos(10, report:GetTall() + report.y + 10)
	other:SetText("Other")
	other.DoClick = function()
		if scroll:IsVisible() then
			scroll:SetVisible(false)
			what:SetVisible(true)
			whatLbl:SetVisible(true)
			entry:SetVisible(true)
			who:SetVisible(true)
			other:SetText("Incidents")
		else
			scroll:SetVisible(true)
			
			what:SetVisible(false)
			whatLbl:SetVisible(false)
			entry:SetVisible(false)
			who:SetVisible(false)
			other:SetText("Other")
		end
	end

	local submit = vgui.Create("DButton", fr)
	submit:SetSize(other:GetSize())
	submit:SetPos(other.x + other:GetWide() + 10, report:GetTall() + report.y + 10)
	submit:SetText("Submit")
	submit.DoClick = function()
		if (NextCommand > CurTime()) then
			chat.AddText(Color(30, 30, 30), "CG | ", Color(255, 100, 100), "Slow down!")
			return
		end
		if table.Count(reports) > 2 then
			chat.AddText(Color(255, 100, 100), "CG | ", Color(250, 250, 250), "You've hit your report limit (3)!")
			return
		end
		if what:GetSelected() then
			local whoPly = entry.InputValue && entry.InputValue || (entry:GetValue() != "" && entry:GetValue())
			if isstring(whoPly) && string.len(whoPly) > 45 then return end
			local whatTxt = what:GetSelected()
			net.Start("Report")
				if whoPly then
					net.WriteBit(1)
					if whoPly && isentity(whoPly) then
						net.WriteBit(1)
						net.WritePlayer(whoPly)
					else
						net.WriteBit(0)
						net.WriteString(whoPly)
					end
				else
					net.WriteBit(0)
				end
				net.WriteUInt(what:GetSelectedID(), 5)
			net.SendToServer()
			NextCommand = CurTime() + 2
			fr:Close()
		end
	end

	local open = vgui.Create("DPanel", fr)
	open:SetPos(10, submit.y + submit:GetTall() + 10)
	open:SetSize(fr:GetWide() - 20, fr:GetTall() - (submit.y + submit:GetTall() + 20))

	local openLbl = DankUI.CreateLabel(open, "Your Reports", "dank_ui.small")
	openLbl:SetPos(open:GetWide() / 2 - openLbl:GetWide() / 2, 5)

	local scrollY = openLbl:GetTall() + openLbl.y + 5

	local report_scroll = vgui.Create("dank_ui.scroll", open)
	report_scroll:SetPos(0, scrollY)
	report_scroll:SetSize(open:GetWide(), open:GetTall() - scrollY * 2)
	report_scroll:SetSpacing(-1)
	for k, v in ipairs(reports) do 
		local rep = vgui.Create("DPanel", report_scroll)
		rep:SetTall(30)

		local time = DankUI.CreateLabel(rep, MinutesAgo(v.time) .. " |", "dank_ui.small")
		time:SetPos(5, rep:GetTall() / 2 - time:GetTall() / 2)

		local txt 
		if (v.whoNick) then
			txt = DankUI.CreateLabel(rep, "Report on " .. v.whoNick .. " for " .. CGA.ReportOptions[v.what], "dank_ui.small")
		else
			txt = DankUI.CreateLabel(rep, "Report with reason " .. CGA.ReportOptions[v.what], "dank_ui.small")
		end
		txt:SetPos(time.x + time:GetWide() + 5, rep:GetTall() / 2 - txt:GetTall() / 2)

		local status = vgui.Create("DButton", rep)
		status:SetSize(60, 20)
		status:SetText("Close")
		status:SetPos(report_scroll:GetWide() - status:GetWide() - 5, rep:GetTall() / 2 - status:GetTall() / 2)
		status.DoClick = function()
			if (NextCommand > CurTime()) then
				chat.AddText(Color(30, 30, 30), "CG | ", Color(255, 100, 100), "Slow down!")
				return
			end
			RunConsoleCommand("_close_report", k)
			reports[k] = nil
			NextCommand = CurTime() + 2
			rep:Remove()
		end

		report_scroll:AddItem(rep)
	end
end
net.Receive("Report", DrawMenu)

local function SortLogData(data)
	local categorised = {}
	for k, v in pairs(data) do
		if !categorised[v.event] then
			categorised[v.event] = {}
		end
		table.insert(categorised[v.event], v)
	end
	return categorised
end

local fr
local function OpenReport(k, v, pnl)
	if IsValid(fr) then fr:Remove() end
	fr = vgui.Create("dank_ui.frame")
	fr:SetSize(700, 400)
	fr:Center()
	fr:SetTitle("Report View")
	fr.NoPopUp = true
	gui.EnableScreenClicker(true)
	fr.OnClose = function()
		gui.EnableScreenClicker(false)
	end
	
	local show_more = vgui.Create("DButton", fr)
	show_more:SetSize(100, 30)
	show_more:SetPos(fr.btnClose.x - show_more:GetWide())
	show_more:SetText("Show Less")

	local reporter = vgui.Create("DButton", fr)
	reporter:SetText(IsValid(v.reporter) and v.reporter:Nick() or "(disconnected)")
	reporter:SetEnabled(IsValid(v.reporter))
	reporter:SetSize(120, 50)
	reporter:SetPos(5, 35)
	reporter.DoClick = function()
		if not IsValid(v.reporter) then return end
		local rc = DermaMenu()
		local sid = v.reporter:SteamID()
		rc:AddOption("Goto",function() RunConsoleCommand("cga","goto", sid) end):SetIcon("icon16/wand.png")
		rc:AddOption("Bring",function() RunConsoleCommand("cga","bring", sid) end):SetIcon("icon16/wand.png")
		rc:AddOption("Bring Request",function() LocalPlayer():ConCommand("say !bringr " .. sid) end):SetIcon("icon16/wand.png")
		rc:AddOption("Return",function() RunConsoleCommand("cga","return", sid) end):SetIcon("icon16/wand.png")
		rc:AddOption("Copy SteamID",function() SetClipboardText(sid) end):SetIcon("icon16/wand.png")
		rc:Open()
	end
	
	local txt = DankUI.CreateLabel(fr, CGA.ReportOptions[v.what], "dank_ui.medium")
	txt:SetPos(fr:GetWide() / 2 - txt:GetWide() / 2, reporter.y + reporter:GetTall() / 2 - txt:GetTall() / 2)
	
	local target = vgui.Create("DButton", fr)
	target:SetText(v.whoNick && v.whoNick or "N/A")
	target:SetSize(120, 50)
	target:SetPos(fr:GetWide() - target:GetWide() - 5, 35)
	if (!v.who || v.who == "") then
		target:SetEnabled(false)
	end
	target.DoClick = function()
		if v.whoSteamID then
			local rc = DermaMenu()
			rc:AddOption("Goto",function() RunConsoleCommand("cga","goto", v.whoSteamID) end):SetIcon("icon16/wand.png")
			rc:AddOption("Bring",function() RunConsoleCommand("cga","bring", v.whoSteamID) end):SetIcon("icon16/wand.png")
			rc:AddOption("Bring Request",function() LocalPlayer():ConCommand("say !bringr " .. v.whoSteamID) end):SetIcon("icon16/wand.png")
			rc:AddOption("Return",function() RunConsoleCommand("cga","return", v.whoSteamID) end):SetIcon("icon16/wand.png")
			rc:AddOption("Copy SteamID",function() SetClipboardText(v.whoSteamID) end):SetIcon("icon16/wand.png")
			rc:Open()
		end
	end

	local log = vgui.Create("dank_ui.scroll", fr)
	log:SetSize(fr:GetWide() - 20, 200)
	log:SetPos(10, target.y + target:GetTall() + 50)

	if v.logData && table.Count(v.logData) > 0 then
		local drop_down = vgui.Create("DComboBox", fr)
		drop_down:SetValue("Log Options")
		drop_down:SetSize(fr:GetWide() - 10, 35)
		drop_down:SetPos(5, target.y + target:GetTall() + 10)
		for k, key in pairs(table.GetKeys(v.logData)) do
			drop_down:AddChoice(key)
		end
		drop_down.OnSelect = function(s, index, value)
			log:Reset()
			for k, v in SortedPairsByMemberValue(v.logData[value], "date", true) do
				local info = Logs.Types[v.event] || Logs.FindParentLogType(v.event)
				if v.command && Logs.SAOnlyCommands[v.command] && !LocalPlayer():IsSeniorAdmin() then continue end
				local pnl = Logs.CreateRow(k, v, info, log)
				log:AddItem(pnl)
			end
		end
	end

	/*
		log:SetValue(table.concat(v.logData, "\n"))
	else
		log:SetValue("No log data found.")
	end
*/

	local close = vgui.Create("DButton", fr)
	close:SetSize(fr:GetWide() / 3 - 12.5, 50)
	close:SetText("Close Report")
	close:SetPos(10, log.y + log:GetTall() + 10)
	close.DoClick = function()
		RunConsoleCommand("_delete_report", k)
		fr:Close()
		pnl:Remove()
	end

	local dock = vgui.Create("DButton", fr)
	dock:SetText("Dock")
	dock:SetSize(close:GetSize())
	dock:SetPos(close.x + close:GetWide() + 10, close.y)
	dock.DoClick = function()
		fr:SetPos(0, 0)
		gui.EnableScreenClicker(false)
		-- show_more:ToggleView()
	end

	local unclaim = vgui.Create("DButton", fr)
	unclaim:SetText("Unclaim")
	unclaim:SetSize(dock:GetSize())
	unclaim:SetPos(dock.x + close:GetWide() + 10, close.y)
	unclaim.DoClick = function()
		if IsValid(v.admin) and v.admin != LocalPlayer() and LocalPlayer():IsAdminPlus() then
			RunConsoleCommand("_claim_report", k, "force")
			fr:Close()
			return
		end
		RunConsoleCommand("_claim_report", k)
		fr:Close()
	end
	if IsValid(v.admin) and v.admin != LocalPlayer() and LocalPlayer():IsAdminPlus() then
		unclaim:SetText("Force unclaim")
	end

	fr:SetTall(close.y + close:GetTall() + 10)
	fr:Center()

	show_more.ToggleView = function(self)
		if self.More then
			self:SetText("Show Less")
			fr:SetTall(close.y + close:GetTall() + 10)
			self.More = false 
		else
			self:SetText("Show More")
			fr:SetHeight(target.y + target:GetTall() + 5)
			self.More = true
		end
	end
	show_more.DoClick = show_more.ToggleView
end

local tip
local cache = {}
concommand.Add("_reports_clear_cache", function()
	cache = {}
end)
local function DrawAdminMenu()
	local all_reports = ReadReports()
	if !IsValid(tip) then
		tip = vgui.Create("DTextEntry")
		tip:SetSize(150, 75)
		tip:SetMultiline(true)
		tip:SetSkin("material_dark")
		tip:SetVisible(false)
		tip:SetDrawOnTop(true)
	end

	local fr = vgui.Create("dank_ui.frame")
	fr:SetSize(850, 500)
	fr:Center()
	fr:SetTitle("Report Admin")
	fr.OnClose = function()
		if IsValid(tip) then
			tip:Remove()
			tip = nil
		end
	end

	if LocalPlayer():IsAdminPlus() and #all_reports > 0 then
		local clear_all = vgui.Create("DButton", fr)
		clear_all:SetSize(150, 30)
		clear_all:SetPos(fr:GetWide() - clear_all:GetWide() - 30, 0)
		clear_all:SetText("Clear All Reports")
		clear_all.DoClick = function()
			local confirm = vgui.Create("dank_ui.confirm")
			confirm:SetQuestion("Are you sure you want clear (delete) all reports?")
			confirm.OnYes = function()
				RunConsoleCommand("_clear_reports")
				if IsValid(confirm) then confirm:Remove() end
				if IsValid(fr) then fr:Remove() end
			end
		end
	end
	
	local scroll = vgui.Create("dank_ui.scroll", fr)
	scroll:SetPos(0, 31)
	scroll:SetSpacing(-1)
	scroll:SetSize(fr:GetWide(), fr:GetTall() - 60)

	for k, v in SortedPairsByMemberValue(all_reports, "time") do
		if !IsValid(v.reporter) then
			continue
		end
		local pnl = vgui.Create("DPanel", scroll)
		pnl:SetHeight(30)
		scroll:AddItem(pnl)
		local time = DankUI.CreateLabel(pnl, MinutesAgo(v.time), "dank_ui.small")
		time:SetPos(10, pnl:GetTall() / 2 - time:GetTall() / 2)
		local reporter = vgui.Create("DPanel", pnl)
		reporter:SetSize(160, 30)
		reporter:SetPos(60, 0)
		local reporterLbl = DankUI.CreateLabel(reporter, v.reporter:Nick(), "dank_ui.small")
		reporterLbl:Center()
		local txt
		if v.whoNick then
			txt = DankUI.CreateLabel(pnl, "Report on " .. v.whoNick .. " for " .. CGA.ReportOptions[v.what], "dank_ui.small")
		else
			txt = DankUI.CreateLabel(pnl, "Report with reason: " .. CGA.ReportOptions[v.what], "dank_ui.small")
		end
		txt:SetPos(reporter.x + reporter:GetWide() + 5, pnl:GetTall() / 2 - txt:GetTall() / 2)

		local claim = vgui.Create("DButton", pnl)
		claim:SetSize(150, pnl:GetTall())
		claim:SetPos(pnl:GetWide() - claim:GetWide(), 0)
		if v.admin == LocalPlayer() then
			claim:SetText("Open")
			claim.DoClick = function()
				if !v.hasLogData || (cache[k] && IsValid(cache[k].reporter)) then
					if cache[k] then
						v.logData = cache[k]
					end
					OpenReport(k, v, pnl, claim)
					fr:Close()
				else
					claim:SetText("Wait...")
					Logs.SetDataCallback(function(logData) 
						v.logData = SortLogData(logData)
						OpenReport(k, v, pnl, claim)
						fr:Close()
					end)
					net.Start("Report.LogData")
					net.WriteUInt(k, 16)
					net.SendToServer()
				end
			end
		elseif IsValid(v.admin) and v.admin != LocalPlayer() then
			claim:SetEnabled(false)
			claim:SetText(v.admin:Nick())
		elseif v.admin and not IsValid(v.admin) then
			claim:SetEnabled(false)
			claim:SetText("Staff (offline)")
		else
			claim:SetText("Claim")
			claim.DoClick = function() 
				RunConsoleCommand("_claim_report", k)
				if !v.hasLogData then
					OpenReport(k, v, pnl, claim)
					fr:Close()
				else
					claim:SetText("Wait...")
					Logs.SetDataCallback(function(logData) 
						v.logData = SortLogData(logData)
						cache[k] = v.logData
						OpenReport(k, v, pnl, claim)
						fr:Close()
					end)
				end
			end
		end
		local delete = vgui.Create("DButton", pnl)
		delete:SetSize(100, pnl:GetTall())
		delete:SetPos(claim.x - delete:GetWide(), 0)
		delete:SetText("Delete")
		if IsValid(v.admin) and LocalPlayer() != v.admin then
			delete:SetEnabled(false)
		end
		delete.DoClick = function()
			if IsValid(v.admin) and v.admin != LocalPlayer() then return end
			RunConsoleCommand("_delete_report", k)
			if cache[k] then
				cache[k] = nil
			end
			pnl:Remove()
		end
		if IsValid(v.admin) and v.admin != LocalPlayer() and LocalPlayer():IsAdminPlus() then
			local open = vgui.Create("DButton", pnl)
			open:SetSize(100, pnl:GetTall())
			open:SetPos(delete.x - open:GetWide(), 0)
			open:SetText("View")
			open.DoClick = function()
				if !v.hasLogData || (cache[k] && IsValid(cache[k].reporter)) then
					if cache[k] then
						v.logData = cache[k]
					end
					OpenReport(k, v, pnl, claim)
					fr:Close()
				else
					claim:SetText("Wait...")
					Logs.SetDataCallback(function(logData) 
						v.logData = SortLogData(logData)
						OpenReport(k, v, pnl, claim)
						fr:Close()
					end)
					net.Start("Report.LogData")
					net.WriteUInt(k, 16)
					net.SendToServer()
				end
			end
		end
	end
end
net.Receive("Report.Admin", DrawAdminMenu)

net.Receive("Report.Notify", function()
	local ply = net.ReadPlayer()
	local close = net.ReadBool()
	if close then
		D3A.Chat.Add("Report closed by " .. ply:NameID() .. ".")
	else
		D3A.Chat.Add("A new report has been submitted by " .. ply:NameID() .. ".")
	end
end)
