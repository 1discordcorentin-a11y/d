-- oink.industries
-- lua source: gamemodes/darkrp/gamemode/modules/minigames_scenarios/gungame/sh_gungame.lua
local minigames = DarkRP.Minigames
local Deathmatch = assert(minigames.scenarios.deathmatch, "Load Deathmatch before Gun Game")
local GunGame = minigames.scenarios.gungame or class(Deathmatch)

Deathmatch.FinishOnReload()

GunGame.static.isDefaultScenario = false
GunGame.static.defaultLevelId = Deathmatch.defaultLevelId
GunGame.static.settingsDefaults = table.Copy(Deathmatch.settingsDefaults)
GunGame.settingsDefaults.scenarioId = "gungame"
GunGame.settingsDefaults.scenario.killLimit = nil
GunGame.settingsDefaults.scenario.weaponClasses = {"nxw_ak47", "nxw_m4a1", "nxw_mp5", "nxw_deagle", "nxw_glock", "nxw_dv2"}

if CLIENT then
	function GunGame.static:AddSettingsFields(form)
		Deathmatch.parent.AddSettingsFields(self, form)
		form:AddScenarioField("duration", 10, 3600)
		form:AddScenarioList("weaponClasses", 1, nil, "weaponSequence")
		form:AddScenarioList("attachments", 0, 32)
	end
end

function GunGame.static.ValidateSettings(config)
	return Deathmatch.ValidateLoadoutSettings(config)
end

function GunGame:ApplySettings(config)
	local applied, reason = Deathmatch.methods.ApplySettings(self, config)
	if not applied then return false, reason end

	self.killLimit = #self.weaponClasses
	return true
end

minigames.Register("gungame", GunGame)

