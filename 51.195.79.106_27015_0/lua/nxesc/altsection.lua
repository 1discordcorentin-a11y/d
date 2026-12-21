-- oink.industries
-- lua source: lua/nxesc/altsection.lua
include("hostname.lua")
include("discord.lua")
include("news.lua")
include("servers.lua")

local paddingOffset = yscale(24)

local PANEL = {}

local white = Color(200, 200, 200, 200)

function PANEL:Init()
	self:DockPadding(0, 0, 0, 50)

	local branding = self:Add("EditablePanel")
	branding:Dock(TOP)
	--branding:SetTall(nearestPowerOfTwo(yscale(128)))
	branding:SetTall(yscale(128))
	branding:DockMargin(0, 0, 0, paddingOffset)

	self.hostname = branding:Add("NxEscHostname")
	self.hostname:Dock(FILL)

	--[[
	self.discord = self:Add("NxEscDiscord")
	self.discord:Dock(TOP)
	self.discord:SetTall(290)
	self.discord:DockMargin(0, 0, 0, paddingOffset)
	]]

	self.news = self:Add("NxEscNews")
	self.news:Dock(TOP)
	self.news:SetTall(yscale(290))
	self.news:DockMargin(0, 0, yscale(10) + SmallMargin, paddingOffset)

	self.servers = self:Add("NxEscServers")
	self.servers:Dock(FILL)
end

function PANEL:Paint(w, h)
	--surface.SetDrawColor(Color(255, 0, 0))
	--surface.DrawOutlinedRect(0, 0, w, h)
end

function PANEL:PerformLayout(w, h)
	--self.news:SetTall(290/960 * w)
	--self.discord:SetTall(yscale(64))
	--self.news:SetTall(yscale(290))
	self.servers:InvalidateLayout(true)
end

derma.DefineControl("NxEscAltSection", "", PANEL, "EditablePanel")
