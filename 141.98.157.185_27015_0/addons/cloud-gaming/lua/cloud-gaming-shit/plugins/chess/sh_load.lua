-- oink.industries
-- lua source: addons/cloud-gaming/lua/cloud-gaming-shit/plugins/chess/sh_load.lua
Chess = Chess or {}
Chess.MessageID = Cloud.Message.Register( Color( 133, 212, 250 ), "Board" )

if SERVER then
	CreateConVar( "chess_wagers", 1, FCVAR_ARCHIVE, "Set whether players can wager on their chess games." )
	CreateConVar( "chess_debug", 0, FCVAR_ARCHIVE, "Debug mode." )
	CreateConVar( "chess_limitmoves", 1, FCVAR_ARCHIVE, "Enable 50 move rule." )
else
	CreateConVar( "chess_gridletters", 1, FCVAR_ARCHIVE, "Show grid letters." )
end

Cloud.IncludeSH( "sh_player_ext.lua" )
Cloud.IncludeSV( "sv_elo.lua" )
Cloud.IncludeSV( "sv_spawns.lua" )
Cloud.IncludeCL( "cl_top.lua" )
Cloud.IncludeCL( "cl_gamepick.lua" )

