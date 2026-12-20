-- oink.industries
-- lua source: addons/cloud-gaming/lua/cloud-gaming-shit/cl_player_data.lua
hook.Add("InitPostEntity", "Cloud.GetPlayerData", function()
	RunConsoleCommand("_load_data")
end)

net.Receive("Cloud.PlayerDataLoaded", function()
	hook.Run("Cloud.PlayerDataLoaded")
end)
