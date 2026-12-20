-- oink.industries
-- lua source: gamemodes/darkrp/gamemode/modules/doors/sh_newplayer.lua
--[[
	DarkRP.IsNewPlayer(ply)
	Returns true if the player has played less than 10 hours.
	Uses D3A.Time when available (CGA addon). Used for new-player keypad and door protection.
]]
DarkRP.IsNewPlayer = DarkRP.IsNewPlayer or function(ply)
	if not IsValid(ply) or not ply:IsPlayer() then return false end
	if not D3A or not D3A.Time or not D3A.Time.HasPlayedFor then return false end
	return not D3A.Time.HasPlayedFor(ply, 10)
end

