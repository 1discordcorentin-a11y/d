-- oink.industries
-- lua source: gamemodes/darkrp/gamemode/modules/minigames_scenarios/deathmatch/cl_scoreboard.lua
local minigames = DarkRP.Minigames
local Deathmatch = assert(minigames.scenarios.deathmatch, "Load the deathmatch class before its scoreboard")
assert(Deathmatch.parent == DarkRP.MinigamesScenarios.BaseCombatScenario, "Deathmatch must inherit the combat base")

function Deathmatch:GetScoreboard()
	local rows = {}
	for _, pl in ipairs(minigames.GetScoreboardPlayers(self)) do
		table.insert(rows, {pl = pl, name = pl:Nick(), score = pl:GetNWInt("match_dm_score")})
	end

	table.sort(rows, function(first, second)
		if first.score ~= second.score then return first.score > second.score end
		return first.pl:EntIndex() < second.pl:EntIndex()
	end)
	return rows
end

function Deathmatch:DrawScoreboard()
	local pl = LocalPlayer()
	if not IsValid(pl) or not pl:GetNWBool("match_" .. self.scenarioId) then return end
	if pl:GetNWInt("match_instance") ~= self.serverInstanceId then return end

	local rows = self:GetScoreboard()
	local ending = pl:GetNWBool("match_round_ending")
	local colors = minigames.ScoreboardColors
	local displayRows = {}

	for _, row in ipairs(rows) do
		local color = row.pl == pl and colors.localPlayer or colors.opponent
		if ending and row.score == rows[1].score then color = colors.winner end

		table.insert(displayRows, {label = row.name, value = tostring(row.score), color = color})
	end

	self:DrawScoreboardWithSummary(pl, displayRows)
end

function Deathmatch:GetScoreboardObjective(pl)
	return {label = DarkRP.getPhrase("match_dm_target_label"), value = tostring(pl:GetNWInt("match_dm_limit"))}
end

function Deathmatch:DrawScoreboardWithSummary(pl, displayRows, resultLabel)
	table.insert(displayRows, self:GetScoreboardObjective(pl))
	if resultLabel then
		table.insert(displayRows, {label = resultLabel, value = ""})
	else
		local ending = pl:GetNWBool("match_round_ending")
		local remaining = math.max(0, math.ceil(pl:GetNWFloat("match_dm_ends_at") - CurTime()))
		local timeLabel = DarkRP.getPhrase(ending and "match_dm_results" or "match_dm_time_label")
		local time = string.format("%d:%02d", math.floor(remaining / 60), remaining % 60)
		table.insert(displayRows, {label = timeLabel, value = time})
	end

	minigames.DrawScoreboard(displayRows)
end

