-- oink.industries
-- lua source: lua/entities/gmod_wire_expression2/core/cl_player.lua
local lastStatus

hook.Add("OnEntityCreated", "wire_expression2_extension_player", function(ent)
	if not ent:IsPlayer() then return end

	local friends = {}
	for _, pl in ipairs(player.GetHumans()) do
		if pl:GetFriendStatus() == "friend" then
			table.insert(friends, pl:EntIndex())
		end
	end

	local status = table.concat(friends, ",")
	if status == lastStatus then return end
	RunConsoleCommand("wire_expression2_friend_status", status)
	lastStatus = status
end)

-- The server forgets disconnected friends, even if their slot is reused.
hook.Add("EntityRemoved", "wire_expression2_extension_player", function(ent)
	if ent:IsPlayer() and ent:GetFriendStatus() == "friend" then lastStatus = nil end
end)

