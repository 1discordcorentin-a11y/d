-- oink.industries
-- lua source: gamemodes/darkrp/gamemode/modules/terrorist/sh_challenges.lua
local challenges = {
	["complete_terrorist_missions"] = {
        hook = "Terrorist.MissionReward",
        name = "Successfully complete %s terrorist missions.",
        reward = 10,
		tiers = {
            [1] = 10,
            [2] = 50,
            [3] = 100,
			[4] = 250,
			[5] = 500
        },
		category = "Terrorists",
        goal = 100
    }
}

for id, tbl in pairs(challenges) do
	Cloud.Skills.RegisterChallenge(id, tbl) 
end 
