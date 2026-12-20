-- oink.industries
-- lua source: gamemodes/darkrp/gamemode/modules/arena/sh_net.lua
if SERVER then
	function Arena.WriteTeam(arena, t)
		if arena.event.GangEvent then
			net.WriteBit(1)
			net.WriteString(t)
			net.WriteString(Arena.GetGangRank(t))
		else
			net.WriteBit(0)
			net.WritePlayer(t)
			net.WriteString(Arena.GetRank(t))
		end
	end

	util.AddNetworkString("Arena.UpdateUI")
	function Arena.PlayerChangeUI(arena, t, ply, plys, status)
		net.Start("Arena.UpdateUI")
		net.WriteBit(0)
		Arena.WriteTeam(arena, t)
		net.WritePlayer(ply)
		net.WriteBool(status == true)
		net.Send(plys)
	end

	function Arena.OnReadyChangeUI(arena, t, plys, status)
		net.Start("Arena.UpdateUI")
		net.WriteBit(1)
		Arena.WriteTeam(arena, t)
		net.WriteBool(status == true)
		net.Send(plys)
	end
end

function Arena.ReadTeam()
	local t = net.ReadBit() == 1 && net.ReadString() || net.ReadPlayer()
	return t, net.ReadString()
end
