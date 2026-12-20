-- oink.industries
-- lua source: addons/cloud-gaming/lua/cloud-gaming-shit/plugins/achievements/cl_achievements.lua
Achievements.PlayerData = Achievements.PlayerData or {}
Achievements.PendingCallbacks = Achievements.PendingCallbacks or {}

function Achievements.RequestForPlayer(ply, callback)
	if !IsValid(ply) or !ply:IsPlayer() then return end
	Achievements.PendingCallbacks[ply] = callback
	net.Start("Achievements.Request")
		net.WriteEntity(ply)
	net.SendToServer()
end

net.Receive("Achievements.SendTo", function()
	local target = net.ReadEntity()
	if !IsValid(target) then return end
	local count = net.ReadUInt(8)
	local data = {}
	for i = 1, count do
		local id = net.ReadString()
		local progress = net.ReadUInt(16)
		if id and id != "" then
			data[id] = progress == 65535 and true or progress
		end
	end
	Achievements.PlayerData[target] = data
	local cb = Achievements.PendingCallbacks[target]
	if cb then
		Achievements.PendingCallbacks[target] = nil
		cb(data)
	end
end)

