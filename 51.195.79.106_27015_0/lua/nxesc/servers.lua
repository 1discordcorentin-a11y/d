-- oink.industries
-- lua source: lua/nxesc/servers.lua
include("servercard.lua")

local paddingOffset = yscale(10)
local paddingOffsetSmall = yscale(5)

EscServerStatus = EscServerStatus or {}

local PANEL = {}

function PANEL:Init()
	self:GetCanvas():DockPadding(0, 0, 0, 0)
	fixscrollbar(self)

	EscServerStatus[self] = true

	self.dropdown = self:Add("EditablePanel")
	self.dropdown:SetTall(yscale(54))
	self.dropdown:Dock(TOP)
	self.dropdown:SetZPos(999999)
	self.dropdown.open = server.region.area == "world"

	self.button = self.dropdown:Add("DButton")
	self.button:SetDoubleClickingEnabled(false)
	self.button:SetTall(yscale(54))
	self.button:Dock(TOP)
	self.button.Paint = function(s, w, h)
		local col = Color(0, 0, 0, 127)

		if s:IsDown() or s.m_bSelected then
			col = Color(0, 71, 145, 127)
		elseif s.Hovered then
			col = Color(0, 87, 184, 127)
		end

		surface.SetDrawColor(col)
		surface.DrawRect(0, 0, w, h)
	end
	self.button:SetFont("NxEsc-News-Text2")
	self.button:SetText("▼")
	self.button:SetContentAlignment(4)
	self.button:SetTextInset(yscale(18), 0)
	surface.SetFont("NxEsc-News-Text2")
	local w = surface.GetTextSize("▼")
	self.button:DockPadding(yscale(18) + w + yscale(18), 0, 0, 0)
	self.button:SetTextColor(Color(255, 255, 255, 127))
	self.button.Think = function(s)
		if s.Hovered and not s.wasHovered then
			surface.PlaySound("ambient/water/rain_drip1.wav")
		end

		s.wasHovered = s.Hovered
	end
	self.button.DoClick = function(s)
		surface.PlaySound("ambient/water/rain_drip3.wav")

		self.dropdown.open = not self.dropdown.open
		self:SizeDropdown()
		s:SetText(self.dropdown.open and "▲" or "▼")
	end

	self.holder = self.dropdown:Add("EditablePanel")
	self.holder:Dock(TOP)
	self.holder:DockPadding(paddingOffset, paddingOffset, paddingOffset, paddingOffset)
	self.holder:DockMargin(paddingOffsetSmall, 0, paddingOffsetSmall, 0)
	self.holder.Paint = function(s, w, h)
		surface.SetDrawColor(0, 0, 0, 64)
		surface.DrawRect(0, 0, w, h)
	end

	--self:Update(serverlistsample)

	self.dropdown:SetVisible(self.holder:HasChildren())
end

function PANEL:SizeDropdown()
	if self.dropdown.open then
		self.dropdown:InvalidateLayout(true)
		self.holder:InvalidateLayout(true)
		self.holder:SizeToChildren(false, true)
		self.dropdown:SizeToChildren(false, true)
	else
		self.holder:SetTall(0)
		self.dropdown:SetTall(self.button:GetTall())
	end
end

function PANEL:Update(status)
	for k, v in ipairs(self:GetCanvas():GetChildren()) do
		if v ~= self.dropdown then
			v:Remove()
		end
	end

	for k, v in ipairs(self.holder:GetChildren()) do
		v:Remove()
	end

	local otherRegions = {}
	for _, data in ipairs(status) do
		local regionMatches = data.region == server.region.area or data.region == "world"

		if not regionMatches then
			otherRegions[data.region] = true
		end

		local card = (regionMatches and self or self.holder):Add("NxEscServerCard")
		card:Dock(TOP)
		card:SetTall(yscale(54))
		card:DockMargin(0, 0, 0, paddingOffset)
		card:SetData(data)
	end

	self.button:Clear()
	for region in pairs(otherRegions) do
		local flag = self.button:Add("NxEscServerFlag")
		flag:Set(region)
	end

	self:SizeDropdown()
	self.dropdown:SetVisible(self.holder:HasChildren())
end

local function sort(a, b)
	return a.n > b.n
end
net.Receive("EscServerStatus", function()
	local status = {}
	while net.ReadBool() do
		table.insert(status, {
			name = net.ReadString(),
			alias = net.ReadString(),
			n = net.ReadUInt(8),
			maxn = net.ReadUInt(8),
			map = net.ReadString(),
			hostip = net.ReadUInt(32),
			hostport = net.ReadUInt(16),
			region = net.ReadString(),
		})
	end
	table.sort(status, sort)

	for panel in ValidPairs(EscServerStatus) do
		panel:Update(status)
	end
end)

function PANEL:Think()
end

function PANEL:PerformLayout(w, h)
	local Tall = self.pnlCanvas:GetTall()
	local Wide = self:GetWide()
	local YPos = 0

	self:Rebuild()

	self.VBar:SetUp( self:GetTall(), self.pnlCanvas:GetTall() )
	YPos = self.VBar:GetOffset()

	Wide = Wide - self.VBar:GetWide()

	self.pnlCanvas:SetPos( 0, YPos )
	self.pnlCanvas:SetWide( Wide )

	self:Rebuild()

	if ( Tall != self.pnlCanvas:GetTall() ) then
		self.VBar:SetScroll( self.VBar:GetScroll() ) -- Make sure we are not too far down!
	end
end

derma.DefineControl("NxEscServers", "", PANEL, "DScrollPanel")
