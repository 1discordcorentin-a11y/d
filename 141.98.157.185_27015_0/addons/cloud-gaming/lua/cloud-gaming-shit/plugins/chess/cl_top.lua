-- oink.industries
-- lua source: addons/cloud-gaming/lua/cloud-gaming-shit/plugins/chess/cl_top.lua
Chess = Chess or {}

local Columns = {
	{ x = 8, w = 36 },
	{ x = 48, w = 148 },
	{ x = 200, w = 181 },
	{ x = 385, w = 50 },
}

local function AddRow( scroll, rank, name, steamid, elo )
	local row = vgui.Create( "DPanel" )
	row:SetTall( 26 )
	row.Paint = function( s, w, h )
		draw.RoundedBox( 0, 0, 0, w, h, DankUI.Panel )
		surface.SetDrawColor( DankUI.Outline )
		surface.DrawOutlinedRect( 0, 0, w, h )
	end

	local values = { rank, name, steamid, elo }
	for i = 1, 4 do
		local lbl = DankUI.CreateLabel( row, tostring( values[i] ), "dank_ui.small" )
		lbl:SetPos( Columns[i].x, 4 )
		lbl:SetWide( Columns[i].w )
	end

	scroll:AddItem( row )
end

local Top10
local function ChessTop10( typ )
	if IsValid(Top10) then Top10:Remove() end

	typ = typ or "Chess"

	Top10 = vgui.Create( "dank_ui.frame" )
	Chess._Top10 = Top10
	Top10:SetSize( 450, 245 )
	Top10:Center()
	Top10:SetTitle( "Top 10 "..typ.." Elo ratings" )

	local pnl = vgui.Create( "DPanel", Top10 )
	pnl:SetSkin( "material_dark" )
	pnl.Paint = function() end
	pnl:SetTall( 20 )
	pnl:Dock( BOTTOM )

	Top10.Rank = DankUI.CreateLabel( pnl, "", "dank_ui.small" )
	Top10.Rank:Dock( LEFT )
	Top10.Rank:SetWide( 220 )

	Top10.Updated = DankUI.CreateLabel( pnl, "", "dank_ui.small" )
	Top10.Updated:Dock( RIGHT )
	Top10.Updated:SetWide( 150 )

	Top10.List = vgui.Create( "dank_ui.scroll", Top10 )
	Top10.List:SetPos( 5, 32 )
	Top10.List:SetSize( 440, 183 )
	Top10.List:SetSpacing( 2 )

	AddRow( Top10.List, "", "Loading...", "", "" )

	net.Start( "Chess.Top10" ) net.WriteString( typ ) net.SendToServer()
end
local function DraughtsTop10()
	ChessTop10( "Draughts" )
end
concommand.Add( "chess_top", function( p,c,a ) ChessTop10() end)
concommand.Add( "checkers_top", function( p,c,a ) DraughtsTop10() end)

net.Receive( "Chess.OpenTop", function()
	ChessTop10( net.ReadString() )
end)

local function SecondsToTime( num )
	if num>=60 then
		return ("%i minute%s"):format( math.floor(num/60), num>=120 and "s" or "")
	else
		return ("%i second%s"):format( num, num>=2 and "s" or "")
	end
end

net.Receive( "Chess.Top10", function()
	if not (IsValid(Top10) and IsValid(Top10.List)) then return end

	Top10.List:Reset()

	local typ = net.ReadString()
	Top10:SetTitle( "Top 10 "..typ.." Elo ratings" )

	AddRow( Top10.List, "Rank", "Name", "SteamID", "Elo" )

	local count = net.ReadUInt( 5 )
	for i=1, count do
		local name = net.ReadString()
		local steamid64 = net.ReadString()
		local elo = net.ReadInt( 16 )
		AddRow( Top10.List, i, name, steamid64, elo )
	end
	if count==0 then
		AddRow( Top10.List, "", "No rated players yet.", "", "" )
	end

	Top10.Rank:SetText( "You are rank "..net.ReadString() )
	Top10.Rank:SizeToContents()

	local age = net.ReadUInt( 16 )
	Top10.Updated:SetText( ("Updated %s ago."):format( SecondsToTime( math.max(age, 1) ) ) )
	Top10.Updated:SizeToContents()
end)

if IsValid(Chess._Top10) then
	Chess._Top10:Remove()
	Chess._Top10 = nil
end

