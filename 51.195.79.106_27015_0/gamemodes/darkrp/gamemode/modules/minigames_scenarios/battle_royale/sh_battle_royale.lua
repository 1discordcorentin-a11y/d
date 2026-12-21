-- oink.industries
-- lua source: gamemodes/darkrp/gamemode/modules/minigames_scenarios/battle_royale/sh_battle_royale.lua
local minigames = DarkRP.Minigames
if minigames.active and minigames.active.scenarioId == "battle_royale" then minigames.active:Finish("reload") end

local BaseCombatScenario = assert(DarkRP.MinigamesScenarios.BaseCombatScenario, "Load the combat base before the Battle Royale class")
local BattleRoyale = minigames.scenarios.battle_royale or class(BaseCombatScenario)
assert(BattleRoyale.parent == BaseCombatScenario, "Battle Royale must inherit the combat base")
BattleRoyale.static.capacity = 64
BattleRoyale.static.defaultLevelId = "rockford_battle_royale"
BattleRoyale.static.settingsDefaults = {
	scenarioId = "battle_royale",
	common = {minPlayers = 1, maxPlayers = 64, botCount = 0},
	scenario = BaseCombatScenario.RuleDefaults({}),
}

if CLIENT then BattleRoyale.static.lockBotCountSetting = true end

function BattleRoyale.static.ValidateSettings(config)
	if config.common.botCount ~= 0 then return false, "match_br_bots_unavailable" end

	return BaseCombatScenario.ValidateSettings(config)
end

function BattleRoyale:ApplySettings(config)
	local projection = self.levelRuntime
	if not projection or not projection.arena or type(projection.spawns) ~= "table" then
		return false, "level: compiled BR arena and spawns required"
	end

	local arena, reason = BaseCombatScenario.BuildArena(projection.arena)
	if not arena then return false, reason end

	self.minPlayers, self.maxPlayers, self.botCount = config.common.minPlayers, config.common.maxPlayers, 0
	self.arena, self.map = arena, projection.map
	self.spawns = {}
	for _, spawn in ipairs(projection.spawns) do
		table.insert(self.spawns, {pos = Vector(spawn.pos), angles = Angle(spawn.angles.p, spawn.angles.y, 0)})
	end

	return true
end

function BattleRoyale:ClearLevel()
	self.arena, self.map, self.spawns = nil, nil, nil
end

function BattleRoyale:GetPlayerLimit()
	return math.min(self.maxPlayers, #self.spawns)
end

minigames.Register("battle_royale", BattleRoyale)

