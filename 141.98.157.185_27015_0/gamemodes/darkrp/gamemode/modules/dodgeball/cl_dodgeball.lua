-- oink.industries
-- lua source: gamemodes/darkrp/gamemode/modules/dodgeball/cl_dodgeball.lua
Dodgeball.Active = false
Dodgeball.ScoreRows = Dodgeball.ScoreRows or {}
Dodgeball.ClientMissile = nil

net.Receive("Dodgeball.Scores", function()
	Dodgeball.Active = net.ReadBool()
	Dodgeball.ScoreRows = net.ReadTable() or {}
end)

net.Receive("Dodgeball.Missile", function()
	Dodgeball.ClientMissile = net.ReadEntity()
end)

net.Receive("Dodgeball.Targeted", function()
	surface.PlaySound(Dodgeball.TARGET_BLEEP_SOUND)
end)

local panelColor = Color(35, 35, 35, 200)
local outlineColor = Color(10, 10, 10, 150)

local function drawScoreboard()
	if !Dodgeball.Active then return end
	if !LocalPlayer():InDodgeball() then return end

	local w, h = 280, 238
	local x, y = ScrW() - w - 24, 80

	draw.RoundedBox(0, x, y, w, h, panelColor)
	surface.SetDrawColor(outlineColor)
	surface.DrawOutlinedRect(x, y, w, h)

	draw.SimpleText("Dodgeball", "dank_ui.medium", x + w * 0.5, y + 16, Color(255, 140, 50), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)

	local mphText = "Ball: -- MPH"
	if IsValid(Dodgeball.ClientMissile) then
		mphText = "Ball: " .. Dodgeball.SpeedToMPH(Dodgeball.ClientMissile:GetBallSpeed()) .. " MPH"
	end
	draw.SimpleText(mphText, "dank_ui.small", x + w * 0.5, y + 38, Color(255, 200, 120), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
	draw.SimpleText("Kills / Deaths", "dank_ui.small", x + w * 0.5, y + 56, Color(220, 220, 220), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)

	local rows = {}
	for steam64, row in pairs(Dodgeball.ScoreRows) do
		table.insert(rows, {
			steam64 = steam64,
			name = row.name or steam64,
			kills = row.kills or 0,
			deaths = row.deaths or 0,
		})
	end

	table.sort(rows, function(a, b)
		if a.kills == b.kills then
			return a.deaths < b.deaths
		end
		return a.kills > b.kills
	end)

	local lineY = y + 76
	for i = 1, math.min(#rows, 8) do
		local row = rows[i]
		local text = string.format("%s  %d / %d", row.name, row.kills, row.deaths)
		local col = Color(230, 230, 230)
		if row.steam64 == LocalPlayer():SteamID64() then
			col = Color(255, 180, 80)
		end
		draw.SimpleText(text, "dank_ui.small", x + 12, lineY, col, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
		lineY = lineY + 18
	end
end

hook.Add("HUDPaint", "Dodgeball.Scoreboard", drawScoreboard)

