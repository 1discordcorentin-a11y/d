-- oink.industries
-- lua source: gamemodes/darkrp/gamemode/modules/minigames_scenarios/team_deathmatch/sh_team_deathmatch.lua
local minigames = DarkRP.Minigames
local Deathmatch = assert(minigames.scenarios.deathmatch, "Load Deathmatch before Team Deathmatch")
local TeamDeathmatch = minigames.scenarios.team_deathmatch or class(Deathmatch)

Deathmatch.FinishOnReload()

TeamDeathmatch.static.isDefaultScenario = false
TeamDeathmatch.static.defaultLevelId = Deathmatch.defaultLevelId
TeamDeathmatch.static.settingsDefaults = table.Copy(Deathmatch.settingsDefaults)
TeamDeathmatch.settingsDefaults.scenarioId = "team_deathmatch"

if CLIENT then TeamDeathmatch.static.killLimitSettingLabel = "teamKillLimit" end

TeamDeathmatch.static.teamNames = {"match_tdm_red", "match_tdm_blue"}
TeamDeathmatch.static.teamColors = {Color(225, 100, 115), Color(105, 200, 245)}

minigames.Register("team_deathmatch", TeamDeathmatch)

