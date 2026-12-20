-- oink.industries
-- lua source: addons/addons_misc/lua/ch_purge/client/vgui/ch_purge_menu_leaderboard.lua
function CH_Purge.LeaderboardMenu( leaderboard )
	local ply = LocalPlayer()
	
	local GUI_LeaderboardFrame = vgui.Create( "DFrame" )
	GUI_LeaderboardFrame:SetTitle( "" )
	GUI_LeaderboardFrame:SetSize( CH_Purge.ScrW * 0.6, CH_Purge.ScrH * 0.6875 )
	GUI_LeaderboardFrame:Center()
	GUI_LeaderboardFrame.Paint = function( self, w, h )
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
	GUI_LeaderboardFrame:MakePopup()
	GUI_LeaderboardFrame:SetDraggable( false )
	GUI_LeaderboardFrame:ShowCloseButton( false )
	
	local GUI_CloseMenu = vgui.Create( "DButton", GUI_LeaderboardFrame )
	GUI_CloseMenu:SetPos( CH_Purge.ScrW * 0.582, CH_Purge.ScrH * 0.01 )
	GUI_CloseMenu:SetSize( 24, 24 )
	GUI_CloseMenu:SetText( "" )
	GUI_CloseMenu.Paint = function( self, w, h )
		surface.SetDrawColor( self:IsHovered() and CH_Purge.Colors.Red or color_white )
		surface.SetMaterial( CH_Purge.Materials.CloseIcon )
		surface.DrawTexturedRect( 0, 0, CH_Purge.ScrW * 0.0125, CH_Purge.ScrH * 0.02223 )
	end
	GUI_CloseMenu.DoClick = function()
		GUI_LeaderboardFrame:Remove()
	end
	
	local GUI_DashboardFrameBtn = vgui.Create( "DButton", GUI_LeaderboardFrame )
	GUI_DashboardFrameBtn:SetSize( CH_Purge.ScrW * 0.1, CH_Purge.ScrH * 0.04 )
	GUI_DashboardFrameBtn:SetPos( CH_Purge.ScrW * 0.005, CH_Purge.ScrH * 0.0475 )
	GUI_DashboardFrameBtn:SetText( "" )
	GUI_DashboardFrameBtn.Paint = function( self, w, h )
		surface.SetDrawColor( self:IsHovered() and CH_Purge.Colors.GMSBlue or CH_Purge.Colors.GrayBG )
		surface.DrawRect( 0, 0, w, h )

		surface.SetDrawColor( color_white )
		surface.SetMaterial( CH_Purge.Materials.DashboardIcon )
		surface.DrawTexturedRect( w * 0.065, h * 0.2, CH_Purge.ScrW * 0.014065, CH_Purge.ScrH * 0.025 )
		
		draw.SimpleText( CH_Purge.LangString( "Dashboard" ), "CH_Purge_Font_Size9", w * 0.25, h / 2, self:IsHovered() and color_white or CH_Purge.Colors.WhiteAlpha2, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER )
	end
	GUI_DashboardFrameBtn.DoClick = function()
		GUI_LeaderboardFrame:Remove()
		
		CH_Purge.PurgeDashboard()
	end
	
	if CH_Purge.Config.EnablePurgeShop then
		local GUI_ShopFrameBtn = vgui.Create( "DButton", GUI_LeaderboardFrame )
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
			GUI_LeaderboardFrame:Remove()
			
			CH_Purge.ShopMenu()
		end
	end
	
	local GUI_LeaderboardFrameBtn = vgui.Create( "DButton", GUI_LeaderboardFrame )
	GUI_LeaderboardFrameBtn:SetSize( CH_Purge.ScrW * 0.1, CH_Purge.ScrH * 0.04 )
	GUI_LeaderboardFrameBtn:SetPos( CH_Purge.ScrW * 0.005, CH_Purge.Config.EnablePurgeShop and CH_Purge.ScrH * 0.1425 or CH_Purge.ScrH * 0.095 )
	GUI_LeaderboardFrameBtn:SetText( "" )
	GUI_LeaderboardFrameBtn.Paint = function( self, w, h )
		surface.SetDrawColor( self:IsHovered() and CH_Purge.Colors.GMSBlue or CH_Purge.Colors.GrayBG )
		surface.DrawRect( 0, 0, w, h )

		surface.SetDrawColor( CH_Purge.Colors.GMSBlue )
		surface.DrawRect( 0, 0, 2, h )
		
		surface.SetDrawColor( color_white )
		surface.SetMaterial( CH_Purge.Materials.LeaderboardIcon )
		surface.DrawTexturedRect( w * 0.065, h * 0.2, CH_Purge.ScrW * 0.014065, CH_Purge.ScrH * 0.025 )
		
		draw.SimpleText( CH_Purge.LangString( "Leaderboards" ), "CH_Purge_Font_Size9", w * 0.25, h / 2, color_white, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER )
	end
	GUI_LeaderboardFrameBtn.DoClick = function()
		GUI_LeaderboardFrame:Remove()
		
		CH_Purge.LeaderboardMenu( "Kills" )
	end
	
	local GUI_InfoFrameBtn = vgui.Create( "DButton", GUI_LeaderboardFrame )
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
		GUI_LeaderboardFrame:Remove()
		
		CH_Purge.InfoMenu()
	end

	-- Select leaderboard buttons
	local GUI_MostKills_Btn = vgui.Create( "DButton", GUI_LeaderboardFrame )
	GUI_MostKills_Btn:SetSize( CH_Purge.ScrW * 0.0775, CH_Purge.ScrH * 0.04 )
	GUI_MostKills_Btn:SetPos( CH_Purge.ScrW * 0.109, CH_Purge.ScrH * 0.0475 )
	GUI_MostKills_Btn:SetText( "" )
	GUI_MostKills_Btn.Paint = function( self, w, h )
		surface.SetDrawColor( self:IsHovered() and CH_Purge.Colors.GMSBlue or CH_Purge.Colors.GrayBG )
		surface.DrawRect( 0, 0, w, h )
		
		if leaderboard == "Kills" then
			surface.SetDrawColor( CH_Purge.Colors.GMSBlue )
			surface.DrawRect( 0, h - 2, w, 2 )
		end
		
		draw.SimpleText( CH_Purge.LangString( "Most Kills" ), "CH_Purge_Font_Size8", w / 2, h * 0.475, ( leaderboard == "Kills" ) and color_white or CH_Purge.Colors.WhiteAlpha2, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER )
	end
	GUI_MostKills_Btn.DoClick = function()
		GUI_LeaderboardFrame:Remove()
		
		CH_Purge.LeaderboardMenu( "Kills" )
	end
	
	local GUI_MostDeaths_Btn = vgui.Create( "DButton", GUI_LeaderboardFrame )
	GUI_MostDeaths_Btn:SetSize( CH_Purge.ScrW * 0.0775, CH_Purge.ScrH * 0.04 )
	GUI_MostDeaths_Btn:SetPos( CH_Purge.ScrW * 0.191, CH_Purge.ScrH * 0.0475 )
	GUI_MostDeaths_Btn:SetText( "" )
	GUI_MostDeaths_Btn.Paint = function( self, w, h )
		surface.SetDrawColor( self:IsHovered() and CH_Purge.Colors.GMSBlue or CH_Purge.Colors.GrayBG )
		surface.DrawRect( 0, 0, w, h )

		if leaderboard == "Deaths" then
			surface.SetDrawColor( CH_Purge.Colors.GMSBlue )
			surface.DrawRect( 0, h - 2, w, 2 )
		end
		
		draw.SimpleText( CH_Purge.LangString( "Most Deaths" ), "CH_Purge_Font_Size8", w / 2, h * 0.475, ( leaderboard == "Deaths" or self:IsHovered() ) and color_white or CH_Purge.Colors.WhiteAlpha2, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER )
	end
	GUI_MostDeaths_Btn.DoClick = function()
		GUI_LeaderboardFrame:Remove()
		
		CH_Purge.LeaderboardMenu( "Deaths" )
	end
	
	local GUI_MostTimeAlive_Btn = vgui.Create( "DButton", GUI_LeaderboardFrame )
	GUI_MostTimeAlive_Btn:SetSize( CH_Purge.ScrW * 0.0775, CH_Purge.ScrH * 0.04 )
	GUI_MostTimeAlive_Btn:SetPos( CH_Purge.ScrW * 0.2725, CH_Purge.ScrH * 0.0475 )
	GUI_MostTimeAlive_Btn:SetText( "" )
	GUI_MostTimeAlive_Btn.Paint = function( self, w, h )
		surface.SetDrawColor( self:IsHovered() and CH_Purge.Colors.GMSBlue or CH_Purge.Colors.GrayBG )
		surface.DrawRect( 0, 0, w, h )

		if leaderboard == "TimeAlive" then
			surface.SetDrawColor( CH_Purge.Colors.GMSBlue )
			surface.DrawRect( 0, h - 2, w, 2 )
		end
		
		draw.SimpleText( CH_Purge.LangString( "Most Time Alive" ), "CH_Purge_Font_Size8", w / 2, h * 0.475, ( leaderboard == "TimeAlive" or self:IsHovered()) and color_white or CH_Purge.Colors.WhiteAlpha2, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER )
	end
	GUI_MostTimeAlive_Btn.DoClick = function()
		GUI_LeaderboardFrame:Remove()
		
		CH_Purge.LeaderboardMenu( "TimeAlive" )
	end
	
	local GUI_RefreshBoard_Btn = vgui.Create( "DButton", GUI_LeaderboardFrame )
	GUI_RefreshBoard_Btn:SetSize( CH_Purge.ScrW * 0.02, CH_Purge.ScrW * 0.02 )
	GUI_RefreshBoard_Btn:SetPos( CH_Purge.ScrW * 0.5782, CH_Purge.ScrH * 0.05 )
	GUI_RefreshBoard_Btn:SetText( "" )
	GUI_RefreshBoard_Btn.Paint = function( self, w, h )
		surface.SetDrawColor( not self:IsHovered() and color_white or CH_Purge.Colors.GMSBlue )
		surface.SetMaterial( CH_Purge.Materials.Loading )
		if self:IsHovered() then
			surface.DrawTexturedRectRotated( w / 2, h / 2, w * 0.9, h * 0.9, CurTime() * -75 )
		else
			surface.DrawTexturedRect( w * 0.05, h * 0.05, w * 0.9, h * 0.9 )
		end
		
	end
	GUI_RefreshBoard_Btn.DoClick = function()
		GUI_RefreshBoard_Btn:Remove()

		net.Start( "CH_Purge_Net_InitLeaderboards" )
		net.SendToServer()
		
		timer.Simple( 1, function()
			GUI_LeaderboardFrame:Remove()
			CH_Purge.LeaderboardMenu( leaderboard )
		end )
	end
	
	-- The leaderboard
	local GUI_LeaderboardsList = vgui.Create( "DPanelList", GUI_LeaderboardFrame )
	GUI_LeaderboardsList:SetSize( CH_Purge.ScrW * 0.491, CH_Purge.ScrH * 0.585 )
	GUI_LeaderboardsList:SetPos( CH_Purge.ScrW * 0.109, CH_Purge.ScrH * 0.095 )
	GUI_LeaderboardsList:EnableVerticalScrollbar( true )
	GUI_LeaderboardsList:EnableHorizontal( true )
	GUI_LeaderboardsList:SetSpacing( 8.5 )
	GUI_LeaderboardsList.Paint = function( self, w, h )
		draw.RoundedBox( 0, 0, 0, w, h, color_transparent )
	end
	if ( GUI_LeaderboardsList.VBar ) then
		GUI_LeaderboardsList.VBar.Paint = function( self, w, h ) -- BG
			surface.SetDrawColor( CH_Purge.Colors.GrayBG )
			surface.DrawRect( 0, 0, 7, h )
		end
		
		GUI_LeaderboardsList.VBar.btnUp.Paint = function( self, w, h )
			surface.SetDrawColor( CH_Purge.Colors.GrayBG )
			surface.DrawRect( 0, 0, 7, h )
		end
		
		GUI_LeaderboardsList.VBar.btnGrip.Paint = function( self, w, h )
			surface.SetDrawColor( CH_Purge.Colors.GMSBlue )
			surface.DrawRect( 0, 0, 7, h )
		end
		
		GUI_LeaderboardsList.VBar.btnDown.Paint = function( self, w, h )
			surface.SetDrawColor( CH_Purge.Colors.GrayBG )
			surface.DrawRect( 0, 0, 7, h )
		end
	end
	
	-- We have no leaderboards to show :(
	if not CH_Purge.Leaderboards[ leaderboard ] then
		return
	end
	
	local total_items = #CH_Purge.Leaderboards[ leaderboard ]
	
	for number, lead in ipairs( CH_Purge.Leaderboards[ leaderboard ] ) do
		if lead then
			local GUI_LeaderboardPanel = vgui.Create( "DPanelList" )
			GUI_LeaderboardPanel:SetSize( CH_Purge.ScrW * 0.487, CH_Purge.ScrH * 0.04 )
			GUI_LeaderboardPanel.Paint = function( self, w, h )
				-- Background
				surface.SetDrawColor( CH_Purge.Colors.GrayBG )
				if total_items <= 12 then
					surface.DrawRect( 0, 0, w, h )
				else
					surface.DrawRect( 0, 0, w * 0.986, h )
				end

				-- Place
				if number == 1 then
					surface.SetDrawColor( color_white )
					surface.SetMaterial( CH_Purge.Materials.Small_Leaderboard_First )
					surface.DrawTexturedRect( w * 0.03, h * 0.14, CH_Purge.ScrW * 0.01667, CH_Purge.ScrH * 0.02963 )
				elseif number == 2 then
					surface.SetDrawColor( color_white )
					surface.SetMaterial( CH_Purge.Materials.Small_Leaderboard_Second )
					surface.DrawTexturedRect( w * 0.03, h * 0.14, CH_Purge.ScrW * 0.01667, CH_Purge.ScrH * 0.02963 )
				elseif number == 3 then
					surface.SetDrawColor( color_white )
					surface.SetMaterial( CH_Purge.Materials.Small_Leaderboard_Third )
					surface.DrawTexturedRect( w * 0.03, h * 0.14, CH_Purge.ScrW * 0.01667, CH_Purge.ScrH * 0.02963 )
				else
					draw.SimpleText( "#".. number, "CH_Purge_Font_Size9", w * 0.035, h / 2, color_white, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER )
				end
				
				-- Name
				draw.SimpleText( lead.Name, "CH_Purge_Font_Size9", w * 0.175, h / 2, color_white, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER )

				-- Amount
				if leaderboard == "Kills" then
					draw.SimpleText( string.Comma( lead.Amount ) .." ".. CH_Purge.LangString( "kills" ), "CH_Purge_Font_Size9", w * 0.52, h / 2, color_white, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER )
				elseif leaderboard == "Deaths" then
					draw.SimpleText( string.Comma( lead.Amount ) .." ".. CH_Purge.LangString( "deaths" ), "CH_Purge_Font_Size9", w * 0.52, h / 2, color_white, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER )
				elseif leaderboard == "TimeAlive" then
					draw.SimpleText( CH_Purge.FormatPlaytime( lead.Amount ), "CH_Purge_Font_Size9", w * 0.52, h / 2, color_white, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER )
				end
			end

			GUI_LeaderboardsList:AddItem( GUI_LeaderboardPanel )
		end
	end
end
