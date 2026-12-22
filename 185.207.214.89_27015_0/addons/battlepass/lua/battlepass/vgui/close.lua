-- oink.industries
-- lua source: addons/battlepass/lua/battlepass/vgui/close.lua
local PANEL = {}

local COLOR_BASE = Color(65, 29, 39)
local COLOR_HOVER = Color(113, 51, 69)
local COLOR_DOWN = Color(255, 63, 63)

local MAT_CROSS = WebMaterial("battlepass/cross.png")

local SIZE_CROSS

function PANEL:Init()
	SIZE_CROSS = math.Round(BATTLEPASS.ScreenScale(15))

	self:SetText("")

	self.Color = Color(COLOR_BASE.r, COLOR_BASE.g, COLOR_BASE.b)
	self.CrossColor = Color(COLOR_DOWN.r, COLOR_DOWN.g, COLOR_DOWN.b)
end

function PANEL:Paint(w, h)
	local isHovered = self:IsHovered()
	local isDown = self:IsDown()

	do
		self.Color = BATTLEPASS.LerpColor(FrameTime() * 5, self.Color, COLOR_BASE)

		if isHovered then
			self.Color = BATTLEPASS.LerpColor(FrameTime() * 5, self.Color, COLOR_HOVER)
		end

		if isDown then
			self.Color = BATTLEPASS.LerpColor(FrameTime() * 5, self.Color, COLOR_DOWN)
		end
	end

	self.CrossColor = BATTLEPASS.LerpColor(FrameTime() * 5, self.CrossColor, isDown and COLOR_BASE or COLOR_DOWN)

	surface.SetDrawColor(self.Color)
	surface.DrawRect(0, 0, w, h)

	surface.SetDrawColor(self.CrossColor)
	surface.SetMaterial(MAT_CROSS)
	surface.DrawTexturedRect(
		(w / 2) - (SIZE_CROSS / 2),
		(h / 2) - (SIZE_CROSS / 2),
		SIZE_CROSS,
		SIZE_CROSS
	)
end

vgui.Register("BATTLEPASS_Close", PANEL, "DButton")
