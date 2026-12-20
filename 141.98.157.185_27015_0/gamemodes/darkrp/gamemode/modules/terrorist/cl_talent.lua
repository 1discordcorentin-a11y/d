-- oink.industries
-- lua source: gamemodes/darkrp/gamemode/modules/terrorist/cl_talent.lua
local function ApplyInfo(tip, id, talent, data)
	for k, v in pairs(tip:GetChildren()) do
		if IsValid(v) then
			v:Remove()
		end
	end
	local current_tier = data[id] && data[id][2] || 0
	local previous_tier_goal = current_tier > 0 && talent.progress.tiers[current_tier]
	local title = DankUI.CreateLabel(tip, talent.title .. " | Tier " .. current_tier, "dank_ui.20")
	title:SetPos(tip:GetWide() / 2 - title:GetWide() / 2, 5)
	local desc = DankUI.CreateLabel(tip, talent.desc, "dank_ui.small")
	desc:SetPos(tip:GetWide() / 2 - desc:GetWide() / 2, title.y + title:GetTall() - 2.5)
	local divider = vgui.Create("dank_ui.divider", tip)
	divider:SetPos(5, desc.y + desc:GetTall() + 2.5)
	local str = ""
	for k, v in pairs(talent.tiers) do
		local percent
		if talent.increment then
			if (talent.tiers[1] < 1 && talent.tiers[1] * 100 > talent.increment) then
				percent = talent.tiers[k] * 100
			else
				percent = k * talent.increment
			end	
		elseif talent.format then
			percent = talent.format(v)
		else
			percent = math.Round(((v - talent.baseNum) / talent.baseNum) * 100, 1)
		end
		str = str .. "Tier: " .. k .. " | " .. (math.abs(percent) .. "%")
		if k != #talent.tiers then
			str = str .. "\n"
		end
	end
	local tiers = DankUI.CreateLabel(tip, str, "dank_ui.20")
	tiers:SetPos(tip:GetWide() / 2 - tiers:GetWide() / 2, divider.y + divider:GetTall() + 2.5)
	local divider = vgui.Create("dank_ui.divider", tip)
	divider:SetPos(5, tiers.y + tiers:GetTall())
	local challenge = DankUI.CreateLabel(tip, talent.progress.name, "dank_ui.small")
	title:SetPos(tip:GetWide() / 2 - title:GetWide() / 2, 5)
	challenge:SetPos(5, divider.y + divider:GetTall() + 2.5)
	local isMaxTier = current_tier >= #talent.progress.tiers
	local goal = talent.progress.tiers[isMaxTier && current_tier || current_tier + 1]
	local progress = data[id] && data[id][1] || 0
	if previous_tier_goal then
		if isMaxTier && progress == goal then
			goal = goal
			progress = goal
		else
			goal = goal - previous_tier_goal
			progress = progress - previous_tier_goal
		end
	end
	local goalStr, goalProgressStr = goal, progress 
    if talent.progress.goalFormat then
        goalStr = talent.progress.goalFormat(goal)
        goalProgressStr = talent.progress.goalFormat(progress)
    end
	local level_bar = vgui.Create("DPanel", tip)
	level_bar:SetSize(tip:GetWide() - 10, 20)
	level_bar:SetPos(5, challenge.y + challenge:GetTall() + 2.5)
	level_bar.Paint = function(s, w, h)
		draw.RoundedBox(8, 0, 0, w, h, Color(50, 50, 50, 220))
		draw.RoundedBox(8, 0, 0, w / (goal/progress), h, Color(50, 255, 50, 220))
	end
	local prog = DankUI.CreateLabel(tip, goalProgressStr .. "/" .. goalStr, "dank_ui.small")
	prog:SetPos(5, level_bar.y + level_bar:GetTall() + 2.5)
	local tier = DankUI.CreateLabel(tip, "Tier " .. (isMaxTier && current_tier || current_tier + 1), "dank_ui.small")
	tier:SetPos(tip:GetWide() - tier:GetWide() - 5, prog.y)
	tip:SetTall(tier.y + tier:GetTall() + 2.5)
