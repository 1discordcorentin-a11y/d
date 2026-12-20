-- oink.industries
-- lua source: gamemodes/darkrp/gamemode/base/friendlies/sh_friendlies.lua
nw.Register("KeypadGangs")
	:Write(net.WriteTable)
	:Read(net.ReadTable)
	:SetLocalPlayer()

nw.Register("KeypadPlayers")
	:Write(net.WriteTable)
	:Read(net.ReadTable)
	:SetLocalPlayer()
