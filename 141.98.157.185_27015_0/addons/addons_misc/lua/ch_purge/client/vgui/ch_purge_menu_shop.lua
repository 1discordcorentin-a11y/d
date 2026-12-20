-- oink.industries
-- lua source: addons/addons_misc/lua/ch_purge/client/vgui/ch_purge_menu_shop.lua
function CH_Purge.ShopMenu()
	local ply = LocalPlayer()
	
	local GUI_ShopFrame = vgui.Create( "DFrame" )
	GUI_ShopFrame:SetTitle( "" )
	GUI_ShopFrame:SetSize( CH_Purge.ScrW * 0.6, CH_Purge.ScrH * 0.6875 )
	GUI_ShopFrame:Center()
	GUI_ShopFrame.Paint = function( self, w, h )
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
	GUI_ShopFrame:MakePopup()
	GUI_ShopFrame:SetDraggable( false )
	GUI_ShopFrame:ShowCloseButton( false )
	
	local GUI_CloseMenu = vgui.Create( "DButton", GUI_ShopFrame )
	GUI_CloseMenu:SetPos( CH_Purge.ScrW * 0.582, CH_Purge.ScrH * 0.01 )
	GUI_CloseMenu:SetSize( 24, 24 )
	GUI_CloseMenu:SetText( "" )
	GUI_CloseMenu.Paint = function( self, w, h )
		surface.SetDrawColor( self:IsHovered() and CH_Purge.Colors.Red or color_white )
		surface.SetMaterial( CH_Purge.Materials.CloseIcon )
		surface.DrawTexturedRect( 0, 0, CH_Purge.ScrW * 0.0125, CH_Purge.ScrH * 0.02223 )
	end
	GUI_CloseMenu.DoClick = function()
		GUI_ShopFrame:Remove()
	end
	
	local GUI_DashboardFrameBtn = vgui.Create( "DButton", GUI_ShopFrame )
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
		GUI_ShopFrame:Remove()
		
		CH_Purge.PurgeDashboard()
	end

	if CH_Purge.Config.EnablePurgeShop then
		local GUI_ShopFrameBtn = vgui.Create( "DButton", GUI_ShopFrame )
		GUI_ShopFrameBtn:SetSize( CH_Purge.ScrW * 0.1, CH_Purge.ScrH * 0.04 )
		GUI_ShopFrameBtn:SetPos( CH_Purge.ScrW * 0.005, CH_Purge.ScrH * 0.095 )
		GUI_ShopFrameBtn:SetText( "" )
		GUI_ShopFrameBtn.Paint = function( self, w, h )
			surface.SetDrawColor( self:IsHovered() and CH_Purge.Colors.GMSBlue or CH_Purge.Colors.GrayBG )
			surface.DrawRect( 0, 0, w, h )

			surface.SetDrawColor( CH_Purge.Colors.GMSBlue )
			surface.DrawRect( 0, 0, 2, h )
			
			surface.SetDrawColor( color_white )
			surface.SetMaterial( CH_Purge.Materials.ShopIcon )
			surface.DrawTexturedRect( w * 0.065, h * 0.2, CH_Purge.ScrW * 0.014065, CH_Purge.ScrH * 0.025 )
			
			draw.SimpleText( CH_Purge.LangString( "Shop" ), "CH_Purge_Font_Size9", w * 0.25, h / 2, color_white, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER )
		end
		GUI_ShopFrameBtn.DoClick = function()
			GUI_ShopFrame:Remove()
			
			CH_Purge.ShopMenu()
		end
	end
	
	local GUI_LeaderboardFrameBtn = vgui.Create( "DButton", GUI_ShopFrame )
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
		GUI_ShopFrame:Remove()
		
		CH_Purge.LeaderboardMenu( "Kills" )
	end
	
	local GUI_InfoFrameBtn = vgui.Create( "DButton", GUI_ShopFrame )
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
		GUI_ShopFrame:Remove()
		
		CH_Purge.InfoMenu()
	end

	-- The list of items
	local total_items = table.Count( CH_Purge.Shop )
	local purge_points = ply.CH_Purge_Points
	
	local GUI_ShopList = vgui.Create( "DPanelList", GUI_ShopFrame )
	GUI_ShopList:SetSize( CH_Purge.ScrW * 0.491, CH_Purge.ScrH * 0.6325 )
	GUI_ShopList:SetPos( CH_Purge.ScrW * 0.109, CH_Purge.ScrH * 0.0475 )
	GUI_ShopList:EnableVerticalScrollbar( true )
	GUI_ShopList:EnableHorizontal( true )
	GUI_ShopList:SetSpacing( 9 )
	GUI_ShopList.Paint = function( self, w, h )
		draw.RoundedBox( 0, 0, 0, w, h, color_transparent )
	end
	if ( GUI_ShopList.VBar ) then
		GUI_ShopList.VBar.Paint = function( self, w, h ) -- BG
			surface.SetDrawColor( CH_Purge.Colors.GrayBG )
			surface.DrawRect( 0, 0, 7, h )
		end
		
		GUI_ShopList.VBar.btnUp.Paint = function( self, w, h )
			surface.SetDrawColor( CH_Purge.Colors.GrayBG )
			surface.DrawRect( 0, 0, 7, h )
		end
		
		GUI_ShopList.VBar.btnGrip.Paint = function( self, w, h )
			surface.SetDrawColor( CH_Purge.Colors.GMSBlue )
			surface.DrawRect( 0, 0, 7, h )
		end
		
		GUI_ShopList.VBar.btnDown.Paint = function( self, w, h )
			surface.SetDrawColor( CH_Purge.Colors.GrayBG )
			surface.DrawRect( 0, 0, 7, h )
		end
	end
	
	for k, item in pairs( CH_Purge.Shop ) do
		local GUI_ItemPanel = vgui.Create( "DPanelList" )
		GUI_ItemPanel:SetSize( CH_Purge.ScrW * 0.487, CH_Purge.ScrH * 0.1351 )
		GUI_ItemPanel.Paint = function( self, w, h )
			-- Background
			surface.SetDrawColor( CH_Purge.Colors.GrayBG )
			if total_items <= 4 then
				surface.DrawRect( 0, 0, w, h )
			else
				surface.DrawRect( 0, 0, w * 0.986, h )
			end
			
			-- Name
			draw.SimpleText( item.Name, "CH_Purge_Font_Size12", w * 0.18, h * 0.185, color_white, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER )
			
			-- Description
			local wrapped_text = DarkRP.textWrap( item.Description, "CH_Purge_Font_Size8", w * 0.54 )
			draw.DrawText( wrapped_text, "CH_Purge_Font_Size8", w * 0.18, h * 0.3, CH_Purge.Colors.WhiteAlpha2, TEXT_ALIGN_LEFT )
			
			-- Price
			draw.SimpleText( string.Comma( item.Price ) .." ".. CH_Purge.LangString( "Points" ), "CH_Purge_Font_Size12", w * 0.972, h * 0.185, purge_points > item.Price and CH_Purge.Colors.Green or CH_Purge.Colors.Red, TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER )
		end

		local GUI_ItemModel = vgui.Create( "SpawnIcon", GUI_ItemPanel )
		GUI_ItemModel:SetSize( CH_Purge.ScrW * 0.08, CH_Purge.ScrH * 0.13 )
		GUI_ItemModel:SetPos( CH_Purge.ScrW * 0.005, CH_Purge.ScrH * 0.005 )
		GUI_ItemModel:SetModel( item.Model )
		GUI_ItemModel:SetVisible( true )
		GUI_ItemModel.PaintOver = function( self )
			EndTooltip( self )
		end
		GUI_ItemModel.OnMousePressed = function()
			return
		end
	
		local GUI_PurchaseItemBtn = vgui.Create( "DButton", GUI_ItemPanel )
		GUI_PurchaseItemBtn:SetSize( CH_Purge.ScrW * 0.125, CH_Purge.ScrH * 0.04 )
		GUI_PurchaseItemBtn:SetPos( CH_Purge.ScrW * 0.35, CH_Purge.ScrH * 0.085 )
		GUI_PurchaseItemBtn:SetText( "" )
		GUI_PurchaseItemBtn.Paint = function( self, w, h )
			if self:IsHovered() then
				surface.SetDrawColor( CH_Purge.Colors.GrayFront )
				surface.DrawRect( 0, 0, w, h )
			
				surface.SetDrawColor( purge_points > item.Price and CH_Purge.Colors.Green or CH_Purge.Colors.Red )
				surface.DrawRect( 0, 0, w, 1 )
				surface.DrawRect( 0, h-1, w, 1 )
				surface.DrawRect( w-1, 0, 1, h )
				surface.DrawRect( 0, 0, 1, h )
			else
				surface.SetDrawColor( CH_Purge.Colors.GrayFront )
				surface.DrawRect( 0, 0, w, h )
				
				surface.SetDrawColor( purge_points > item.Price and CH_Purge.Colors.Green or CH_Purge.Colors.Red )
				surface.DrawRect( 0, 0, 1, 10 )
				surface.DrawRect( 0, 0, 10, 1 )
				surface.DrawRect( 0, h-10, 1, 10 )
				surface.DrawRect( 0, h-1, 10, 1 )
				surface.DrawRect( w-1, 0, 1, 10 )
				surface.DrawRect( w-10, 0, 10, 1 )
				surface.DrawRect( w-1, h-10, 1, 10 )
				surface.DrawRect( w-10, h-1, 10, 1 )
			end
			
			draw.SimpleText( purge_points > item.Price and CH_Purge.LangString( "Purchase Item" ) or CH_Purge.LangString( "Cannot Afford" ), "CH_Purge_Font_Size9", w / 2, h / 2, color_white, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER )
		end
		GUI_PurchaseItemBtn.DoClick = function()
			if purge_points < item.Price then
				surface.PlaySound( "common/wpn_denyselect.wav" )
				return
			end
			
			net.Start( "CH_Purge_Net_BuyPurgeItem" )
				net.WriteString( k )
			net.SendToServer()
			
			GUI_ShopFrame:Remove()
		end
		
		
		GUI_ShopList:AddItem( GUI_ItemPanel )
	end
end
