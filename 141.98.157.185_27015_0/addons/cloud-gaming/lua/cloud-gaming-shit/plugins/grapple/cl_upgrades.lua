-- oink.industries
-- lua source: addons/cloud-gaming/lua/cloud-gaming-shit/plugins/grapple/cl_upgrades.lua
local Grapple = Cloud.Grapple
local lockedText = Color(150, 150, 150, 220)
local menu

local function paintRow(_, w, h)
	draw.RoundedBox(0, 0, 0, w, h, DankUI.Panel)
	surface.SetDrawColor(DankUI.Outline)
	surface.DrawOutlinedRect(0, 0, w, h)
end

local function timeLeft(seconds)
	seconds = math.max(0, math.floor(seconds))
	local days, hours, minutes = math.floor(seconds / 86400), math.floor(seconds % 86400 / 3600), math.floor(seconds % 3600 / 60)
	if days > 0 then return days .. "d " .. hours .. "h" end
	if hours > 0 then return hours .. "h " .. minutes .. "m" end
	return math.max(1, minutes) .. "m"
end

local function needsText(upgrade)
	local names = {}
	for _, id in ipairs(upgrade.requires || {}) do
		for _, other in ipairs(Grapple.Upgrades) do
			if other.id == id then
				table.insert(names, other.name)
			end
		end
	end
	return "Locked: needs " .. table.concat(names, " and ") .. " active"
end

local function requirementsActive(upgrade, byId)
	for _, id in ipairs(upgrade.requires || {}) do
		if !byId[id] || byId[id].expiresAt <= CurTime() then return false end
	end
	return true
end

local function addRow(list, upgrade, state, byId)
	local row = vgui.Create("DPanel", list)
	row:SetSize(list:GetWide(), 34 + #upgrade.tasks * 22 + 30)
	row.Paint = paintRow
	local title = DankUI.CreateLabel(row, upgrade.name, "dank_ui.20")
	title:SetPos(10, 5)
	local status = DankUI.CreateLabel(row, "", "dank_ui.small")
	status:SetPos(20 + title:GetWide(), 11)
	local desc = DankUI.CreateLabel(row, upgrade.desc, "dank_ui.small")
	desc:SetPos(10, 34)
	for i, task in ipairs(upgrade.tasks) do
		local done = state.progress[i] >= task.goal
		local line = DankUI.CreateLabel(row, (done && "Done: " || "") .. task.name .. " " .. state.progress[i] .. "/" .. task.goal, "dank_ui.small")
		line:SetPos(20, 34 + i * 22)
		line:SetTextColor(done && DankUI.CloudBlue || DankUI.TextColor)
	end
	local needs = upgrade.requires && needsText(upgrade)
	row.Think = function()
		local left = state.expiresAt - CurTime()
		status:SetText(left > 0 && "Active: " .. timeLeft(left) .. " left" || needs && !requirementsActive(upgrade, byId) && needs || "Locked: finish the list below")
		status:SetTextColor(left > 0 && DankUI.CloudBlue || lockedText)
		status:SizeToContents()
	end
	list:AddItem(row)
end

function Grapple.OpenMenu(states)
	if IsValid(menu) then
		menu:Remove()
	end
	local frame = vgui.Create("dank_ui.frame")
	menu = frame
	local height = 50
	for _, upgrade in ipairs(Grapple.Upgrades) do
		height = height + 34 + #upgrade.tasks * 22 + 30 + 3
	end
	frame:SetSize(640, height)
	frame:Center()
	frame:SetTitle("Grapple Upgrades")
	local list = vgui.Create("dank_ui.scroll", frame)
	list:SetPos(10, 37)
	list:SetSize(frame:GetWide() - 20, frame:GetTall() - 47)
	list:SetSpacing(3)
	local byId = {}
	for i, upgrade in ipairs(Grapple.Upgrades) do
		byId[upgrade.id] = states[i]
	end
	for i, upgrade in ipairs(Grapple.Upgrades) do
		addRow(list, upgrade, states[i], byId)
	end
end

function Grapple.RequestMenu()
	net.Start("Grapple.Upgrades.Request")
	net.SendToServer()
end

net.Receive("Grapple.Upgrades.Menu", function()
	local states = {}
	for i, upgrade in ipairs(Grapple.Upgrades) do
		local state = {expiresAt = CurTime() + net.ReadUInt(20), progress = {}}
		for j in ipairs(upgrade.tasks) do
			state.progress[j] = net.ReadUInt(16)
		end
		states[i] = state
	end
	Grapple.OpenMenu(states)
end)

