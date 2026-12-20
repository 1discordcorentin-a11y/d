-- oink.industries
-- lua source: gamemodes/darkrp/gamemode/modules/party/cl_party.lua
Party.Members = Party.Members or {}
Party.DuoPartners = Party.DuoPartners or {}

local hudCvar = CreateClientConVar("cg_party_hud", "1", true, false)
local espCvar = CreateClientConVar("cg_party_esp", "1", true, false)
local trackerPositions = {}
local revengeTargets = {}
local TRACKER_STALE_SECONDS = 3
local MUTED = Color(200, 200, 200, 220)
local GOLD = Color(220, 220, 80, 230)
local GREEN = Color(120, 220, 120, 220)
local RED = Color(230, 80, 80, 230)
local BAR_BACK = Color(25, 25, 25, 200)
local selectedPartner
local lastPage = "Party"

local function DrawBox(text, x, y, color)
	surface.SetFont("dank_ui.small")
	local w, h = surface.GetTextSize(text)
	draw.RoundedBox(0, x, y, w + 16, h + 8, DankUI.Panel)
	surface.SetDrawColor(DankUI.Outline)
	surface.DrawOutlinedRect(x, y, w + 16, h + 8)
	draw.SimpleText(text, "dank_ui.small", x + 8, y + 4, color)
	return h + 8
end

local function RankName(data)
	return Party.GetRankInfo(data.rank).name
end

local function RosterText(member, data)
	local name = member:Nick() .. ", " .. RankName(data)
	if member:IsDormant() then return name .. "  away" end
	if !member:Alive() then return name .. "  dead" end
	local text = name .. "  " .. member:Health() .. " HP"
	if member:Armor() > 0 then
		text = text .. "  " .. member:Armor() .. " AP"
	end
	return text
end

local function DrawRoster()
	if !hudCvar:GetBool() then return end
	local y = ScrH() * 0.3
	for member, data in pairs(Party.Members) do
		if IsValid(member) then
			local color = member == Party.Leader && Party.COLOR || DankUI.TextColor
			y = y + DrawBox(RosterText(member, data), 10, y, color) + 4
		end
	end
end

local function ClientPerksBlocked()
	local ply = LocalPlayer()
	if ply:InEvent() || ply:GetNetVar("inFFA") || ply:IsCloaked() then return true end
	if ply.InGangEvent && ply:InGangEvent() then return true end
	if Turfs && Turfs.HasActive && Turfs.HasActive() then return true end
	return false
end

local function DrawTracker(member)
	local data = trackerPositions[member]
	if !data || data.time < CurTime() - TRACKER_STALE_SECONDS then return end
	local screen = data.pos:ToScreen()
	if !screen.visible then return end
	local dist = math.Round(LocalPlayer():GetPos():DistToSqr(data.pos) / 10000)
	draw.SimpleText(member:Nick(), "dank_ui.small", screen.x, screen.y - 20, Party.COLOR, TEXT_ALIGN_CENTER)
	draw.SimpleText(dist .. "m", "dank_ui.small", screen.x, screen.y, Party.COLOR, TEXT_ALIGN_CENTER)
end

local function CanDrawPerksFor(member, data)
	if !IsValid(member) || data.rivals || Party.PerksSuspended(LocalPlayer(), member) then return false end
	if member:Team() == TEAM_ADMIN || member:Team() == TEAM_MOD then return false end
	return !member:IsCloaked()
end

local function DrawRevenge()
	for killer, expires in pairs(revengeTargets) do
		if !IsValid(killer) || expires < CurTime() then
			revengeTargets[killer] = nil
		elseif killer:Alive() && !killer:IsDormant() then
			Cloud.DrawESP(killer, true, true, true, RED.r, RED.g, RED.b)
		end
	end
end

