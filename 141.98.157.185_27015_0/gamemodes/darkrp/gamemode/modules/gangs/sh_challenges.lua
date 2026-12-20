-- oink.industries
-- lua source: gamemodes/darkrp/gamemode/modules/gangs/sh_challenges.lua
local challenges = {
	["level_up_gang"] = {
        hook = "Gang.LevelUp",
        name = "Level up a gang to %s times.",
        reward = 10,
		tiers = {
            [1] = 1,
            [2] = 5,
            [3] = 10
        },
		category = "Gangs",
        goal = 100
    },
	["prestige_gang"] = {
        hook = "Gang.Prestige",
        name = "Prestige a gang.",
        reward = 10,
		tiers = {
            [1] = 1
        },
		category = "Gangs",
        goal = 100
    },
}

for id, tbl in pairs(challenges) do
	Cloud.Skills.RegisterChallenge(id, tbl) 
end 
