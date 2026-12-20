-- oink.industries
-- lua source: gamemodes/darkrp/gamemode/base/turfs/sh_challenges.lua
local challenges = {
	["turf_kills"] = {
        hook = "Turf.PlayerDeath",
        name = "Get %s kills in turf wars.",
		customCheck = function(ply, attacker)
			return ply != attacker && ply:GetGang() != attacker:GetGang() && ply:GetGang() != nil && attacker:GetGang() != nil
		end,
		plyArgumentIndex = 2,
        reward = 30,
		tiers = {
            [1] = 100,
            [2] = 250,
            [3] = 500,
			[4] = 1000,
			[5] = 2500
        },
		category = "Gangs",
        goal = 100
    }
}

for id, tbl in pairs(challenges) do
	Cloud.Skills.RegisterChallenge(id, tbl) 
end 
