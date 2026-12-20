-- oink.industries
-- lua source: gamemodes/darkrp/gamemode/modules/police/cl_loadout.lua
local function CountTrees(tree_data)
	local count = 0
	for k, v in pairs(tree_data) do
		if v.tree then
			count = count + 1
		end
	end
	return count
end

local button_w, button_h = 100, 50
local spacing = 10
local line_thickness = 1
local line_colour = Color(200, 200, 200, 60)

local hidden = {}

local function DrawTreePanel(pnl, tree_data, last_pos, branch)
	local total_tree_count = CountTrees(tree_data)
	local singles = #tree_data - total_tree_count
	local spacing = (pnl:GetWide() - (25 * total_tree_count)) / 3
	local tree_count = 0
	local first_pos = last_pos
	local line = vgui.Create("DPanel", pnl)
	line:SetSize(line_thickness, (singles + 1)*(button_h + 5) - (branch && 2.5 || button_h))
	line:SetPos(last_pos.x + button_w / 2 - line:GetWide() / 2, last_pos.y - (branch && 2.5 || -button_h))
	line:SetAlpha(0)
	table.insert(hidden, line)
	line.Paint = function(s, w, h)
		draw.RoundedBox(0, 0, 0, w, h, line_colour)
	end
	for k, v in SortedPairs(tree_data) do
		local x, y = last_pos.x, last_pos.y + button_h + 5
		if v.tree then
			x = tree_count == 0 && first_pos.x - button_w / 2 - 2.5 || first_pos.x + button_w / 2 + 2.5
			y = tree_count == 0 && y || last_pos.y

			if tree_count == 0 then
				local line = vgui.Create("DPanel", pnl)
				line:SetSize(button_w + 5, line_thickness)
				line:SetPos(x + button_w / 2, last_pos.y + button_h + 2.5)
				line:SetAlpha(0)
				line.Paint = function(s, w, h)
					draw.RoundedBox(0, 0, 0, w, h, line_colour)
				end
				table.insert(hidden, line)
			end
			tree_count = tree_count + 1

			DrawTreePanel(pnl, v.tree, {x=x, y=y}, true)
		end

		local name = vgui.Create("DButton", pnl)
		name:SetSize(button_w, button_h)
		name:SetText(v.name)
		name:SetPos(x, y)
		name:SetAlpha(0)
		table.insert(hidden, name)

		last_pos = {x=x, y=y}
	end
end

local function TreePanel(pnl, job)
	local x, y = button_w / 2 + 20, 30
	for name, tree_data in pairs(CP.Trees[job]) do
		local main = vgui.Create("DButton", pnl)
		main:SetSize(button_w, button_h)
		main:SetText(name)
		main:SetPos(x, y)
		main:SetAlpha(0)
		table.insert(hidden, main)
		DrawTreePanel(pnl, tree_data, {x=x, y=y})
		x = x + button_w * 2 + 20
		y = 30
	end
	for k, v in pairs(hidden) do
		v:AlphaTo(255, 1.75)
	end
	table.Empty(hidden)
end

