-- oink.industries
-- lua source: addons/addons_misc/lua/ch_purge/client/vgui/ch_purge_menu_round_stats.lua
net.Receive( "CH_Purge_Net_RoundStatsMenu", function()
	local ply = LocalPlayer()
	
	local GUI_RoundStats_Frame = vgui.Create( "DFrame" )
	GUI_RoundStats_Frame:SetTitle( "" )
	GUI_RoundStats_Frame:SetSize( CH_Purge.ScrW * 0.35, CH_Purge.ScrH * 0.5 )
	GUI_RoundStats_Frame:Center()
	GUI_RoundStats_Frame.Paint = function( self, w, h )
		-- Draw frame
		surface.SetDrawColor( CH_Purge.Colors.GrayFront )
		surface.DrawRect( 0, 0, w, h )
		
		-- Draw top
		surface.SetDrawColor( CH_Purge.Colors.GrayBG )
		surface.DrawRect( 0, 0, w, h * 0.08 )
		
		-- Draw the top title.
		draw.SimpleText( CH_Purge.LangString( "Round Statistics" ), "CH_Purge_Font_Size10", w / 2, h * 0.0375, color_white, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER )
		
		if not CH_Purge.RoundStats then
			return
		end
		
		-- Most kills
		surface.SetDrawColor( color_white )
		surface.SetMaterial( CH_Purge.Materials.Skull )
		surface.DrawTexturedRect( w * 0.075, h * 0.15, CH_Purge.ScrW * 0.03, CH_Purge.ScrW * 0.03 )
		
		draw.SimpleText( CH_Purge.RoundStats["Kills"].Name .." ".. CH_Purge.LangString( "got the most kills during the purge" ), "CH_Purge_Font_Size10", w * 0.175, h * 0.175, color_white, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER )
		draw.SimpleText( CH_Purge.RoundStats["Kills"].Amount .." ".. CH_Purge.LangString( "kills" ), "CH_Purge_Font_Size10", w * 0.175, h * 0.225, color_white, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER )
		
		-- Most deaths
		surface.SetDrawColor( color_white )
		surface.SetMaterial( CH_Purge.Materials.Skull )
		surface.DrawTexturedRect( w * 0.075, h * 0.475, CH_Purge.ScrW * 0.03, CH_Purge.ScrW * 0.03 )
		
		draw.SimpleText( CH_Purge.RoundStats["Deaths"].Name .." ".. CH_Purge.LangString( "died the most during the purge" ), "CH_Purge_Font_Size10", w * 0.175, h * 0.5, color_white, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER )
		draw.SimpleText( CH_Purge.RoundStats["Deaths"].Amount .." ".. CH_Purge.LangString( "deaths" ), "CH_Purge_Font_Size10", w * 0.175, h * 0.55, color_white, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER )
		
		-- Most time alive
		surface.SetDrawColor( color_white )
		surface.SetMaterial( CH_Purge.Materials.Skull )
		surface.DrawTexturedRect( w * 0.075, h * 0.8, CH_Purge.ScrW * 0.03, CH_Purge.ScrW * 0.03 )
		
		draw.SimpleText( CH_Purge.RoundStats["TimeAlive"].Name .." ".. CH_Purge.LangString( "was most alive during the purge" ), "CH_Purge_Font_Size10", w * 0.175, h * 0.825, color_white, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER )
		draw.SimpleText( CH_Purge.RoundStats["TimeAlive"].Amount .." ".. CH_Purge.LangString( "minutes" ), "CH_Purge_Font_Size10", w * 0.175, h * 0.875, color_white, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER )
	end
	GUI_RoundStats_Frame:MakePopup()
	GUI_RoundStats_Frame:SetDraggable( false )
	GUI_RoundStats_Frame:ShowCloseButton( false )
	
	local GUI_CloseMenu = vgui.Create( "DButton", GUI_RoundStats_Frame )
	GUI_CloseMenu:SetPos( CH_Purge.ScrW * 0.332, CH_Purge.ScrH * 0.01 )
	GUI_CloseMenu:SetSize( 24, 24 )
	GUI_CloseMenu:SetText( "" )
	GUI_CloseMenu.Paint = function( self, w, h )
		surface.SetDrawColor( self:IsHovered() and CH_Purge.Colors.Red or color_white )
		surface.SetMaterial( CH_Purge.Materials.CloseIcon )
		surface.DrawTexturedRect( 0, 0, CH_Purge.ScrW * 0.0125, CH_Purge.ScrH * 0.02223 )
	end
	GUI_CloseMenu.DoClick = function()
		GUI_RoundStats_Frame:Remove()
	end
end )
