-- oink.industries
-- lua source: lua/nxshop/cl_dermaskin.lua
local SKIN = {}

local glass = Color(255, 255, 255, 10)
local glass2 = Color(200, 200, 200, 20)

function SKIN:PaintPropertySheet( panel, w, h )
	do return end
	-- TODO: Tabs at bottom, left, right

	local ActiveTab = panel:GetActiveTab()
	local Offset = 0
	if ( ActiveTab ) then Offset = ActiveTab:GetTall() - 8 end

	--self.tex.Tab_Control( 0, Offset, w, h-Offset )
	surface.SetDrawColor(glass)
	surface.DrawRect(0, 0, w, h)
end

function SKIN:PaintFrame( panel, w, h )

	if ( panel.m_bPaintShadow ) then

		DisableClipping( true )
		SKIN.tex.Shadow( -4, -4, w+10, h+10 )
		DisableClipping( false )

	end

	if ( panel:HasHierarchicalFocus() ) then

		surface.SetDrawColor(glass2)
		surface.DrawRect(0, 0, w, h)

	else

		surface.SetDrawColor(glass2)
		surface.DrawRect(0, 0, w, h)

	end

end

function SKIN:PaintTab( panel, w, h )

	if ( panel:IsActive() ) then
		return self:PaintActiveTab( panel, w, h )
	end

	surface.SetDrawColor(glass)
	surface.DrawRect(0, 0, w, h)

end

function SKIN:PaintActiveTab( panel, w, h )

	surface.SetDrawColor(glass)
	surface.DrawRect(0, 0, w, h)

end

SKIN.Colours = derma.SkinList.NxShop and derma.SkinList.NxShop.Colours or nil
local function colors()
	SKIN.Colours = table.Copy(derma.GetDefaultSkin().Colours)

	local grey = Color(128, 128, 128)
	SKIN.Colours.Button = {}
	SKIN.Colours.Button.Normal			= color_white
	SKIN.Colours.Button.Hover			= color_white
	SKIN.Colours.Button.Down			= color_white
	SKIN.Colours.Button.Disabled		= grey
end 
hook.Add("PostGamemodeLoaded", "NxShopDermaSkin", colors)

local b_color = Color(0x28, 0x35, 0x93)
local b_color_hover = Color(0x30, 0x3F, 0x9F)
local b_color_down = Color(0x1A, 0x23, 0x7E)
local b_color_disabled = Color(0x45, 0x5A, 0x64)

function SKIN:PaintButton( panel, w, h )
	local col = b_color
	local otl = false

	if panel:IsDown() or panel.m_bSelected then
		otl = true
		col = b_color_down
	elseif panel:GetDisabled() then
		col = b_color_disabled
	elseif panel.Hovered then
		col = b_color_hover
	end

	surface.SetDrawColor(col)
	if otl then
		surface.DrawRect(1, 1, w - 2, h - 2)
		--draw.RoundedBox(1.5, 1, 1, w - 2, h - 2, col)
	else
		--draw.RoundedBox(1.5, 0, 0, w, h, col)
		surface.DrawRect(0, 0, w, h)
	end

end

function SKIN:PaintVScrollBar( panel, w, h )
end

function SKIN:PaintScrollBarGrip( panel, w, h )

	local off = SmallMargin

	if ( panel:GetDisabled() ) then
		return self.tex.Scroller.ButtonV_Disabled( off, 0, w - off, h )
	end

	if ( panel.Depressed ) then
		return self.tex.Scroller.ButtonV_Down( off, 0, w - off, h )
	end

	if ( panel.Hovered ) then
		return self.tex.Scroller.ButtonV_Hover( off, 0, w - off, h )
	end

	return self.tex.Scroller.ButtonV_Normal( off, 0, w - off, h )

end

derma.DefineSkin("NxShop", "", SKIN)

