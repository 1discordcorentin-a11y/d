-- oink.industries
-- lua source: addons/ch_garbage_system/lua/ch_garbage_system/client/ch_garbage_empty_trash_menu.lua
local mat_close_menu = Material( "materials/craphead_scripts/ch_garbage_system/closebtn.png", "noclamp smooth" )

net.Receive( "CH_GarbageSystem_ShowTrashConfirmationMenu", function( len, ply )
	local ent = net.ReadEntity()

	if not LocalPlayer():CH_GARBAGE_IsGarbageCollector() then
		return
	end
	
	local GUI_GarbageTruck_Frame = vgui.Create( "DFrame" )
	GUI_GarbageTruck_Frame:SetTitle( "" )
	GUI_GarbageTruck_Frame:SetSize( ScrW() * 0.2, ScrH() * 0.235 )
	GUI_GarbageTruck_Frame:Center()
	GUI_GarbageTruck_Frame.Paint = function( self, w, h )
		-- Draw frame
		draw.RoundedBox( 8, 0, 0, w, h, CH_GarbageSystem.Config.Themes[CH_GarbageSystem.Config.Theme].color_gray_light )
		-- Draw top
		draw.RoundedBoxEx( 8, 0, 0, w, ScrH() * 0.03, CH_GarbageSystem.Config.Themes[CH_GarbageSystem.Config.Theme].color_gray_dark, true, true, false, false )

		-- Draw the top title.
		draw.SimpleText( CH_GarbageSystem.Config.Lang["Empty Trash"][CH_GarbageSystem.Config.Language], "CH_GARBAGE_UIText", w / 2, ScrH() * 0.015, CH_GarbageSystem.Config.Themes[CH_GarbageSystem.Config.Theme].color_white, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER )
	end
	GUI_GarbageTruck_Frame:MakePopup()
	GUI_GarbageTruck_Frame:SetDraggable( false )
	GUI_GarbageTruck_Frame:ShowCloseButton( false )
	
	local GUI_CloseMenu = vgui.Create( "DButton", GUI_GarbageTruck_Frame )
	GUI_CloseMenu:SetPos( ScrW() * 0.185, ScrH() * 0.01 )
	GUI_CloseMenu:SetSize( 16, 16 )
	GUI_CloseMenu:SetText( "" )
	GUI_CloseMenu.Paint = function( self, w, h )
		surface.SetDrawColor( color_white )
		surface.SetMaterial( mat_close_menu )
		surface.DrawTexturedRect( 0, 0, 16, 16 )
	end
	GUI_CloseMenu.DoClick = function()
		GUI_GarbageTruck_Frame:Remove()
	end

	local GUI_GarbageTruckPanel = vgui.Create( "DPanel", GUI_GarbageTruck_Frame )
	GUI_GarbageTruckPanel:SetSize( ScrW() * 0.18, ScrH() * 0.175 )
	GUI_GarbageTruckPanel:SetPos( ScrW() * 0.01, ScrH() * 0.045 )
	GUI_GarbageTruckPanel.Paint = function( self, w, h )
		draw.RoundedBox( 8, 0, 0, w, h, CH_GarbageSystem.Config.Themes[CH_GarbageSystem.Config.Theme].color_gray_dark )
		
		-- Draw the worth
		if ent:GetClass() == "ch_garbage_trash_dumpster" then
			draw.SimpleTextOutlined( CH_GarbageSystem.Config.Lang["Dumpster Worth"][CH_GarbageSystem.Config.Language], "CH_GARBAGE_UITextLarge", w / 2, ScrH() * 0.025, CH_GarbageSystem.Config.Themes[CH_GarbageSystem.Config.Theme].color_white, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER, 2, CH_GarbageSystem.Config.Themes[CH_GarbageSystem.Config.Theme].color_black )
		else
			draw.SimpleTextOutlined( CH_GarbageSystem.Config.Lang["Bin Worth"][CH_GarbageSystem.Config.Language], "CH_GARBAGE_UITextLarge", w / 2, ScrH() * 0.025, CH_GarbageSystem.Config.Themes[CH_GarbageSystem.Config.Theme].color_white, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER, 2, CH_GarbageSystem.Config.Themes[CH_GarbageSystem.Config.Theme].color_black )
		end
		
		draw.SimpleTextOutlined( "Now: ".. DarkRP.formatMoney( ent:GetCurrentWorth() ), "CH_GARBAGE_UIText", w / 2, ScrH() * 0.06, CH_GarbageSystem.Config.Themes[CH_GarbageSystem.Config.Theme].color_green, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER, 2, CH_GarbageSystem.Config.Themes[CH_GarbageSystem.Config.Theme].color_black )
		draw.SimpleTextOutlined( "Max: ".. DarkRP.formatMoney( ent:GetMaxWorth() ), "CH_GARBAGE_UIText", w / 2, ScrH() * 0.085, CH_GarbageSystem.Config.Themes[CH_GarbageSystem.Config.Theme].color_red, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER, 2, CH_GarbageSystem.Config.Themes[CH_GarbageSystem.Config.Theme].color_black )
	end

	local GUI_RetrieveTruck_Button = vgui.Create( "DButton", GUI_GarbageTruckPanel )
	GUI_RetrieveTruck_Button:SetSize( ScrW() * 0.13, ScrH() * 0.04 )
	GUI_RetrieveTruck_Button:SetPos( GUI_GarbageTruckPanel:GetWide() / 2 - GUI_RetrieveTruck_Button:GetWide() / 2, ScrH() * 0.115 )
	GUI_RetrieveTruck_Button:SetTextColor( Color( 0, 0, 0, 255 ) )
	GUI_RetrieveTruck_Button:SetText( "" )
	GUI_RetrieveTruck_Button.Paint = function( self, w, h )
		if self:IsHovered() then
			draw.RoundedBox( 8, 0, 0, w, h, CH_GarbageSystem.Config.Themes[CH_GarbageSystem.Config.Theme].color_green_hovered )
		else
			draw.RoundedBox( 8, 0, 0, w, h, CH_GarbageSystem.Config.Themes[CH_GarbageSystem.Config.Theme].color_green )
		end
		
			draw.SimpleText( CH_GarbageSystem.Config.Lang["Empty Trash"][CH_GarbageSystem.Config.Language], "CH_GARBAGE_UIText", w / 2, h / 2, CH_GarbageSystem.Config.Themes[CH_GarbageSystem.Config.Theme].color_white, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER )
		end
			
	GUI_RetrieveTruck_Button.DoClick = function()
		net.Start( "CH_GarbageSystem_EmptyTrashContainer" )
			net.WriteEntity( ent )
		net.SendToServer()
			
		GUI_GarbageTruck_Frame:Remove()
	end
end )