end

local function OpenUI()
	local talents = net.ReadTable()
	local progress = net.ReadTable()
	local fr = vgui.Create("dank_ui.frame")
	fr:SetSize(720, 500)
	fr:Center()
	local total_talent = Terrorist.CalculateTalentValue(talents)
	fr:SetTitle("Terrorist Talents (" .. total_talent .. "/" .. Terrorist.MaxTalent .. ")")
	fr.tool_tip = vgui.Create("DPanel")
	fr.tool_tip:SetSkin("dank_ui")
	fr.tool_tip:SetVisible(false)
	fr.tool_tip.Paint = function(s, w, h)
		DankUI.DrawOutlinedRect(0, 0, w, h, 255)
	end
	fr.tool_tip:SetSize(300, 200)
	fr.OnRemove = function()
		fr.tool_tip:Remove()
	end
	fr.tool_tip.OnFocusChanged = function(s, gained)
		if !gained then
			timer.Simple(0, function()
				if !fr.tool_tip:HasFocus() then
					fr.tool_tip:MakePopup()
				end
			end)
		end
	end
	
	local tbl = vgui.Create("dank_ui.item_table", fr)
	tbl:SetPos(0, 30)
	tbl:SetSize(fr:GetWide(), fr:GetTall() - 30)
	tbl:SetItemsPerRow(3)
	tbl:SetRowHeight(75)


	local menu

	local pnls = {}
	for k, v in pairs(Terrorist.Talents) do
		local is_unlocked = progress && progress[k] && progress[k][2] > 0
		local pnl = vgui.Create("DPanel", tbl)
		pnl:SetSize(tbl:GetWide() / tbl.items_per_row, tbl.height)
		pnl.OnCursorEntered = function()
			if IsValid(menu) then return end
			pnl:SetCursor("hand")
			fr.tool_tip:SetVisible(true)
			fr.tool_tip:MakePopup()
			fr.tool_tip:SetMouseInputEnabled(false)
			ApplyInfo(fr.tool_tip, k, v, progress)
		end
		pnl.Paint = function(s, w, h)
			if talents[k] then
				draw.RoundedBox(0, 0, 0, w, h, Color(50, 100, 50, 50))
			end
			DankUI.DrawOutlinedRect(0, 0, w, h, 150)
		end
		pnl.OnCursorExited = function()
			fr.tool_tip:SetVisible(false)
		end
		pnl.OnCursorMoved = function()
			local x, y = gui.MousePos()
			fr.tool_tip:SetPos( x, y - fr.tool_tip:GetTall() )
		end
		pnl.OnMousePressed = function()
			if is_unlocked then
				fr.tool_tip:SetVisible(false)
				menu = DermaMenu()
				menu:AddOption(talents[k] && "Unequip" || "Equip", function()
					if !talents[k] && total_talent >= Terrorist.MaxTalent then
						DarkRP.NotifyWithName("You have reached your max talent value. Please un-equip a talent to equip a new one.", "Terrorist")
						return
					end
					RunConsoleCommand("_equip_talent", k)
					if talents[k] then
						talents[k] = nil
					else
						talents[k] = true
					end
					total_talent = Terrorist.CalculateTalentValue(talents)
					fr:SetTitle("Terrorist Talents (" .. total_talent .. "/" .. Terrorist.MaxTalent .. ")")
				end)
				menu:Open()
			end
		end
		
		local icon = vgui.Create("DPanel", pnl)
		icon:SetSize(tbl.height, tbl.height)
		icon.Paint = function(s, w, h)
			draw.WebImage(v.icon, 0, 0, w, h, color_white)
		end
		local lbl = DankUI.CreateLabel(pnl, v.title, "dank_ui.20")
		local space_taken= (icon.x + icon:GetWide())
		lbl:SetPos(space_taken + (pnl:GetWide() - space_taken) / 2 - lbl:GetWide() / 2, tbl.height / 2 - lbl:GetTall() / 2)
		table.insert(pnls, pnl)
	end
	tbl:AddItems(pnls)
end
net.Receive("Terrorist.Menu", OpenUI)
