-- oink.industries
-- lua source: gamemodes/darkrp/gamemode/modules/minigames_scenarios/team_deathmatch/cl_team_deathmatch.lua
local minigames = DarkRP.Minigames
local TeamDeathmatch = assert(minigames.scenarios.team_deathmatch, "Load the shared Team Deathmatch class first")

TeamDeathmatch.FinishOnReload()

local colors = minigames.ScoreboardColors
local teamColors = TeamDeathmatch.teamColors
local scoreKeys = {"match_tdm_red_score", "match_tdm_blue_score"}

function TeamDeathmatch:DrawScoreboard()
	local pl = LocalPlayer()
	if not IsValid(pl) or not pl:GetNWBool("match_team_deathmatch") then return end
	if pl:GetNWInt("match_instance") ~= self.serverInstanceId then return end

	local ownTeam = pl:GetNWInt("match_tdm_team")
	if not teamColors[ownTeam] then return end

	local ending = pl:GetNWBool("match_round_ending")
	local winner = ending and pl:GetNWInt("match_tdm_winner") or 0
	local rows = {}
	for teamId, name in ipairs(TeamDeathmatch.teamNames) do
		local label = DarkRP.getPhrase(name)
		if teamId == ownTeam then label = DarkRP.getPhrase("match_tdm_own_team", label) end
		table.insert(rows, {label = label, value = tostring(pl:GetNWInt(scoreKeys[teamId])),
			color = teamId == winner and colors.winner or teamColors[teamId]})
	end

	table.insert(rows, {label = DarkRP.getPhrase("match_tdm_personal"), value = tostring(pl:GetNWInt("match_dm_score"))})

	local result
	if ending then
		result = winner == 0 and DarkRP.getPhrase("match_tdm_draw")
			or DarkRP.getPhrase(winner == ownTeam and "match_tdm_win" or "match_tdm_loss")
	end

	self:DrawScoreboardWithSummary(pl, rows, result)

	if ending or not pl:Alive() then return end
	local target = pl:GetEyeTrace().Entity
	if not IsValid(target) or not target:IsPlayer() or not target:GetNWBool("match_team_deathmatch")
		or target:GetNWInt("match_instance") ~= self.serverInstanceId then return end

	local targetTeam = target:GetNWInt("match_tdm_team")
	if not teamColors[targetTeam] then return end

	draw.BeautyText(target:Nick(), "nx_hud_hint", "nx_hud_hint_shadow", ScrW() * .5, ScrH() * .5 + yscale(24),
		teamColors[targetTeam], .5, 0)
end

