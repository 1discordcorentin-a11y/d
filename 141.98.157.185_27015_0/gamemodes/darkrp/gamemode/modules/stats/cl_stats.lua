-- oink.industries
-- lua source: gamemodes/darkrp/gamemode/modules/stats/cl_stats.lua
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
end

local function BuildPage(panel, data)
	local icon = vgui.Create("DPanel", panel)
	icon:SetSize(120, 120)
	icon.Paint = function(s, w, h)
		draw.WebImage(Stats.RANK_ICON_URL .. data.rank .. ".png", 0, 0, w, h, color_white)
	end

	local name = DankUI.CreateLabel(panel, data.name, "dank_ui.medium")
	local rank = DankUI.CreateLabel(panel, "Highest rank: " .. data.rank, "dank_ui.20")

	local scroll = vgui.Create("dank_ui.scroll", panel)
	AddRow(scroll, "Playtime", data.playtime)
	AddRow(scroll, "Turf kills", string.Comma(data.turf_kills))
	AddRow(scroll, "Kills", string.Comma(data.kills))
	AddRow(scroll, "Deaths", string.Comma(data.deaths))

	panel.PerformLayout = function(s, w, h)
		icon:SetPos(10, 10)

		name:SizeToContents()
		name:SetWide(name:GetWide() + 1)
		name:SetPos(icon.x + icon:GetWide() + 15, 25)

		rank:SizeToContents()
		rank:SetWide(rank:GetWide() + 1)
		rank:SetPos(name.x, name.y + name:GetTall() + 6)

		scroll:SetPos(10, icon.y + icon:GetTall() + 15)
		scroll:SetSize(w - 20, h - scroll.y - 10)
	end
end

net.Receive("Stats.Menu", function()
	local data = {
		name = net.ReadString(),
		playtime = net.ReadString(),
		turf_kills = net.ReadUInt(32),
		kills = net.ReadUInt(32),
		deaths = net.ReadUInt(32),
		rank = net.ReadString(),
	}

	if IsValid(Stats.Frame) then
		Stats.Frame:Remove()
	end

	local fr = vgui.Create("dank_ui.top_menu")
	Stats.Frame = fr
	fr:SetSize(math.Clamp(ScrW() * 0.35, 420, 640), math.Clamp(ScrH() * 0.45, 340, 520))
	fr:Center()
	fr:SetTitle("Stats")
	fr:SetLastPage("Stats")

	local panel = vgui.Create("DPanel", fr)
	panel:SetSkin("material_dark")
	fr:AddPage("Stats", panel)
	BuildPage(panel, data)
end)

if IsValid(Stats.Frame) then
	Stats.Frame:Remove()
	Stats.Frame = nil
end

