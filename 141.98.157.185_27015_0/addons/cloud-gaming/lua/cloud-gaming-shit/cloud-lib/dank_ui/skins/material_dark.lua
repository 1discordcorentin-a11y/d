-- oink.industries
-- lua source: addons/cloud-gaming/lua/cloud-gaming-shit/cloud-lib/dank_ui/skins/material_dark.lua
local SKIN 		= {}

SKIN.PrintName 	= "material_dark"
SKIN.Author 	= "roast"

SKIN.Background 			= Color(20,20,20)
SKIN.Header 				= Color(18, 18, 18)	
SKIN.PanelTransparent 					= Color(38, 38, 38, 249)
SKIN.Panel = Color(46, 46, 46)
SKIN.TextColor 				= Color(230, 230, 230, 245)
SKIN.ButtonTextColor 		= Color(250, 250, 250, 150)
SKIN.Outline 				= Color(65, 65, 65, 200)
SKIN.Button 				= Color(52, 52, 52, 245)
SKIN.ButtonHovered 			= Color(61, 61, 61, 255)
SKIN.ButtonOutline 				= SKIN.Outline

DankUI.FrameBG = SKIN.PanelTransparent
DankUI.CloudBlue = Color(133,212,250,255)
DankUI.CloudBlueLight = Color(133,212,250,100)
DankUI.CloudBlueFaint = Color(133,212,250,10)
DankUI.TextColor = SKIN.TextColor
DankUI.Panel = SKIN.Panel
DankUI.Background = SKIN.Background
DankUI.Outline = SKIN.Outline
SKIN.Red = DankUI.Red
SKIN.Close = Color(200,112,123,150)
SKIN.CloseHovered = Color(200,112,123,250)

local function drawBox(x, y, w, h, col)
	surface.SetDrawColor(col)
	surface.DrawRect(x, y, w, h)
end

local function drawOutline(w, h, col)
	surface.SetDrawColor(col)
	surface.DrawOutlinedRect(0, 0, w, h)
end

local function drawOutlinedBox(x, y, w, h, col, outline_col)
	surface.SetDrawColor(col)
	surface.DrawRect(x, y, w, h)
	if outline_col then
		surface.SetDrawColor(outline_col)
		surface.DrawOutlinedRect(0, 0, w, h)
	end
end

function SKIN:PaintCollapsibleCategory( panel, w, h )
	panel.Header:SetFont(self.Font || "dank_ui.20")
	if ( h <= panel:GetHeaderHeight() ) then
		//self.tex.CategoryList.Header( 0, 0, w, h )

		drawOutlinedBox(0, 0, w, h, SKIN.Panel, SKIN.Outline)
		self.tex.Input.ComboBox.Button.Down( w - 18, 8, 15, 15 )
		-- Little hack, draw the ComboBox's dropdown arrow to tell the player the category is collapsed and not empty
		//self.tex.Input.ComboBox.Button.Down( w - 18, h / 2 - 8, 15, 15 )
		return
	end

	//self.tex.CategoryList.InnerH( 0, 0, w, panel:GetHeaderHeight() )
	//self.tex.CategoryList.Inner( 0, panel:GetHeaderHeight(), w, h - panel:GetHeaderHeight() )
	drawOutlinedBox(0, 0, w, panel:GetHeaderHeight(), SKIN.Panel, SKIN.Outline)
	drawOutlinedBox(0, panel:GetHeaderHeight() - 1, w, h, SKIN.PanelTransparent, SKIN.Outline)
	self.tex.Input.ComboBox.Button.Down( w - 18, 8, 15, 15 )

end

function SKIN:PaintCategoryList( panel, w, h )

	//self.tex.CategoryList.Outer( 0, 0, w, h, panel:GetBackgroundColor() )

end

local ROUNDNESS = 8

function SKIN:PaintFrame(self, w, h)
	DankUI.Blur(self, 8)
	drawOutlinedBox(0, 0, w, h, SKIN.PanelTransparent, SKIN.Outline)
	surface.SetDrawColor(SKIN.Outline)
	surface.DrawLine(0, 30, w, 30)
	if self.btnClose:IsVisible() then
		local buttonW, buttonH = 30, 30
		local buttonX = w - buttonW
		local buttonY = 0
		drawBox(w - buttonW, 0, 30, 30, self.btnClose.Hovered and SKIN.CloseHovered or SKIN.Close)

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
end

local function ButtonColorFunc(self)
	return function(col, t)
		return Color(col.r + t, col.g + t, col.b + t, col.a + (t * 2))
	end
end

