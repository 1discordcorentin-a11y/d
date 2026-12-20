-- oink.industries
-- lua source: addons/addons_misc/lua/entities/ch_purge_leaderboard/cl_init.lua
include( "shared.lua" )
local imgui = include( "ch_purge/client/ch_purge_imgui.lua" )

--[[
	Cache some variables for the main screen
--]]
local sw, sh = 1785, 980
local pos = Vector( 44.6, 0.1, 28.5 )
local ang = Angle( 0, 180, 90 )
local scale = 0.05

--[[
	Initialize the entity
--]]
function ENT:Initialize()
	-- First leaderboard on init
	self:SCREEN_ShowLeaderboard( "Kills", false )
	
	self.SCREEN_LastRefreshed = 0
end

--[[
	DrawTranslucent function to draw 3d2d UI on ATM
--]]
function ENT:DrawTranslucent()
	self:DrawModel()
	
	if LocalPlayer():GetPos():DistToSqr( self:GetPos() ) >= CH_Purge.Config.DistanceTo3D2D then
		return
	end
	
	if imgui.Entity3D2D( self, pos, ang, scale ) then
		-- BG
		surface.SetDrawColor( CH_Purge.Colors.GrayFront )
		surface.DrawRect( 0, 0, sw, sh )
		
		-- Top
		surface.SetDrawColor( CH_Purge.Colors.GrayBG )
		surface.DrawRect( 0, 0, sw, 150 )

		-- Draw icons left and right
		surface.SetDrawColor( color_white )
		surface.SetMaterial( CH_Purge.Materials.Ent_Leaderboard )
		surface.DrawTexturedRect( 50, 30, 90, 90 )
		
		surface.SetDrawColor( color_white )
		surface.SetMaterial( CH_Purge.Materials.Ent_Leaderboard )
		surface.DrawTexturedRect( 1650, 30, 90, 90 )

		imgui.End3D2D()
	end
	
	-- 3D2D functions
	self.Draw3D2DPage()
end

--[[
	These functions are later used to store only the 3d2d that we're currently rendering for the player
--]]
function ENT.Draw3D2DPage()
end

--[[
	Format some text based on the board
--]]
local function CH_Purge_Board_FormatText( input, board )
	if board == "Kills" then
		return string.Comma( input ) .." ".. CH_Purge.LangString( "kills" )
	elseif board == "Deaths" then
		return string.Comma( input ) .." ".. CH_Purge.LangString( "deaths" )
	elseif board == "TimeAlive" then
		return CH_Purge.FormatPlaytime( input )
	end
	
	return input
end

local function CH_Purge_Board_FormatTitle( board )
	if board == "Kills" then
		return CH_Purge.LangString( "Most Kills" )
	elseif board == "Deaths" then
		return CH_Purge.LangString( "Most Deaths" )
	elseif board == "TimeAlive" then
		return CH_Purge.LangString( "Most Time Alive" )
	end
	
	return board
end

