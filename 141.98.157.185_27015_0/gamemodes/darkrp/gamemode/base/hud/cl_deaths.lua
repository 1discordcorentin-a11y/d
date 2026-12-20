-- oink.industries
-- lua source: gamemodes/darkrp/gamemode/base/hud/cl_deaths.lua
KillFeed = KillFeed || {}

net.Receive("KillFeed", function()
	local victim = net.ReadPlayer()
	local inflictor = net.ReadEntity()
	local inflictor_str = ""
	local attacker = net.ReadPlayer()
	if (IsValid(victim) and IsValid(attacker)) then
		if IsValid(inflictor) then
			inflictor_str = inflictor:GetClass()
		end
		GAMEMODE:AddDeathNotice(attacker:Name(), attacker:Team(), inflictor_str, victim:Name(), victim:Team())
	end
	if victim == LocalPlayer() then
		local class = IsValid(inflictor) && inflictor:GetClass()
		local wep = class && weapons.Get(class)
		KillFeed.LastDeathInfo = {(wep && wep.PrintName) || class || "Unknown", attacker}
	end
end)
