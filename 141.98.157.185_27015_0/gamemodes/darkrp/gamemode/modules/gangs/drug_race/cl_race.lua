-- oink.industries
-- lua source: gamemodes/darkrp/gamemode/modules/gangs/drug_race/cl_race.lua
local own_gang_color = Color(0, 50, 0, 50)

local function AddRow(scroll, label, value, own_gang)
	local row = vgui.Create("DPanel")
	row:SetTall(34)
	row.Paint = function(s, w, h)
		draw.RoundedBox(0, 0, 0, w, h, DankUI.Panel)
		if own_gang then
			draw.RoundedBox(0, 0, 0, w, h, own_gang_color)
		end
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

local function BuildPage(panel, standings)
	local scroll = vgui.Create("dank_ui.scroll", panel)
	if #standings == 0 then
		AddRow(scroll, "No gang has earned anything yet.", "")
	end

	local own_gang = LocalPlayer():GetGang()
	for place, entry in ipairs(standings) do
		AddRow(scroll, place .. ". " .. entry.name, DarkRP.formatMoney(math.floor(entry.total)), entry.name == own_gang)
	end

	panel.PerformLayout = function(s, w, h)
		scroll:SetPos(10, 10)
		scroll:SetSize(w - 20, h - 20)
	end
end

net.Receive("Gangs.DrugRace.Menu", function()
	local standings = {}
	for i = 1, net.ReadUInt(16) do
		standings[i] = {
			name = net.ReadString(),
			total = net.ReadDouble(),
		}
	end

	if IsValid(Gangs._DrugRaceMenu) then
		Gangs._DrugRaceMenu:Remove()
	end

	local fr = vgui.Create("dank_ui.top_menu")
	Gangs._DrugRaceMenu = fr
	fr:SetSize(math.Clamp(ScrW() * 0.35, 420, 640), math.Clamp(ScrH() * 0.45, 340, 520))
	fr:Center()
	fr:SetTitle("Drug Race")
	fr:SetLastPage("Standings")

	local panel = vgui.Create("DPanel", fr)
	panel:SetSkin("material_dark")
	fr:AddPage("Standings", panel)
	BuildPage(panel, standings)
end)

if IsValid(Gangs._DrugRaceMenu) then
	Gangs._DrugRaceMenu:Remove()
	Gangs._DrugRaceMenu = nil
end

