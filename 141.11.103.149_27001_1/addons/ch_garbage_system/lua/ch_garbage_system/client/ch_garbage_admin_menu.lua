-- oink.industries
-- lua source: addons/ch_garbage_system/lua/ch_garbage_system/client/ch_garbage_admin_menu.lua
local mat_close_menu = Material( "materials/craphead_scripts/ch_garbage_system/closebtn.png", "noclamp smooth" )
local back_button = Material( "materials/craphead_scripts/ch_garbage_system/arrowbtn.png", "noclamp smooth" )

function CH_GarbageSystem.AddTrashSpawn_Menu()
	if not LocalPlayer():IsAdmin() then
		return
	end
	
	local GUI_AddTrashSpawn_Frame = vgui.Create( "DFrame" )
	GUI_AddTrashSpawn_Frame:SetTitle( "" )
	GUI_AddTrashSpawn_Frame:SetSize( ScrW() * 0.2, ScrH() * 0.2 )
	GUI_AddTrashSpawn_Frame:Center()
	GUI_AddTrashSpawn_Frame.Paint = function( self, w, h )
		-- Draw frame
		draw.RoundedBox( 8, 0, 0, w, h, CH_GarbageSystem.Config.Themes[CH_GarbageSystem.Config.Theme].color_gray_light )
		-- Draw top
		draw.RoundedBoxEx( 8, 0, 0, w, ScrH() * 0.03, CH_GarbageSystem.Config.Themes[CH_GarbageSystem.Config.Theme].color_gray_dark, true, true, false, false )

		-- Draw the top title.
		draw.SimpleText( CH_GarbageSystem.Config.Lang["Add Trash Spawner"][CH_GarbageSystem.Config.Language], "CH_GARBAGE_UIText", w / 2, ScrH() * 0.015, CH_GarbageSystem.Config.Themes[CH_GarbageSystem.Config.Theme].color_white, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER )
	end
	GUI_AddTrashSpawn_Frame:MakePopup()
	GUI_AddTrashSpawn_Frame:SetDraggable( false )
	GUI_AddTrashSpawn_Frame:ShowCloseButton( false )
	
	local GUI_CloseMenu = vgui.Create( "DButton", GUI_AddTrashSpawn_Frame )
	GUI_CloseMenu:SetPos( ScrW() * 0.185, ScrH() * 0.01 )
	GUI_CloseMenu:SetSize( 16, 16 )
	GUI_CloseMenu:SetText( "" )
	GUI_CloseMenu.Paint = function( self, w, h )
		surface.SetDrawColor( color_white )
		surface.SetMaterial( mat_close_menu )
		surface.DrawTexturedRect( 0, 0, 16, 16 )
	end
	GUI_CloseMenu.DoClick = function()
		GUI_AddTrashSpawn_Frame:Remove()
	end
	
	local GUI_GoBack = vgui.Create( "DButton", GUI_AddTrashSpawn_Frame )
	GUI_GoBack:SetPos( ScrW() * 0.1725, ScrH() * 0.01 )
	GUI_GoBack:SetSize( 16, 16 )
	GUI_GoBack:SetText( "" )
	GUI_GoBack.Paint = function( self, w, h )
		surface.SetDrawColor( color_white )
		surface.SetMaterial( back_button )
		surface.DrawTexturedRect( 0, 0, 16, 16 )
	end
	GUI_GoBack.DoClick = function()
		CH_GarbageSystem.AdminMenu()
		
		GUI_AddTrashSpawn_Frame:Remove()
	end

	local GUI_GarbageTruckPanel = vgui.Create( "DPanel", GUI_AddTrashSpawn_Frame )
	GUI_GarbageTruckPanel:SetSize( ScrW() * 0.18, ScrH() * 0.14 )
	GUI_GarbageTruckPanel:SetPos( ScrW() * 0.01, ScrH() * 0.045 )
	GUI_GarbageTruckPanel.Paint = function( self, w, h )
		draw.RoundedBox( 8, 0, 0, w, h, CH_GarbageSystem.Config.Themes[CH_GarbageSystem.Config.Theme].color_gray_dark )
	end
	
	local GUI_TrashSpawner_NameEntry = vgui.Create( "DTextEntry", GUI_AddTrashSpawn_Frame )
	GUI_TrashSpawner_NameEntry:SetSize( ScrW() * 0.16, ScrH() * 0.04 )
	GUI_TrashSpawner_NameEntry:SetPos( ScrW() * 0.02, ScrH() * 0.065 )
	GUI_TrashSpawner_NameEntry:SetFont( "CH_GARBAGE_UIText" )
	GUI_TrashSpawner_NameEntry:SetTextColor( CH_GarbageSystem.Config.Themes[CH_GarbageSystem.Config.Theme].color_gray_dark )
	GUI_TrashSpawner_NameEntry:SetPlaceholderText( "Enter unique name" )
	GUI_TrashSpawner_NameEntry.OnEnter = function( self )
		chat.AddText( self:GetValue() )
	end
	
	local GUI_Button1 = vgui.Create( "DButton", GUI_GarbageTruckPanel )
	GUI_Button1:SetSize( ScrW() * 0.16, ScrH() * 0.045 )
	GUI_Button1:SetPos( GUI_GarbageTruckPanel:GetWide() / 2 - GUI_Button1:GetWide() / 2, ScrH() * 0.08 )
	GUI_Button1:SetTextColor( Color( 0, 0, 0, 255 ) )
	GUI_Button1:SetText( "" )
	GUI_Button1.Paint = function( self, w, h )
		if self:IsHovered() then
			draw.RoundedBox( 8, 0, 0, w, h, CH_GarbageSystem.Config.Themes[CH_GarbageSystem.Config.Theme].color_gray_trans )
		else
			draw.RoundedBox( 8, 0, 0, w, h, CH_GarbageSystem.Config.Themes[CH_GarbageSystem.Config.Theme].color_gray_light )
		end
		
		draw.SimpleText( CH_GarbageSystem.Config.Lang["Add Trash Spawner"][CH_GarbageSystem.Config.Language], "CH_GARBAGE_UIText", w / 2, h / 2, CH_GarbageSystem.Config.Themes[CH_GarbageSystem.Config.Theme].color_white, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER )
	end
		
	GUI_Button1.DoClick = function()
		local trash_spawn_name = GUI_TrashSpawner_NameEntry:GetValue()
		LocalPlayer():ConCommand( "ch_garbage_addtrashspawn ".. trash_spawn_name )
		
		GUI_AddTrashSpawn_Frame:Remove()
	end
