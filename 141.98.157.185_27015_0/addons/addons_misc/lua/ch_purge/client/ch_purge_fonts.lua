-- oink.industries
-- lua source: addons/addons_misc/lua/ch_purge/client/ch_purge_fonts.lua
--[[
	Create scaled fonts
--]]
local function CH_Purge_CreateFonts()
	-- Regular Fonts
	surface.CreateFont( "CH_Purge_Font_Size7", {
		font = "Open Sans", 
		size = ScreenScale( 7 ), 
		weight = 500
	} )
	
	surface.CreateFont( "CH_Purge_Font_Size8", {
		font = "Open Sans", 
		size = ScreenScale( 8 ), 
		weight = 500
	} )
	
	surface.CreateFont( "CH_Purge_Font_Size9", {
		font = "Open Sans", 
		size = ScreenScale( 9 ), 
		weight = 500
	} )
	
	surface.CreateFont( "CH_Purge_Font_Size10", {
		font = "Open Sans", 
		size = ScreenScale( 10 ), 
		weight = 500
	} )
	
	surface.CreateFont( "CH_Purge_Font_Size12", {
		font = "Open Sans", 
		size = ScreenScale( 12 ), 
		weight = 500
	} )
	
	surface.CreateFont( "CH_Purge_Font_Size14", {
		font = "Open Sans", 
		size = ScreenScale( 14 ), 
		weight = 500
	} )
	
	surface.CreateFont( "CH_Purge_Font_Size22", {
		font = "Open Sans", 
		size = ScreenScale( 22 ), 
		weight = 500
	} )
end

CH_Purge_CreateFonts()

--[[
	3d2d fonts
--]]
surface.CreateFont( "CH_Purge_Font_2D3D_Size150", {
	font = "Open Sans", 
	size = 150, 
	weight = 500
} )

surface.CreateFont( "CH_Purge_Font_2D3D_Size110", {
	font = "Open Sans", 
	size = 110, 
	weight = 500
} )

surface.CreateFont( "CH_Purge_Font_2D3D_Size80", {
	font = "Open Sans", 
	size = 80, 
	weight = 500
} )

surface.CreateFont( "CH_Purge_Font_2D3D_Size70", {
	font = "Open Sans", 
	size = 70, 
	weight = 500
} )

surface.CreateFont( "CH_Purge_Font_2D3D_Size60", {
	font = "Open Sans", 
	size = 60, 
	weight = 500
} )

surface.CreateFont( "CH_Purge_Font_2D3D_Size50", {
	font = "Open Sans", 
	size = 50, 
	weight = 500
} )

surface.CreateFont( "CH_Purge_Font_2D3D_Size40", {
	font = "Open Sans", 
	size = 40, 
	weight = 500
} )

surface.CreateFont( "CH_Purge_Font_2D3D_Size30", {
	font = "Open Sans", 
	size = 30, 
	weight = 500
} )

--[[
	Update when screen sizes changes
--]]
local function CH_Purge_OnScreenSizeChanged()
	CH_Purge.ScrW = ScrW()
	CH_Purge.ScrH = ScrH()
	
	-- Recreate fonts
    CH_Purge_CreateFonts()
end
hook.Add( "OnScreenSizeChanged", "CH_Purge_OnScreenSizeChanged", CH_Purge_OnScreenSizeChanged )
