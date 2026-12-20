-- oink.industries
-- lua source: addons/addons_misc/lua/ch_purge/client/vgui/ch_purge_menu_info.lua
function CH_Purge.InfoMenu()
	local ply = LocalPlayer()
	
	local GUI_InfoFrame = vgui.Create( "DFrame" )
	GUI_InfoFrame:SetTitle( "" )
	GUI_InfoFrame:SetSize( CH_Purge.ScrW * 0.6, CH_Purge.ScrH * 0.6875 )
	GUI_InfoFrame:Center()
	GUI_InfoFrame.Paint = function( self, w, h )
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
	GUI_InfoFrame:MakePopup()
	GUI_InfoFrame:SetDraggable( false )
	GUI_InfoFrame:ShowCloseButton( false )
	
	local GUI_CloseMenu = vgui.Create( "DButton", GUI_InfoFrame )
	GUI_CloseMenu:SetPos( CH_Purge.ScrW * 0.582, CH_Purge.ScrH * 0.01 )
	GUI_CloseMenu:SetSize( 24, 24 )
	GUI_CloseMenu:SetText( "" )
	GUI_CloseMenu.Paint = function( self, w, h )
		surface.SetDrawColor( self:IsHovered() and CH_Purge.Colors.Red or color_white )
		surface.SetMaterial( CH_Purge.Materials.CloseIcon )
		surface.DrawTexturedRect( 0, 0, CH_Purge.ScrW * 0.0125, CH_Purge.ScrH * 0.02223 )
	end
	GUI_CloseMenu.DoClick = function()
		GUI_InfoFrame:Remove()
	end
	
	local GUI_DashboardFrameBtn = vgui.Create( "DButton", GUI_InfoFrame )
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
		GUI_InfoFrame:Remove()
		
		CH_Purge.PurgeDashboard()
	end
	
	if CH_Purge.Config.EnablePurgeShop then
		local GUI_ShopFrameBtn = vgui.Create( "DButton", GUI_InfoFrame )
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
			GUI_InfoFrame:Remove()
			
			CH_Purge.ShopMenu()
		end
	end
	
	local GUI_LeaderboardFrameBtn = vgui.Create( "DButton", GUI_InfoFrame )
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
		GUI_InfoFrame:Remove()
		
		CH_Purge.LeaderboardMenu( "Kills" )
	end
	
	local GUI_InfoFrameBtn = vgui.Create( "DButton", GUI_InfoFrame )
	GUI_InfoFrameBtn:SetSize( CH_Purge.ScrW * 0.1, CH_Purge.ScrH * 0.04 )
	GUI_InfoFrameBtn:SetPos( CH_Purge.ScrW * 0.005, CH_Purge.Config.EnablePurgeShop and CH_Purge.ScrH * 0.19 or CH_Purge.ScrH * 0.1425 )
	GUI_InfoFrameBtn:SetText( "" )
	GUI_InfoFrameBtn.Paint = function( self, w, h )
		surface.SetDrawColor( self:IsHovered() and CH_Purge.Colors.GMSBlue or CH_Purge.Colors.GrayBG )
		surface.DrawRect( 0, 0, w, h )

		surface.SetDrawColor( CH_Purge.Colors.GMSBlue )
		surface.DrawRect( 0, 0, 2, h )
		
		surface.SetDrawColor( color_white )
		surface.SetMaterial( CH_Purge.Materials.InfoIcon )
		surface.DrawTexturedRect( w * 0.065, h * 0.2, CH_Purge.ScrW * 0.014065, CH_Purge.ScrH * 0.025 )
		
		draw.SimpleText( CH_Purge.LangString( "Information" ), "CH_Purge_Font_Size9", w * 0.25, h / 2, color_white, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER )
	end
	GUI_InfoFrameBtn.DoClick = function()
		GUI_InfoFrame:Remove()
		
		CH_Purge.InfoMenu()
	end

	-- Whatever happens now
	local GUI_DashboardPanel = vgui.Create( "DPanel", GUI_InfoFrame )
	GUI_DashboardPanel:SetSize( CH_Purge.ScrW * 0.487, CH_Purge.ScrH * 0.6325 )
	GUI_DashboardPanel:SetPos( CH_Purge.ScrW * 0.109, CH_Purge.ScrH * 0.0475 )
	GUI_DashboardPanel.Paint = function( self, w, h )
		-- Background
		surface.SetDrawColor( color_transparent )
		surface.DrawRect( 0, 0, w, h )
		
		-- Top box
		surface.SetDrawColor( CH_Purge.Colors.GrayBG )
		surface.DrawRect( 0, 0, w, h * 0.325 )
		
		surface.SetFont( "CH_Purge_Font_Size22" )
		local title = CH_Purge.LangString( "Purge Basics" )
		local x, y = surface.GetTextSize( title )
		draw.SimpleText( title, "CH_Purge_Font_Size22", w * 0.015, h * 0.05, color_white, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER )
		
		surface.SetDrawColor( color_white )
		surface.SetMaterial( CH_Purge.Materials.Info_Basics )
		surface.DrawTexturedRect( w * 0.0175 + ( x + CH_Purge.ScrW * 0.007 ), h * 0.022, CH_Purge.ScrW * 0.02605, CH_Purge.ScrH * 0.04635 )
	
		local wrapped_text = DarkRP.textWrap( CH_Purge.LangString( "The purge is a time-based event that triggers with an emergency broadcast and a siren to launch the event. Weapons of class 4 and lower have been authorized for use during the purge. All other weapons are restricted. Government officials of ranking 10 have been granted immunity from the purge and shall not be harmed. Commencing at the siren, any and all crime, including murder, will be legal. Police, fire, and emergency medical services will be unavailable until the purge concludes." ), "CH_Purge_Font_Size8", w * 0.95 )
		draw.DrawText( wrapped_text, "CH_Purge_Font_Size8", w * 0.015, h * 0.097, color_white, TEXT_ALIGN_LEFT )

		-- Middle box
		surface.SetDrawColor( CH_Purge.Colors.GrayBG )
		surface.DrawRect( 0, h * 0.3375, w, h * 0.325 )
		
		surface.SetFont( "CH_Purge_Font_Size22" )
		local title = CH_Purge.LangString( "Purge Phases" )
		local x, y = surface.GetTextSize( title )
		draw.SimpleText( title, "CH_Purge_Font_Size22", w * 0.015, h * 0.3825, color_white, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER )
		
		surface.SetDrawColor( color_white )
		surface.SetMaterial( CH_Purge.Materials.Info_Phases )
		surface.DrawTexturedRect( w * 0.0175 + ( x + CH_Purge.ScrW * 0.007 ), h * 0.3525, CH_Purge.ScrW * 0.02605, CH_Purge.ScrH * 0.04635 )
	
		local wrapped_text = DarkRP.textWrap( CH_Purge.LangString( "The purge phases are Inactive, Initializing and Active. When the purge is inactive, you roleplay like usual and obey by the normal rules. When the purge is initializing, you should prepare your homes for raids and restock on weapons and ammunition. You should expect that your home will be raided and that people will try to kill you and there's no medics to help you. The active phase means that any and all crime, including murder, will be legal until the purge ends. The phases are announced via the large purge board, your heads up display and city sirens." ), "CH_Purge_Font_Size8", w * 0.95 )
		draw.DrawText( wrapped_text, "CH_Purge_Font_Size8", w * 0.015, h * 0.4325, color_white, TEXT_ALIGN_LEFT )
		
		-- Bottom box
		surface.SetDrawColor( CH_Purge.Colors.GrayBG )
		surface.DrawRect( 0, h * 0.674, w, h * 0.325 )
		
		surface.SetFont( "CH_Purge_Font_Size22" )
		local title = CH_Purge.LangString( "Purge Rewards" )
		local x, y = surface.GetTextSize( title )
		draw.SimpleText( title, "CH_Purge_Font_Size22", w * 0.015, h * 0.72, color_white, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER )
		
		surface.SetDrawColor( color_white )
		surface.SetMaterial( CH_Purge.Materials.Info_Rewards )
		surface.DrawTexturedRect( w * 0.0175 + ( x + CH_Purge.ScrW * 0.005 ), h * 0.69, CH_Purge.ScrW * 0.02605, CH_Purge.ScrH * 0.04635 )
		
		local wrapped_text = DarkRP.textWrap( CH_Purge.LangString( "There are multiple ways of earning rewards during the purge. Killing players and successfully lockpicking doors during the purge is one way to earn rewards. At the end of the purge, there are also announced winners of the purge. The player with the most kills receive a reward. The player with the longest alive streak also receives a reward. Rewards are given in purge points, darkrp cash and XP. Depending on which currencies the server have enabled." ), "CH_Purge_Font_Size8", w * 0.95 )
		draw.DrawText( wrapped_text, "CH_Purge_Font_Size8", w * 0.015, h * 0.77, color_white, TEXT_ALIGN_LEFT )
	end
end

net.Receive( "CH_Purge_Net_OpenPurgeInfoMenu", function( len, ply )
	CH_Purge.InfoMenu()
end )