local function DrawPerks()
	if !espCvar:GetBool() || ClientPerksBlocked() then return end
	local color = Party.COLOR
	for member, data in pairs(Party.Members) do
		if CanDrawPerksFor(member, data) then
			if member:IsDormant() then
				DrawTracker(member)
			elseif member:Alive() && Party.RankHasPerk(data.rank, data.paused, "esp") then
				Cloud.DrawESP(member, true, true, true, color.r, color.g, color.b)
			end
		end
	end
	DrawRevenge()
end

local function UpdateHudHook()
	if Party.InParty then
		hook.Add("HUDPaint", "Party.HUD", function()
			DrawRoster()
			DrawPerks()
		end)
	else
		table.Empty(revengeTargets)
		hook.Remove("HUDPaint", "Party.HUD")
	end
end

net.Receive("Party.Sync", function()
	Party.Members = {}
	Party.Leader = nil
	Party.InParty = net.ReadBool()
	if Party.InParty then
		Party.Leader = net.ReadPlayer()
		for i = 1, net.ReadUInt(3) do
			local member = net.ReadPlayer()
			local data = net.ReadTable()
			data.blockedUntil = CurTime() + data.blocked
			if IsValid(member) then
				Party.Members[member] = data
			end
		end
	end
	UpdateHudHook()
	if IsValid(Party.Frame) then
		Party.OpenMenu()
	end
end)

net.Receive("Party.Tracker", function()
	for i = 1, net.ReadUInt(3) do
		local target, pos = net.ReadPlayer(), net.ReadVector()
		if IsValid(target) then
			trackerPositions[target] = {pos = pos, time = CurTime()}
		end
	end
end)

hook.Add("Pings.CanPing", "Party.Pings", function()
	if Party.InParty then return true end
end)

net.Receive("Party.Revenge", function()
	local killer = net.ReadPlayer()
	if IsValid(killer) then
		revengeTargets[killer] = CurTime() + Party.REVENGE_SECONDS
	end
end)

net.Receive("Party.DuoPartner", function()
	local ply = net.ReadPlayer()
	local partner = net.ReadBool() && net.ReadPlayer() || nil
	if IsValid(ply) then
		Party.DuoPartners[ply] = partner
	end
end)

function Party.RequestDuoPartner(ply)
	net.Start("Party.DuoPartner")
		net.WritePlayer(ply)
	net.SendToServer()
end

local function AddRow(scroll, label, value)
	local row = vgui.Create("DPanel")
	row:SetTall(34)
	row.Paint = function(s, w, h)
		draw.RoundedBox(0, 0, 0, w, h, DankUI.Panel)
		surface.SetDrawColor(DankUI.Outline)
		surface.DrawOutlinedRect(0, 0, w, h)
	end

	local name = DankUI.CreateLabel(row, label, "dank_ui.small")
	name:SetPos(10, 8)

	local val = DankUI.CreateLabel(row, value, "dank_ui.small")
	row.PerformLayout = function(s, w, h)
		val:SizeToContents()
		val:SetWide(val:GetWide() + 1)
		val:SetPos(w - val:GetWide() - 10, 8)
	end

	scroll:AddItem(row)
	return row
end

local function AddRowButton(row, text, width, rightOffset, onClick)
	local button = vgui.Create("DButton", row)
	button:SetSize(width, 24)
	button:SetText(text)
	button.DoClick = onClick
	local layout = row.PerformLayout
	row.PerformLayout = function(s, w, h)
		layout(s, w, h)
		button:SetPos(w - rightOffset, 5)
	end
end

local function GetNextRank(data)
	return Party.GetRankInfo(data.rank + 1)
end

local function CanBail(member, data)
	return data.arrested && !data.rivals && !Party.PerksSuspended(LocalPlayer(), member) && Party.RankHasPerk(data.rank, data.paused, "bail")
end

