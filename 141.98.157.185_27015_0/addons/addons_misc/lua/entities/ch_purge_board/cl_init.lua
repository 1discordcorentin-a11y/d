-- oink.industries
-- lua source: addons/addons_misc/lua/entities/ch_purge_board/cl_init.lua
include( "shared.lua" )

function ENT:DrawTranslucent()
	self:DrawModel()
	
	if LocalPlayer():GetPos():DistToSqr( self:GetPos() ) >= CH_Purge.Config.DistanceTo3D2D then
		return
	end
	
	local pos = self:GetPos()
	local ang = self:GetAngles()
	
	ang:RotateAroundAxis( ang:Forward(), 90 )
	ang:RotateAroundAxis( ang:Right(), 180 )
	
	local phase_time = CH_Purge.PhaseTimer
	local cur_time = CurTime()
	
	local skull_color = color_white
	if CH_Purge.IsActive() or CH_Purge.IsCountdown() then
		skull_color = Color( 235 * math.abs( math.sin( cur_time * 1.1 ) ), 0, 0, 255 )
	end
	
	cam.Start3D2D( pos + ang:Up() * 0.2, ang, 0.15 )		
		-- Draw frame
		surface.SetDrawColor( CH_Purge.Colors.GrayFront )
		surface.DrawRect( -745, -475, 1490, 820 )
		
		-- Draw top
		surface.SetDrawColor( CH_Purge.Colors.GrayBG )
		surface.DrawRect( -745, -475, 1490, 130 )
		
		draw.SimpleText( CH_Purge.LangString( "THE PURGE" ), "CH_Purge_Font_2D3D_Size150", 0, -415, CH_Purge.Colors.Red, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER )

		local formatted_time = CH_Purge.FormattedTime( math.Round( phase_time - cur_time ) )
		
		if CH_Purge.IsActive() then
			-- Text
			draw.SimpleText( CH_Purge.LangString( "Purge Active" ), "CH_Purge_Font_2D3D_Size110", 0, -275, CH_Purge.Colors.Green, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER )
			
			-- Time remaining
			draw.SimpleText( CH_Purge.LangString( "Time Remaining" ) ..": ".. formatted_time, "CH_Purge_Font_2D3D_Size110", 0, -155, color_white, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER )
		elseif CH_Purge.IsCountdown() then
			-- Text
			draw.SimpleText( CH_Purge.LangString( "Initializing Purge" ), "CH_Purge_Font_2D3D_Size110", 0, -275, skull_color, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER )
			
			-- Time remaining
			draw.SimpleText( CH_Purge.LangString( "Starting In" ) ..": ".. formatted_time, "CH_Purge_Font_2D3D_Size110", 0, -160, color_white, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER )
		else
			-- Text
			draw.SimpleText( CH_Purge.LangString( "Purge Inactive" ), "CH_Purge_Font_2D3D_Size110", 0, -275, CH_Purge.Colors.Red, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER )
			
			-- Time remaining
			if CH_Purge.Config.PurgeMode == "OS" then
				formatted_time = CH_Purge.Config.OSTimeToStartPurgeAt .." ".. CH_Purge.Config.OSTimeTimezone
				
				draw.SimpleText( CH_Purge.LangString( "The time is currently" ) ..": ".. os.date( "%H:%M" ) .." ".. CH_Purge.Config.OSTimeTimezone, "CH_Purge_Font_2D3D_Size30", 0, -95, color_white, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER )
			end
			
			draw.SimpleText( CH_Purge.Config.PurgeMode == "Manual" and CH_Purge.LangString( "Manual Activation Required" ) or CH_Purge.LangString( "Next Purge" ) ..": ".. formatted_time, "CH_Purge_Font_2D3D_Size110", 0, -160, color_white, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER )
		end

		-- Draw icons left and right
		surface.SetDrawColor( skull_color )
		surface.SetMaterial( CH_Purge.Materials.Skull )
		surface.DrawTexturedRect( -725, -460, 100, 100 )

		surface.DrawTexturedRect( 625, -460, 100, 100 )
		
		--[[
			LAST PURGE STATS
			-- 76561197970789347
		--]]
		-- Draw top
		surface.SetDrawColor( CH_Purge.Colors.GrayBG )
		surface.DrawRect( -745, -70, 1490, 130 )
		
		draw.SimpleText( CH_Purge.LangString( "PURGE STATISTICS" ), "CH_Purge_Font_2D3D_Size110", 0, -10, CH_Purge.Colors.Red, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER )
		draw.SimpleText( CH_Purge.LangString( "Showing statistics of the previous purge" ), "CH_Purge_Font_2D3D_Size40", 0, 100, color_white, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER )
		
		
		-- Box 1 (city funds)
		surface.SetDrawColor( CH_Purge.Colors.GrayBG )
		surface.DrawRect( -700, 150, 440, 150 )
		
		draw.SimpleText( CH_Purge.LangString( "Most Kills" ), "CH_Purge_Font_2D3D_Size50", -485, 182.5, color_white, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER )
		draw.SimpleText( CH_Purge.RoundStats["Kills"].Name, "CH_Purge_Font_2D3D_Size40", -485, 225, color_white, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER )
		draw.SimpleText( string.Comma( CH_Purge.RoundStats["Kills"].Amount ), "CH_Purge_Font_2D3D_Size40", -485, 265, color_white, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER )
		
		-- Box 2 (civilians)
		surface.SetDrawColor( CH_Purge.Colors.GrayBG )
		surface.DrawRect( -220, 150, 440, 150 )
		
		draw.SimpleText( CH_Purge.LangString( "Most Deaths" ), "CH_Purge_Font_2D3D_Size50", 0, 182.5, color_white, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER )
		draw.SimpleText( CH_Purge.RoundStats["Deaths"].Name, "CH_Purge_Font_2D3D_Size40", 0, 225, color_white, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER )
		draw.SimpleText( string.Comma( CH_Purge.RoundStats["Deaths"].Amount ), "CH_Purge_Font_2D3D_Size40", 0, 265, color_white, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER )
		
		-- Box 3 (wanted criminals)
		surface.SetDrawColor( CH_Purge.Colors.GrayBG )
		surface.DrawRect( 265, 150, 440, 150 )

		draw.SimpleText( CH_Purge.LangString( "Most Time Alive" ), "CH_Purge_Font_2D3D_Size50", 485, 182.5, color_white, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER )
		draw.SimpleText( CH_Purge.RoundStats["TimeAlive"].Name, "CH_Purge_Font_2D3D_Size40", 485, 225, color_white, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER )
		draw.SimpleText( CH_Purge.FormatPlaytime( CH_Purge.RoundStats["TimeAlive"].Amount ), "CH_Purge_Font_2D3D_Size40", 485, 265, color_white, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER )
	cam.End3D2D()
end
