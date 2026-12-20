-- oink.industries
-- lua source: addons/cloud-gaming/lua/cloud-gaming-shit/plugins/achievements/sh_staff.lua
-- CGA rank weights: mod=3, supermod=4, admin=5, advisor=6, nino=7, admin+=8, superadmin=9+
-- CGA.RankChange fires as (ply, newRank, oldRank) or (steamId, newRank, oldRank) for offline SQL paths.
local function rankIdFromHookArg(first)
	if IsValid(first) and first:IsPlayer() then
		return first.GetRankID and first:GetRankID() or 0
	end
	if isstring(first) and Cloud and Cloud.FindPlayer then
		local ply = Cloud.FindPlayer(first, true)
		if IsValid(ply) and ply:IsPlayer() then
			return ply.GetRankID and ply:GetRankID() or 0
		end
	end
	return 0
end

Achievements.Add("staff_rank_mod", "Moderator", "Promoted to moderator", 1, "icon16/user_green.png", { "Cloud.PlayerDataLoaded", "CGA.RankChange" }, function(first)
	if rankIdFromHookArg(first) >= 3 then return 1 end
end)

Achievements.Add("staff_rank_admin", "Administrator", "Promoted to administrator", 1, "icon16/wrench.png", { "Cloud.PlayerDataLoaded", "CGA.RankChange" }, function(first)
	if rankIdFromHookArg(first) >= 5 then return 1 end
end)

Achievements.Add("staff_rank_adminplus", "Admin+", "Promoted to admin+", 1, "icon16/shield.png", { "Cloud.PlayerDataLoaded", "CGA.RankChange" }, function(first)
	if rankIdFromHookArg(first) >= 8 then return 1 end
end)

Achievements.Add("staff_rank_superadmin", "Super Admin", "Promoted to super admin", 1, "icon16/star.png", { "Cloud.PlayerDataLoaded", "CGA.RankChange" }, function(first)
	if rankIdFromHookArg(first) >= 9 then return 1 end
end)

Achievements.Add("meet_wilton", "Meet Wilton", "See Wilton", 1, "icon16/heart.png", "PlayerInitialSpawn", function(ply)
	if !IsValid(ply) or !ply:IsPlayer() then return end
	local wilton = "STEAM_0:1:5261809"
	for _, o in ipairs(player.GetAll()) do
		if o ~= ply and o:SteamID() == wilton then return 1 end
	end
end)

Achievements.Add("cp_civil_protector", "Civil Protector", "100 hours between CP jobs", 100, "icon16/shield.png")

