-- oink.industries
-- lua source: gamemodes/darkrp/gamemode/modules/scoreboard/cl_selected_player.lua
local surface = surface
local color_white = Color(250,250,250)
local red = table.Copy(DankUI.Red)
local PANEL = {}

local cooldown
local function InviteToGang(ply)
	if cooldown and cooldown > CurTime() then return end
	cooldown = CurTime() + 5
	if LocalPlayer():GetGang() and Gangs.Permissions.HasPermission("i") then
		net.Start("Gangs.Invite")
			net.WritePlayer(ply)
		net.SendToServer()
	else
		Gangs.Notify("You do not have permission to do this.")
	end
end

local options = {
	["Copy Steamid"] = function(ply) SetClipboardText(ply:SteamID()) end,
	["Invite To Gang"] = InviteToGang,
	["Steam Profile"] = function(ply) gui.OpenURL( 'http://steamcommunity.com/profiles/' .. ply:SteamID64() .. '/' ) end
}

local infos = {
	["Gang"] = function(ply) return ply:GetGang() and ply:GetGang() or "none" end,
	["Steam Name"] = function(ply) return ply:SteamName() end
}

local admin_options = {
	["Bring"] = function(ply) RunConsoleCommand("cga", "bring", ply:SteamID()) end,
	["Freeze"] = function(ply) RunConsoleCommand("cga", "freeze", ply:SteamID()) end,
	["Goto"] = function(ply) RunConsoleCommand("cga", "goto", ply:SteamID()) end,
	["Kick"] = function(ply) RunConsoleCommand("cga", "kick", ply:SteamID()) end,
	["Cloak Goto"] = function(ply) RunConsoleCommand("cga", "cloak", ply:SteamID()) RunConsoleCommand("cga", "goto", ply:SteamID()) end,
	["View Info"] = function(ply) RunConsoleCommand("cga", "info", ply:SteamID()) end,
	["Spectate"] = function(ply) RunConsoleCommand("cga", "spectate", ply:SteamID()) end,
	["Set Job"] = function(ply)	
		local men = DermaMenu()
		for k,v in pairs(RPExtraTeams) do
			men:AddOption(v.name, function()
				RunConsoleCommand("cga", "setjob", ply:SteamID(), v.command)
			end)
		end
		men:Open()
	end,
}

function PANEL:Init()
	self.Avatar = vgui.Create("AvatarImage", self)

	self.NickName = DankUI.CreateLabel(self, "", "dank_ui.medium")
	self.NickName:SetColor(color_white)
	self.NickName.Paint = function(s)
		draw.SimpleTextOutlined(s:GetText(), s:GetFont(), 0, 0, color_white, nil, nil, 1, color_black)
	end

	self.Rank = DankUI.CreateLabel(self, "", "dank_ui.20")
	self.Rank:SetColor(color_white)
	self.Rank.Paint = function(s)
		draw.SimpleTextOutlined(s:GetText(), s:GetFont(), 0, 0, color_white, nil, nil, 1, color_black)
	end

	self:SetSkin("material_dark")

	self.Divider1 = vgui.Create("dank_ui.divider", self)
	self.Divider2 = vgui.Create("dank_ui.divider", self)
	self.Divider3 = vgui.Create("dank_ui.divider", self)
end

local col = Color(255, 255, 255, 100)
local default_card_url = "http://cloud-gaming.co.uk/darkrp/calling_cards/default.png"
function PANEL:Paint(w, h)
	local duo = Party.DuoPartners[self.Player]
	if self.Player:GetNetVar("card") then
		local url = CallingCards.ByInt[self.Player:GetNetVar("card")]
		draw.WebImage(url, 0, 0, w, 64, col)
	elseif IsValid(duo) then
		draw.WebImage(default_card_url, 0, 0, w, 64, col)
	end
	if IsValid(duo) then
		draw.SimpleTextOutlined("& " .. duo:Nick(), "dank_ui.20", self.NickName.x + self.NickName:GetWide() + 6, self.NickName.y + self.NickName:GetTall() - 2, color_white, TEXT_ALIGN_LEFT, TEXT_ALIGN_BOTTOM, 1, color_black)
	end
end

