-- oink.industries
-- lua source: addons/cga/lua/d3a/plugins/logs/cl_menu.lua
local LAST_PAGE = "players"

local function CreateList(pnl, columns)
	local lizt = vgui.Create("dank_ui.searchable_list", pnl)
	lizt:SetSize(pnl:GetWide(), pnl:GetTall() - 30)
	lizt:SetPos(0, 0)
	lizt:AddColumns(columns)
	lizt.scroll:SetPadding(5)
	lizt.sort = SortedPairsByMemberValue
	lizt.key = "date_sort"
	lizt.sort_desc = true
	return lizt
end

local function TagsString(tags)
	local str = ""
	for k, v in pairs(tags) do
		str = str .. "[" .. v .. "] "
	end
	return str
end

surface.CreateFont("bold.18", {
	size = 18,
	weight = 1000
})

local function CreateLogRow(k, v, info, parent, list_columns, fr)
	local pnl = vgui.Create("DPanel", parent)
	pnl:SetCursor("hand")
	if !parent.Count then
		parent.Count = 1
	end
	pnl.IDs = {tostring(parent.Count)}
	parent.Count = parent.Count + 1
	pnl.line_string = ""
	for k, v in pairs(v) do
		if !istable(v) then
			local str = tostring(v)
			table.insert(pnl.IDs, str)
			local explode = string.Explode(" ", str)
			for _, word in pairs(explode) do
				table.insert(pnl.IDs, word)
			end
		end
	end
	pnl.date = v.date
	pnl.date_sort = v.date_sort or v.date
	pnl.OnMousePressed = function(s)
		local m = DermaMenu()
		local line_str = ""
		for k, v in pairs(v) do
			if istable(v) then continue end
			m:AddOption("Copy " .. k, function()
				SetClipboardText(v)
			end)
		end
		if v.attacker_id && v.victim_id && v["time"] then
			m:AddOption("View full interaction", function()
				net.Start("Logs.ViewInteraction")
					net.WriteString(v["attacker_id"])
					net.WriteString(v["victim_id"])
					net.WriteUInt(v["time"], 17)
				net.SendToServer()
				if IsValid(fr) then fr:Close() end
			end)
		end
		m:AddOption("Copy line", function()
			SetClipboardText(s.line_string)
		end)
		m:Open()
	end
	local max_h = 25
	local next_x = 5
	local drawn = false
	local is_attacker = true
	for k, col in ipairs(info.columns) do
		local key, length = unpack(col)
		local has_steamid = v[key .. "_id"]
		local name = (has_steamid && v[key .. "_name"] .. "(" .. v[key .. "_id"] .. ") " .. TagsString(v[key .. "_tags"] || {})) || (v[key] || "None")
		if has_steamid && !list_columns && is_attacker then
			name = name .. "  ->  "
			is_attacker = false
		end
		local lbl = DankUI.CreateLabel(pnl, name, "dank_ui.small")
		pnl.line_string = pnl.line_string .. name .. " | "
		lbl:SetPos(list_columns && list_columns[k].x || next_x, 2.5)
		if lbl:GetTall() > max_h then
			max_h = lbl:GetTall()
		end
		if !list_columns && !drawn then
			local lbl2 = DankUI.CreateLabel(pnl, " | " .. v.event .. " | ", "bold.18")
			pnl.line_string = pnl.line_string .. v.event .. " | "
			lbl2:SetPos(lbl:GetWide() + lbl.x, 2.5)
			next_x = lbl2.x + lbl2:GetWide() + 5
			drawn = true
		else
			next_x = next_x + lbl:GetWide() + 5
		end
	end

	pnl:SetTall(max_h)
	return pnl
end
Logs.CreateRow = CreateLogRow

local function DrawData(pnl, id, info, data, fr)
	local lizt = CreateList(pnl, info.columns)
	local btn = vgui.Create("DButton", pnl)
	btn:SetPos(pnl:GetWide() / 2 - btn:GetWide() / 2, pnl:GetTall() - btn:GetTall() - 5)
	btn:SetText(pnl.Page == 1 && 2 || 1)
	btn.DoClick = function()
		pnl.Page = pnl.Page == 1 && 2 || 1
		for k, v in pairs(pnl:GetChildren()) do
			if IsValid(v) then
				v:Remove()
			end
		end
		pnl:FetchData(id, info)
	end
	for k, v in SortedPairsByMemberValue(data, "date_sort", true) do
		if v.command && Logs.SAOnlyCommands[v.command] && !LocalPlayer():IsSeniorAdmin() then continue end
		local pnl = CreateLogRow(k, v, info, lizt.scroll, lizt.columns, fr)
		lizt:AddItem(pnl)
	end
end

local function HigherOrLower(a, b)
	if not IsValid(b) or not IsValid(a) then return false end

	if a:Team() == TEAM_CONNECTING then return false end
	if b:Team() == TEAM_CONNECTING then return true end

	local myTeam = team.GetName(a:GetNetVar("job"))
	local theirTeam = team.GetName(b:GetNetVar("job"))

	if myTeam == theirTeam then
		return myTeam < theirTeam 
	end

	return myTeam < theirTeam 
end

