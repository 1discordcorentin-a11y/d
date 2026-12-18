-- oink.industries
-- lua source: addons/darkrpadvancedmayor/lua/autorun/client/mayor_client.lua
surface.CreateFont("MAYOR_UiBoldSmall", {
	font = "Tahoma", 
	size = ScreenScale( 3.5 ), 
	weight = 700
})

surface.CreateFont("MAYOR_UiBold", {
	font = "Tahoma", 
	size = ScreenScale( 4.5 ), 
	weight = 700
})

surface.CreateFont("MAYOR_UiBoldBig", {
	font = "Tahoma", 
	size = ScreenScale( 5.5 ), 
	weight = 800
})

surface.CreateFont("MAYOR_Trebuchet24", {
	font = "World Of Water", 
	size = ScreenScale( 8 ), 
	weight = 500
})

surface.CreateFont("MAYOR_Trebuchet20", {
	font = "Primer Print", 
	size = ScreenScale( 7 ), 
	weight = 900
})
--[[
function MAYOR_HUDPaint()
	if ADVMayor.Design.DisplayHUD and nw.GetGlobal("MAYOR_EcoPoints") then
		surface.SetDrawColor( Color( 255, 255, 255, 255 ) )
		surface.SetMaterial( Material( "craphead_scripts/advanced_mayor/hud/mayor_ecobg.png" ) )
		surface.DrawTexturedRect( ScreenScale( ADVMayor.Design.HUDPosX ), ScreenScale( ADVMayor.Design.HUDPosY ), ScreenScale( 140 ), ScreenScale( 45 ) )

		surface.SetDrawColor( Color( 255, 255, 255, 255 ) )
		surface.SetMaterial( Material( "craphead_scripts/advanced_mayor/hud/mayor_ecopointer.png" ) )
		surface.DrawTexturedRect( ( ScreenScale( ADVMayor.Design.HUDPosX ) + ScreenScale ( 64 ) ) + ( 100 * ( nw.GetGlobal("MAYOR_EcoPoints") / 40 ) ), ( ScreenScale( ADVMayor.Design.HUDPosY ) + ScreenScale( 12 ) ), 32, 32 )
		
		draw.SimpleTextOutlined( "City Tax: ".. nw.GetGlobal( "MAYOR_EcoTax" ) .."%", "MAYOR_Trebuchet24", ( ScreenScale( ADVMayor.Design.HUDPosX ) + ScreenScale ( 70 ) ), ( ScreenScale( ADVMayor.Design.HUDPosY ) + ScreenScale( 32.5 ) ), Color( 255, 255, 255, 255 ), 1, 1, 2.2, Color( 0, 0, 0, 175 ) )
	end
end
hook.Add( "HUDPaint", "MAYOR_HUDPaint", MAYOR_HUDPaint )
]] 
