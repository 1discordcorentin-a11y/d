-- oink.industries
-- lua source: lua/nxesc/social_button.lua
local PANEL = {}

function PANEL:Init()
	self:SetText("")
	self:NoClipping(true)
end

function PANEL:Set(network, url, tlp)
	self:SetImage("null")
	LoadWebIcon(network, yscale(64), function(success, fn)
		if success then
			self:SetImage("../data/" .. fn)

			if self.m_Image:GetMaterial():IsError() then
				self:SetImage("icon16/asterisk_yellow.png")
			end
		else
			self:SetImage("icon16/asterisk_yellow.png")
		end
	end)

	self.url = url
	self.tlpText = tlp
end

local hover = Color(0, 87, 184)
local down = Color(0, 71, 145)
local white = Color(255, 255, 255, 64)

function PANEL:Paint(w, h)
	local col = white

	if self:IsDown() or self.m_bSelected then
		col = down
	elseif self.Hovered then
		col = hover
	end

	draw.RoundedBox(h/2, 0, 0, w, h, col)

	--

	if not self.tlpText then return end

	self.tlpAlpha = math.Clamp((self.tlpAlpha or 0) + FrameTime() * (self.Hovered and 8 or -8), 0, 1)

	surface.SetAlphaMultiplier(self.tlpAlpha)

	surface.SetFont("NxEsc-Buttons-Tooltip")

	local w, h = surface.GetTextSize(self.tlpText)
	local pw = w + 16 + 1
	local ph = h + 16 + 1

	surface.SetDrawColor(Color(50, 50, 50))
	surface.DrawRect(0 + 1, -ph + 1 - 10, pw - 2, ph - 2)

	surface.SetDrawColor(color_white)
	surface.DrawOutlinedRect(0, -ph - 10, pw, ph)

	surface.SetTextPos((pw-w)/2, (-ph-h)/2 - 10)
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
	if self.url then
		gui.OpenURL(self.url)
	end
end

function PANEL:DoClick(...)
	surface.PlaySound("ambient/water/rain_drip3.wav")

	return self:Click(...)
end

function PANEL:OnMousePressed( mousecode )
	DButton.OnMousePressed( self, mousecode )
end

derma.DefineControl("NxEscSocialButton", "", PANEL, "DImageButton")
