-- oink.industries
-- lua source: addons/addons_misc/lua/ch_purge/client/ch_purge_client.lua
CH_Purge.Colors = CH_Purge.Colors or {}
CH_Purge.Materials = CH_Purge.Materials or {}

CH_Purge.ScrW = ScrW()
CH_Purge.ScrH = ScrH()

--[[
	Cache materials
--]]
CH_Purge.Materials.Skull = Material( "materials/craphead_scripts/ch_purge/skull.png", "noclamp smooth" )
CH_Purge.Materials.CloseIcon = Material( "materials/craphead_scripts/ch_purge/close.png", "noclamp smooth" )
CH_Purge.Materials.Cursor = Material( "materials/craphead_scripts/ch_purge/cursor.png", "noclamp smooth" )
CH_Purge.Materials.Loading = Material( "materials/craphead_scripts/ch_purge/loading.png", "noclamp smooth" )

CH_Purge.Materials.SmallSkull = Material( "materials/craphead_scripts/ch_purge/small_skull.png", "noclamp smooth" )
CH_Purge.Materials.DashboardIcon = Material( "materials/craphead_scripts/ch_purge/dashboard.png", "noclamp smooth" )
CH_Purge.Materials.ShopIcon = Material( "materials/craphead_scripts/ch_purge/shop.png", "noclamp smooth" )
CH_Purge.Materials.LeaderboardIcon = Material( "materials/craphead_scripts/ch_purge/leaderboard.png", "noclamp smooth" )
CH_Purge.Materials.InfoIcon = Material( "materials/craphead_scripts/ch_purge/info.png", "noclamp smooth" )

CH_Purge.Materials.Info_Basics = Material( "materials/craphead_scripts/ch_purge/basics.png", "noclamp smooth" )
CH_Purge.Materials.Info_Phases = Material( "materials/craphead_scripts/ch_purge/phases.png", "noclamp smooth" )
CH_Purge.Materials.Info_Rewards = Material( "materials/craphead_scripts/ch_purge/rewards.png", "noclamp smooth" )

CH_Purge.Materials.Ent_Leaderboard = Material( "materials/craphead_scripts/ch_purge/trophy.png", "noclamp smooth" )
CH_Purge.Materials.Ent_Leaderboard_First = Material( "materials/craphead_scripts/ch_purge/first.png", "noclamp smooth" )
CH_Purge.Materials.Ent_Leaderboard_Second = Material( "materials/craphead_scripts/ch_purge/second.png", "noclamp smooth" )
CH_Purge.Materials.Ent_Leaderboard_Third = Material( "materials/craphead_scripts/ch_purge/third.png", "noclamp smooth" )

CH_Purge.Materials.Small_Leaderboard_First = Material( "materials/craphead_scripts/ch_purge/small_first.png", "noclamp smooth" )
CH_Purge.Materials.Small_Leaderboard_Second = Material( "materials/craphead_scripts/ch_purge/small_second.png", "noclamp smooth" )
CH_Purge.Materials.Small_Leaderboard_Third = Material( "materials/craphead_scripts/ch_purge/small_third.png", "noclamp smooth" )

--[[
	Cache colors
--]]
CH_Purge.Colors.GrayBG = Color( 30, 30, 30, 255 )
CH_Purge.Colors.GrayFront = Color( 22, 22, 22, 255 )
CH_Purge.Colors.GrayAlpha = Color( 22, 22, 22, 225 )

CH_Purge.Colors.Green = Color( 52, 178, 52, 255 )
CH_Purge.Colors.Red = Color( 201, 29, 29, 255 )
CH_Purge.Colors.WhiteAlpha = Color( 255, 255, 255, 5 )
CH_Purge.Colors.WhiteAlpha2 = Color( 255, 255, 255, 100 )
CH_Purge.Colors.GMSBlue = Color( 52, 152, 219, 255 )
