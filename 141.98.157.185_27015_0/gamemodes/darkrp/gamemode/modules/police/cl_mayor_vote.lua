-- oink.industries
-- lua source: gamemodes/darkrp/gamemode/modules/police/cl_mayor_vote.lua
net.Receive('Mayor.Vote', function()
	local confirm = vgui.Create('dank_ui.confirm')
	confirm:SetQuestion('Would you like to run for mayor (£5000)?')
	confirm.OnYes = function()
		RunConsoleCommand('mayor_vote_enter')
		confirm:Remove()
	end
end)