local function NavColorFunc(self)
	return function(col, t)
		if self.nav_button then
			return Color(col.r, col.g, col.b, t)
		else
			return Color(col.r, col.g, col.b, t * 0.075)
		end
	end
end

local function ColorFunc(self)
	return function(col, t)
		return Color(col.r, col.g, col.b, t)
	end
end

local black_transparent = Color(50, 50, 50, 0)

function SKIN:PaintPanel(self, w, h)
	if not (self.m_bBackground) then return end
	if !istable(self.elements) then 
		self.elements = {} 
		self.elements["background"] = DankUI.Element.Create(self.FadeColor || black_transparent, self.FadeMin || 0, self.FadeMax || 255, 2, function(col, t)
			if self.Style then
				self.Style(self, w, h, col, t)
			end
		end, ColorFunc(self))
	end

	if self.blur_amount then
		DankUI.Blur(self, self.blur_amount)
		drawOutlinedBox(0, 0, w, h, SKIN.PanelTransparent, SKIN.Outline)
		return
	end

	drawOutlinedBox(0, 0, w, h, SKIN.Panel, SKIN.Outline)
	DankUI.Fade.Elements(self, false)
end

local function CreateButtonElements(self, w, h)
	self.elements["background"] = DankUI.Element.Create(SKIN.Button, 0, 10, 3, function(col)
		if self.Selected then return end
		if self.NoBackground then return end
		drawOutlinedBox(0, 0, w, h, col, !self.no_outline and SKIN.ButtonOutline)
	end, ButtonColorFunc(self))
	self.elements["text"] = DankUI.Element.Create(SKIN.ButtonTextColor, SKIN.ButtonTextColor.a, 255, 3, function(col)
	end, ButtonColorFunc(self))
	self.elements["gradient"] = DankUI.Element.Create(self.gradient_color and Color(self.gradient_color.r, self.gradient_color.g, self.gradient_color.b, 0) or Color(133,212,250, 0), 0, 80, 5, function(col)
		if self.Selected then return end
		if self.Style then
			self.Style(self, w, h, col)
		end
	end, NavColorFunc(self))
end

function SKIN:PaintButton(self, w, h)
	if not (self.m_bBackground) then return end 
	self:SetFont(self.Font || "dank_ui.small")
	if !self:IsEnabled() then
		drawOutlinedBox(0, 0, w, h, Color(51, 51, 51), SKIN.ButtonOutline)
		return
	end
	if self.Selected then
		if self.NoSelectBox then
			drawOutlinedBox(0, 0, w, h, SKIN.ButtonHovered, SKIN.ButtonOutline)
			drawBox(w - 5, 0, 5, h, DankUI.CloudBlue)
		else
			local col = self.gradient_color and Color(self.gradient_color.r, self.gradient_color.g, self.gradient_color.b, 120) or DankUI.CloudBlue 
			if !self.NoBackground then 
				drawOutlinedBox(0, 0, w, h, SKIN.Button, SKIN.ButtonOutline)
			end
			DankUI.Element.MovingGradient(self, w, h, col, 0.1, 0.125, false, true, false, false, 8)
			col.a = 255
			drawBox(0, h - 2.5, w, 3, col)
		end
	end

	if !istable(self.elements) then 
		self.elements = {} 
		CreateButtonElements(self, w, h)
	end
	DankUI.Fade.Elements(self, false)

	local text_col = self.textColor or SKIN.ButtonTextColor
	local alpha = text_col.a
	local fade_value = self.elements["text"].fade and self.elements["text"].fade.value
	if !self.Selected and fade_value then
		alpha = fade_value
	elseif self.Selected then
		alpha = 255
	end
	self:SetTextColor(Color(text_col.r, text_col.g, text_col.b, alpha))
end

function SKIN:PaintWindowCloseButton(panel, w, h)
	if not (panel.m_bBackground) then return end
end

function SKIN:PaintScrollBarGrip(self, w, h)
	drawBox(0, 0, w, h, SKIN.Header)
	drawOutline(w, h, SKIN.Outline)
end
SKIN.PaintButtonDown 	= SKIN.PaintScrollBarGrip
SKIN.PaintButtonUp 		= SKIN.PaintScrollBarGrip

function SKIN:PaintScrollPanel(self, w, h) end
function SKIN:PaintVScrollBar(self, w, h) end

function SKIN:PaintDankUIScrollBar(self, w, h)
	draw.RoundedBox(0, 0, self.scrollButton.y, w, self.height, DankUI.Red)
end

derma.DefineSkin("material_dark", "Material Dark", SKIN)
