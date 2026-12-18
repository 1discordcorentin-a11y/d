-- oink.industries
-- lua source: gamemodes/darkrp/gamemode/core/smallscripts/test_sh.lua
local test = {}

if (SERVER) then
	RunConsoleCommand('mp_show_voice_icons', '0')
	RunConsoleCommand('sv_allowupload', '1')
	RunConsoleCommand('sv_allowcslua', '0')
	RunConsoleCommand('sv_stats', '0')
	RunConsoleCommand('sv_allowdownload', '1')
	RunConsoleCommand('sv_logbans', '1')
	RunConsoleCommand('sv_logecho', '1')
	RunConsoleCommand('sv_logfile', '1')
	RunConsoleCommand('net_maxfilesize', '500')
	RunConsoleCommand('sv_lan', '0')
	RunConsoleCommand('decalfrequency', '10')
	RunConsoleCommand('sv_alltalk', '0')
	RunConsoleCommand('sv_voiceenable', '1')
end

hook.Add('Initialize', 'IntPostEntityLoad', function()
	timer.Simple( 3, function()
		hook.Call( "PostEntityLoad" )
	end )
end)

if SERVER then 
	local function gmrp_Restart( ply, cmd, args )
		if not IsValid(ply) or ply:IsRoot() then -- [fastrp] как на GMRP: и из консоли сервера
			local map = game.GetMap()
			game.ConsoleCommand("changelevel " .. map .. "\n")
		end 
	end
	concommand.Add("rs", gmrp_Restart)


	

	

end



