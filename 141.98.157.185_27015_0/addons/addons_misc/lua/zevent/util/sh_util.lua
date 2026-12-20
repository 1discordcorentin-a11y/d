-- oink.industries
-- lua source: addons/addons_misc/lua/zevent/util/sh_util.lua
/*
    Addon id: 5d8b797b-05d3-45b1-9efb-d4bfab61cce1
    Version: v3.4.5 (stable)
*/

zpn = zpn or {}

function zpn.IsProtected(ply)
	return IsValid(ply) and ply:IsPlayer() and Cloud.Zone.IsProtected(ply)
end

if SERVER then
	local damageSources = {
		zpn_boss = true,
		zpn_minion = true,
		zpn_ghost = true,
		zpn_bomb = true,
		zpn_fireball = true,
		zpn_firearea = true,
		zpn_slapper_fire = true,
	}

	hook.Add("EntityTakeDamage", "zpn.SafeZone", function(target, damage)
		if not zpn.IsProtected(target) then return end

		local attacker = damage:GetAttacker()
		local inflictor = damage:GetInflictor()
		if (IsValid(attacker) and damageSources[attacker:GetClass()]) or (IsValid(inflictor) and damageSources[inflictor:GetClass()]) then
			damage:SetDamage(0)
			return true
		end
	end)
end
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 03c78d3f69b10b5977526611a49a348ef2457a417cd5bb6708e294318ffc3cfc

function zpn.Print(msg)
	MsgC(Color(226, 147, 45), "[Zero´s PumpkinNight] -> ", Color(255, 255, 255), msg .. "\n")
end
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 76561198089950198
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 0cc19f78859fd6e5f660b9c6cd03822e699b4191cf02a9c6f92ad3f8398e5a45
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 76561198089950198
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- a0eb78232a70c2762ed04f9aac58879b454c8050f6df267f63af5a46e0d0a9b5

if (CLIENT) then
	// Returns the correct Icon depending on Candy Amount
	function zpn.CandyIcon(candy,max)
		if candy >= max then
			return "zpn_candy_large"
		elseif candy >= max / 2 then
			return "zpn_candy_medium"
		else
			return "zpn_candy_small"
		end
	end
end

