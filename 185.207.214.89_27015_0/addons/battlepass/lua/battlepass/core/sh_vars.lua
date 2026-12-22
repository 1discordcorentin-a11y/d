-- oink.industries
-- lua source: addons/battlepass/lua/battlepass/core/sh_vars.lua
nw.Register("battlepass_lvl")
	:Write(net.WriteUInt, 8)
	:Read(net.ReadUInt, 8)
	:SetLocalPlayer()
	:Accessor("BPLevel")

nw.Register("battlepass_exp")
	:Write(net.WriteUInt, 16)
	:Read(net.ReadUInt, 16)
	:SetLocalPlayer()
	:Accessor("BPExperience")

nw.Register("battlepass_premium")
	:Write(net.WriteBool)
	:Read(net.ReadBool)
	:SetLocalPlayer()
	:Accessor("BPPremium")