end

function CH_GarbageSystem.RemoveTrashSpawn_Menu()
	if not LocalPlayer():IsAdmin() then
		return
	end
	
	local GUI_RemoveTrashSpawn_Frame = vgui.Create( "DFrame" )
	GUI_RemoveTrashSpawn_Frame:SetTitle( "" )
	GUI_RemoveTrashSpawn_Frame:SetSize( ScrW() * 0.2, ScrH() * 0.2 )
	GUI_RemoveTrashSpawn_Frame:Center()
	GUI_RemoveTrashSpawn_Frame.Paint = function( self, w, h )
		-- Draw frame
		draw.RoundedBox( 8, 0, 0, w, h, CH_GarbageSystem.Config.Themes[CH_GarbageSystem.Config.Theme].color_gray_light )
		-- Draw top
		draw.RoundedBoxEx( 8, 0, 0, w, ScrH() * 0.03, CH_GarbageSystem.Config.Themes[CH_GarbageSystem.Config.Theme].color_gray_dark, true, true, false, false )

		-- Draw the top title.
		draw.SimpleText( CH_GarbageSystem.Config.Lang["Remove Trash Spawner"][CH_GarbageSystem.Config.Language], "CH_GARBAGE_UIText", w / 2, ScrH() * 0.015, CH_GarbageSystem.Config.Themes[CH_GarbageSystem.Config.Theme].color_white, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER )
	end
	GUI_RemoveTrashSpawn_Frame:MakePopup()
	GUI_RemoveTrashSpawn_Frame:SetDraggable( false )
	GUI_RemoveTrashSpawn_Frame:ShowCloseButton( false )
	
	local GUI_CloseMenu = vgui.Create( "DButton", GUI_RemoveTrashSpawn_Frame )
	GUI_CloseMenu:SetPos( ScrW() * 0.185, ScrH() * 0.01 )
	GUI_CloseMenu:SetSize( 16, 16 )
	GUI_CloseMenu:SetText( "" )
	GUI_CloseMenu.Paint = function( self, w, h )
		surface.SetDrawColor( color_white )
		surface.SetMaterial( mat_close_menu )
		surface.DrawTexturedRect( 0, 0, 16, 16 )
	end
	GUI_CloseMenu.DoClick = function()
		GUI_RemoveTrashSpawn_Frame:Remove()
	end
	
	local GUI_GoBack = vgui.Create( "DButton", GUI_RemoveTrashSpawn_Frame )
	GUI_GoBack:SetPos( ScrW() * 0.1725, ScrH() * 0.01 )
	GUI_GoBack:SetSize( 16, 16 )
	GUI_GoBack:SetText( "" )
	GUI_GoBack.Paint = function( self, w, h )
		surface.SetDrawColor( color_white )
		surface.SetMaterial( back_button )
		surface.DrawTexturedRect( 0, 0, 16, 16 )
	end
	GUI_GoBack.DoClick = function()
		CH_GarbageSystem.AdminMenu()
		
		GUI_RemoveTrashSpawn_Frame:Remove()
	end
	
	local GUI_GarbageTruckPanel = vgui.Create( "DPanel", GUI_RemoveTrashSpawn_Frame )
	GUI_GarbageTruckPanel:SetSize( ScrW() * 0.18, ScrH() * 0.14 )
	GUI_GarbageTruckPanel:SetPos( ScrW() * 0.01, ScrH() * 0.045 )
	GUI_GarbageTruckPanel.Paint = function( self, w, h )
		draw.RoundedBox( 8, 0, 0, w, h, CH_GarbageSystem.Config.Themes[CH_GarbageSystem.Config.Theme].color_gray_dark )
	end
	
	local GUI_TrashSpawner_NameEntry = vgui.Create( "DTextEntry", GUI_RemoveTrashSpawn_Frame )
	GUI_TrashSpawner_NameEntry:SetSize( ScrW() * 0.16, ScrH() * 0.04 )
	GUI_TrashSpawner_NameEntry:SetPos( ScrW() * 0.02, ScrH() * 0.065 )
	GUI_TrashSpawner_NameEntry:SetFont( "CH_GARBAGE_UIText" )
	GUI_TrashSpawner_NameEntry:SetTextColor( CH_GarbageSystem.Config.Themes[CH_GarbageSystem.Config.Theme].color_gray_dark )
	GUI_TrashSpawner_NameEntry:SetPlaceholderText( "Enter spawner name" )
	GUI_TrashSpawner_NameEntry.OnEnter = function( self )
		chat.AddText( self:GetValue() )
	end
	
	local GUI_Button1 = vgui.Create( "DButton", GUI_GarbageTruckPanel )
	GUI_Button1:SetSize( ScrW() * 0.16, ScrH() * 0.045 )
	GUI_Button1:SetPos( GUI_GarbageTruckPanel:GetWide() / 2 - GUI_Button1:GetWide() / 2, ScrH() * 0.08 )
	GUI_Button1:SetTextColor( Color( 0, 0, 0, 255 ) )
	GUI_Button1:SetText( "" )
	GUI_Button1.Paint = function( self, w, h )
		if self:IsHovered() then
			draw.RoundedBox( 8, 0, 0, w, h, CH_GarbageSystem.Config.Themes[CH_GarbageSystem.Config.Theme].color_gray_trans )
		else
			draw.RoundedBox( 8, 0, 0, w, h, CH_GarbageSystem.Config.Themes[CH_GarbageSystem.Config.Theme].color_gray_light )
		end
		
		draw.SimpleText( CH_GarbageSystem.Config.Lang["Remove Trash Spawner"][CH_GarbageSystem.Config.Language], "CH_GARBAGE_UIText", w / 2, h / 2, CH_GarbageSystem.Config.Themes[CH_GarbageSystem.Config.Theme].color_white, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER )
	end
		
	GUI_Button1.DoClick = function()
		local trash_spawn_name = GUI_TrashSpawner_NameEntry:GetValue()
		LocalPlayer():ConCommand( "ch_garbage_removetrashspawn ".. trash_spawn_name )
		
		GUI_RemoveTrashSpawn_Frame:Remove()
	end
