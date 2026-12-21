-- oink.industries
-- lua source: lua/nxesc/mainsection_button.lua
local PANEL = {}

surface.CreateFont("NxEsc-Buttons", {
	font = "Roboto",
	extended = true,
	size = yscale(40),
	weight = 500,
	antialias = true,
})

surface.CreateFont("NxEsc-Buttons-Tooltip", {
	font = "Roboto",
	extended = true,
	size = yscale(20),
	weight = 300,
	antialias = true,
})



function PANEL:Init()
	self:SetFont("NxEsc-Buttons")
	self:SetContentAlignment(4)
	self:NoClipping(true)
end

local hover = Color(0, 87, 184)
local down = Color(0, 71, 145)
local white = Color(200, 200, 200, 200)

function PANEL:UpdateColours( skin )

	if ( !self:IsEnabled() )					then return self:SetTextStyleColor( skin.Colours.Button.Disabled ) end
	if ( self:IsDown() || self.m_bSelected )	then return self:SetTextStyleColor( down ) end
	if ( self.Hovered )							then return self:SetTextStyleColor( hover ) end

	return self:SetTextStyleColor( white )

end

function PANEL:Paint()
	if not self.tlpText then return end

	self.tlpAlpha = math.Clamp((self.tlpAlpha or 0) + FrameTime() * (self.Hovered and 8 or -8), 0, 1)

	surface.SetAlphaMultiplier(self.tlpAlpha)

	surface.SetFont("NxEsc-Buttons-Tooltip")

	local w, h = surface.GetTextSize(self.tlpText)
	local pw = w + 16 + 1
	local ph = h + 16 + 1

	surface.SetDrawColor(Color(50, 50, 50))
	surface.DrawRect(0 + 1, -ph + 1, pw - 2, ph - 2)

	surface.SetDrawColor(color_white)
	surface.DrawOutlinedRect(0, -ph, pw, ph)

	surface.SetTextPos((pw-w)/2, (-ph-h)/2)
	surface.SetTextColor(color_white)
	surface.DrawText(self.tlpText)

	surface.SetAlphaMultiplier(1)
end

function PANEL:Think()
	if self.Hovered and not self.wasHovered then
		surface.PlaySound("ambient/water/rain_drip1.wav")
	end

	self.wasHovered = self.Hovered
end

function PANEL:Click()
end

function PANEL:DoClick(...)
	surface.PlaySound("ambient/water/rain_drip3.wav")

	return self:Click(...)
end

derma.DefineControl("NxEscMainSectionButton", "", PANEL, "DButton")

