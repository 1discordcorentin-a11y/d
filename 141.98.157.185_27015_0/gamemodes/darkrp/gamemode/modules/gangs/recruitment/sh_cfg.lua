-- oink.industries
-- lua source: gamemodes/darkrp/gamemode/modules/gangs/recruitment/sh_cfg.lua
Gangs.Recruitment = Gangs.Recruitment or {}

Gangs.Recruitment.REQUEST = 1
Gangs.Recruitment.INSTANT = 2

Gangs.Recruitment.ListingCost = 100000

function Gangs.Recruitment.IsValidMessage(message)
	return message != "" && string.len(message) > 5 && string.len(message) <= 80 && !Cloud.ContainsBadWord(message)
end
