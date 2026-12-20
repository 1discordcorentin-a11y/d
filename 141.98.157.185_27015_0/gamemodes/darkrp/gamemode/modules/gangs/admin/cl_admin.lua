-- oink.industries
-- lua source: gamemodes/darkrp/gamemode/modules/gangs/admin/cl_admin.lua
local adminColor = Color(180, 120, 255)
local selectedColor = Color(0, 50, 0, 50)
local pad = 10
local rowH = 32
local buttonH = 30
local lastPage = "Gangs"

local pages = {}
local gangList = {}
local selectedId = nil
local selectedName = nil
local details = nil

local function GetMenu()
	return Gangs._AdminMenu
end

local function SetMenu(fr)
	Gangs._AdminMenu = fr
end

local function ChatFeedback(msg)
	chat.AddText(adminColor, "Gang Admin | ", color_white, msg)
end

local function FitLabel(label)
	if not IsValid(label) then return end
	label:SizeToContents()
	label:SetWide(label:GetWide() + 1)
end

local function Confirm(question, onYes)
	local dialog = vgui.Create("dank_ui.confirm")
	dialog:SetQuestion(question)
	dialog.OnYes = function()
		dialog:Remove()
		onYes()
	end
end

local function AuditActionLabel(action)
	local labels = Gangs.AuditActionLabels or {}
	return labels[action] or action or "?"
end

local function RequestDetails(gang_id)
	net.Start("Gangs.Admin.Details")
	net.WriteUInt(gang_id, 13)
	net.SendToServer()
end

local function HasDetails()
	return details ~= nil and selectedId ~= nil and details.id == selectedId
end

local function SetPageHeader(page)
	if not selectedId then
		page.header:SetText("Select a gang on the Gangs page")
	else
		page.header:SetText(selectedName .. " (#" .. selectedId .. ")")
	end
	FitLabel(page.header)
end

local function AddTextRow(scroll, text)
	local row = vgui.Create("DPanel")
	row:SetTall(rowH)
	row.Paint = function(_, w, h)
		draw.RoundedBox(0, 0, 0, w, h, DankUI.Panel)
		surface.SetDrawColor(DankUI.Outline)
		surface.DrawOutlinedRect(0, 0, w, h)
	end
	local lbl = DankUI.CreateLabel(row, text, "dank_ui.small")
	lbl:SetPos(10, 6)
	scroll:AddItem(row)
	return row
end

local function AddEmptyLabel(scroll, text)
	local row = vgui.Create("DPanel")
	row:SetTall(rowH)
	row.Paint = function() end
	local lbl = DankUI.CreateLabel(row, text, "dank_ui.small")
	lbl:SetPos(10, 6)
	scroll:AddItem(row)
end

local function RepopulatePlayerCombo(page)
	if not IsValid(page.playerCombo) then return end
	if IsValid(page.playerCombo.Menu) then return end
	local _, selectedTarget = page.playerCombo:GetSelected()
	if IsValid(selectedTarget) and not selectedTarget:GetGang() then return end
	page.playerCombo:Clear()
	page.playerCombo:SetValue("Select an online player")
	for _, target in ipairs(player.GetAll()) do
		if not target:GetGang() then
			page.playerCombo:AddChoice(target:Nick(), target)
		end
	end
end