local function AddMemberRows(scroll, member, data)
	local title = member:Nick() .. ", " .. RankName(data)
	if member == Party.Leader then
		title = title .. " (Leader)"
	end

	local row = AddRow(scroll, title, "Bond " .. Party.GetPoints(data.counts))
	local isLeader = Party.Leader == LocalPlayer()
	if isLeader then
		AddRowButton(row, "Kick", 60, 150, function()
			RunConsoleCommand("party", "kick", member:SteamID64())
		end)
		AddRowButton(row, "Make Leader", 90, 250, function()
			RunConsoleCommand("party", "leader", member:SteamID64())
		end)
	end
	if CanBail(member, data) then
		AddRowButton(row, "Bail " .. DarkRP.formatMoney(Party.BAIL_COST), 130, isLeader && 390 || 300, function()
			net.Start("Party.Bail")
				net.WritePlayer(member)
			net.SendToServer()
		end)
	end

	local nextRank = GetNextRank(data)
	if nextRank then
		AddRow(scroll, "    Next rank: " .. nextRank.name, "Bond " .. nextRank.points)
	end

	for _, id in ipairs(Party.ActivityOrder) do
		local count = data.counts[id] or 0
		if count > 0 then
			AddRow(scroll, "    " .. Party.Activities[id].name, string.Comma(count))
		end
	end
end

local function OpenInviteEntry(frame)
	frame:SetVisible(false)
	local entry = vgui.Create("dank_ui.entry")
	entry:PlayerAutoComplete()
	entry:SetQuestion("Invite an online player.")
	entry.OnClose = function()
		if IsValid(frame) then
			frame:SetVisible(true)
		end
	end
	entry.OnYes = function(s, v)
		if IsValid(frame) then
			frame:SetVisible(true)
		end
		if isstring(v) then
			Cloud.Message.Show(Party.MessageID, "Please select a player from the drop down list.")
			return
		end
		RunConsoleCommand("party", "invite", v:SteamID64())
	end
end

local function BuildPartyPage(panel, frame)
	local invite = vgui.Create("DButton", panel)
	invite:SetText("Invite")
	invite:SetEnabled(!Party.InParty || Party.Leader == LocalPlayer())
	invite.DoClick = function()
		OpenInviteEntry(frame)
	end

	local leave = vgui.Create("DButton", panel)
	leave:SetText("Leave")
	leave:SetEnabled(Party.InParty == true)
	leave.DoClick = function()
		RunConsoleCommand("party", "leave")
	end

	local scroll = vgui.Create("dank_ui.scroll", panel)
	if Party.InParty then
		for member, data in pairs(Party.Members) do
			if IsValid(member) then
				AddMemberRows(scroll, member, data)
			end
		end
		AddRow(scroll, "Pings: ping key (middle mouse, change it in F4) = Go here, double tap = Enemy here, /ping help = Need help", "")
		AddRow(scroll, "Party chat: /pc <message>", "")
	else
		AddRow(scroll, "Not in a party", "Invite a player to start one")
	end

	panel.PerformLayout = function(s, w, h)
		invite:SetPos(10, 10)
		invite:SetSize((w - 30) / 2, 30)
		leave:SetPos(invite.x + invite:GetWide() + 10, 10)
		leave:SetSize((w - 30) / 2, 30)
		scroll:SetPos(10, 50)
		scroll:SetSize(w - 20, h - 60)
	end
end

local function PaintCard(w, h)
	draw.RoundedBox(0, 0, 0, w, h, DankUI.Panel)
	surface.SetDrawColor(Party.COLOR.r, Party.COLOR.g, Party.COLOR.b, 55)
	surface.DrawRect(0, 0, 4, h)
	surface.SetDrawColor(DankUI.Outline)
	surface.DrawOutlinedRect(0, 0, w, h)
end

local function PaintBar(x, y, w, frac, color)
	draw.RoundedBox(0, x, y, w, 14, BAR_BACK)
	draw.RoundedBox(0, x, y, math.floor(w * math.Clamp(frac, 0, 1)), 14, color)
	surface.SetDrawColor(DankUI.Outline)
	surface.DrawOutlinedRect(x, y, w, 14)
