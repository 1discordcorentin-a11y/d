-- oink.industries
-- lua source: addons/ch_garbage_system/lua/ch_garbage_system/shared/ch_garbage_themes_config.lua
CH_GarbageSystem.Config.Themes = CH_GarbageSystem.Config.Themes or {}

--[[
	DEFAULT THEME
--]]
CH_GarbageSystem.Config.Themes["Gray"] = {
	color_red = Color( 125, 0, 0, 255 ),
	color_red_hovered = Color( 160, 0, 0, 255 ),
	
	color_green = Color( 0, 125, 0, 255 ),
	color_green_hovered = Color( 0, 160, 0, 255 ),
	
	color_gray_title = Color( 55, 55, 55, 255 ),
	color_tablet_bg = Color( 20, 20, 20, 255 ),
	color_gray_dark = Color( 30, 30, 30, 255 ),
	color_gray_light = Color( 40, 40, 40, 255 ),
	color_gray_trans = Color( 20, 20, 20, 200 ),
	
	color_white = Color( 255, 255, 255, 255 ),
	color_black = Color( 0, 0, 0, 255 ),
}

--[[
	GMS BLUE THEME
--]]
CH_GarbageSystem.Config.Themes["GMSBlue"] = {
	color_red = Color( 125, 0, 0, 255 ),
	color_red_hovered = Color( 160, 0, 0, 255 ),
	
	color_green = Color( 0, 125, 0, 255 ),
	color_green_hovered = Color( 0, 160, 0, 255 ),
	
	color_gray_title = Color( 52, 152, 219, 255 ),
	color_tablet_bg = Color( 20, 20, 20, 255 ),
	color_gray_dark = Color( 52, 152, 219, 255 ), -- Blue
	color_gray_light = Color( 44, 62, 80, 255 ), -- Blue but lighter
	color_gray_trans = Color( 52, 152, 219, 110 ), -- Third blue contrast
	
	color_white = Color( 255, 255, 255, 255 ),
	color_black = Color( 0, 0, 0, 255 ),
}
