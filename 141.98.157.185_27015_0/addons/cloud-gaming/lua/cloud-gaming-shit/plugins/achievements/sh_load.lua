-- oink.industries
-- lua source: addons/cloud-gaming/lua/cloud-gaming-shit/plugins/achievements/sh_load.lua
Achievements = Achievements || {}

Achievements.All = {}
Achievements.IDToInt = {}
Achievements.IntToID = {}

function Achievements.Add(id, name, desc, goal, img, hookName, func)
	Achievements.All[id] = {
		name = name,
		desc = desc,
		goal = goal,
		img = img
	}

	if hookName then
		Achievements.All[id].hook = hookName
	end

	if func then
		Achievements.All[id].func = func
	end

	local int = #Achievements.IDToInt + 1
	Achievements.IDToInt[id] = int
	Achievements.IntToID[int] = id
end

function Achievements.NetWrite(ply, data)
	net.Start("Achievements")
		net.WritePlayer(ply)
		net.WriteUInt(#data, 5)
		for k, v in ipairs(data) do
			net.WriteUInt(Achievements.IDToInt[k], 5)
		end
	net.Broadcast()
end

function Achievements.NetRead()
	local data = {}

	local ply = net.ReadPlayer()
	local count = net.ReadUInt(5)
	for i = 1, count do
		local achievement = net.ReadUInt(5)
		data[achievement] = net.ReadUInt(5)
	end
	return data
end

Cloud.IncludeSH("sh_gang.lua")
Cloud.IncludeSH("sh_misc.lua")
Cloud.IncludeSH("sh_legacy_wallet.lua")
Cloud.IncludeSH("sh_staff.lua")
Cloud.IncludeSH("sh_hooks.lua")
Cloud.IncludeSV("sv_achievements.lua")
Cloud.IncludeCL("cl_achievements.lua")
