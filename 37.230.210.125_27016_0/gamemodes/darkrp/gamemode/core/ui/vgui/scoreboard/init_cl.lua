-- oink.industries
-- lua source: gamemodes/darkrp/gamemode/core/ui/vgui/scoreboard/init_cl.lua
if IsValid(rp.Scoreboard) then rp.Scoreboard:Remove() end

function GM:ScoreboardShow()
	if (not IsValid(rp.Scoreboard)) then
		rp.Scoreboard = ui.Create 'rp_scoreboard'
	end

	rp.Scoreboard:Open()

	gui.EnableScreenClicker(true)
end

function GM:ScoreboardHide()
	gui.EnableScreenClicker(false)

	if IsValid(rp.Scoreboard) then
		rp.Scoreboard:Close()
	end
end
