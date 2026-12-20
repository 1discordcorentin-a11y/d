-- oink.industries
-- lua source: addons/ch_garbage_system/lua/ch_garbage_system/client/ch_garbage_truck_menu.lua
local mat_close_menu = Material( "materials/craphead_scripts/ch_garbage_system/closebtn.png", "noclamp smooth" )

net.Receive( "CH_GarbageSystem_NetworkGarbageTruck", function()
	LocalPlayer().CH_GARBAGE_CurrentGarbageTruck = net.ReadEntity()
end )

net.Receive( "CH_GarbageSystem_ShowTruckMenu", function()
	local ply = LocalPlayer()
	local cur_garbagetruck = ply.CH_GARBAGE_CurrentGarbageTruck
	local cur_garbagetruck_model = ""
	
	if IsValid( cur_garbagetruck ) then
		cur_garbagetruck_model = cur_garbagetruck:GetModel()
	end
	
	local GUI_GarbageTruck_Frame = vgui.Create( "DFrame" )
	GUI_GarbageTruck_Frame:SetTitle( "" )
	GUI_GarbageTruck_Frame:SetSize( ScrW() * 0.3, ScrH() * 0.46 )
	GUI_GarbageTruck_Frame:Center()
	GUI_GarbageTruck_Frame.Paint = function( self, w, h )
		-- Draw frame
		draw.RoundedBox( 8, 0, 0, w, h, CH_GarbageSystem.Config.Themes[CH_GarbageSystem.Config.Theme].color_gray_light )
		-- Draw top
		draw.RoundedBoxEx( 8, 0, 0, w, ScrH() * 0.03, CH_GarbageSystem.Config.Themes[CH_GarbageSystem.Config.Theme].color_gray_dark, true, true, false, false )

		-- Draw the top title.
		draw.SimpleText( CH_GarbageSystem.Config.Lang["Garbage Truck"][CH_GarbageSystem.Config.Language], "CH_GARBAGE_UIText", w / 2, ScrH() * 0.015, CH_GarbageSystem.Config.Themes[CH_GarbageSystem.Config.Theme].color_white, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER )
	end
	GUI_GarbageTruck_Frame:MakePopup()
	GUI_GarbageTruck_Frame:SetDraggable( false )
	GUI_GarbageTruck_Frame:ShowCloseButton( false )
	
	local GUI_CloseMenu = vgui.Create( "DButton", GUI_GarbageTruck_Frame )
	GUI_CloseMenu:SetPos( ScrW() * 0.285, ScrH() * 0.01 )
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
	GUI_GarbageTruckPanel:SetSize( ScrW() * 0.28, ScrH() * 0.4 )
	GUI_GarbageTruckPanel:SetPos( ScrW() * 0.01, ScrH() * 0.045 )
	GUI_GarbageTruckPanel.Paint = function( self, w, h )
		draw.RoundedBox( 8, 0, 0, w, h, CH_GarbageSystem.Config.Themes[CH_GarbageSystem.Config.Theme].color_gray_dark )
		
		-- Draw the garbage truck name.
		draw.SimpleText( CH_GarbageSystem.Config.GarbageTruckName, "CH_GARBAGE_UITextLarge", w / 2, ScrH() * 0.025, CH_GarbageSystem.Config.Themes[CH_GarbageSystem.Config.Theme].color_white, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER )
		
		-- Draw the description.
		draw.DrawText( CH_GarbageSystem.Config.Lang["Use the garbage truck to empty bins and dumpsters"][CH_GarbageSystem.Config.Language], "CH_GARBAGE_UITextSmall", w / 2, ScrH() * 0.045, CH_GarbageSystem.Config.Themes[CH_GarbageSystem.Config.Theme].color_white, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER )
	end
	
	local GUI_GarbageTruck_Model = vgui.Create( "DModelPanel", GUI_GarbageTruckPanel )
	GUI_GarbageTruck_Model:SetPos( ScrW() * 0.03, ScrH() * 0.1 )
	GUI_GarbageTruck_Model:SetSize( ScrW() * 0.25, ScrH() * 0.2 )
	GUI_GarbageTruck_Model:SetModel( CH_GarbageSystem.Config.GarbageTruckModel )
	
	GUI_GarbageTruck_Model:GetEntity():SetAngles( Angle( 12, 280, 17 ) )
	GUI_GarbageTruck_Model:SetColor( CH_GarbageSystem.Config.GarbageTruckColor )
	
	local mn, mx = GUI_GarbageTruck_Model.Entity:GetRenderBounds()
	local size = 0
	size = math.max( size, math.abs( mn.x ) + math.abs( mx.x ) )
	size = math.max( size, math.abs( mn.y ) + math.abs( mx.y ) )
	size = math.max( size, math.abs( mn.z ) + math.abs( mx.z ) )
	GUI_GarbageTruck_Model:SetFOV( 45 )
	GUI_GarbageTruck_Model:SetCamPos( Vector( size, size, size ) )
	GUI_GarbageTruck_Model:SetLookAt( (mn + mx) * 0.5 )
	function GUI_GarbageTruck_Model:LayoutEntity( Entity ) return end
	
	if cur_garbagetruck_model != CH_GarbageSystem.Config.GarbageTruckModel then
		local GUI_RetrieveTruck_Button = vgui.Create( "DButton", GUI_GarbageTruckPanel )
		GUI_RetrieveTruck_Button:SetSize( ScrW() * 0.13, ScrH() * 0.045 )
		GUI_RetrieveTruck_Button:SetPos( GUI_GarbageTruckPanel:GetWide() / 2 - GUI_RetrieveTruck_Button:GetWide() / 2, ScrH() * 0.34 )
		GUI_RetrieveTruck_Button:SetTextColor( Color( 0, 0, 0, 255 ) )
		GUI_RetrieveTruck_Button:SetText( "" )
		GUI_RetrieveTruck_Button.Paint = function( self, w, h )
			if self:IsHovered() then
				draw.RoundedBox( 8, 0, 0, w, h, CH_GarbageSystem.Config.Themes[CH_GarbageSystem.Config.Theme].color_green_hovered )
			else
				draw.RoundedBox( 8, 0, 0, w, h, CH_GarbageSystem.Config.Themes[CH_GarbageSystem.Config.Theme].color_green )
			end
			
				draw.SimpleText( CH_GarbageSystem.Config.Lang["Retrieve Truck"][CH_GarbageSystem.Config.Language], "CH_GARBAGE_UIText", w / 2, h / 2, CH_GarbageSystem.Config.Themes[CH_GarbageSystem.Config.Theme].color_white, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER )
			end
			
		GUI_RetrieveTruck_Button.DoClick = function()
			net.Start( "CH_GarbageSystem_SpawnGarbageTruck" )
			net.SendToServer()
			
			GUI_GarbageTruck_Frame:Remove()
		end
	else
		local GUI_RemoveTruck_Button = vgui.Create( "DButton", GUI_GarbageTruckPanel )
		GUI_RemoveTruck_Button:SetSize( ScrW() * 0.13, ScrH() * 0.045 )
		GUI_RemoveTruck_Button:SetPos( GUI_GarbageTruckPanel:GetWide() / 2 - GUI_RemoveTruck_Button:GetWide() / 2, ScrH() * 0.34 )
		GUI_RemoveTruck_Button:SetTextColor( Color( 0, 0, 0, 255 ) )
		GUI_RemoveTruck_Button:SetText( "" )
		GUI_RemoveTruck_Button.Paint = function( self, w, h )
			if self:IsHovered() then
				draw.RoundedBox( 8, 0, 0, w, h, CH_GarbageSystem.Config.Themes[CH_GarbageSystem.Config.Theme].color_red_hovered )
			else
				draw.RoundedBox( 8, 0, 0, w, h, CH_GarbageSystem.Config.Themes[CH_GarbageSystem.Config.Theme].color_red )
			end

			draw.SimpleText( CH_GarbageSystem.Config.Lang["Remove Truck"][CH_GarbageSystem.Config.Language], "CH_GARBAGE_UIText", w / 2, h / 2, CH_GarbageSystem.Config.Themes[CH_GarbageSystem.Config.Theme].color_white, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER )
		end
		GUI_RemoveTruck_Button.DoClick = function()
			net.Start( "CH_GarbageSystem_RemoveGarbageTruck" )
			net.SendToServer()
			
			ply.CH_GARBAGE_CurrentGarbageTruck = nil
			
			GUI_GarbageTruck_Frame:Remove()
		end
	end
end )


