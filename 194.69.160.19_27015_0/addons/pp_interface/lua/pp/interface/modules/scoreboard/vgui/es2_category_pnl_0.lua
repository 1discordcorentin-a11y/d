-- oink.industries
-- lua source: addons/pp_interface/lua/pp/interface/modules/scoreboard/vgui/es2_category_pnl.lua
local presentation = PPGM.Library.Presentation
local PANEL = {}

AccessorFunc(PANEL, "text", "Text")
AccessorFunc(PANEL, "font", "Font")
AccessorFunc(PANEL, "icon", "Icon")
AccessorFunc(PANEL, "color", "Color")
AccessorFunc(PANEL, "icon_color", "IconColor")
AccessorFunc(PANEL, "player", "Player")

function PANEL:Init()
    self.shadow_color = Color(0,0,0, 150)
end

function PANEL:Paint(w,h)

	presentation.draw:MaterialCenteredShadowed(h*0.5, h*0.5+2, h*0.25, self.icon_color, self.icon, 1, self.shadow_color)
	presentation.draw:ShadowText(self.text, self.font, h+2, h*0.5, self.color, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER, 2)
end

vgui.Register( "escore2.category_pnl", PANEL, "DPanel" );

