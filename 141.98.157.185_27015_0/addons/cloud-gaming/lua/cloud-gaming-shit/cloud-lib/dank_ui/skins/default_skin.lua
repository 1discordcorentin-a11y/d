-- oink.industries
-- lua source: addons/cloud-gaming/lua/cloud-gaming-shit/cloud-lib/dank_ui/skins/default_skin.lua
local SKIN 		= {}

SKIN.PrintName 	= "dank_ui"
SKIN.Author 	= "roast"

SKIN.Background 			= Color(35,35,35,255)
SKIN.Header 				= Color(45,45,45,255)
SKIN.TextColor 				= Color(220, 220, 220, 245)

SKIN.Panel 					= Color(55,55,55,100)
SKIN.Outline 				= DankUI.Outline

SKIN.Button 				= Color(230,230,230)
SKIN.ButtonHovered			= Color(55, 55, 55, 250)

SKIN.Red = DankUI.Red
SKIN.Close = Color(DankUI.Red.r, DankUI.Red.g, DankUI.Red.b, 100)

function SKIN:PaintFrame(self, w, h)
	DankUI.DrawBox(0, 0, w, h, SKIN.Background)
	DankUI.DrawBox(0, 0, w, 30, SKIN.Header)

	local buttonW, buttonH = 30, 30
	local buttonX = w - buttonW
	local buttonY = 0

	if self.btnClose:IsVisible() then
		DankUI.DrawBox(w - buttonW, 0, 29, 29, SKIN.Close)

		local lineSize = 15
		local overAllSize = lineSize
		local lineX = buttonX + ((buttonW / 2) - (overAllSize / 2))
		local lineY = buttonY + ((buttonW / 2) - (overAllSize / 2))
		surface.SetDrawColor(Color(230, 230, 230, 200))
		surface.DrawLine(lineX,
						lineY,  
						lineX + lineSize,
						lineY + lineSize) 

		surface.DrawLine(lineX + lineSize,
						lineY,  
						lineX,
						lineY + lineSize) 
	end

	DankUI.DrawOutline(w, h, SKIN.Outline)
	DankUI.DrawOutline(w, 30, SKIN.Outline)
end

function SKIN:PaintPanel(self, w, h)
	if not (self.m_bBackground) then return end
	DankUI.DrawBox(0, 0, w, h, self.dark and SKIN.Background or SKIN.Panel)
	DankUI.DrawOutline(w, h, SKIN.Outline)
end

function SKIN:PaintButton(self, w, h)
	if not (self.m_bBackground) then return end 

	local color = !self:IsEnabled() and Color(105, 105, 105, 50) or SKIN.Header

	if self.Hovered and self:IsEnabled() then
		color = SKIN.ButtonHovered 
	end

	DankUI.DrawBox(0, 0, w, h, color)
	DankUI.DrawOutline(w, h, SKIN.Outline)
	self:SetTextColor(self.Selected and DankUI.Red or self.textColor and self.textColor or SKIN.TextColor)
	self:SetFont("dank_ui.small")
end

function SKIN:PaintWindowCloseButton(panel, w, h)
	if not (panel.m_bBackground) then return end
	if panel.Hovered then
		SKIN.Close = Color(255, 0, 0, 70)
	else
		SKIN.Close = Color(DankUI.Red.r, DankUI.Red.g, DankUI.Red.b, 100)
	end
end

function SKIN:PaintScrollBarGrip(self, w, h)
	DankUI.DrawBox(0, 0, w, h, SKIN.Header)
	DankUI.DrawOutline(w, h, SKIN.Outline)
end
SKIN.PaintButtonDown 	= SKIN.PaintScrollBarGrip
SKIN.PaintButtonUp 		= SKIN.PaintScrollBarGrip

function SKIN:PaintScrollPanel(self, w, h) end
function SKIN:PaintVScrollBar(self, w, h) end

function SKIN:PaintDankUIScrollBar(self, w, h)
	draw.RoundedBox(12, 0, self.scrollButton.y, w, self.height, DankUI.Orange)
end

derma.DefineSkin("dank_ui", "Dank UI", SKIN)