local function DrawPlayers(fr, scroll)
	local events_scroll = vgui.Create("dank_ui.scroll", fr)
	events_scroll:SetSize(scroll:GetWide(), scroll:GetTall() - 30)
	events_scroll:SetPos(0, 0)
	events_scroll:SetVisible(false)
	local back = vgui.Create("DButton", fr)
	back:SetPos(fr:GetWide() / 2 - back:GetWide() / 2, fr:GetTall() - back:GetTall() - 5)
	back:SetText("BACK")
	back.DoClick = function()
		events_scroll:Reset()
		events_scroll:SetVisible(false)
		scroll:SetVisible(true)
	end
	local plys = table.Copy(player.GetAll())
	table.sort(plys, HigherOrLower)
	for k, v in ipairs(plys) do
		local btn = vgui.Create("DButton", scroll)
		btn:SetHeight(30)
		btn:SetText("")
		btn.TeamColor = team.GetColor(v:Team())
		btn.NameID = v:NameID()
		btn.Paint = function(s, w, h)
			draw.RoundedBox(4, 0, 0, w, h, s.TeamColor)
			draw.SimpleTextOutlined(btn.NameID, "dank_ui.small", w/2, h/2, color_white, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER, 1, color_black)
		end
		btn.DoClick = function()
			Logs.RequestPlayerData(v:SteamID(), function(data)
				scroll:SetVisible(false)
				events_scroll:SetVisible(true)
				for k, v in SortedPairsByMemberValue(data, "date_sort", true) do
					if v.command && Logs.SAOnlyCommands[v.command] && !LocalPlayer():IsSeniorAdmin() then continue end
					local info = Logs.Types[v.event] || Logs.FindParentLogType(v.event)
					if !info then
						print("NO LOG TYPE ", v.event)
						return
					end
					local pnl = CreateLogRow(k, v, info, events_scroll)
					events_scroll:AddItem(pnl)
				end
			end)
		end
		scroll:AddItem(btn)
	end
end

net.Receive("Logs.PlayerData", function()
	local fr = vgui.Create("dank_ui.frame")
	fr:SetSize(ScrW() * 0.95, ScrH() * 0.95)
	fr:SetTitle("Player Events")
	fr:Center()
	local category_label = DankUI.CreateLabel(fr, "Category:", "dank_ui.small")
	category_label:SetPos(10, 42)
	local category = vgui.Create("DComboBox", fr)
	category:SetSize(220, 30)
	category:SetPos(category_label.x + category_label:GetWide() + 10, 35)
	category:SetFont("dank_ui.small")
	category:SetSortItems(false)
	category:AddChoice("All", "all", true)
	for id in SortedPairs(Logs.Types) do
		category:AddChoice(string.upper(string.sub(id, 1, 1)) .. string.sub(id, 2), id)
	end
	local events_scroll = vgui.Create("dank_ui.scroll", fr)
	events_scroll:SetSize(fr:GetWide(), fr:GetTall() - 75)
	events_scroll:SetPos(0, 75)
	Logs.RequestPlayerData(net.ReadString(), function(data)
		if !IsValid(fr) then return end
		local function DrawEvents(selected_category)
			events_scroll:Reset()
			events_scroll.Count = nil
			for k, v in SortedPairsByMemberValue(data, "date_sort", true) do
				if v.command && Logs.SAOnlyCommands[v.command] && !LocalPlayer():IsSeniorAdmin() then continue end
				local info = Logs.Types[v.event] || Logs.FindParentLogType(v.event)
				if !info then
					print("NO LOG TYPE ", v.event)
					return
				end
				if selected_category == "all" || info == Logs.Types[selected_category] then
					local pnl = CreateLogRow(k, v, info, events_scroll)
					events_scroll:AddItem(pnl)
				end
			end
			if !events_scroll.Count then
				local empty = DankUI.CreateLabel(events_scroll, "No events in this category.", "dank_ui.small")
				events_scroll:AddItem(empty)
			end
		end
		category.OnSelect = function(s, index, value, id)
			DrawEvents(id)
		end
		local _, selected_category = category:GetSelected()
		DrawEvents(selected_category)
	end)
end)

local function Menu()
	local fr = vgui.Create("dank_ui.frame")
	fr:SetSize(ScrW() * 0.95, ScrH() * 0.95)
	fr.OnClose = function()
	end
	fr.cache = {}
	fr:SetTitle("Logs")
	fr:Center()

	local m = vgui.Create("token.menu", fr)
	m:SetSize(fr:GetWide(), fr:GetTall() - 30)
	m:SetPos(0, 30)
	m:SetLastPage(LAST_PAGE)
	local pnl = vgui.Create("DPanel", m)
	pnl.Page = 1
	m:AddPage("players", pnl, function(s)
		fr.cache["players"] = {}
		local scroll = vgui.Create("dank_ui.scroll", s)
		scroll:SetPos(0, 5)
		scroll:SetSize(s:GetWide(), s:GetTall() - 5)
		scroll:SetPadding(5)
		DrawPlayers(s, scroll)
	end)
	for id, info in SortedPairs(Logs.Types) do
		local pnl = vgui.Create("DPanel", m)
		pnl.Page = 1
		pnl.FetchData = function(pnl, id, info)
			if info.client_data then
				DrawData(pnl, id, info, Logs.Cache[id], fr)
			elseif fr.cache[id][pnl.Page] then
				DrawData(pnl, id, info, fr.cache[id][pnl.Page], fr)
			else
				Logs.RequestData(id, pnl.Page, function(data)
					fr.cache[id][pnl.Page] = data
					DrawData(pnl, id, info, data, fr)
				end)
			end
		end
		fr.cache[id] = {}
		m:AddPage(id, pnl, function(pnl)
			pnl:FetchData(id, info)
		end)
	end
	pnl:SetVisible(true)
end
net.Receive("Logs", Menu)
if Cloud.TestMode then
	concommand.Add("_logs", Menu)
end
