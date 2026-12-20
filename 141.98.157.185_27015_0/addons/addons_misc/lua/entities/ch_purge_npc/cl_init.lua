-- oink.industries
-- lua source: addons/addons_misc/lua/entities/ch_purge_npc/cl_init.lua
include( "shared.lua" )

function ENT:DrawTranslucent()
	self:DrawModel()
	
	local ply = LocalPlayer()
	
	if ply:GetPos():DistToSqr( self:GetPos() ) >= CH_Purge.Config.DistanceTo3D2D then
		return
	end
	
	local Ang = self:GetAngles()
	local AngEyes = ply:EyeAngles()

	Ang:RotateAroundAxis( Ang:Forward(), 90 )
	Ang:RotateAroundAxis( Ang:Right(), -90 )
	
	cam.Start3D2D( self:GetPos() + self:GetUp() * 85, Angle( 0, AngEyes.y - 90, 90 ), 0.05 )
		if CH_Purge.Config.DrawDetailed3D2D then
			draw.RoundedBox( 8, -300, 20, 600, 200, CH_Purge.Colors.GrayFront )

			-- Wallet icon
			surface.SetDrawColor( CH_Purge.Colors.Red )
			surface.SetMaterial( CH_Purge.Materials.Skull )
			surface.DrawTexturedRect( -280, 35, 165, 165 )
			
			local ply_name = CH_Purge.LangString( "Hey" ) .." ".. ply:Nick() ..","
			if string.len( ply_name ) > 17 then
				ply_name = string.Left( ply_name, 17 ) ..".."
			end
			
			draw.SimpleTextOutlined( CH_Purge.LangString( "The Purge" ), "CH_Purge_Font_2D3D_Size60", -90, 60, CH_Purge.Colors.Red, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER, 2, color_black )
			draw.SimpleTextOutlined( ply_name, "CH_Purge_Font_2D3D_Size50", -90, 120, color_white, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER, 2, color_black )
			draw.SimpleTextOutlined( CH_Purge.LangString( "Full purge overview here!" ), "CH_Purge_Font_2D3D_Size40", -90, 175, color_white, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER, 2, color_black )
		elseif CH_Purge.Config.DrawSimplistc3D2D then
			draw.SimpleTextOutlined( CH_Purge.LangString( "The Purge" ), "CH_Purge_Font_2D3D_Size80", 0, 120, CH_Purge.Colors.Red, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER, 3, color_black )
			draw.SimpleTextOutlined( CH_Purge.LangString( "Full purge overview here!" ), "CH_Purge_Font_2D3D_Size50", 0, 180, color_white, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER, 3, color_black )
		end
	cam.End3D2D()
end