local function UpdateGangsPage()
	local page = pages["Gangs"]
	if not page or not page.built then return end

	if not selectedId then
		page.header:SetText("Select a gang")
		page.infoLabel:SetText("")
		page.moneyLabel:SetText("")
		page.motdLabel:SetText("")
	elseif HasDetails() then
		page.header:SetText(selectedName .. " (#" .. selectedId .. ")")
		page.infoLabel:SetText(#details.members .. " members | level " .. details.level .. " | prestige " .. details.prestige)
		page.moneyLabel:SetText(details.credits .. " credits | " .. DarkRP.formatMoney(details.bank) .. " bank")
		page.motdLabel:SetText("MOTD: " .. details.motd)
	else
		page.header:SetText(selectedName .. " (#" .. selectedId .. ")")
		page.infoLabel:SetText("Loading...")
		page.moneyLabel:SetText("")
		page.motdLabel:SetText("")
	end
	FitLabel(page.header)
	FitLabel(page.infoLabel)
	FitLabel(page.moneyLabel)
end

local function UpdateMembersPage()
	local page = pages["Members"]
	if not page or not page.built then return end

	SetPageHeader(page)
	RepopulatePlayerCombo(page)

	if not IsValid(page.scroll) then return end
	page.scroll:Reset()
	if not selectedId then return end
	if not HasDetails() then
		AddEmptyLabel(page.scroll, "Loading...")
		return
	end

	local members = table.Copy(details.members)
	table.SortByMember(members, "rank", true)
	for _, member in ipairs(members) do
		local row = AddTextRow(page.scroll, member.rank .. " | " .. (member.name or member.steamid))

		local remove = vgui.Create("DButton", row)
		remove:SetText("Remove")
		remove.DoClick = function()
			Confirm("Remove " .. (member.name or member.steamid) .. " from " .. selectedName .. "?", function()
				net.Start("Gangs.Admin.RemoveMember")
				net.WriteUInt(selectedId, 13)
				net.WriteString(member.steamid)
				net.SendToServer()
			end)
		end

		local makeOwner = vgui.Create("DButton", row)
		makeOwner:SetText("Make owner")
		makeOwner:SetEnabled(member.rank ~= "owner")
		makeOwner.DoClick = function()
			Confirm("Make " .. (member.name or member.steamid) .. " the owner of " .. selectedName .. "?", function()
				net.Start("Gangs.Admin.SetOwner")
				net.WriteUInt(selectedId, 13)
				net.WriteString(member.steamid)
				net.SendToServer()
			end)
		end

		row.PerformLayout = function(_, w, h)
			remove:SetSize(70, h - 8)
			remove:SetPos(w - 70 - 5, 4)
			makeOwner:SetSize(90, h - 8)
			makeOwner:SetPos(w - 70 - 5 - 90 - 5, 4)
		end
	end
end

local function UpdateAuditPage()
	local page = pages["Audit"]
	if not page or not page.built then return end

	SetPageHeader(page)

	if not IsValid(page.scroll) then return end
	page.scroll:Reset()
	if not selectedId then return end
	if not HasDetails() then
		AddEmptyLabel(page.scroll, "Loading...")
		return
	end
	if #details.audit == 0 then
		AddEmptyLabel(page.scroll, "No audit log entries yet.")
		return
	end

	for _, entry in ipairs(details.audit) do
		local dateText = os.date("%d/%m/%y %H:%M", tonumber(entry.date) or 0)
		local actionText = AuditActionLabel(entry.action)
		local infoText = (entry.name or "?") .. " " .. (entry.info or "")
		local row = vgui.Create("DPanel")
		row:SetTall(rowH)
		row.Paint = function(_, w, h)
			draw.RoundedBox(0, 0, 0, w, h, DankUI.Panel)
			surface.SetDrawColor(DankUI.Outline)
			surface.DrawOutlinedRect(0, 0, w, h)
			draw.SimpleText(dateText, "dank_ui.small", 10, h / 2, DankUI.TextColor, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
			draw.SimpleText(actionText, "dank_ui.small", 140, h / 2, DankUI.Red, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
			draw.SimpleText(infoText, "dank_ui.small", 220, h / 2, DankUI.TextColor, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
		end
		page.scroll:AddItem(row)
	end
end

local function UpdateBankPage()
	local page = pages["Bank"]
	if not page or not page.built then return end

	SetPageHeader(page)
	if HasDetails() then
		page.balanceLabel:SetText(DarkRP.formatMoney(details.bank) .. " in the bank | " .. details.credits .. " credits")
	elseif selectedId then
		page.balanceLabel:SetText("Loading...")
	else
		page.balanceLabel:SetText("")
	end
	FitLabel(page.balanceLabel)

	if not IsValid(page.logScroll) or not IsValid(page.itemScroll) then return end
	page.logScroll:Reset()
	page.itemScroll:Reset()
	if not selectedId or not HasDetails() then return end

	if #details.bankLog == 0 then
		AddEmptyLabel(page.logScroll, "No bank transactions yet.")
	end
	for _, entry in ipairs(details.bankLog) do
		local dateText = os.date("%d/%m/%y %H:%M", tonumber(entry.date) or 0)
		local line = dateText .. "  " .. (entry.name or entry.steamid or "?") .. " " .. (entry.action or "?") .. " " .. DarkRP.formatMoney(tonumber(entry.amount) or 0)
		AddTextRow(page.logScroll, line)
	end

	if #details.items == 0 then
		AddEmptyLabel(page.itemScroll, "Gang inventory is empty.")
	end
	for _, item in ipairs(details.items) do
		local row = AddTextRow(page.itemScroll, item.label)
		local del = vgui.Create("DButton", row)
		del:SetText("Delete")
		del.DoClick = function()
			Confirm("Delete " .. item.label .. " from " .. selectedName .. "'s gang inventory?", function()
				net.Start("Gangs.Admin.RemoveItem")
				net.WriteUInt(selectedId, 13)
				net.WriteUInt(item.slot or 0, 6)
				net.SendToServer()
			end)
		end
		row.PerformLayout = function(_, w, h)
			del:SetSize(60, h - 8)
			del:SetPos(w - 60 - 5, 4)
		end
	end
end

local function UpdateAllPages()
	UpdateGangsPage()
	UpdateMembersPage()
	UpdateAuditPage()
	UpdateBankPage()
end

local function SelectGang(gang_id, name)
	selectedId = gang_id
	selectedName = name
	details = nil
	UpdateAllPages()
	RequestDetails(gang_id)
end

local function RebuildGangList()
	local page = pages["Gangs"]
	if not page or not page.built or not IsValid(page.listScroll) then return end
	page.listScroll:Reset()

	local filter = ""
	if IsValid(page.searchEntry) then
		filter = string.lower(string.Trim(page.searchEntry:GetValue() or ""))
	end

	for _, gang in ipairs(gangList) do
		local gang_id = tonumber(gang.gang_id)
		if filter == "" or string.find(string.lower(gang.name), filter, 1, true) then
			local row = vgui.Create("DPanel")
			row:SetTall(rowH)
			row:SetCursor("hand")
			row.Paint = function(_, w, h)
				draw.RoundedBox(0, 0, 0, w, h, DankUI.Panel)
				if selectedId == gang_id then
					draw.RoundedBox(0, 0, 0, w, h, selectedColor)
				end
				surface.SetDrawColor(DankUI.Outline)
				surface.DrawOutlinedRect(0, 0, w, h)
			end
			row.OnMousePressed = function()
				SelectGang(gang_id, gang.name)
			end

			local lbl = DankUI.CreateLabel(row, "#" .. gang_id .. "  " .. gang.name, "dank_ui.small")
			lbl:SetPos(10, 6)
			lbl:SetMouseInputEnabled(false)

			page.listScroll:AddItem(row)
		end
	end
end

local function LayoutGangsPage(page)
	if not page or not IsValid(page.panel) then return end
	local panel = page.panel
	local listW = math.floor(panel:GetWide() * 0.45)
	local colX = listW + pad * 2
	local colW = panel:GetWide() - colX - pad

	if IsValid(page.searchEntry) then
		page.searchEntry:SetPos(pad, pad)
		page.searchEntry:SetSize(listW, buttonH)
	end

	if IsValid(page.listScroll) then
		page.listScroll:SetPos(pad, pad + buttonH + 6)
		page.listScroll:SetSize(listW, panel:GetTall() - pad * 2 - buttonH - 6)
	end

	local y = pad
	if IsValid(page.header) then
		FitLabel(page.header)
		page.header:SetPos(colX, y)
		y = y + page.header:GetTall() + 6
	end
	if IsValid(page.infoLabel) then
		FitLabel(page.infoLabel)
		page.infoLabel:SetPos(colX, y)
		y = y + page.infoLabel:GetTall() + 4
	end
	if IsValid(page.moneyLabel) then
		FitLabel(page.moneyLabel)
		page.moneyLabel:SetPos(colX, y)
		y = y + page.moneyLabel:GetTall() + 4
	end
	if IsValid(page.motdLabel) then
		page.motdLabel:SetPos(colX, y)
		page.motdLabel:SetSize(colW, 40)
		y = y + 40 + 10
	end

	if IsValid(page.renameEntry) and IsValid(page.renameButton) then
		page.renameEntry:SetSize(colW - 95, buttonH)
		page.renameEntry:SetPos(colX, y)
		page.renameButton:SetSize(90, buttonH)
		page.renameButton:SetPos(colX + colW - 90, y)
		y = y + buttonH + 10
	end

	if IsValid(page.creditsEntry) and IsValid(page.giveButton) and IsValid(page.takeButton) then
		page.creditsEntry:SetSize(colW - 150, buttonH)
		page.creditsEntry:SetPos(colX, y)
		page.giveButton:SetSize(70, buttonH)
		page.giveButton:SetPos(colX + colW - 145, y)
		page.takeButton:SetSize(70, buttonH)
		page.takeButton:SetPos(colX + colW - 70, y)
	end

	if IsValid(page.disbandButton) then
		page.disbandButton:SetSize(colW, 36)
		page.disbandButton:SetPos(colX, panel:GetTall() - 36 - pad)
	end
end

local function BuildGangsPage()
	local page = pages["Gangs"]
	if not page or not IsValid(page.panel) or page.built then return end
	local panel = page.panel

	page.searchEntry = vgui.Create("DTextEntry", panel)
	page.searchEntry:SetPlaceholderText("Search gang name...")
	page.searchEntry:SetUpdateOnType(true)
	page.searchEntry.OnValueChange = function()
		RebuildGangList()
	end

	page.listScroll = vgui.Create("dank_ui.scroll", panel)

	page.header = DankUI.CreateLabel(panel, "Select a gang", "dank_ui.medium")
	page.infoLabel = DankUI.CreateLabel(panel, "", "dank_ui.small")
	page.moneyLabel = DankUI.CreateLabel(panel, "", "dank_ui.small")
	page.motdLabel = DankUI.CreateLabel(panel, "", "dank_ui.small")
	page.motdLabel:SetWrap(true)

	page.renameEntry = vgui.Create("DTextEntry", panel)
	page.renameEntry:SetPlaceholderText("New gang name")

	page.renameButton = vgui.Create("DButton", panel)
	page.renameButton:SetText("Rename")
	page.renameButton.DoClick = function()
		if not selectedId then
			ChatFeedback("Select a gang first.")
			return
		end
		local newName = string.Trim(page.renameEntry:GetValue() or "")
		if newName == "" then
			ChatFeedback("Enter a new gang name.")
			return
		end
		Confirm("Rename " .. selectedName .. " to " .. newName .. "?", function()
			net.Start("Gangs.Admin.Rename")
			net.WriteUInt(selectedId, 13)
			net.WriteString(newName)
			net.SendToServer()
			page.renameEntry:SetValue("")
		end)
	end

	page.creditsEntry = vgui.Create("DTextEntry", panel)
	page.creditsEntry:SetNumeric(true)
	page.creditsEntry:SetPlaceholderText("Credit amount")

	local function sendCredits(sign)
		if not selectedId then
			ChatFeedback("Select a gang first.")
			return
		end
		local amount = math.floor(tonumber(page.creditsEntry:GetValue()) or 0)
		if amount <= 0 then
			ChatFeedback("Enter a credit amount above 0.")
			return
		end
		net.Start("Gangs.Admin.Credits")
		net.WriteUInt(selectedId, 13)
		net.WriteString(tostring(amount * sign))
		net.SendToServer()
	end

	page.giveButton = vgui.Create("DButton", panel)
	page.giveButton:SetText("Give")
	page.giveButton.DoClick = function()
		sendCredits(1)
	end

	page.takeButton = vgui.Create("DButton", panel)
	page.takeButton:SetText("Take")
	page.takeButton.DoClick = function()
		sendCredits(-1)
	end

	page.disbandButton = vgui.Create("DButton", panel)
	page.disbandButton:SetText("Disband gang")
	page.disbandButton.DoClick = function()
		if not selectedId then
			ChatFeedback("Select a gang first.")
			return
		end
		Confirm("Disband " .. selectedName .. "? This cannot be undone.", function()
			net.Start("Gangs.Admin.Disband")
			net.WriteUInt(selectedId, 13)
			net.SendToServer()
		end)
	end

	panel.PerformLayout = function()
		LayoutGangsPage(page)
	end

	page.built = true
	RebuildGangList()
	UpdateGangsPage()
	LayoutGangsPage(page)
end

local function LayoutMembersPage(page)
	if not page or not IsValid(page.panel) then return end
	local panel = page.panel
	local contentW = panel:GetWide() - pad * 2

	local y = pad
	if IsValid(page.header) then
		FitLabel(page.header)
		page.header:SetPos(pad, y)
		y = y + page.header:GetTall() + 10
	end

	if IsValid(page.playerCombo) and IsValid(page.addButton) then
		page.playerCombo:SetSize(contentW - 115, buttonH)
		page.playerCombo:SetPos(pad, y)
		page.addButton:SetSize(110, buttonH)
		page.addButton:SetPos(pad + contentW - 110, y)
		y = y + buttonH + 10
	end

	if IsValid(page.scroll) then
		page.scroll:SetPos(pad, y)
		page.scroll:SetSize(contentW, panel:GetTall() - y - pad)
	end
end

local function BuildMembersPage()
	local page = pages["Members"]
	if not page or not IsValid(page.panel) or page.built then return end
	local panel = page.panel

	page.header = DankUI.CreateLabel(panel, "Select a gang on the Gangs page", "dank_ui.medium")

	page.playerCombo = vgui.Create("DComboBox", panel)
	page.playerCombo:SetValue("Select an online player")

	page.addButton = vgui.Create("DButton", panel)
	page.addButton:SetText("Add to gang")
	page.addButton.DoClick = function()
		if not selectedId then
			ChatFeedback("Select a gang first.")
			return
		end
		local _, target = page.playerCombo:GetSelected()
		if not IsValid(target) then
			ChatFeedback("Select an online player to add.")
			return
		end
		net.Start("Gangs.Admin.AddMember")
		net.WriteUInt(selectedId, 13)
		net.WritePlayer(target)
		net.SendToServer()
	end

	page.scroll = vgui.Create("dank_ui.scroll", panel)

	panel.PerformLayout = function()
		LayoutMembersPage(page)
	end

	page.built = true
	UpdateMembersPage()
	LayoutMembersPage(page)
end

local function LayoutHeaderScrollPage(page)
	if not page or not IsValid(page.panel) then return end
	local panel = page.panel
	local contentW = panel:GetWide() - pad * 2

	local y = pad
	if IsValid(page.header) then
		FitLabel(page.header)
		page.header:SetPos(pad, y)
		y = y + page.header:GetTall() + 10
	end

	if IsValid(page.scroll) then
		page.scroll:SetPos(pad, y)
		page.scroll:SetSize(contentW, panel:GetTall() - y - pad)
	end
end

local function BuildAuditPage()
	local page = pages["Audit"]
	if not page or not IsValid(page.panel) or page.built then return end
	local panel = page.panel

	page.header = DankUI.CreateLabel(panel, "Select a gang on the Gangs page", "dank_ui.medium")
	page.scroll = vgui.Create("dank_ui.scroll", panel)

	panel.PerformLayout = function()
		LayoutHeaderScrollPage(page)
	end

	page.built = true
	UpdateAuditPage()
	LayoutHeaderScrollPage(page)
end

local function LayoutBankPage(page)
	if not page or not IsValid(page.panel) then return end
	local panel = page.panel
	local contentW = panel:GetWide() - pad * 2
	local halfW = math.floor((contentW - pad) / 2)

	local y = pad
	if IsValid(page.header) then
		FitLabel(page.header)
		page.header:SetPos(pad, y)
		y = y + page.header:GetTall() + 6
	end
	if IsValid(page.balanceLabel) then
		FitLabel(page.balanceLabel)
		page.balanceLabel:SetPos(pad, y)
		y = y + page.balanceLabel:GetTall() + 10
	end

	if IsValid(page.logCaption) then
		FitLabel(page.logCaption)
		page.logCaption:SetPos(pad, y)
	end
	if IsValid(page.itemCaption) then
		FitLabel(page.itemCaption)
		page.itemCaption:SetPos(pad + halfW + pad, y)
	end
	y = y + 20

	local scrollH = panel:GetTall() - y - pad
	if IsValid(page.logScroll) then
		page.logScroll:SetPos(pad, y)
		page.logScroll:SetSize(halfW, scrollH)
	end
	if IsValid(page.itemScroll) then
		page.itemScroll:SetPos(pad + halfW + pad, y)
		page.itemScroll:SetSize(halfW, scrollH)
	end
end

local function BuildBankPage()
	local page = pages["Bank"]
	if not page or not IsValid(page.panel) or page.built then return end
	local panel = page.panel

	page.header = DankUI.CreateLabel(panel, "Select a gang on the Gangs page", "dank_ui.medium")
	page.balanceLabel = DankUI.CreateLabel(panel, "", "dank_ui.small")
	page.logCaption = DankUI.CreateLabel(panel, "Money log", "dank_ui.small")
	page.itemCaption = DankUI.CreateLabel(panel, "Gang inventory", "dank_ui.small")
	page.logScroll = vgui.Create("dank_ui.scroll", panel)
	page.itemScroll = vgui.Create("dank_ui.scroll", panel)

	panel.PerformLayout = function()
		LayoutBankPage(page)
	end

	page.built = true
	UpdateBankPage()
	LayoutBankPage(page)
end

local function SetupMenu()
	local menu = GetMenu()
	if IsValid(menu) then return end

	pages = {
		["Gangs"] = {panel = false, built = false},
		["Members"] = {panel = false, built = false},
		["Audit"] = {panel = false, built = false},
		["Bank"] = {panel = false, built = false},
	}

	local w, h = math.Clamp(ScrW() * 0.55, 520, 900), math.Clamp(ScrH() * 0.65, 420, 800)
	menu = vgui.Create("dank_ui.top_menu")
	SetMenu(menu)
	menu:SetSize(w, h)
	menu:Center()
	menu:SetTitle("Gang Admin")
	menu:SetLastPage(lastPage)
	menu.OnNewPage = function(_, title)
		lastPage = title
		if title == "Members" then
			UpdateMembersPage()
		end
	end

	local refresh = vgui.Create("DButton", menu)
	refresh:SetText("Refresh")
	refresh:SetSize(70, 24)
	refresh:SetPos(menu:GetWide() - 30 - 70 - 6, 3)
	refresh.DoClick = function()
		net.Start("Gangs.Admin.Open")
		net.WriteUInt(selectedId or 0, 13)
		net.SendToServer()
		refresh:SetEnabled(false)
		timer.Simple(10, function()
			if IsValid(refresh) then
				refresh:SetEnabled(true)
			end
		end)
	end

	for _, name in ipairs({"Gangs", "Members", "Audit", "Bank"}) do
		local panel = vgui.Create("DPanel", menu)
		panel:SetSkin("material_dark")
		menu:AddPage(name, panel)
		pages[name].panel = panel
	end

	BuildGangsPage()
	BuildMembersPage()
	BuildAuditPage()
	BuildBankPage()
end

local function ApplyGangList(list)
	gangList = list or {}

	if selectedId then
		local stillExists = false
		for _, gang in ipairs(gangList) do
			if tonumber(gang.gang_id) == selectedId then
				stillExists = true
				break
			end
		end
		if not stillExists then
			selectedId = nil
			selectedName = nil
			details = nil
		end
	end

	RebuildGangList()
	UpdateAllPages()
end

net.Receive("Gangs.Admin.Open", function()
	local list = net.ReadTable() or {}
	SetupMenu()
	ApplyGangList(list)
end)

net.Receive("Gangs.Admin.List", function()
	local list = net.ReadTable() or {}
	if not IsValid(GetMenu()) then return end
	ApplyGangList(list)
end)

net.Receive("Gangs.Admin.Details", function()
	local gang_id = net.ReadUInt(13)
	local gangName = net.ReadString()
	local credits = net.ReadUInt(32)
	local bank = tonumber(net.ReadString()) or 0
	local level = net.ReadUInt(8)
	local prestige = net.ReadUInt(8)
	local motd = net.ReadString()
	local members = net.ReadTable() or {}
	local audit = net.ReadTable() or {}
	local bankLog = net.ReadTable() or {}
	local items = net.ReadTable() or {}

	if not IsValid(GetMenu()) then return end
	if selectedId ~= gang_id then return end

	selectedName = gangName
	details = {
		id = gang_id,
		credits = credits,
		bank = bank,
		level = level,
		prestige = prestige,
		motd = motd,
		members = members,
		audit = audit,
		bankLog = bankLog,
		items = items,
	}
	UpdateAllPages()
end)

if IsValid(Gangs._AdminMenu) then
	Gangs._AdminMenu:Remove()
	Gangs._AdminMenu = nil
end

