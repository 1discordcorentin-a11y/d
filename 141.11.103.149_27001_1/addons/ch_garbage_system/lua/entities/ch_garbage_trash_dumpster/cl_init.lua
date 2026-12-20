-- oink.industries
-- lua source: addons/ch_garbage_system/lua/entities/ch_garbage_trash_dumpster/cl_init.lua
include( "shared.lua" )

local mat_dollar = Material( "materials/craphead_scripts/ch_garbage_system/money.png", "noclamp smooth" )

function ENT:DrawTranslucent()
	self:DrawModel()
	
	if LocalPlayer():GetPos():DistToSqr( self:GetPos() ) >= CH_GarbageSystem.Config.DistanceTo3D2D or LocalPlayer():InVehicle() then
		return
	end
	
	local Pos = self:GetPos() 
	Pos = Pos + self:GetUp() * 52
	
	local Ang = self:GetAngles()
	local AngEyes = LocalPlayer():EyeAngles()
	
	Ang:RotateAroundAxis( Ang:Forward(), 90 )
	Ang:RotateAroundAxis( Ang:Right(), -90 )

	cam.Start3D2D( Pos, Angle( 0, AngEyes.y - 90, 90 ), 0.06 )
		draw.RoundedBox( 8, -300, 0, 600, 200, CH_GarbageSystem.Config.Themes[CH_GarbageSystem.Config.Theme].color_gray_trans )

		-- Draw crate of crops
		surface.SetDrawColor( color_white )
		surface.SetMaterial( mat_dollar )
		surface.DrawTexturedRect( -280, 10, 175, 175 )
		
		draw.SimpleTextOutlined( CH_GarbageSystem.Config.Lang["Dumpster Worth"][CH_GarbageSystem.Config.Language], "CH_GARBAGE_TrashLarge", 85, 45, CH_GarbageSystem.Config.Themes[CH_GarbageSystem.Config.Theme].color_white, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER, 2, CH_GarbageSystem.Config.Themes[CH_GarbageSystem.Config.Theme].color_black )
		
		if self:GetCurrentWorth() then
			draw.SimpleTextOutlined( "Now: ".. DarkRP.formatMoney( self:GetCurrentWorth() ), "CH_GARBAGE_TrashMedium", 85, 100, CH_GarbageSystem.Config.Themes[CH_GarbageSystem.Config.Theme].color_green, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER, 2, CH_GarbageSystem.Config.Themes[CH_GarbageSystem.Config.Theme].color_black )
			
			draw.RoundedBox( 8, -64, 128, 308, 9, CH_GarbageSystem.Config.Themes[CH_GarbageSystem.Config.Theme].color_black )
			draw.RoundedBox( 8, -60, 131, 300, 3, CH_GarbageSystem.Config.Themes[CH_GarbageSystem.Config.Theme].color_white )
			
			draw.SimpleTextOutlined( "Max: ".. DarkRP.formatMoney( self:GetMaxWorth() ), "CH_GARBAGE_TrashMedium", 85, 160, CH_GarbageSystem.Config.Themes[CH_GarbageSystem.Config.Theme].color_red, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER, 2, CH_GarbageSystem.Config.Themes[CH_GarbageSystem.Config.Theme].color_black )
		end
	cam.End3D2D()
end
