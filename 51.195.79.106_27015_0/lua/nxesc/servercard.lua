-- oink.industries
-- lua source: lua/nxesc/servercard.lua
local PANEL = {}

function PANEL:Init()
	self:SetMouseInputEnabled(false)
	self:Dock(LEFT)
	self:SetWide(yscale(32))
	self:DockMargin(0, 0, yscale(8), 0)

	self.H = yscale(24)

	--self:SetWide(yscale(32))
	--self:SetTall(yscale(24))
end

function PANEL:Paint(w, h)
	if not self.mat then return end

	surface.SetMaterial(self.mat)
	surface.SetDrawColor(color_white)
	surface.DrawTexturedRect(0, (h-self.H)/2, w, w)
end

local flagmats = {
	au = true,
	de = true,
	fr = true,
	gb = true,
	ru = true,
	un = true,
	us = true,
	world = true,
}

function PANEL:Set(region)
	if not flagmats[region] then
		self.mat = flagmats.world
		return
	end

	self.mat = nil
	LoadWebIcon(region, yscale(32), function(success, fn)
		if success and self:IsValid() then
			self.mat = Material("../data/" .. fn)

			if self.mat:IsError() then
				self.mat = nil
			end
		end
	end)
end

derma.DefineControl("NxEscServerFlag", "", PANEL, "EditablePanel")

local PANEL = {}

surface.CreateFont("NxEsc-Servers-Title", {
	font = "Roboto",
	extended = true,
	size = yscale(41),
	weight = 300,
	antialias = true,
})

surface.CreateFont("NxEsc-Servers-Text", {
	font = "Roboto",
	extended = true,
	size = yscale(20),
	weight = 300,
	antialias = true,
})

surface.CreateFont("NxEsc-Servers-Button", {
	font = "Roboto",
	extended = true,
	size = yscale(20),
	weight = 400,
	antialias = true,
})


local white = Color(200, 200, 200, 200)

function PANEL:Init()
	self:SetTall(200, 300)
	self:DockPadding(yscale(10), yscale(5), yscale(10), yscale(5))

	self:SetExpensiveShadow(4, color_black)

	--self.flag = self:Add("DHTML")
	self.flag = self:Add("NxEscServerFlag")


	self.title = self:Add("DLabel")
	self.title:SetFont("NxEsc-Servers-Title")
	self.title:SetContentAlignment(5)
	self.title:Dock(LEFT)
	--self.title:DockMargin(0, 0, 0, yscale(20))
	self.title:SetTextColor(color_white)

	local plContainer = self:Add("EditablePanel")
	plContainer:Dock(FILL)


	self.players = plContainer:Add("DLabel")
	self.players:SetFont("NxEsc-Servers-Text")
	self.players:SetContentAlignment(5)
	self.players:Dock(TOP)
	self.players:SetTextColor(color_white)

	self.map = plContainer:Add("DLabel")
	self.map:SetFont("NxEsc-Servers-Text")
	self.map:SetContentAlignment(5)
	self.map:Dock(TOP)
	--self.map:DockMargin(0, 0, 0, yscale(20))
	self.map:SetTextColor(color_white)

	self.join = self:Add("DButton")
	self.join:SetTextColor(color_black)
	self.join:Dock(RIGHT)
	self.join:SetFont("NxEsc-Servers-Button")
	--self.join:SetTall(yscale(32))
	self.join:SetText(Translate("esc.join"))
	self.join:SizeToContents()
	self.join:SetWide(yscale(20) + self.join:GetWide())

	self.join.Paint = function(s, w, h)
		local col = Color(139, 208, 0)

		if s:IsDown() or s.m_bSelected then
			col = Color(123, 192, 0)
		elseif s.Hovered then
			col = Color(155, 224, 0)
		end

		surface.SetDrawColor(col)
		surface.DrawRect(0, 0, w, h)
	end

	function self.join:Think()
		if self.Hovered and not self.wasHovered then
			surface.PlaySound("ambient/water/rain_drip1.wav")
		end

		self.wasHovered = self.Hovered
	end

	function self.join:Click(...)
		if self.address then
			LocalPlayer():ConCommand("connect " .. self.address)
		end
	end

	function self.join:DoClick(...)
		surface.PlaySound("ambient/water/rain_drip3.wav")

		return self:Click(...)
	end
end

function PANEL:SetData(data)
	--PrintTable(data)

	self.flag:Set(data.region)

	self.title:SetText(data.name)
	self.title:SizeToContents()

	self.players:SetText(Translate("esc.players"):format(data.n))
	self.players:SizeToContents()

	self.map:SetText(Translate("esc.on_map"):format(data.map))
	self.map:SizeToContents()

	self.join.address = IP_NA(data.hostip) .. ":" .. data.hostport
	self.join:SetVisible(server.alias ~= data.alias)
end

function PANEL:Paint(w, h)
	surface.SetDrawColor(Color(255, 255, 255, 12))
	surface.DrawRect(0, 0, w, h)

	DisableClipping( true )
	self:GetSkin().tex.Shadow( -4, -4, w+10, h+10 )
	DisableClipping( false )
end

function PANEL:Think()
end

derma.DefineControl("NxEscServerCard", "", PANEL, "EditablePanel")
