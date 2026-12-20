-- oink.industries
-- lua source: gamemodes/darkrp/gamemode/modules/terrorist/cl_mission.lua
local function ApplyInfo(tip, id, mission)
	for k, v in pairs(tip:GetChildren()) do
		if IsValid(v) then
			v:Remove()
		end
	end
	local title = DankUI.CreateLabel(tip, mission.name, "dank_ui.20")
	title:SetPos(tip:GetWide() / 2 - title:GetWide() / 2, 5)
	local divider = vgui.Create("dank_ui.divider", tip)
	divider:SetPos(5, title.y + title:GetTall() + 2.5)
	local wrap = DankUI.WordWrap("dank_ui.small", mission.desc, tip:GetWide())
    local wrapped_desc = table.concat(wrap, "\n")
	wrapped_desc = wrapped_desc:sub(1, -2)
	local desc = DankUI.CreateLabel(tip, wrapped_desc, "dank_ui.small")
	desc:SetPos(5, divider.y + divider:GetTall())
	local reward = mission.reward_each && (DarkRP.formatMoney(mission.difficulty * mission.reward_each) .. " X successes each.") || (DarkRP.formatMoney(mission.difficulty * 50000) .. " split.")
	local str = "Required terrorists: " .. mission.required .. "\nDifficulty: " .. mission.difficulty .. "\nReward: " .. reward
	if mission.supplies then
		str = str .. "\nSupply Runs: " .. mission.supplies
	end
	local required = DankUI.CreateLabel(tip, str, "dank_ui.small")
	required:SetPos(5, tip:GetTall() - required:GetTall() - 2.5)
end

local function Menu()
	local fr = vgui.Create("dank_ui.frame")
	fr:SetSize(350, 450)
	fr:Center()
	fr:SetTitle("Missions")
	fr.tool_tip = vgui.Create("DPanel")
	fr.tool_tip:SetSkin("dank_ui")
	fr.tool_tip:SetVisible(false)
	fr.tool_tip.Paint = function(s, w, h)
		DankUI.DrawOutlinedRect(0, 0, w, h, 255)
	end
	fr.tool_tip:SetSize(260, 220)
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

	local scroll = vgui.Create("dank_ui.scroll", fr)
	scroll:SetSize(fr:GetWide(), fr:GetTall() - 30)
	scroll:SetPos(0, 30)
	
	for k, v in pairs(Terrorist.Missions) do
		local btn = vgui.Create("DButton", scroll)
		btn:SetSize(scroll:GetWide(), 40)
		btn:SetText(v.name)
		btn.DoClick = function()
			RunConsoleCommand("start_mission", k)
		end
		btn.OnCursorEntered = function()
			if IsValid(menu) then return end
			btn:SetCursor("hand")
			fr.tool_tip:SetVisible(true)
			fr.tool_tip:MakePopup()
			fr.tool_tip:SetMouseInputEnabled(false)
			ApplyInfo(fr.tool_tip, k, v)
		end
		btn.OnCursorExited = function()
			fr.tool_tip:SetVisible(false)
		end
		btn.OnCursorMoved = function()
			local x, y = gui.MousePos()
			fr.tool_tip:SetPos( x, y - fr.tool_tip:GetTall() )
		end
		scroll:AddItem(btn)
	end
end
net.Receive("Terrorist.Missions", Menu)
