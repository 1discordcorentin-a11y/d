-- oink.industries
-- lua source: gamemodes/darkrp/gamemode/modules/gangs/recruitment/cl_listing.lua
local callback
local function FetchStats(gang_id, cback)
	net.Start("Gangs.Stats")
		net.WriteUInt(gang_id, 13)
	net.SendToServer()
	callback = cback
end

net.Receive("Gangs.Stats", function()
	if net.ReadBit() == 1 then
		if callback then callback(net.ReadTable()) end
	else
		if callback then callback() end
	end
end)

local function StatsMenu(data, stats)
	local fr = vgui.Create("dank_ui.frame")
	fr:SetSize(ScrW() * 0.4, ScrH() * 0.6)
	fr:SetTitle(data.name .. " Stats")
	fr:Center()

	local scroll = vgui.Create("dank_ui.scroll", fr)
	scroll:SetSize(fr:GetWide(), fr:GetTall() - 30)
	scroll:SetPos(0, 30)
	
	local layout = vgui.Create("DIconLayout", scroll)
	layout:SetSize(scroll:GetWide() - 20, scroll:GetTall() - 20)
	layout:SetPos(12, 10)
	layout:SetSpaceX(5)
	layout:SetSpaceY(5)

	for k, v in pairs(stats) do
		local pnl = layout:Add("DPanel")
		pnl:SetSize(layout:GetWide() / 2 - 5, fr:GetTall() * 0.1)

		local name = DankUI.CreateLabel(pnl, k, "dank_ui.20")
		name:SetPos(5, pnl:GetTall() / 2 - name:GetTall() / 2)

		local value = DankUI.CreateLabel(pnl, v, "dank_ui.20")
		value:SetPos(pnl:GetWide() - value:GetWide() - 5, pnl:GetTall() / 2 - value:GetTall() / 2)
	end
end

local function GangPanel(data, scroll, hack)
	local pnl = vgui.Create("DPanel", scroll)

	if !hack then
		scroll:AddItem(pnl)
	else
		pnl:SetWide(scroll:GetWide())
	end

	pnl:SetHeight(130)

	local name = DankUI.CreateLabel(pnl, data.name, "dank_ui.medium")
	name:SetPos(pnl:GetWide() / 2 - name:GetWide() / 2, 5)

	local lvl = DankUI.CreateLabel(pnl, "Level "..data.level .. " - " .. "Prestige " .. data.prestige, "dank_ui.20")
	lvl:SetPos(pnl:GetWide() / 2 - lvl:GetWide() / 2, name.y + name:GetTall())

	local msg = DankUI.CreateLabel(pnl, data.message, "dank_ui.small")
	msg:SetPos(pnl:GetWide() / 2 - msg:GetWide() / 2, lvl.y + name:GetTall())

	if !hack then
		local stats = vgui.Create("DButton", pnl)
		stats:SetSize(pnl:GetWide() / 2 - 15, 30)
		stats:SetPos(10, msg.y + msg:GetTall() + 7.5)
		stats:SetText('Stats')
		stats.DoClick = function()
			FetchStats(data.gang_id, function(stats_data)
				if stats_data then
					stats_data["Level"] = data.level
					stats_data["Prestige"] = data.prestige

					StatsMenu(data, stats_data)
				else
					stats:SetEnabled(false)
					stats:SetText("Gang Offline")
				end
			end)
		end

		local join = vgui.Create("DButton", pnl)
		join:SetSize(stats:GetSize())
		join:SetPos(stats.x + stats:GetWide() + 10, stats.y)

		if data.type == Gangs.Recruitment.INSTANT then
			join:SetText('Join')
			join.DoClick = function()
				RunConsoleCommand("gw_join_from_listing", data.gang_id)
			end
		else
			join:SetText('Request')
			join.DoClick = function()
				RunConsoleCommand("gw_request_from_listing", data.gang_id)
			end
		end
		pnl:SetHeight(stats.y + stats:GetTall() + 10)
	else
		pnl:SetHeight(msg.y + msg:GetTall() + 10)
	end
	return pnl:GetTall()
end
Gangs.Recruitment.CreatePanel = GangPanel

local scroll
local page, nav
local current_page_num
local function Menu()
	local page_num = net.ReadUInt(3)
	current_page_num = page_num

	local tbl = net.ReadTable()

	if !IsValid(scroll) then
		local fr = vgui.Create("dank_ui.frame")
		fr:SetSize(ScrW() * 0.5, ScrH() * 0.7)
		fr:SetTitle("Gang Recruitment Listings")
		fr:Center()

		nav = vgui.Create("DPanel", fr)
		nav:SetSize(fr:GetWide(), 50)
		nav:SetPos(0, fr:GetTall() - 50)

		page = DankUI.CreateLabel(nav, "Page: "..page_num, "dank_ui.20")
		page:SetPos(5, nav:GetTall() / 2 - page:GetTall() / 2)

		local back = vgui.Create("DButton", nav)
		back:SetSize(50, 50)
		back:SetPos(nav:GetWide() - 100, nav:GetTall() / 2 - back:GetTall() / 2)
		back:SetText("<")
		back.DoClick = function()
			if current_page_num == 1 then return end

			net.Start("Gangs.Listings")	
				net.WriteUInt(current_page_num - 1, 3)
			net.SendToServer()
		end

		local forward = vgui.Create("DButton", nav)
		forward:SetSize(50, 50)
		forward:SetPos(nav:GetWide() - 50, nav:GetTall() / 2 - forward:GetTall() / 2)
		forward:SetText(">")
		forward.DoClick = function()
			net.Start("Gangs.Listings")	
				net.WriteUInt(current_page_num + 1, 3)
			net.SendToServer()
		end

		scroll = vgui.Create("dank_ui.scroll", fr)
		scroll:SetSize(fr:GetWide(), fr:GetTall() - 80)
		scroll:SetPos(0, 30)
	else
		page:SetText("Page: "..page_num)
		page:SetPos(5, nav:GetTall() / 2 - page:GetTall() / 2)

		scroll:Reset()
	end

	for k, v in pairs(tbl) do
		GangPanel(v, scroll)
	end
end
net.Receive("Gangs.Listings", Menu)
