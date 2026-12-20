-- oink.industries
-- lua source: addons/addons_misc/lua/ch_purge/client/ch_purge_hud.lua
function CH_Purge.DrawPurgeHUD()
	local ply = LocalPlayer()
	local cur_time = CurTime()
	
	local phase = CH_Purge.CurrentPhase
	local phase_time = CH_Purge.PhaseTimer
	
	-- If not initialized or if purge isn't countdown/active
	if not phase then
		return
	end
	
	local formatted_time = CH_Purge.FormattedTime( math.Round( phase_time - cur_time ) )
	local purge_hud_x = CH_Purge.ScrW * CH_Purge.Config.HUDPositionX
	local purge_hud_y = CH_Purge.ScrH * CH_Purge.Config.HUDPositionY
	
	if CH_Purge.IsActive() then
		-- Draw frame
		surface.SetDrawColor( ColorAlpha( CH_Purge.Colors.GrayFront, 250 ) )
		surface.DrawRect( purge_hud_x, purge_hud_y, CH_Purge.ScrW * 0.2, CH_Purge.ScrH * 0.065 )

		-- Draw left box
		surface.SetDrawColor( ColorAlpha( CH_Purge.Colors.GrayFront, 150 ) )
		surface.DrawRect( purge_hud_x, purge_hud_y, CH_Purge.ScrW * 0.03, CH_Purge.ScrH * 0.065 )
		
		-- Draw icons left and right
		local red_flash = Color( 235 * math.abs( math.sin( cur_time * 1.5 ) ), 0, 0, 255 )
		surface.SetDrawColor( red_flash )
		surface.SetMaterial( CH_Purge.Materials.Skull )
		surface.DrawTexturedRect( purge_hud_x + ( CH_Purge.ScrW * 0.005 ), purge_hud_y + ( CH_Purge.ScrH * 0.0125 ), CH_Purge.ScrW * 0.0225, CH_Purge.ScrH * 0.04 )

		draw.SimpleText( CH_Purge.LangString( "Purge Active" ), "CH_Purge_Font_Size12", purge_hud_x + ( CH_Purge.ScrW * 0.035 ), purge_hud_y + ( CH_Purge.ScrH * 0.0175 ), CH_Purge.Colors.Red, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER )
	
		-- Time remaining
		draw.SimpleText( CH_Purge.LangString( "Time Remaining" ) .. ": ".. formatted_time, "CH_Purge_Font_Size10", purge_hud_x + ( CH_Purge.ScrW * 0.035 ), purge_hud_y + ( CH_Purge.ScrH * 0.045 ), color_white, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER )
	elseif CH_Purge.IsCountdown() then
		-- Draw frame
		surface.SetDrawColor( ColorAlpha( CH_Purge.Colors.GrayFront, 250 ) )
		surface.DrawRect( purge_hud_x + ( CH_Purge.ScrW * 0.025 ), purge_hud_y, CH_Purge.ScrW * 0.15, CH_Purge.ScrH * 0.065 )

		-- Draw left box
		surface.SetDrawColor( ColorAlpha( CH_Purge.Colors.GrayFront, 150 ) )
		surface.DrawRect( purge_hud_x + ( CH_Purge.ScrW * 0.025 ), purge_hud_y, CH_Purge.ScrW * 0.03, CH_Purge.ScrH * 0.065 )
		
		-- Draw icons left and right
		local red_flash = Color( 235 * math.abs( math.sin( cur_time * 1.5 ) ), 0, 0, 255 )
		surface.SetDrawColor( red_flash )
		surface.SetMaterial( CH_Purge.Materials.Skull )
		surface.DrawTexturedRect( purge_hud_x + ( CH_Purge.ScrW * 0.03 ), purge_hud_y + ( CH_Purge.ScrH * 0.0125 ), CH_Purge.ScrW * 0.0225, CH_Purge.ScrH * 0.04 )
		
		draw.SimpleText( CH_Purge.LangString( "Initializing Purge" ), "CH_Purge_Font_Size12", purge_hud_x + ( CH_Purge.ScrW * 0.06 ), purge_hud_y + ( CH_Purge.ScrH * 0.0175 ), CH_Purge.Colors.Red, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER )
	
		-- Time remaining
		draw.SimpleText( CH_Purge.LangString( "Starting In" ) ..": ".. string.ToMinutesSeconds( math.Round( phase_time - cur_time ) ), "CH_Purge_Font_Size10", purge_hud_x + ( CH_Purge.ScrW * 0.06 ), purge_hud_y + ( CH_Purge.ScrH * 0.045 ), color_white, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER )
	elseif not CH_Purge.IsActive() and CH_Purge.Config.ShowNextPurgeCountdownHUD then
		-- Draw frame
		surface.SetDrawColor( ColorAlpha( CH_Purge.Colors.GrayFront, 250 ) )
		surface.DrawRect( purge_hud_x + ( CH_Purge.ScrW * 0.025 ), purge_hud_y, CH_Purge.ScrW * 0.15, CH_Purge.ScrH * 0.065 )
		
		draw.SimpleText( CH_Purge.LangString( "Purge Inactive" ), "CH_Purge_Font_Size12", purge_hud_x + ( CH_Purge.ScrW * 0.1 ), purge_hud_y + ( CH_Purge.ScrH * 0.015 ), CH_Purge.Colors.Red, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER )
	
		-- Time remaining
		draw.SimpleText( CH_Purge.LangString( "Next Purge" ) ..": ".. formatted_time, "CH_Purge_Font_Size10", purge_hud_x + ( CH_Purge.ScrW * 0.1 ), purge_hud_y + ( CH_Purge.ScrH * 0.045 ), color_white, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER )
	end
end
hook.Add( "HUDPaint", "CH_Purge.DrawPurgeHUD", CH_Purge.DrawPurgeHUD )