end

local function AddSection(scroll, title, desc)
	local section = vgui.Create("DPanel")
	section:SetTall(64)
	section.Paint = function(s, w, h)
		PaintCard(w, h)
	end
	DankUI.CreateLabel(section, title, "dank_ui.medium"):SetPos(12, 4)
	local sub = DankUI.CreateLabel(section, desc, "dank_ui.small")
	sub:SetTextColor(MUTED)
	sub:SetPos(12, 38)
	scroll:AddItem(section)
end

local function CreateCard(title, desc, value, valueColor, note)
	local card = vgui.Create("DPanel")
	card:SetTall(58)
	card.Paint = function(s, w, h)
		PaintCard(w, h)
	end

	DankUI.CreateLabel(card, title, "dank_ui.small"):SetPos(12, 8)
	local sub = DankUI.CreateLabel(card, desc, "dank_ui.small")
	sub:SetTextColor(MUTED)
	sub:SetPos(12, 32)

	local val = DankUI.CreateLabel(card, value, "dank_ui.small")
	val:SetTextColor(valueColor)
	local noteLbl = note && DankUI.CreateLabel(card, note, "dank_ui.small")
	if noteLbl then
		noteLbl:SetTextColor(MUTED)
	end
	card.PerformLayout = function(s, w, h)
		val:SetPos(w - val:GetWide() - 12, 8)
		if noteLbl then
			noteLbl:SetPos(w - noteLbl:GetWide() - 12, 32)
		end
	end
	return card
end

local function AddCardProgress(card, progress, goal)
	card:SetTall(84)
	local count = DankUI.CreateLabel(card, math.min(progress, goal) .. " / " .. goal, "dank_ui.small")
	count:SetTextColor(MUTED)
	count:SetPos(12, 56)
	card.Paint = function(s, w, h)
		PaintCard(w, h)
		PaintBar(120, 59, w - 140, progress / goal, progress >= goal && GREEN || Party.COLOR)
	end
end

