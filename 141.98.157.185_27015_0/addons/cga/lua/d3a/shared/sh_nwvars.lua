-- oink.industries
-- lua source: addons/cga/lua/d3a/shared/sh_nwvars.lua
nw.Register "rank"
	:Write(net.WriteUInt, 4)
	:Read(net.ReadUInt, 4)
	:SetPlayer()

nw.Register "lastTimeSave"
	:Write(net.WriteUInt, 32)
	:Read(net.ReadUInt, 32)
	:SetLocalPlayer()

nw.Register "cloaked"
	:Write(net.WriteBool)
	:Read(net.ReadBool)
	:SetPlayer()
