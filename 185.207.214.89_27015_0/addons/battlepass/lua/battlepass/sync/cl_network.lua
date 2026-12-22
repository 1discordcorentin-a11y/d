-- oink.industries
-- lua source: addons/battlepass/lua/battlepass/sync/cl_network.lua
net.Receive("BATTLEPASS_SyncData", function()
	do
		local genBytes = net.ReadUInt(16)
		local genCompressed = net.ReadData(genBytes)
		local genDecompressed = util.Decompress(genCompressed)

		local generated = util.JSONToTable(genDecompressed)
		BATTLEPASS.ClientData["quests_daily"] = generated["quests_daily"]
		BATTLEPASS.ClientData["quests_seasonal"] = generated["quests_seasonal"]
	end

	do
		local storedBytes = net.ReadUInt(16)
		local storedCompressed = net.ReadData(storedBytes)
		local storedDecompressed = util.Decompress(storedCompressed)

		local stored = util.JSONToTable(storedDecompressed)
		BATTLEPASS.ClientData["quests_stored"] = stored
	end

	local nextSeason = net.ReadUInt(31)
	BATTLEPASS.ClientData["next_season"] = nextSeason
end)

net.Receive("BATTLEPASS_SyncProgress", function()
	local inProgress = net.ReadTable()
	BATTLEPASS.ClientData["quests_progress"] = inProgress

	local hasCompleted = net.ReadTable()
	BATTLEPASS.ClientData["quests_completed"] = hasCompleted
end)