local function SortedPartners()
	local partners = {}
	for member in pairs(Party.Members) do
		if IsValid(member) then
			partners[#partners + 1] = member
		end
	end
	table.sort(partners, function(a, b) return a:Nick() < b:Nick() end)
	return partners
end

local function RankNeeds(info)
	local needs = {}
	if info.variety > 0 then
		needs[#needs + 1] = info.variety .. " different activities"
	end
	if info.trial then
		needs[#needs + 1] = Party.Trials[info.trial].name .. " trial"
	end
	return #needs > 0 && table.concat(needs, " + ") || nil
end

local function GetRankGoal(data)
	local nextRank = GetNextRank(data)
	if !nextRank then return "Top rank reached" end
	local points = Party.GetPoints(data.counts)
	if points < nextRank.points then
		return points .. " / " .. nextRank.points .. " to " .. nextRank.name
	end
	if Party.GetVariety(data.counts) < nextRank.variety then
		return "Bond from " .. nextRank.variety .. " different activities needed for " .. nextRank.name
	end
	return "Pass the " .. Party.Trials[nextRank.trial].name .. " trial for " .. nextRank.name
end

local function CreateBondHeader(panel, partner, data)
	local points = Party.GetPoints(data.counts)
	local nextRank = GetNextRank(data)

	local header = vgui.Create("DPanel", panel)
	header.Paint = function(s, w, h)
		PaintCard(w, h)
		PaintBar(14, h - 26, w - 28, nextRank && points / nextRank.points || 1, nextRank && Party.COLOR || GREEN)
	end

	local who = DankUI.CreateLabel(header, IsValid(partner) && "Bond with " .. partner:Nick() || "Not in a party", "dank_ui.small")
	who:SetTextColor(MUTED)
	who:SetPos(14, 8)

	DankUI.CreateLabel(header, "BOND " .. points .. "   " .. string.upper(RankName(data)), "dank_ui.medium"):SetPos(14, 28)

	local goalLbl = DankUI.CreateLabel(header, IsValid(partner) && GetRankGoal(data) || "Invite someone on the Party tab to start", "dank_ui.small")
	goalLbl:SetTextColor(MUTED)
	goalLbl:SetPos(14, 62)

	return header
end

local function CountContractBond(data)
	local bond = 0
	for _, contract in ipairs(data.contracts) do
		if contract.progress >= Party.Contracts[contract.id].goal then
			bond = bond + Party.CONTRACT_BOND
		end
	end
	return bond
end

local function AddStatusCards(scroll, data)
	local week = "Activities " .. data.activityBond .. " / " .. Party.WEEKLY_ACTIVITY_BOND .. " bond   Contracts " .. CountContractBond(data) .. " / " .. Party.WEEKLY_CONTRACT_BOND .. " bond"
	scroll:AddItem(CreateCard("This week", week, "Streak " .. data.streak .. " weeks", GOLD))

	if data.paused then
		local card = CreateCard("Perks paused", "No bond together for 14 days. Rank 3 to 5 perks are off until you earn " .. Party.UPKEEP_RECOVERY_BOND .. " bond together", "Paused", RED)
		AddCardProgress(card, data.recovery, Party.UPKEEP_RECOVERY_BOND)
		scroll:AddItem(card)
	end

	local blocked = data.blockedUntil - CurTime()
	if blocked > 0 then
		scroll:AddItem(CreateCard("Bond blocked", "One of you killed the other. No bond together until the block ends", math.ceil(blocked / 3600) .. " h left", RED))
	end
end

local function AddDuoButton(scroll, partner, data)
	if !Party.RankHasPerk(data.rank, data.paused, "duo_card") then return end
	local button = vgui.Create("DButton")
	button:SetTall(30)
	button:SetText(data.duo && "Unequip duo calling card" || "Equip duo calling card with " .. partner:Nick())
	button.DoClick = function()
		net.Start("Party.DuoCard")
			net.WritePlayer(partner)
			net.WriteBool(!data.duo)
		net.SendToServer()
	end
	scroll:AddItem(button)
end

local function AddTrialCard(scroll, data)
	local points = Party.GetPoints(data.counts)
	for _, info in ipairs(Party.Ranks) do
		local trial = info.trial && Party.Trials[info.trial]
		if trial && !data.trials[info.trial] && points >= info.points then
			local progress = Party.GetTrialProgress(info.trial, data.weekCounts, data.cleanRaids)
			local card = CreateCard("Trial: " .. trial.name, trial.desc, "For " .. info.name, GOLD)
			AddCardProgress(card, progress, trial.goal)
			scroll:AddItem(card)
			return
		end
	end
end

local function AddContractCards(scroll, data)
	AddSection(scroll, "Contracts", "3 shared goals a week, " .. Party.CONTRACT_BOND .. " bond each. They reset on Monday")
	if #data.contracts <= 0 then
		scroll:AddItem(CreateCard("No contracts yet", "Contracts appear once you're both on the same side", "", MUTED))
	end
	for _, contract in ipairs(data.contracts) do
		local info = Party.Contracts[contract.id]
		local done = contract.progress >= info.goal
		local card = CreateCard(info.name, info.desc, done && "Done" || "+" .. Party.CONTRACT_BOND .. " bond", done && GREEN || GOLD)
		AddCardProgress(card, contract.progress, info.goal)
		scroll:AddItem(card)
	end
	AddTrialCard(scroll, data)
end

local function AddRankCards(scroll, data)
	AddSection(scroll, "Ranks", "Earned separately with each partner")
	local points = Party.GetPoints(data.counts)
	for i, info in ipairs(Party.Ranks) do
		local rank = i - 1
		local unlocked = data.rank >= rank
		local title = rank > 0 && rank .. ". " .. info.name || info.name
		local card = CreateCard(title, info.unlocks, unlocked && "Unlocked" || info.points .. " bond", unlocked && GREEN || GOLD, !unlocked && RankNeeds(info) || nil)
		if rank > 0 then
			AddCardProgress(card, points, info.points)
		end
		scroll:AddItem(card)
	end
end

local function AddActivityCards(scroll, data)
	AddSection(scroll, "Earn bond", "Do these together, close by, on the same side. Each counts " .. Party.WEEKLY_ACTIVITY_LIMIT .. " times a week")
	for _, id in ipairs(Party.ActivityOrder) do
		local activity = Party.Activities[id]
		local thisWeek = data.weekCounts[id] or 0
		scroll:AddItem(CreateCard(activity.name, activity.desc, "+" .. activity.points .. " bond", GOLD, "This week " .. math.min(thisWeek, Party.WEEKLY_ACTIVITY_LIMIT) .. " / " .. Party.WEEKLY_ACTIVITY_LIMIT))
	end
end

local BuildPerksPage

local function CreatePartnerTabs(panel, partners)
	local tabs = {}
	for _, partner in ipairs(partners) do
		local tab = vgui.Create("DButton", panel)
		tab:SetText(partner:Nick())
		tab.Selected = partner == selectedPartner
		tab.DoClick = function()
			selectedPartner = partner
			panel:Clear()
			BuildPerksPage(panel)
			panel:InvalidateLayout()
		end
		tabs[#tabs + 1] = tab
	end
	return tabs
end

function BuildPerksPage(panel)
	local partners = SortedPartners()
	if !table.HasValue(partners, selectedPartner) then
		selectedPartner = partners[1]
	end
	local data = selectedPartner && Party.Members[selectedPartner]

	local header = CreateBondHeader(panel, selectedPartner, data || {counts = {}, rank = 0})
	local tabs = #partners > 1 && CreatePartnerTabs(panel, partners) || {}

	local scroll = vgui.Create("dank_ui.scroll", panel)
	scroll:SetSpacing(8)

	if data then
		AddStatusCards(scroll, data)
		AddDuoButton(scroll, selectedPartner, data)
		AddContractCards(scroll, data)
		AddRankCards(scroll, data)
		AddActivityCards(scroll, data)
	end

	panel.PerformLayout = function(s, w, h)
		header:SetPos(10, 10)
		header:SetSize(w - 20, 110)
		local y = 130
		if #tabs > 0 then
			local tabW = (w - 20) / #tabs
			for i, tab in ipairs(tabs) do
				tab:SetPos(10 + (i - 1) * tabW, y)
				tab:SetSize(tabW, 30)
			end
			y = y + 40
		end
		scroll:SetPos(10, y)
		scroll:SetSize(w - 20, h - y - 10)
	end
end

function Party.OpenMenu()
	if IsValid(Party.Frame) then
		Party.Frame:Remove()
	end

	local fr = vgui.Create("dank_ui.top_menu")
	Party.Frame = fr
	fr:SetSize(ScrW() * 0.5, ScrH() * 0.7)
	fr:Center()
	fr:SetTitle("Party")
	fr:SetLastPage(lastPage)
	fr.OnNewPage = function(s, title)
		lastPage = title
	end

	local panel = vgui.Create("DPanel", fr)
	panel:SetSkin("material_dark")
	fr:AddPage("Party", panel)
	BuildPartyPage(panel, fr)

	local perks = vgui.Create("DPanel", fr)
	perks:SetSkin("material_dark")
	fr:AddPage("Perks", perks)
	BuildPerksPage(perks)
end

net.Receive("Party.Menu", Party.OpenMenu)

Advert.Register(Color(50, 200, 250), "Type !party to start a party with up to 2 other players, then !pc to talk to them")

