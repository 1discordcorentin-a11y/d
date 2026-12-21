-- oink.industries
-- lua source: gamemodes/darkrp/gamemode/modules/minigames/presentation/cl_scoreboard.lua
local minigames = DarkRP.Minigames
local background = Color(18, 26, 33, 210)
local gradient = Material("vgui/gradient-r")
minigames.ScoreboardColors = {
	foreground = Color(237, 241, 247),
	localPlayer = Color(105, 200, 245),
	opponent = Color(225, 100, 115),
	winner = Color(255, 207, 100),
}

function minigames.GetScoreboardPlayers(match)
	local players = {}
	for _, pl in ipairs(player.GetAll()) do
		if pl:GetNWBool("match_" .. match.scenarioId) and pl:GetNWString("match_scenario") == match.scenarioId
			and pl:GetNWInt("match_instance") == match.serverInstanceId then
			table.insert(players, pl)
		end
	end

	return players
end

-- Scenario adapters provide ordered label/value rows, including their summary rows.
function minigames.DrawScoreboard(rows)
	if #rows == 0 then return end

	local width = minimap and minimap.w or yscale(250)
	local x = minimap and minimap.x or ScrW() - yscale(40) - width
	local mapY = minimap and minimap.y or ScrH() - yscale(190)
	surface.SetFont("nx_hud_small")
	local _, captionHeight = surface.GetTextSize("Ag")
	surface.SetFont("nx_hud")
	local _, valueHeight = surface.GetTextSize("0:00")
	local valueWidth = yscale(56)
	for _, row in ipairs(rows) do
		local textWidth = surface.GetTextSize(row.value)
		valueWidth = math.max(valueWidth, textWidth + yscale(12))
	end

	local rowHeight = math.max(yscale(30), valueHeight + yscale(4))
	local rowStep = rowHeight + yscale(3)
	local height = #rows * rowStep - yscale(3)
	local y = math.max(yscale(20), mapY - yscale(20) - captionHeight - yscale(16) - height)
	local fadeWidth = math.floor(width / 3)
	local labelRight = x + width - valueWidth - yscale(12)

	for index, row in ipairs(rows) do
		local rowY = y + (index - 1) * rowStep
		local color = row.color or minigames.ScoreboardColors.foreground
		surface.SetMaterial(gradient)
		surface.SetDrawColor(background)
		surface.DrawTexturedRect(x, rowY, fadeWidth, rowHeight)
		surface.DrawRect(x + fadeWidth, rowY, width - fadeWidth, rowHeight)
		local centerY = rowY + rowHeight * .5
		render.SetScissorRect(x + yscale(10), rowY, labelRight + yscale(2), rowY + rowHeight, true)
		draw.BeautyText(row.label, "nx_hud_hint", "nx_hud_hint_shadow", labelRight, centerY, color, 1, .5)
		render.SetScissorRect(0, 0, 0, 0, false)
		draw.BeautyText(row.value, "nx_hud", "nx_hud_shadow", x + width - yscale(12), centerY, color, 1, .5)
	end
end

