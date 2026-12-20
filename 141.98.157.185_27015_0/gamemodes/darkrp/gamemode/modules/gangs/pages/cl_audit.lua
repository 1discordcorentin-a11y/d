-- oink.industries
-- lua source: gamemodes/darkrp/gamemode/modules/gangs/pages/cl_audit.lua
local lastRows = nil
local lastPage = 1
local hasMore = false
local rebuildAuditLog = nil

Gangs.AuditActionLabels = {
	["kick"] = "Kick",
	["set_rank"] = "Rank",
	["set_motd"] = "MOTD",
	["store_buy"] = "Store",
	["prestige"] = "Prestige",
	["create_gang"] = "Gang",
	["change_name"] = "Gang",
	["disband"] = "Gang",
	["leave"] = "Member",
	["join"] = "Member",
	["invite"] = "Member",
	["create_rank"] = "Rank",
	["update_rank"] = "Rank",
	["delete_rank"] = "Rank",
	["rank_color"] = "Rank",
	["level_up"] = "Level",
	["prestige_up"] = "Prestige",
	["vip_event"] = "Event",
	["ally"] = "Ally",
	["rival"] = "Rival",
	["recruitment"] = "Recruit",
	["item_bank"] = "Inventory",
}

local actionLabels = Gangs.AuditActionLabels

net.Receive("Gangs.AuditLog.List", function()
	lastPage = net.ReadUInt(16)
	hasMore = net.ReadBool()
	lastRows = net.ReadTable() or {}
	if rebuildAuditLog then rebuildAuditLog() end
end)

local function requestPage(page)
	net.Start("Gangs.AuditLog.Get")
		net.WriteUInt(page, 16)
	net.SendToServer()
end

function Gangs.OpenAuditLog(gang)
	lastRows = nil
	lastPage = 1
	hasMore = false
	requestPage(1)

	local frame = vgui.Create("dank_ui.frame")
	frame:SetTitle("Audit Log")
	frame:SetSize(math.min(ScrW() * 0.45, 900), 424)
	frame:Center()

	local prevBtn = vgui.Create("DButton", frame)
	prevBtn:SetSize(80, 24)
	prevBtn:SetPos(10, frame:GetTall() - 30)
	prevBtn:SetText("Prev")
	prevBtn.DoClick = function()
		if lastPage > 1 then requestPage(lastPage - 1) end
	end

	local nextBtn = vgui.Create("DButton", frame)
	nextBtn:SetSize(80, 24)
	nextBtn:SetPos(frame:GetWide() - 90, frame:GetTall() - 30)
	nextBtn:SetText("Next")
	nextBtn.DoClick = function()
		if hasMore then requestPage(lastPage + 1) end
	end

	local pageLabel = DankUI.CreateLabel(frame, "Page 1", "dank_ui.small")

	local scroll

	local function addRow(dateText, actionText, infoText)
		local row = vgui.Create("DPanel", scroll)
		scroll:AddItem(row)
		row:SetSize(scroll:GetWide(), 34)
		row.Paint = function(s, w, h)
			draw.RoundedBox(0, 0, 0, w, h, DankUI.Panel)
			surface.SetDrawColor(DankUI.Outline)
			surface.DrawOutlinedRect(0, 0, w, h)
			draw.SimpleText(dateText, "dank_ui.small", 10, h / 2, DankUI.TextColor, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
			draw.SimpleText(actionText, "dank_ui.small", 140, h / 2, DankUI.Red, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
			draw.SimpleText(infoText, "dank_ui.small", 220, h / 2, DankUI.TextColor, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
		end
	end

	local function rebuild()
		prevBtn:SetDisabled(lastPage <= 1)
		nextBtn:SetDisabled(not hasMore)
		pageLabel:SetText("Page " .. lastPage)
		pageLabel:SizeToContents()
		pageLabel:CenterHorizontal()
		pageLabel:SetY(frame:GetTall() - 27)

		if IsValid(scroll) then scroll:Remove() end
		scroll = vgui.Create("dank_ui.scroll", frame)
		scroll:SetPos(10, 40)
		scroll:SetSize(frame:GetWide() - 20, frame:GetTall() - 84)

		if not lastRows or #lastRows == 0 then
			local empty = DankUI.CreateLabel(scroll, lastRows and "No audit log entries yet." or "Loading...", "dank_ui.small")
			empty:SetPos(10, 10)
			return
		end

		for _, row in ipairs(lastRows) do
			local dateText = os.date("%d/%m/%y %H:%M", tonumber(row.date) or 0)
			local actionText = actionLabels[row.action] or row.action or "?"
			local infoText = (row.name or "?") .. " " .. (row.info or "")
			addRow(dateText, actionText, infoText)
		end
	end

	rebuild()

	rebuildAuditLog = function()
		if not IsValid(frame) then return end
		rebuild()
	end

	frame.OnRemove = function()
		rebuildAuditLog = nil
	end
end

