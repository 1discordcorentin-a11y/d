-- oink.industries
-- lua source: gamemodes/darkrp/gamemode/modules/police/cl_mayor.lua
net.Receive("Mayor.Menu", function()
	local hacked = net.ReadBool()
	local lp = LocalPlayer()
	MayorHub.HackedTerroristComputer = hacked and IsValid(lp) and lp.isTerrorist and lp:isTerrorist()

	if MayorHub and MayorHub.Open then
		MayorHub.Open()
	else
		MayorHub.HackedTerroristComputer = false
		RunConsoleCommand("say", "!mayor")
	end
end)