local function Menu()
	local minutes, points, level = net.ReadUInt(20), net.ReadUInt(7), net.ReadUInt(7)
	local fr = vgui.Create("dank_ui.frame")
	fr:SetSize(ScrW() * 0.7, ScrH() * 0.7)
	fr:SetTitle("CP - " .. points .. " Points")
	fr:Center()
	button_w, button_h = fr:GetWide() * 0.08, fr:GetTall() * 0.04

	local trees = vgui.Create("DPanel", fr)
	local num_of_buttons = 6
	local offset = 25
	trees:SetSize(offset + (button_w * num_of_buttons) + (num_of_buttons * spacing), fr:GetTall() * 0.75)
	trees:SetPos(0, 30)

	local preview = vgui.Create("DPanel", fr)
	preview:SetSize(fr:GetWide() - trees:GetWide() + 1, fr:GetTall() * 0.8)
	preview:SetPos(trees.x + trees:GetWide() - 1, trees.y)

	local image_w = preview:GetWide() - 30

	local image_bg = vgui.Create("DPanel", preview)
	image_bg:SetSize(image_w, image_w * 0.8)
	image_bg:SetPos(15, preview:GetTall() - image_bg:GetTall() - 10)

	local image = vgui.Create("DModelPanel", image_bg)
	image:SetModel("models/Gibs/HGIBS.mdl")
	image:SetSize(image_bg:GetSize())
	image:SetLookAt(Vector(20, 20, 20))
	image:SetFOV(10)

	local unlock = vgui.Create("DButton", fr)
	unlock:SetText("Unlock [5 points]")
	unlock:SetSize(preview:GetWide() - 20, 50)
	unlock.Style = function(self, w, h, col)
		DankUI.Element.MovingGradient(self, w, h, DankUI.CloudBlueFaint, 0.1, 0.5, false, true)
	end

	local title = DankUI.CreateLabel(preview, "Boobzka", "dank_ui.medium")
	title:SetPos(preview:GetWide() / 2 - title:GetWide() / 2, 5)

	local divider = vgui.Create("dank_ui.divider", preview)
	divider:SetPos(10, title.y + title:GetTall() + 5)

	local str = "This is a mock description. Boobs are welcomed on cloud gaming, male or female. We don't judge."
	local wrapped = D3A.WordWrap("dank_ui.20", str, preview:GetWide() - 20)
	local desc = DankUI.CreateLabel(preview, table.concat(wrapped, "\n"), "dank_ui.20")
	desc:SetPos(10, divider.y + divider:GetTall() + 5)
	
	local level_title = DankUI.CreateLabel(fr, "Level", "dank_ui.20")
	level_title:SetPos(10, fr:GetTall() - level_title:GetTall() - 10)

	local current = DankUI.CreateLabel(fr, "Current", "dank_ui.20")
	current:SetPos(level_title.x, level_title.y - level_title:GetTall() - 2.5)

	local minutes_progress = CP.GetLevelProgress(minutes, level)
	local goal = CP.GetMinutesToLevel(level + 1)

	local level_bar = vgui.Create("DPanel", fr)
	level_bar:SetSize(trees:GetWide() - current:GetWide() - 30, 20)
	level_bar:SetPos(current.x + current:GetWide() + 10, current.y + (current:GetTall() / 2 - level_bar:GetTall() / 2))
	level_bar.Paint = function(s, w, h)
		draw.RoundedBox(8, 0, 0, w, h, Color(50, 50, 50, 220))
		draw.RoundedBox(8, 0, 0, w / (goal/minutes_progress), h, Color(50, 255, 50, 220))
	end

	local current_level = DankUI.CreateLabel(fr, level, "dank_ui.medium")
	current_level:SetPos(level_bar.x, level_title.y + (level_title:GetTall() / 2 - current_level:GetTall() / 2))

	local progress = DankUI.CreateLabel(fr, minutes_progress .. "/" .. goal, "dank_ui.20")
	progress:SetPos(level_bar.x + level_bar:GetWide() - progress:GetWide(), current_level.y)

	local options = vgui.Create("DPanel", fr)
	options:SetSize(trees:GetWide(), fr:GetTall() - (current.y + 12))
	options:SetPos(trees.x, trees.y + trees:GetTall() - 1)

	local count = 0
	local btn_w = ((options:GetWide() - 20) / CP.TotalJobs)
	local btns = {}
	for k, v in pairs(CP.Trees) do
		local btn = vgui.Create("DButton", options)
		btn:SetSize(btn_w, options:GetTall() - 10)
		btn:SetPos(5 + (count * (5 +btn_w)), 5)
		btn:SetText(team.GetName(k))
		btn.DoClick = function()
			for k, v in pairs(trees:GetChildren()) do
				if IsValid(v) then
					v:AlphaTo(0, 0.5, 0, function()
						v:Remove()
					end)
				end
			end
			for k, v in pairs(btns) do
				v.Style = nil
			end
			btn.Style = function(self, w, h, col)
				DankUI.Element.MovingGradient(self, w, h, DankUI.CloudBlueFaint, 0.25, 0.75, false, false, true, true)
			end
			timer.Simple(0.5, function()
				TreePanel(trees, k)
			end)
		end
		if count == 0 then
			btn.Style = function(self, w, h, col)
				DankUI.Element.MovingGradient(self, w, h, DankUI.CloudBlueFaint, 0.25, 0.75, false, false, true, true)
			end
		end
		count = count + 1
		table.insert(btns, btn)
	end

	preview:SetHeight((current.y - current:GetTall()) - 15)
	unlock:SetPos(preview.x + 10, current.y + current:GetTall() - unlock:GetTall() / 2)

	TreePanel(trees, TEAM_SWAT)
end
net.Receive("CP.Menu", Menu)
