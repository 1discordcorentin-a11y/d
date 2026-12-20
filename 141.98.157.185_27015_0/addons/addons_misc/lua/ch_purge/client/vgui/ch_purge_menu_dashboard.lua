-- oink.industries
-- lua source: addons/addons_misc/lua/ch_purge/client/vgui/ch_purge_menu_dashboard.lua
function CH_Purge.PurgeDashboard()
	local ply = LocalPlayer()
	
	local GUI_DashboardFrame = vgui.Create( "DFrame" )
	GUI_DashboardFrame:SetTitle( "" )
	GUI_DashboardFrame:SetSize( CH_Purge.ScrW * 0.6, CH_Purge.ScrH * 0.6875 )
	GUI_DashboardFrame:Center()
	GUI_DashboardFrame.Paint = function( self, w, h )
		-- Draw frame
		surface.SetDrawColor( CH_Purge.Colors.GrayFront )
		surface.DrawRect( 0, 0, w, h )
		
		-- Draw top
		surface.SetDrawColor( CH_Purge.Colors.GrayBG )
		surface.DrawRect( 0, 0, w, h * 0.059 )
		
		-- Draw the top title.
		draw.SimpleText( CH_Purge.LangString( "Purge Menu" ), "CH_Purge_Font_Size10", w / 2, h * 0.028, color_white, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER )

		draw.SimpleText( string.Comma( ply.CH_Purge_Points ) .." ".. CH_Purge.LangString( "Points" ), "CH_Purge_Font_Size10", w * 0.011, h * 0.028, color_white, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER )
	end
	GUI_DashboardFrame:MakePopup()
	GUI_DashboardFrame:SetDraggable( false )
	GUI_DashboardFrame:ShowCloseButton( false )
	
	local GUI_CloseMenu = vgui.Create( "DButton", GUI_DashboardFrame )
	GUI_CloseMenu:SetPos( CH_Purge.ScrW * 0.582, CH_Purge.ScrH * 0.01 )
	GUI_CloseMenu:SetSize( 24, 24 )
	GUI_CloseMenu:SetText( "" )
	GUI_CloseMenu.Paint = function( self, w, h )
		surface.SetDrawColor( self:IsHovered() and CH_Purge.Colors.Red or color_white )
		surface.SetMaterial( CH_Purge.Materials.CloseIcon )
		surface.DrawTexturedRect( 0, 0, CH_Purge.ScrW * 0.0125, CH_Purge.ScrH * 0.02223 )
	end
	GUI_CloseMenu.DoClick = function()
		GUI_DashboardFrame:Remove()
	end
	
	local GUI_DashboardFrameBtn = vgui.Create( "DButton", GUI_DashboardFrame )
	GUI_DashboardFrameBtn:SetSize( CH_Purge.ScrW * 0.1, CH_Purge.ScrH * 0.04 )
	GUI_DashboardFrameBtn:SetPos( CH_Purge.ScrW * 0.005, CH_Purge.ScrH * 0.0475 )
	GUI_DashboardFrameBtn:SetText( "" )
	GUI_DashboardFrameBtn.Paint = function( self, w, h )
		surface.SetDrawColor( self:IsHovered() and CH_Purge.Colors.GMSBlue or CH_Purge.Colors.GrayBG )
		surface.DrawRect( 0, 0, w, h )

		surface.SetDrawColor( CH_Purge.Colors.GMSBlue )
		surface.DrawRect( 0, 0, 2, h )
		
		surface.SetDrawColor( color_white )
		surface.SetMaterial( CH_Purge.Materials.DashboardIcon )
		surface.DrawTexturedRect( w * 0.065, h * 0.2, CH_Purge.ScrW * 0.014065, CH_Purge.ScrH * 0.025 )
		
		draw.SimpleText( CH_Purge.LangString( "Dashboard" ), "CH_Purge_Font_Size9", w * 0.25, h / 2, color_white, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER )
	end
	GUI_DashboardFrameBtn.DoClick = function()
		GUI_DashboardFrame:Remove()
		
		CH_Purge.PurgeDashboard()
	end
	
	if CH_Purge.Config.EnablePurgeShop then
		local GUI_ShopFrameBtn = vgui.Create( "DButton", GUI_DashboardFrame )
		GUI_ShopFrameBtn:SetSize( CH_Purge.ScrW * 0.1, CH_Purge.ScrH * 0.04 )
		GUI_ShopFrameBtn:SetPos( CH_Purge.ScrW * 0.005, CH_Purge.ScrH * 0.095 )
		GUI_ShopFrameBtn:SetText( "" )
		GUI_ShopFrameBtn.Paint = function( self, w, h )
			surface.SetDrawColor( self:IsHovered() and CH_Purge.Colors.GMSBlue or CH_Purge.Colors.GrayBG )
			surface.DrawRect( 0, 0, w, h )

			surface.SetDrawColor( color_white )
			surface.SetMaterial( CH_Purge.Materials.ShopIcon )
			surface.DrawTexturedRect( w * 0.065, h * 0.2, CH_Purge.ScrW * 0.014065, CH_Purge.ScrH * 0.025 )
			
			draw.SimpleText( CH_Purge.LangString( "Shop" ), "CH_Purge_Font_Size9", w * 0.25, h / 2, self:IsHovered() and color_white or CH_Purge.Colors.WhiteAlpha2, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER )
		end
		GUI_ShopFrameBtn.DoClick = function()
			GUI_DashboardFrame:Remove()
			
			CH_Purge.ShopMenu()
		end
	end
	
	local GUI_LeaderboardFrameBtn = vgui.Create( "DButton", GUI_DashboardFrame )
	GUI_LeaderboardFrameBtn:SetSize( CH_Purge.ScrW * 0.1, CH_Purge.ScrH * 0.04 )
	GUI_LeaderboardFrameBtn:SetPos( CH_Purge.ScrW * 0.005, CH_Purge.Config.EnablePurgeShop and CH_Purge.ScrH * 0.1425 or CH_Purge.ScrH * 0.095 )
	GUI_LeaderboardFrameBtn:SetText( "" )
	GUI_LeaderboardFrameBtn.Paint = function( self, w, h )
		surface.SetDrawColor( self:IsHovered() and CH_Purge.Colors.GMSBlue or CH_Purge.Colors.GrayBG )
		surface.DrawRect( 0, 0, w, h )

		surface.SetDrawColor( color_white )
		surface.SetMaterial( CH_Purge.Materials.LeaderboardIcon )
		surface.DrawTexturedRect( w * 0.065, h * 0.2, CH_Purge.ScrW * 0.014065, CH_Purge.ScrH * 0.025 )
		
		draw.SimpleText( CH_Purge.LangString( "Leaderboards" ), "CH_Purge_Font_Size9", w * 0.25, h / 2, self:IsHovered() and color_white or CH_Purge.Colors.WhiteAlpha2, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER )
	end
	GUI_LeaderboardFrameBtn.DoClick = function()
		GUI_DashboardFrame:Remove()
		
		CH_Purge.LeaderboardMenu( "Kills" )
	end
	
	local GUI_InfoFrameBtn = vgui.Create( "DButton", GUI_DashboardFrame )
	GUI_InfoFrameBtn:SetSize( CH_Purge.ScrW * 0.1, CH_Purge.ScrH * 0.04 )
	GUI_InfoFrameBtn:SetPos( CH_Purge.ScrW * 0.005, CH_Purge.Config.EnablePurgeShop and CH_Purge.ScrH * 0.19 or CH_Purge.ScrH * 0.1425 )
	GUI_InfoFrameBtn:SetText( "" )
	GUI_InfoFrameBtn.Paint = function( self, w, h )
		surface.SetDrawColor( self:IsHovered() and CH_Purge.Colors.GMSBlue or CH_Purge.Colors.GrayBG )
		surface.DrawRect( 0, 0, w, h )

		surface.SetDrawColor( color_white )
		surface.SetMaterial( CH_Purge.Materials.InfoIcon )
		surface.DrawTexturedRect( w * 0.065, h * 0.2, CH_Purge.ScrW * 0.014065, CH_Purge.ScrH * 0.025 )
		
		draw.SimpleText( CH_Purge.LangString( "Information" ), "CH_Purge_Font_Size9", w * 0.25, h / 2, self:IsHovered() and color_white or CH_Purge.Colors.WhiteAlpha2, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER )
	end
	GUI_InfoFrameBtn.DoClick = function()
		GUI_DashboardFrame:Remove()
		
		CH_Purge.InfoMenu()
	end

	-- Whatever happens now
	local GUI_DashboardPanel = vgui.Create( "DPanel", GUI_DashboardFrame )
	GUI_DashboardPanel:SetSize( CH_Purge.ScrW * 0.487, CH_Purge.ScrH * 0.6 )
	GUI_DashboardPanel:SetPos( CH_Purge.ScrW * 0.109, CH_Purge.ScrH * 0.0475 )
	GUI_DashboardPanel.Paint = function( self, w, h )
		-- Background
		surface.SetDrawColor( color_transparent )
		surface.DrawRect( 0, 0, w, h )
		
		-- Top box with info
		surface.SetDrawColor( CH_Purge.Colors.GrayBG )
		surface.DrawRect( 0, 0, w, h * 0.146 )
		
		surface.SetFont( "CH_Purge_Font_Size14" )
		local welcome_back = CH_Purge.LangString( "Welcome to the purge" ) ..", ".. ply:Nick()
		local x, y = surface.GetTextSize( welcome_back )

		draw.SimpleText( welcome_back, "CH_Purge_Font_Size14", w * 0.01, h * 0.04, color_white, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER )
		
		draw.SimpleText( CH_Purge.LangString( "Here is an overview over the purge statistics, purge shop and purge leaderboards." ), "CH_Purge_Font_Size9", w * 0.01, h * 0.1, color_white, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER )

		surface.SetDrawColor( CH_Purge.Colors.Red )
		surface.SetMaterial( CH_Purge.Materials.SmallSkull )
		surface.DrawTexturedRect( w * 0.01 + ( x + CH_Purge.ScrW * 0.005 ), h * 0.021, CH_Purge.ScrW * 0.0157, CH_Purge.ScrH * 0.027 )
		
		
		-- Purge status and countdown
		surface.SetDrawColor( CH_Purge.Colors.GrayBG )
		surface.DrawRect( 0, h * 0.1575, w, h * 0.146 )
		
		local phase_time = CH_Purge.PhaseTimer
		local cur_time = CurTime()
		local formatted_time = CH_Purge.FormattedTime( math.Round( phase_time - cur_time ) )
		
		surface.SetFont( "CH_Purge_Font_Size14" )
		local status_txt = CH_Purge.LangString( "Purge Status" ) ..":"
		local x, y = surface.GetTextSize( status_txt )
		
		draw.SimpleText( status_txt, "CH_Purge_Font_Size14", w * 0.01, h * 0.195, color_white, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER )
		if CH_Purge.IsActive() then
			draw.SimpleText( CH_Purge.LangString( "Active" ), "CH_Purge_Font_Size14", w * 0.01 + ( x + CH_Purge.ScrW * 0.003 ), h * 0.195, CH_Purge.Colors.Green, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER )
			
			draw.SimpleText( CH_Purge.LangString( "Time Remaining" ) ..": ".. formatted_time, "CH_Purge_Font_Size10", w * 0.01, h * 0.26, color_white, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER )
		elseif CH_Purge.IsCountdown() then
			draw.SimpleText( CH_Purge.LangString( "Initializing Purge" ), "CH_Purge_Font_Size14", w * 0.01 + ( x + CH_Purge.ScrW * 0.003 ), h * 0.195, CH_Purge.Colors.Red, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER )
		
			draw.SimpleText( CH_Purge.LangString( "Starting In" ) ..": ".. formatted_time, "CH_Purge_Font_Size10", w * 0.01, h * 0.26, color_white, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER )
		else
			draw.SimpleText( CH_Purge.LangString( "Purge Inactive" ), "CH_Purge_Font_Size14", w * 0.01 + ( x + CH_Purge.ScrW * 0.003 ), h * 0.195, CH_Purge.Colors.Red, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER )
			
			if CH_Purge.Config.PurgeMode == "OS" then
				formatted_time = CH_Purge.Config.OSTimeToStartPurgeAt .." ".. CH_Purge.Config.OSTimeTimezone
			end
			
			draw.SimpleText( CH_Purge.Config.PurgeMode == "Manual" and CH_Purge.LangString( "Manual Activation Required" ) or CH_Purge.LangString( "Next Purge" ) ..": ".. formatted_time, "CH_Purge_Font_Size10", w * 0.01, h * 0.26, color_white, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER )
		end
		
		-- Stats
		surface.SetDrawColor( CH_Purge.Colors.GrayBG )
		surface.DrawRect( 0, h * 0.3175, w, h * 0.066 )
		
		draw.SimpleText( CH_Purge.LangString( "Showing statistics of the previous purge" ), "CH_Purge_Font_Size10", w * 0.5, h * 0.3475, color_white, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER )
		
		-- Most kills
		surface.SetDrawColor( CH_Purge.Colors.GrayBG )
		surface.DrawRect( 0, h * 0.397, w * 0.3275, h * 0.195 )
		
		draw.SimpleText( CH_Purge.LangString( "Most Kills" ), "CH_Purge_Font_Size14", w * 0.165, h * 0.435, color_white, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER )
		draw.SimpleText( CH_Purge.RoundStats["Kills"].Name, "CH_Purge_Font_Size12", w * 0.165, h * 0.495, color_white, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER )
		draw.SimpleText( string.Comma( CH_Purge.RoundStats["Kills"].Amount ), "CH_Purge_Font_Size10", w * 0.165, h * 0.55, color_white, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER )
		
		-- Most deaths
		surface.SetDrawColor( CH_Purge.Colors.GrayBG )
		surface.DrawRect( w * 0.336, h * 0.397, w * 0.3275, h * 0.195 )
		
		draw.SimpleText( CH_Purge.LangString( "Most Deaths" ), "CH_Purge_Font_Size14", w * 0.5, h * 0.435, color_white, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER )
		draw.SimpleText( CH_Purge.RoundStats["Deaths"].Name, "CH_Purge_Font_Size12", w * 0.5, h * 0.495, color_white, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER )
		draw.SimpleText( string.Comma( CH_Purge.RoundStats["Deaths"].Amount ), "CH_Purge_Font_Size10", w * 0.5, h * 0.55, color_white, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER )
		
		-- Most time alive
		surface.SetDrawColor( CH_Purge.Colors.GrayBG )
		surface.DrawRect( w * 0.6725, h * 0.397, w * 0.3275, h * 0.195 )
		
		draw.SimpleText( CH_Purge.LangString( "Most Time Alive" ), "CH_Purge_Font_Size14", w * 0.835, h * 0.435, color_white, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER )
		draw.SimpleText( CH_Purge.RoundStats["TimeAlive"].Name, "CH_Purge_Font_Size12", w * 0.835, h * 0.495, color_white, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER )
		draw.SimpleText( CH_Purge.FormatPlaytime( CH_Purge.RoundStats["TimeAlive"].Amount ), "CH_Purge_Font_Size10", w * 0.835, h * 0.55, color_white, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER )

		if not ply.CH_Purge_Stats then
			return
		end
		
		-- Personal stats
		surface.SetDrawColor( CH_Purge.Colors.GrayBG )
		surface.DrawRect( 0, h * 0.606, w, h * 0.066 )
		
		draw.SimpleText( CH_Purge.LangString( "Showing personal purge stats" ), "CH_Purge_Font_Size10", w * 0.5, h * 0.633, color_white, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER )
		
		-- Most kills
		surface.SetDrawColor( CH_Purge.Colors.GrayBG )
		surface.DrawRect( 0, h * 0.685, w * 0.3275, h * 0.145 )
		
		draw.SimpleText( CH_Purge.LangString( "Total Kills" ), "CH_Purge_Font_Size14", w * 0.165, h * 0.7225, color_white, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER )
		draw.SimpleText( ply.CH_Purge_Stats["Kills"] .." ".. CH_Purge.LangString( "kills" ), "CH_Purge_Font_Size12", w * 0.165, h * 0.7825, color_white, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER )
		
		-- Most deaths
		surface.SetDrawColor( CH_Purge.Colors.GrayBG )
		surface.DrawRect( w * 0.336, h * 0.685, w * 0.3275, h * 0.145 )
		
		draw.SimpleText( CH_Purge.LangString( "Total Deaths" ), "CH_Purge_Font_Size14", w * 0.5, h * 0.7225, color_white, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER )
		draw.SimpleText( ply.CH_Purge_Stats["Deaths"] .." ".. CH_Purge.LangString( "deaths" ), "CH_Purge_Font_Size12", w * 0.5, h * 0.7825, color_white, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER )
		
		-- Most time alive
		surface.SetDrawColor( CH_Purge.Colors.GrayBG )
		surface.DrawRect( w * 0.6725, h * 0.685, w * 0.3275, h * 0.145 )
		
		draw.SimpleText( CH_Purge.LangString( "Total Time Alive" ), "CH_Purge_Font_Size14", w * 0.835, h * 0.7225, color_white, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER )
		draw.SimpleText( CH_Purge.FormatPlaytime( ply.CH_Purge_Stats["TimeAlive"] ), "CH_Purge_Font_Size12", w * 0.835, h * 0.7825, color_white, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER )
	end
end

net.Receive( "CH_Purge_Net_OpenPurgeMenu", function( len, ply )
	CH_Purge.PurgeDashboard()
end )
