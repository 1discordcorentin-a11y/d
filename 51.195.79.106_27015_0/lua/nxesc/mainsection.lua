-- oink.industries
-- lua source: lua/nxesc/mainsection.lua
include("mainsection_button.lua")
include("social_button.lua")

local paddingOffset = yscale(24)

local PANEL = {}

-- Resume Game

-- Start New Game
-- Find Multiplayer Game

-- Addons
-- Demos
-- Save

-- Options

-- Disconnect
-- Quit

local white = Color(200, 200, 200, 200)

function PANEL:Init()
	local branding = self:Add("EditablePanel")
	branding:Dock(TOP)
	branding:SetTall(yscale(128))
	branding:DockMargin(0, 0, 0, paddingOffset)

	local logo = branding:Add("DImage")
	logo:SetWebIcon("logo184", yscale(128))
	logo:Dock(RIGHT)
	logo:SetSize(yscale(128), yscale(128))

	self.mostWidth = yscale(128)

	for _, t in pairs {
		{Translate("esc.resume"), function() spawnedMenuContainer:Close() end},
		{Translate("esc.shop"), function() spawnedMenuContainer:Close() nxshop.showShop() end},
		{Translate("esc.forum"), function() gui.OpenURL("https://" .. nxui.webHost .. "/forum/") end},

		{"", function() end},

		DarkRP and {Translate("esc.rules"), function() spawnedMenuContainer:Close() DarkRP.openF1Menu() end},
		--{Translate("esc.bans"), function() ray.RunCommand("bans") end},
		--{Translate("esc.find"), function() ray.RunCommand("find") end},
		{Translate("esc.who"), function() ray.RunCommand("who") end},

		{"", function() end},

		--[[
		{"Steam Group", function() gui.OpenURL("https://steamcommunity.com/groups/NxServ") end},
		{"Discord Server", function() gui.OpenURL("https://discord.gg/twJHFR6") end},

		{"", function() end},
		]]

		{Translate("esc.options"), function() gui.ActivateGameUI() RunConsoleCommand("gamemenucommand", "openoptionsdialog") end},

		{"", function() end},

		{Translate("esc.disconnect"), function() RunConsoleCommand("disconnect") end, DarkRP and Translate("esc.disconnect_warn") or nil},
		{Translate("esc.quit"), function() RunConsoleCommand("gamemenucommand", "quit") end, DarkRP and Translate("esc.quit_warn") or nil},
	} do
		if not t then continue end

		local dock = self:Add("EditablePanel")
		--self.dock = dock
		dock:Dock(TOP)

		local b = dock:Add("NxEscMainSectionButton")
		b:Dock(LEFT)
		b:SetText(t[1])
		b:SizeToContents()
		self.mostWidth = math.max(self.mostWidth, b:GetWide())
		b:SetTall(b:GetTall() + 0)
		b.tlpText = t[3]
		dock:SetTall(b:GetTall())
		b.Click = t[2]
	end

	local social = self:Add("EditablePanel")
	social:Dock(TOP)
	social:SetTall(yscale(64))
	social:DockMargin(0, yscale(80), 0, 0)

	for k, network in pairs({
		{"steam", "https://steamcommunity.com/groups/NxServ", "Steam Group"},
		{"discord", "https://" .. nxui.webHost .. "/discord", "Discord Server"},
		--GetConVarString("gmod_language"):lower() == "ru" and {"vk", "https://vk.com/nxserv", "VK Group"},
		{"telegram", "https://t.me/nxserv", "Telegram Channel"},
	}) do
		if not network then
			continue
		end

		local b = social:Add("NxEscSocialButton")
		b:Set(network[1], network[2], network[3])
		b:Dock(LEFT)
		b:SetWide(yscale(64))
		b:DockMargin(0, 0, yscale(15), 0)
	end

	self:SetWide(self.mostWidth)
end

function PANEL:Paint(w, h)
	surface.SetDrawColor(Color(255, 0, 0, 64))
	--surface.DrawRect(0, 0, w, h)
end

function PANEL:PerformLayout(curw, curh)
	self:SetWide(self.mostWidth)
end

derma.DefineControl("NxEscMainSection", "", PANEL, "EditablePanel")

