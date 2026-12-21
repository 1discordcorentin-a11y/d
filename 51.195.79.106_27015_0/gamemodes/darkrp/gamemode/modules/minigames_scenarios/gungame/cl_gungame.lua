-- oink.industries
-- lua source: gamemodes/darkrp/gamemode/modules/minigames_scenarios/gungame/cl_gungame.lua
local GunGame = assert(DarkRP.Minigames.scenarios.gungame, "Load the shared Gun Game class first")

GunGame.FinishOnReload()

function GunGame:GetScoreboardObjective(pl)
	local total = #self.weaponClasses
	local stage = math.min(total, pl:GetNWInt("match_dm_score") + 1)
	local weaponClass = self.weaponClasses[stage]
	local stored = weapons.GetStored(weaponClass)
	local name = stored and stored.PrintName
	return {
		label = name and name ~= "" and language.GetPhrase(name) or weaponClass,
		value = string.format("%d/%d", stage, total),
	}
end

