-- oink.industries
-- lua source: gamemodes/darkrp/gamemode/core/smallscripts/gmodrpplus_sh.lua
nw.Register("GmodRPPlus")
	:Read(net.ReadUInt, 31)
	:Write(net.WriteUInt, 31)
	:SetPlayer()

nw.Register('igs_gos')
	:Write(net.WriteTable)
	:Read(net.ReadTable)
	:SetPlayer()
	:SetNoSync()
	:Filter(function(ent) return ent end)

nw.Register('igs_gos_all')
	:Write(net.WriteTable)
	:Read(net.ReadTable)
	:SetPlayer()