function PANEL:SetPlayer(ply)
	self.Player = ply
	Party.RequestDuoPartner(ply)
	self.Avatar:SetPlayer(ply, 64)
	self.NickName:SetText(ply:Nick())
	self.NickName:SizeToContents()
	self.Rank:SetText(ply:GetUserGroup())
	self.Rank:SizeToContents()

	if IsValid(self.Options) then self.Options:Remove() end
	if IsValid(self.AchievementsPanel) then self.AchievementsPanel:Remove() end
	if IsValid(self.AchievementsScroll) then self.AchievementsScroll:Remove() end
	if IsValid(self.AdminOptions) then self.AdminOptions:Remove() end

	-- Misc section (infos + options) - direct child, positioned in PerformLayout
	self.Options = vgui.Create("dank_ui.scroll", self)
	self.Options:SetPadding(-1)
	for k, v in pairs(infos) do
		local info = vgui.Create("DPanel", self.Options)
		info:SetHeight(50)
		info.Paint = function(s, w, h)
			DankUI.DrawOutlinedBox(0, 0, w, h, Color(30, 30, 30, 100), DankUI.Outline)
			draw.SimpleText(k .. ": " .. v(ply), "dank_ui.small", w / 2, h / 2, k == "Gang" and red or color_white, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
		end
		self.Options:AddItem(info)
	end
	for k, v in pairs(options) do
		local option = vgui.Create("DButton", self.Options)
		option:SetText(k)
		option:SetHeight(50)
		option.DoClick = function() v(ply) end
		self.Options:AddItem(option)
	end

	-- Achievements section (between misc and admin)
	-- Be defensive: achievements plugin may not be loaded or may not have populated globals yet.
	if Achievements and Achievements.RequestForPlayer and Achievements.All then
		self.AchievementsPanel = vgui.Create("DPanel", self)
		self.AchievementsPanel:SetHeight(36)
		local completionText = ""
		self.AchievementsPanel.Paint = function(s, w, h)
			draw.SimpleText("Achievements", "dank_ui.small", 0, h / 2 - 8, color_white, nil, nil)
			if completionText ~= "" then
				draw.SimpleText(completionText, "dank_ui.small", w, h / 2 - 8, color_white, TEXT_ALIGN_RIGHT, nil)
			end
		end
		self.AchievementsScroll = vgui.Create("dank_ui.scroll", self)
		self.AchievementsScroll:SetPadding(-1)
		self.AchievementsScroll:SetHeight(100)
		local function populateAchievements(data)
			if !IsValid(self.AchievementsScroll) or self.Player != ply then return end
			-- Achievements table might disappear or be partially initialised; guard lookups.
			if not Achievements or not Achievements.All then return end

			local total = 0
			local completed = 0
			for id, ach in pairs(Achievements.All or {}) do
				if not ach then continue end
				total = total + 1
				local progress = data and data[id]
				local done = progress == true or (type(progress) == "number" and ach.goal and progress >= ach.goal)
				if done then
					completed = completed + 1
				end
			end
			completionText = tostring(completed) .. "/" .. tostring(total)

			local canvas = self.AchievementsScroll:GetCanvas()
			if IsValid(canvas) then canvas:Clear(true) end
			local rowH = 65
			local descFont = ScrH() <= 720 and "cg.font.14" or "cg.font.18"
			local descColor = Color(200, 200, 200, 220)
			local descLineH = ScrH() <= 720 and 11 or 13
			local sorted = {}
			for id, progress in pairs(data or {}) do
				local ach = Achievements.All and Achievements.All[id]
				if ach then
					local complete = progress == true or (type(progress) == "number" and ach.goal and progress >= ach.goal)
					local group = 3
					if complete then
						group = 1
					elseif type(progress) == "number" and progress > 0 then
						group = 2
					end
					sorted[#sorted + 1] = { group = group, id = id, ach = ach, progress = progress, complete = complete }
				end
			end
			table.sort(sorted, function(a, b)
				if a.group != b.group then return a.group < b.group end
				local an, bn = a.ach.name or "", b.ach.name or ""
				if an != bn then return an < bn end
				return tostring(a.id) < tostring(b.id)
			end)
			local count = #sorted
			for _, entry in ipairs(sorted) do
				local ach = entry.ach
				local progress = entry.progress
				local complete = entry.complete
				local row = vgui.Create("DPanel", self.AchievementsScroll)
				row:SetHeight(rowH)
				row.Paint = function(s, w, h)
					DankUI.DrawOutlinedBox(0, 0, w, h, Color(30, 30, 30, 100), DankUI.Outline)
					local img = ach.img
					if img then
						surface.SetDrawColor(255, 255, 255, complete and 255 or 120)
						surface.SetMaterial(Material(img)) -- no "smooth" = point sampling, keeps small icons crisp when scaled up
						surface.DrawTexturedRect(4, 6, 32, 32)
					end
					draw.SimpleText(ach.name, "dank_ui.small", 42, 4, color_white, nil, nil)
					local desc = ach.desc or ""
					local textW = math.max(w - 50, 40)
					local yLine = 24
					if desc != "" then
						local lines = DankUI.WordWrap(descFont, desc, textW)
						local shown = 0
						for i = 1, #lines do
							if shown >= 2 then break end
							local line = string.Trim(lines[i] or "")
							if line != "" then
								draw.SimpleText(line, descFont, 42, yLine, descColor, nil, nil)
								yLine = yLine + descLineH
								shown = shown + 1
							end
						end
					end
					local status = complete and "Completed" or (ach.goal and (tostring(progress) .. " / " .. ach.goal) or "")
					draw.SimpleText(status, "dank_ui.small", 42, yLine + 5, complete and Color(100, 255, 100) or color_white, nil, nil)
				end
				self.AchievementsScroll:AddItem(row)
			end
			self.AchievementsScroll:SetHeight(math.min(math.max(count * rowH, 60), 220))
			self.AchievementsScroll:InvalidateLayout(true)
		end
		local cached = Achievements.PlayerData and Achievements.PlayerData[ply]
		if cached then
			populateAchievements(cached)
		else
			Achievements.RequestForPlayer(ply, populateAchievements)
		end
	end

	-- Admin section - direct child, positioned in PerformLayout
	self.AdminOptions = vgui.Create("dank_ui.scroll", self)
	self.AdminOptions:SetPadding(-1)
	if LocalPlayer():IsStaff() then
		for k, v in pairs(admin_options) do
			local option = vgui.Create("DButton", self.AdminOptions)
			option:SetText(k)
			option:SetHeight(45)
			option.DoClick = function() v(ply) end
			self.AdminOptions:AddItem(option)
		end
	end
end

function PANEL:Think()
	if IsValid(self.AdminOptions) and !LocalPlayer():IsStaff() then
		self.AdminOptions:Remove()
	end
	if !IsValid(self.Player) then
		self:SetVisible(false)
		self:GetParent():PerformLayout()
	end
	if !IsValid(self.AdminOptions) and LocalPlayer():IsStaff() then
		self.AdminOptions = vgui.Create("dank_ui.scroll", self)
		self.AdminOptions:SetPadding(-1)
		for k, v in pairs(admin_options) do
			local option = vgui.Create("DButton", self.AdminOptions)
			option:SetText(k)
			option:SetHeight(45)
			option.DoClick = function() v(self.Player) end
			self.AdminOptions:AddItem(option)
		end
	end
end

function PANEL:GetPlayer()
	return self.Player
end

function PANEL:PerformLayout()
	self:SetSize(self:GetWide(), self:GetTall())
	local w = self:GetWide()

	self.Avatar:SetPos(0, 0)
	self.Avatar:SetSize(64, 64)

	self.NickName:SizeToContents()
	self.NickName:SetPos(self.Avatar.x + self.Avatar:GetWide() + 5, 5)

	self.Rank:SetPos(self.NickName.x, self.NickName.y + self.NickName:GetTall() - 5)
	self.Rank:SizeToContents()

	self.Divider1:SetPos(0, self.Avatar.y + self.Avatar:GetTall() + 10)

	-- Misc section
	self.Options:SetPos(0, self.Divider1.y + self.Divider1:GetTall() + 10)
	self.Options:SetSize(w, (table.Count(infos) + table.Count(options)) * 50)

	-- Divider after misc
	self.Divider2:SetPos(0, self.Options.y + self.Options:GetTall() + 10)

	local yNext = self.Divider2.y + self.Divider2:GetTall() + 10

	-- Achievements section (between misc and admin)
	if IsValid(self.AchievementsPanel) and IsValid(self.AchievementsScroll) then
		self.AchievementsPanel:SetPos(0, yNext)
		self.AchievementsPanel:SetSize(w, 36)
		yNext = yNext + 36
		self.AchievementsScroll:SetPos(0, yNext)
		self.AchievementsScroll:SetSize(w, math.min(self.AchievementsScroll:GetTall(), 220))
		self.AchievementsScroll:InvalidateLayout(true)
		yNext = yNext + self.AchievementsScroll:GetTall() + 10
		self.Divider3:SetPos(0, yNext)
		yNext = yNext + self.Divider3:GetTall() + 10
	else
		self.Divider3:SetPos(0, yNext)
		yNext = yNext + self.Divider3:GetTall() + 10
	end

	-- Admin section - takes remaining height
	local heightLeft = self:GetTall() - yNext - 10
	if IsValid(self.AdminOptions) then
		self.AdminOptions:SetPos(0, yNext)
		self.AdminOptions:SetSize(w, math.max(heightLeft, 0))
	end
end
vgui.Register("cgrp.scoreboard.selected", PANEL, "Panel")