end

function CH_GarbageSystem.AdminMenu()
	if not LocalPlayer():IsAdmin() then
		return
	end
	
	local GUI_AdminFrame = vgui.Create( "DFrame" )
	GUI_AdminFrame:SetTitle( "" )
	GUI_AdminFrame:SetSize( ScrW() * 0.37, ScrH() * 0.44 )
	GUI_AdminFrame:Center()
	GUI_AdminFrame.Paint = function( self, w, h )
		-- Draw frame
		draw.RoundedBox( 8, 0, 0, w, h, CH_GarbageSystem.Config.Themes[CH_GarbageSystem.Config.Theme].color_gray_light )
		-- Draw top
		draw.RoundedBoxEx( 8, 0, 0, w, ScrH() * 0.03, CH_GarbageSystem.Config.Themes[CH_GarbageSystem.Config.Theme].color_gray_dark, true, true, false, false )

		-- Draw the top title.
		draw.SimpleText( CH_GarbageSystem.Config.Lang["Admin Menu"][CH_GarbageSystem.Config.Language], "CH_GARBAGE_UIText", w / 2, ScrH() * 0.015, CH_GarbageSystem.Config.Themes[CH_GarbageSystem.Config.Theme].color_white, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER )
	end
	GUI_AdminFrame:MakePopup()
	GUI_AdminFrame:SetDraggable( false )
	GUI_AdminFrame:ShowCloseButton( false )
	
	local GUI_CloseMenu = vgui.Create( "DButton", GUI_AdminFrame )
	GUI_CloseMenu:SetPos( ScrW() * 0.355, ScrH() * 0.01 )
	GUI_CloseMenu:SetSize( 16, 16 )
	GUI_CloseMenu:SetText( "" )
	GUI_CloseMenu.Paint = function( self, w, h )
		surface.SetDrawColor( color_white )
		surface.SetMaterial( mat_close_menu )
		surface.DrawTexturedRect( 0, 0, 16, 16 )
	end
	GUI_CloseMenu.DoClick = function()
		GUI_AdminFrame:Remove()
	end

	local GUI_GarbageTruckPanel = vgui.Create( "DPanel", GUI_AdminFrame )
	GUI_GarbageTruckPanel:SetSize( ScrW() * 0.35, ScrH() * 0.38 )
	GUI_GarbageTruckPanel:SetPos( ScrW() * 0.01, ScrH() * 0.045 )
	GUI_GarbageTruckPanel.Paint = function( self, w, h )
		draw.RoundedBox( 8, 0, 0, w, h, CH_GarbageSystem.Config.Themes[CH_GarbageSystem.Config.Theme].color_gray_dark )
	end
	
	local GUI_Button1 = vgui.Create( "DButton", GUI_GarbageTruckPanel )
	GUI_Button1:SetSize( ScrW() * 0.16, ScrH() * 0.045 )
	GUI_Button1:SetPos( ScrW() * 0.01, ScrH() * 0.02 )
	GUI_Button1:SetTextColor( Color( 0, 0, 0, 255 ) )
	GUI_Button1:SetText( "" )
	GUI_Button1.Paint = function( self, w, h )
		if self:IsHovered() then
			draw.RoundedBox( 8, 0, 0, w, h, CH_GarbageSystem.Config.Themes[CH_GarbageSystem.Config.Theme].color_gray_trans )
		else
			draw.RoundedBox( 8, 0, 0, w, h, CH_GarbageSystem.Config.Themes[CH_GarbageSystem.Config.Theme].color_gray_light )
		end
		
		draw.SimpleText( CH_GarbageSystem.Config.Lang["Save Dumpster Entities"][CH_GarbageSystem.Config.Language], "CH_GARBAGE_UIText", w / 2, h / 2, CH_GarbageSystem.Config.Themes[CH_GarbageSystem.Config.Theme].color_white, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER )
	end
		
	GUI_Button1.DoClick = function()
		LocalPlayer():ConCommand( "ch_garbage_savetrashdumpsters" )
		
		GUI_AdminFrame:Remove()
	end
	
	local GUI_Button2 = vgui.Create( "DButton", GUI_GarbageTruckPanel )
	GUI_Button2:SetSize( ScrW() * 0.16, ScrH() * 0.045 )
	GUI_Button2:SetPos( ScrW() * 0.01, ScrH() * 0.08 )
	GUI_Button2:SetTextColor( Color( 0, 0, 0, 255 ) )
	GUI_Button2:SetText( "" )
	GUI_Button2.Paint = function( self, w, h )
		if self:IsHovered() then
			draw.RoundedBox( 8, 0, 0, w, h, CH_GarbageSystem.Config.Themes[CH_GarbageSystem.Config.Theme].color_gray_trans )
		else
			draw.RoundedBox( 8, 0, 0, w, h, CH_GarbageSystem.Config.Themes[CH_GarbageSystem.Config.Theme].color_gray_light )
		end
		
		draw.SimpleText( CH_GarbageSystem.Config.Lang["Clear Dumpster Entities"][CH_GarbageSystem.Config.Language], "CH_GARBAGE_UIText", w / 2, h / 2, CH_GarbageSystem.Config.Themes[CH_GarbageSystem.Config.Theme].color_white, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER )
	end
		
	GUI_Button2.DoClick = function()
		LocalPlayer():ConCommand( "ch_garbage_cleartrashdumpsters" )
		
		GUI_AdminFrame:Remove()
	end
	
	local GUI_Button3 = vgui.Create( "DButton", GUI_GarbageTruckPanel )
	GUI_Button3:SetSize( ScrW() * 0.16, ScrH() * 0.045 )
	GUI_Button3:SetPos( ScrW() * 0.01, ScrH() * 0.14 )
	GUI_Button3:SetTextColor( Color( 0, 0, 0, 255 ) )
	GUI_Button3:SetText( "" )
	GUI_Button3.Paint = function( self, w, h )
		if self:IsHovered() then
			draw.RoundedBox( 8, 0, 0, w, h, CH_GarbageSystem.Config.Themes[CH_GarbageSystem.Config.Theme].color_gray_trans )
		else
			draw.RoundedBox( 8, 0, 0, w, h, CH_GarbageSystem.Config.Themes[CH_GarbageSystem.Config.Theme].color_gray_light )
		end
		
		draw.SimpleText( CH_GarbageSystem.Config.Lang["Save Bin Entities"][CH_GarbageSystem.Config.Language], "CH_GARBAGE_UIText", w / 2, h / 2, CH_GarbageSystem.Config.Themes[CH_GarbageSystem.Config.Theme].color_white, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER )
	end
		
	GUI_Button3.DoClick = function()
		LocalPlayer():ConCommand( "ch_garbage_savetrashbins" )
		
		GUI_AdminFrame:Remove()
	end
	
	local GUI_Button4 = vgui.Create( "DButton", GUI_GarbageTruckPanel )
	GUI_Button4:SetSize( ScrW() * 0.16, ScrH() * 0.045 )
	GUI_Button4:SetPos( ScrW() * 0.01, ScrH() * 0.2 )
	GUI_Button4:SetTextColor( Color( 0, 0, 0, 255 ) )
	GUI_Button4:SetText( "" )
	GUI_Button4.Paint = function( self, w, h )
		if self:IsHovered() then
			draw.RoundedBox( 8, 0, 0, w, h, CH_GarbageSystem.Config.Themes[CH_GarbageSystem.Config.Theme].color_gray_trans )
		else
			draw.RoundedBox( 8, 0, 0, w, h, CH_GarbageSystem.Config.Themes[CH_GarbageSystem.Config.Theme].color_gray_light )
		end
		
		draw.SimpleText( CH_GarbageSystem.Config.Lang["Clear Bin Entities"][CH_GarbageSystem.Config.Language], "CH_GARBAGE_UIText", w / 2, h / 2, CH_GarbageSystem.Config.Themes[CH_GarbageSystem.Config.Theme].color_white, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER )
	end
		
	GUI_Button4.DoClick = function()
		LocalPlayer():ConCommand( "ch_garbage_cleartrashbins" )
		
		GUI_AdminFrame:Remove()
	end
	
	local GUI_Button5 = vgui.Create( "DButton", GUI_GarbageTruckPanel )
	GUI_Button5:SetSize( ScrW() * 0.16, ScrH() * 0.045 )
	GUI_Button5:SetPos( ScrW() * 0.01, ScrH() * 0.26 )
	GUI_Button5:SetTextColor( Color( 0, 0, 0, 255 ) )
	GUI_Button5:SetText( "" )
	GUI_Button5.Paint = function( self, w, h )
		if self:IsHovered() then
			draw.RoundedBox( 8, 0, 0, w, h, CH_GarbageSystem.Config.Themes[CH_GarbageSystem.Config.Theme].color_gray_trans )
		else
			draw.RoundedBox( 8, 0, 0, w, h, CH_GarbageSystem.Config.Themes[CH_GarbageSystem.Config.Theme].color_gray_light )
		end
		
		draw.SimpleText( CH_GarbageSystem.Config.Lang["Add Trash Spawner"][CH_GarbageSystem.Config.Language], "CH_GARBAGE_UIText", w / 2, h / 2, CH_GarbageSystem.Config.Themes[CH_GarbageSystem.Config.Theme].color_white, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER )
	end
		
	GUI_Button5.DoClick = function()
		CH_GarbageSystem.AddTrashSpawn_Menu()
		
		GUI_AdminFrame:Remove()
	end
	
	local GUI_Button6 = vgui.Create( "DButton", GUI_GarbageTruckPanel )
	GUI_Button6:SetSize( ScrW() * 0.16, ScrH() * 0.045 )
	GUI_Button6:SetPos( ScrW() * 0.01, ScrH() * 0.32 )
	GUI_Button6:SetTextColor( Color( 0, 0, 0, 255 ) )
	GUI_Button6:SetText( "" )
	GUI_Button6.Paint = function( self, w, h )
		if self:IsHovered() then
			draw.RoundedBox( 8, 0, 0, w, h, CH_GarbageSystem.Config.Themes[CH_GarbageSystem.Config.Theme].color_gray_trans )
		else
			draw.RoundedBox( 8, 0, 0, w, h, CH_GarbageSystem.Config.Themes[CH_GarbageSystem.Config.Theme].color_gray_light )
		end
		
		draw.SimpleText( CH_GarbageSystem.Config.Lang["Remove Trash Spawner"][CH_GarbageSystem.Config.Language], "CH_GARBAGE_UIText", w / 2, h / 2, CH_GarbageSystem.Config.Themes[CH_GarbageSystem.Config.Theme].color_white, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER )
	end

	GUI_Button6.DoClick = function()
		CH_GarbageSystem.RemoveTrashSpawn_Menu()
		
		GUI_AdminFrame:Remove()
	end
	
	--[[
		RIGHT SIDE BUTTONS
	--]]
	local GUI_ButtonRight1 = vgui.Create( "DButton", GUI_GarbageTruckPanel )
	GUI_ButtonRight1:SetSize( ScrW() * 0.16, ScrH() * 0.045 )
	GUI_ButtonRight1:SetPos( ScrW() * 0.18, ScrH() * 0.02 )
	GUI_ButtonRight1:SetTextColor( Color( 0, 0, 0, 255 ) )
	GUI_ButtonRight1:SetText( "" )
	GUI_ButtonRight1.Paint = function( self, w, h )
		if self:IsHovered() then
			draw.RoundedBox( 8, 0, 0, w, h, CH_GarbageSystem.Config.Themes[CH_GarbageSystem.Config.Theme].color_gray_trans )
		else
			draw.RoundedBox( 8, 0, 0, w, h, CH_GarbageSystem.Config.Themes[CH_GarbageSystem.Config.Theme].color_gray_light )
		end
		
		draw.SimpleText( CH_GarbageSystem.Config.Lang["Set NPC Spawn"][CH_GarbageSystem.Config.Language], "CH_GARBAGE_UIText", w / 2, h / 2, CH_GarbageSystem.Config.Themes[CH_GarbageSystem.Config.Theme].color_white, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER )
	end
		
	GUI_ButtonRight1.DoClick = function()
		LocalPlayer():ConCommand( "ch_garbage_settrucknpcspawn" )
		
		GUI_AdminFrame:Remove()
	end
	
	local GUI_ButtonRight2 = vgui.Create( "DButton", GUI_GarbageTruckPanel )
	GUI_ButtonRight2:SetSize( ScrW() * 0.16, ScrH() * 0.045 )
	GUI_ButtonRight2:SetPos( ScrW() * 0.18, ScrH() * 0.08 )
	GUI_ButtonRight2:SetTextColor( Color( 0, 0, 0, 255 ) )
	GUI_ButtonRight2:SetText( "" )
	GUI_ButtonRight2.Paint = function( self, w, h )
		if self:IsHovered() then
			draw.RoundedBox( 8, 0, 0, w, h, CH_GarbageSystem.Config.Themes[CH_GarbageSystem.Config.Theme].color_gray_trans )
		else
			draw.RoundedBox( 8, 0, 0, w, h, CH_GarbageSystem.Config.Themes[CH_GarbageSystem.Config.Theme].color_gray_light )
		end
		
		draw.SimpleText( CH_GarbageSystem.Config.Lang["Add Truck Spawn"][CH_GarbageSystem.Config.Language], "CH_GARBAGE_UIText", w / 2, h / 2, CH_GarbageSystem.Config.Themes[CH_GarbageSystem.Config.Theme].color_white, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER )
	end
		
	GUI_ButtonRight2.DoClick = function()
		LocalPlayer():ConCommand( "ch_garbage_addtruckspawnpos" )
		
		GUI_AdminFrame:Remove()
	end
	
	local GUI_ButtonRight3 = vgui.Create( "DButton", GUI_GarbageTruckPanel )
	GUI_ButtonRight3:SetSize( ScrW() * 0.16, ScrH() * 0.045 )
	GUI_ButtonRight3:SetPos( ScrW() * 0.18, ScrH() * 0.14 )
	GUI_ButtonRight3:SetTextColor( Color( 0, 0, 0, 255 ) )
	GUI_ButtonRight3:SetText( "" )
	GUI_ButtonRight3.Paint = function( self, w, h )
		if self:IsHovered() then
			draw.RoundedBox( 8, 0, 0, w, h, CH_GarbageSystem.Config.Themes[CH_GarbageSystem.Config.Theme].color_gray_trans )
		else
			draw.RoundedBox( 8, 0, 0, w, h, CH_GarbageSystem.Config.Themes[CH_GarbageSystem.Config.Theme].color_gray_light )
		end
		
		draw.SimpleText( CH_GarbageSystem.Config.Lang["Clear Truck Spawns"][CH_GarbageSystem.Config.Language], "CH_GARBAGE_UIText", w / 2, h / 2, CH_GarbageSystem.Config.Themes[CH_GarbageSystem.Config.Theme].color_white, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER )
	end
		
	GUI_ButtonRight3.DoClick = function()
		LocalPlayer():ConCommand( "ch_garbage_clearalltruckspawns" )
		
		GUI_AdminFrame:Remove()
	end
end
concommand.Add( "ch_garbage_adminmenu", CH_GarbageSystem.AdminMenu )

net.Receive( "CH_GarbageSystem_ShowAdminMenu", function( len, ply )
	if not LocalPlayer():IsAdmin() then
		return
	end
	
	CH_GarbageSystem.AdminMenu()
end )
