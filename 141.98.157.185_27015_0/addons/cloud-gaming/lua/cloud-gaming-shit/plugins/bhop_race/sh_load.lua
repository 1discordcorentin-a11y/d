-- oink.industries
-- lua source: addons/cloud-gaming/lua/cloud-gaming-shit/plugins/bhop_race/sh_load.lua
Cloud.BHopRace = Cloud.BHopRace or {}
Cloud.BHopRace.MessageID = Cloud.Message.Register(Color(80, 175, 255), "Bhop")

if SERVER then
	print("[CLOUD-AI] Including bhop_race plugin")
	-- Pool net messages in a shared-loaded file to ensure they're always registered
	-- before any client tries to `net.Start` them.
	util.AddNetworkString("BHopRace.Active")
	util.AddNetworkString("BHopRace.Builder.Sync")
	util.AddNetworkString("BHopRace.Builder.Clear")
	util.AddNetworkString("BHopRace.Builder.Save")
	util.AddNetworkString("BHopRace.Builder.Load")
	util.AddNetworkString("BHopRace.Menu.Open")
	util.AddNetworkString("BHopRace.Menu.RaceRuns")
	util.AddNetworkString("BHopRace.Leaderboard.Request")
	util.AddNetworkString("BHopRace.Leaderboard.Sync")
end

Cloud.IncludeSH("sh_cfg.lua")
Cloud.IncludeSV("sv_bhop_race.lua")
Cloud.IncludeCL("cl_bhop_race.lua")
Cloud.IncludeCL("cl_leaderboard.lua")
Cloud.IncludeCL("cl_race_admin.lua")

hook.Run("BHopRace.Load") 