--[[
	Show a specified leaderboard
--]]
function ENT:SCREEN_ShowLeaderboard( board )
	local ply = LocalPlayer()

	self.Draw3D2DPage = function()
		if imgui.Entity3D2D( self, pos, ang, scale ) then
			local pressing = imgui.IsPressing()

			local leaderboard = CH_Purge.Leaderboards[ board ]
			
			if not leaderboard then
				-- Title
				draw.SimpleText( CH_Purge.LangString( "Purge Leaderboards" ), "CH_Purge_Font_2D3D_Size110", sw / 2, 70, color_white, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER )
				
				-- Network button
				surface.SetDrawColor( CH_Purge.Colors.GrayBG )
				surface.DrawRect( 540, 450, 700, 150 )
				
				draw.SimpleText( CH_Purge.LangString( "Network Leaderboards" ), "CH_Purge_Font_2D3D_Size70", sw / 2, 485, color_white, TEXT_ALIGN_CENTER, TEXT_ALIGN_TOP )
				
				local hovering = imgui.IsHovering( 540, 450, 700, 150 )
			
				if hovering and pressing then
					net.Start( "CH_Purge_Net_InitLeaderboards" )
					net.SendToServer()
				elseif hovering then
					surface.SetDrawColor( CH_Purge.Colors.GMSBlue )
					surface.DrawRect( 540, 450, 2, 150 )
					surface.DrawRect( 1238, 450, 2, 150 )
					surface.DrawRect( 540, 450, 700, 2 )
					surface.DrawRect( 540, 598, 700, 2 )
				else
					surface.SetDrawColor( CH_Purge.Colors.GMSBlue )
					surface.DrawRect( 540, 450, 2, 10 )
					surface.DrawRect( 540, 450, 10, 2 )
					surface.DrawRect( 540, 590, 2, 10 )
					surface.DrawRect( 540, 598, 10, 2 )
					surface.DrawRect( 1238, 450, 2, 10 )
					surface.DrawRect( 1230, 450, 10, 2 )
					surface.DrawRect( 1238, 590, 2, 10 )
					surface.DrawRect( 1230, 598, 10, 2 )
				end
			else
				-- Title
				draw.SimpleText( CH_Purge.LangString( "Purge Leaderboards" ), "CH_Purge_Font_2D3D_Size80", sw / 2, 45, CH_Purge.Colors.Red, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER )
				draw.SimpleText( CH_Purge_Board_FormatTitle( board ), "CH_Purge_Font_2D3D_Size60", sw / 2, 110, color_white, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER )
				
				-- Kills button
				surface.SetDrawColor( CH_Purge.Colors.GrayBG )
				surface.DrawRect( 21, 170, 565, 80 )
				
				draw.SimpleText( CH_Purge.LangString( "Kills" ), "CH_Purge_Font_2D3D_Size60", 300, 177.5, color_white, TEXT_ALIGN_CENTER, TEXT_ALIGN_TOP )
				
				local hovering = imgui.IsHovering( 21, 170, 565, 80 )
			
				if hovering and pressing then
					self:SCREEN_Refresh( "Kills" )
				elseif hovering then
					surface.SetDrawColor( CH_Purge.Colors.GMSBlue )
					surface.DrawRect( 21, 170, 2, 80 )
					surface.DrawRect( 584, 170, 2, 80 )
					surface.DrawRect( 21, 170, 565, 2 )
					surface.DrawRect( 21, 248, 565, 2 )
				else
					surface.SetDrawColor( CH_Purge.Colors.GMSBlue )
					surface.DrawRect( 21, 170, 2, 10 )
					surface.DrawRect( 21, 170, 10, 2 )
					surface.DrawRect( 21, 240, 2, 10 )
					surface.DrawRect( 21, 248, 10, 2 )
					surface.DrawRect( 584, 170, 2, 10 )
					surface.DrawRect( 575, 170, 10, 2 )
					surface.DrawRect( 584, 240, 2, 10 )
					surface.DrawRect( 575, 248, 10, 2 )
				end
				
				
				-- Deaths button
				surface.SetDrawColor( CH_Purge.Colors.GrayBG )
				surface.DrawRect( 607.5, 170, 565, 80 )
				
				draw.SimpleText( CH_Purge.LangString( "Deaths" ), "CH_Purge_Font_2D3D_Size60", sw / 2, 177.5, color_white, TEXT_ALIGN_CENTER, TEXT_ALIGN_TOP )
				
				local hovering = imgui.IsHovering( 607.5, 170, 565, 80 )
				
				if hovering and pressing then
					self:SCREEN_Refresh( "Deaths" )
				elseif hovering then
					surface.SetDrawColor( CH_Purge.Colors.GMSBlue )
					surface.DrawRect( 607.5, 170, 2, 80 )
					surface.DrawRect( 1170, 170, 2, 80 )
					surface.DrawRect( 607.5, 170, 565, 2 )
					surface.DrawRect( 607.5, 248, 565, 2 )
				else
					surface.SetDrawColor( CH_Purge.Colors.GMSBlue )
					surface.DrawRect( 607.5, 170, 2, 10 )
					surface.DrawRect( 607.5, 170, 10, 2 )
					surface.DrawRect( 607.5, 240, 2, 10 )
					surface.DrawRect( 607.5, 248, 10, 2 )
					surface.DrawRect( 1170, 170, 2, 10 )
					surface.DrawRect( 1162, 170, 10, 2 )
					surface.DrawRect( 1170, 240, 2, 10 )
					surface.DrawRect( 1162, 248, 10, 2 )
				end
				
				-- Time Alive button
				surface.SetDrawColor( CH_Purge.Colors.GrayBG )
				surface.DrawRect( 1195, 170, 565, 80 )
				
				draw.SimpleText( CH_Purge.LangString( "Time Alive" ), "CH_Purge_Font_2D3D_Size60", 1470, 177.5, color_white, TEXT_ALIGN_CENTER, TEXT_ALIGN_TOP )
				
				local hovering = imgui.IsHovering( 1195, 170, 565, 80 )
			
				if hovering and pressing then
					self:SCREEN_Refresh( "TimeAlive" )
				elseif hovering then
					surface.SetDrawColor( CH_Purge.Colors.GMSBlue )
					surface.DrawRect( 1195, 170, 2, 80 )
					surface.DrawRect( 1758, 170, 2, 80 )
					surface.DrawRect( 1195, 170, 565, 2 )
					surface.DrawRect( 1195, 248, 565, 2 )
				else
					surface.SetDrawColor( CH_Purge.Colors.GMSBlue )
					surface.DrawRect( 1195, 170, 2, 10 )
					surface.DrawRect( 1195, 170, 10, 2 )
					surface.DrawRect( 1195, 240, 2, 10 )
					surface.DrawRect( 1195, 248, 10, 2 )
					surface.DrawRect( 1758, 170, 2, 10 )
					surface.DrawRect( 1750, 170, 10, 2 )
					surface.DrawRect( 1758, 240, 2, 10 )
					surface.DrawRect( 1750, 248, 10, 2 )
				end

				-- First place
				surface.SetDrawColor( CH_Purge.Colors.GrayBG )
				surface.DrawRect( 607.5, 320, 565, 180 )
				
				surface.SetDrawColor( color_white )
				surface.SetMaterial( CH_Purge.Materials.Ent_Leaderboard_First )
				surface.DrawTexturedRect( 850, 300, 80, 80 )
				
				if leaderboard[1] then
					draw.SimpleText( leaderboard[1].Name, "CH_Purge_Font_2D3D_Size70", sw / 2, 370, color_white, TEXT_ALIGN_CENTER, TEXT_ALIGN_TOP )
					draw.SimpleText( CH_Purge_Board_FormatText( leaderboard[1].Amount, board ), "CH_Purge_Font_2D3D_Size60", sw / 2, 430, color_white, TEXT_ALIGN_CENTER, TEXT_ALIGN_TOP )
				end
				
				-- Second place
				surface.SetDrawColor( CH_Purge.Colors.GrayBG )
				surface.DrawRect( 20, 320, 565, 180 )
				
				surface.SetDrawColor( color_white )
				surface.SetMaterial( CH_Purge.Materials.Ent_Leaderboard_Second )
				surface.DrawTexturedRect( 265, 300, 80, 80 )
				
				if leaderboard[2] then
					draw.SimpleText( leaderboard[2].Name, "CH_Purge_Font_2D3D_Size70", 300, 370, color_white, TEXT_ALIGN_CENTER, TEXT_ALIGN_TOP )
					draw.SimpleText( CH_Purge_Board_FormatText( leaderboard[2].Amount, board ), "CH_Purge_Font_2D3D_Size60", 300, 430,  color_white, TEXT_ALIGN_CENTER, TEXT_ALIGN_TOP )
				end
				
				-- Third place
				surface.SetDrawColor( CH_Purge.Colors.GrayBG )
				surface.DrawRect( 1195, 320, 565, 180 )
				
				surface.SetDrawColor( color_white )
				surface.SetMaterial( CH_Purge.Materials.Ent_Leaderboard_Third )
				surface.DrawTexturedRect( 1425, 300, 80, 80 )
				
				if leaderboard[3] then
					draw.SimpleText( leaderboard[3].Name, "CH_Purge_Font_2D3D_Size70", 1470, 370, color_white, TEXT_ALIGN_CENTER, TEXT_ALIGN_TOP )
					draw.SimpleText( CH_Purge_Board_FormatText( leaderboard[3].Amount, board ), "CH_Purge_Font_2D3D_Size60", 1470, 430,  color_white, TEXT_ALIGN_CENTER, TEXT_ALIGN_TOP )
				end

				-- Fourth place
				surface.SetDrawColor( CH_Purge.Colors.GrayBG )
				surface.DrawRect( 0, 525, sw, 65 )
				
				if leaderboard[4] then
					draw.SimpleText( "#4", "CH_Purge_Font_2D3D_Size50", 300, 530, color_white, TEXT_ALIGN_CENTER, TEXT_ALIGN_TOP )
					draw.SimpleText( leaderboard[4].Name, "CH_Purge_Font_2D3D_Size50", sw / 2, 530, color_white, TEXT_ALIGN_CENTER, TEXT_ALIGN_TOP )
					draw.SimpleText( CH_Purge_Board_FormatText( leaderboard[4].Amount, board ), "CH_Purge_Font_2D3D_Size50", 1470, 530,  color_white, TEXT_ALIGN_CENTER, TEXT_ALIGN_TOP )
				end
				
				-- Fifth place
				if leaderboard[5] then
					draw.SimpleText( "#5", "CH_Purge_Font_2D3D_Size50", 300, 595, color_white, TEXT_ALIGN_CENTER, TEXT_ALIGN_TOP )
					draw.SimpleText( leaderboard[5].Name, "CH_Purge_Font_2D3D_Size50", sw / 2, 595, color_white, TEXT_ALIGN_CENTER, TEXT_ALIGN_TOP )
					draw.SimpleText( CH_Purge_Board_FormatText( leaderboard[5].Amount, board ), "CH_Purge_Font_2D3D_Size50", 1470, 595,  color_white, TEXT_ALIGN_CENTER, TEXT_ALIGN_TOP )
				end
				
				-- Six place
				surface.SetDrawColor( CH_Purge.Colors.GrayBG )
				surface.DrawRect( 0, 655, sw, 65 )
				
				if leaderboard[6] then
					draw.SimpleText( "#6", "CH_Purge_Font_2D3D_Size50", 300, 660, color_white, TEXT_ALIGN_CENTER, TEXT_ALIGN_TOP )
					draw.SimpleText( leaderboard[6].Name, "CH_Purge_Font_2D3D_Size50", sw / 2, 660, color_white, TEXT_ALIGN_CENTER, TEXT_ALIGN_TOP )
					draw.SimpleText( CH_Purge_Board_FormatText( leaderboard[6].Amount, board ), "CH_Purge_Font_2D3D_Size50", 1470, 660,  color_white, TEXT_ALIGN_CENTER, TEXT_ALIGN_TOP )
				end
				
				-- Seventh place
				if leaderboard[7] then
					draw.SimpleText( "#7", "CH_Purge_Font_2D3D_Size50", 300, 725, color_white, TEXT_ALIGN_CENTER, TEXT_ALIGN_TOP )
					draw.SimpleText( leaderboard[7].Name, "CH_Purge_Font_2D3D_Size50", sw / 2, 725, color_white, TEXT_ALIGN_CENTER, TEXT_ALIGN_TOP )
					draw.SimpleText( CH_Purge_Board_FormatText( leaderboard[7].Amount, board ), "CH_Purge_Font_2D3D_Size50", 1470, 725,  color_white, TEXT_ALIGN_CENTER, TEXT_ALIGN_TOP )
				end
				
				-- Eight place
				surface.SetDrawColor( CH_Purge.Colors.GrayBG )
				surface.DrawRect( 0, 785, sw, 65 )
				
				if leaderboard[8] then
					draw.SimpleText( "#8", "CH_Purge_Font_2D3D_Size50", 300, 790, color_white, TEXT_ALIGN_CENTER, TEXT_ALIGN_TOP )
					draw.SimpleText( leaderboard[8].Name, "CH_Purge_Font_2D3D_Size50", sw / 2, 790, color_white, TEXT_ALIGN_CENTER, TEXT_ALIGN_TOP )
					draw.SimpleText( CH_Purge_Board_FormatText( leaderboard[8].Amount, board ), "CH_Purge_Font_2D3D_Size50", 1470, 790,  color_white, TEXT_ALIGN_CENTER, TEXT_ALIGN_TOP )
				end
				
				-- Ninth place
				if leaderboard[9] then
					draw.SimpleText( "#9", "CH_Purge_Font_2D3D_Size50", 300, 855, color_white, TEXT_ALIGN_CENTER, TEXT_ALIGN_TOP )
					draw.SimpleText( leaderboard[9].Name, "CH_Purge_Font_2D3D_Size50", sw / 2, 855, color_white, TEXT_ALIGN_CENTER, TEXT_ALIGN_TOP )
					draw.SimpleText( CH_Purge_Board_FormatText( leaderboard[9].Amount, board ), "CH_Purge_Font_2D3D_Size50", 1470, 855,  color_white, TEXT_ALIGN_CENTER, TEXT_ALIGN_TOP )
				end
				
				-- Tenth place
				surface.SetDrawColor( CH_Purge.Colors.GrayBG )
				surface.DrawRect( 0, 915, sw, 65 )
				
				if leaderboard[10] then
					draw.SimpleText( "#10", "CH_Purge_Font_2D3D_Size50", 300, 920, color_white, TEXT_ALIGN_CENTER, TEXT_ALIGN_TOP )
					draw.SimpleText( leaderboard[10].Name, "CH_Purge_Font_2D3D_Size50", sw / 2, 920, color_white, TEXT_ALIGN_CENTER, TEXT_ALIGN_TOP )
					draw.SimpleText( CH_Purge_Board_FormatText( leaderboard[10].Amount, board ), "CH_Purge_Font_2D3D_Size50", 1470, 920,  color_white, TEXT_ALIGN_CENTER, TEXT_ALIGN_TOP )
				end
				
				-- button to refresh
				local cur_time = CurTime()
				
				if ( self.SCREEN_LastRefreshed or 0 ) < cur_time then
					local hovering = imgui.IsHovering( 1720, 925, 45, 45 )
					
					surface.SetDrawColor( not hovering and color_white or CH_Purge.Colors.GMSBlue )
					surface.SetMaterial( CH_Purge.Materials.Loading )
					if hovering then
						surface.DrawTexturedRectRotated( 1742.5, 947.5, 45, 45, cur_time * -75 )
					else
						surface.DrawTexturedRect( 1720, 925, 45, 45 )
					end
					
					if hovering and pressing then
						surface.PlaySound( "buttons/lightswitch2.wav" )
						
						net.Start( "CH_Purge_Net_InitLeaderboards" )
						net.SendToServer()
						
						self:SCREEN_Refresh( board )
						
						self.SCREEN_LastRefreshed = cur_time + 60
					end
				end
			end
			
			-- Draw curser
			imgui.xCursor( 0, 0, sw, sh )
			
			imgui.End3D2D()
		end
	end
end

--[[
	Loading screen
--]]
function ENT:SCREEN_Refresh( board )
	surface.PlaySound( "buttons/lightswitch2.wav" )
	
	self.Draw3D2DPage = function()
		if imgui.Entity3D2D( self, pos, ang, scale ) then
			-- Draw spinning loading icon
			surface.SetDrawColor( color_white )
			surface.SetMaterial( CH_Purge.Materials.Loading )
			surface.DrawTexturedRectRotated( sw / 2, 500, 256, 256, CurTime() * -75 )
			
			draw.SimpleText( CH_Purge.LangString( "Loading leaderboard" ), "CH_Purge_Font_2D3D_Size70", sw / 2, 700, color_white, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER )
			
			imgui.End3D2D()
		end
	end
	
	timer.Simple( 1, function()
		if IsValid( self ) then
			self:SCREEN_ShowLeaderboard( board )
		end
	end )
end
