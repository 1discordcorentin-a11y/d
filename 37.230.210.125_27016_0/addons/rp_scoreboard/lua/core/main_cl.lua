-- oink.industries
-- lua source: addons/rp_scoreboard/lua/core/main_cl.lua
local vgui, gui = vgui, gui
local Board 
local function scoreboardShow()
	Board = vgui.Create('ScoreBoard')
	if not IsValid(Board) then return end

	gui.EnableScreenClicker(true)
	Board:LayoutPlayers()

	return true
end

local function scoreboardHide()
	gui.EnableScreenClicker(false)
		
	if IsValid(Board) and Board:Searched() then	
		Board:Close()
	end
end

hook.Add('ScoreboardHide', 'HideMenu', scoreboardHide)
hook.Add('ScoreboardShow', 'ShowMenu', scoreboardShow)
