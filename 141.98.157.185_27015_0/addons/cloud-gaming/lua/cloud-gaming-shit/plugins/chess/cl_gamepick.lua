-- oink.industries
-- lua source: addons/cloud-gaming/lua/cloud-gaming-shit/plugins/chess/cl_gamepick.lua
Chess = Chess or {}

local menu
local menuBoard

local function SendChoice( wantDraughts )
	if IsValid(menuBoard) then
		net.Start( "Chess.PickGame" )
			net.WriteEntity( menuBoard )
			net.WriteBool( wantDraughts )
		net.SendToServer()
	end

	menuBoard = nil
	if IsValid(menu) then menu:Remove() end
end

local function OpenPicker( board )
	if IsValid(menu) then menu:Remove() end
	menuBoard = board

	local w, h = math.Clamp( ScrW() * 0.25, 340, 460 ), math.Clamp( ScrH() * 0.25, 210, 280 )
	menu = vgui.Create( "dank_ui.top_menu" )
	Chess._PickMenu = menu
	menu:SetSize( w, h )
	menu:Center()
	menu:SetTitle( "Board Game" )
	menu:SetLastPage( "Pick a game" )
	menu.OnClose = function()
		menuBoard = nil
	end

	local panel = vgui.Create( "DPanel", menu )
	panel:SetSkin( "material_dark" )
	menu:AddPage( "Pick a game", panel )

	local header = DankUI.CreateLabel( panel, "Chess or Checkers?", "dank_ui.medium" )
	local descOne = DankUI.CreateLabel( panel, "Choose which game this board plays.", "dank_ui.small" )
	local descTwo = DankUI.CreateLabel( panel, "Press E on the table to change it later, while no game is running.", "dank_ui.small" )

	local chessBtn = vgui.Create( "DButton", panel )
	chessBtn:SetText( "Chess" )
	chessBtn.DoClick = function()
		SendChoice( false )
	end

	local checkersBtn = vgui.Create( "DButton", panel )
	checkersBtn:SetText( "Checkers" )
	checkersBtn.DoClick = function()
		SendChoice( true )
	end

	panel.PerformLayout = function( s, pw, ph )
		local pad = 10
		header:SetPos( pad, pad )
		descOne:SetPos( pad, pad + 40 )
		descTwo:SetPos( pad, pad + 60 )

		local buttonH = 36
		local halfW = (pw - pad*2 - 5) / 2
		local bottomY = ph - pad - buttonH
		chessBtn:SetPos( pad, bottomY )
		chessBtn:SetSize( halfW, buttonH )
		checkersBtn:SetPos( pad + halfW + 5, bottomY )
		checkersBtn:SetSize( halfW, buttonH )
	end
end

net.Receive( "Chess.PickGame", function()
	local board = net.ReadEntity()
	if not IsValid(board) then return end

	OpenPicker( board )
end)

if IsValid(Chess._PickMenu) then
	Chess._PickMenu:Remove()
	Chess._PickMenu = nil
end

