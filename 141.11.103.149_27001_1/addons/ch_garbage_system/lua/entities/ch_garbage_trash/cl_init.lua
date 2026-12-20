-- oink.industries
-- lua source: addons/ch_garbage_system/lua/entities/ch_garbage_trash/cl_init.lua
include( "shared.lua" )

local mat_dollar = Material( "materials/craphead_scripts/ch_garbage_system/money.png", "noclamp smooth" )

function ENT:DrawTranslucent()
	self:DrawModel()
	
	if LocalPlayer():GetPos():DistToSqr( self:GetPos() ) >= CH_GarbageSystem.Config.DistanceTo3D2D then
		return
	end
	
	local Pos = self:GetPos() 
	Pos = Pos + self:GetUp() * 22
	
	local Ang = self:GetAngles()
	local AngEyes = LocalPlayer():EyeAngles()
	
	Ang:RotateAroundAxis( Ang:Forward(), 90 )
	Ang:RotateAroundAxis( Ang:Right(), -90 )

	cam.Start3D2D( Pos, Angle( 0, AngEyes.y - 90, 90 ), 0.025 )
		draw.RoundedBox( 8, -250, 0, 500, 150, CH_GarbageSystem.Config.Themes[CH_GarbageSystem.Config.Theme].color_gray_trans )

		-- Draw crate of crops
		surface.SetDrawColor( color_white )
		surface.SetMaterial( mat_dollar )
		surface.DrawTexturedRect( -230, 10, 125, 125 )
		
		draw.SimpleTextOutlined( CH_GarbageSystem.Config.Lang["Trash Worth"][CH_GarbageSystem.Config.Language], "CH_GARBAGE_TrashLarge", 65, 45, CH_GarbageSystem.Config.Themes[CH_GarbageSystem.Config.Theme].color_white, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER, 2, CH_GarbageSystem.Config.Themes[CH_GarbageSystem.Config.Theme].color_black )
		
		if self:GetCurrentWorth() then
			draw.SimpleTextOutlined( DarkRP.formatMoney( self:GetCurrentWorth() ), "CH_GARBAGE_TrashLarge", 65, 105, CH_GarbageSystem.Config.Themes[CH_GarbageSystem.Config.Theme].color_green, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER, 2, CH_GarbageSystem.Config.Themes[CH_GarbageSystem.Config.Theme].color_black )
			
			--draw.RoundedBox( 8, -84, 128, 308, 9, CH_GarbageSystem.Config.Themes[CH_GarbageSystem.Config.Theme].color_black )
			--draw.RoundedBox( 8, -80, 131, 300, 3, CH_GarbageSystem.Config.Themes[CH_GarbageSystem.Config.Theme].color_white )
			
			--draw.SimpleTextOutlined( "Max: ".. DarkRP.formatMoney( self:GetMaxWorth() ), "CH_GARBAGE_TrashMedium", 85, 160, CH_GarbageSystem.Config.Themes[CH_GarbageSystem.Config.Theme].color_red, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER, 2, CH_GarbageSystem.Config.Themes[CH_GarbageSystem.Config.Theme].color_black )
		end
	cam.End3D2D()
end
