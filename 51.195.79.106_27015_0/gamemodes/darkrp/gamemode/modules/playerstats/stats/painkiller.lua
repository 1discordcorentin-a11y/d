-- oink.industries
-- lua source: gamemodes/darkrp/gamemode/modules/playerstats/stats/painkiller.lua
AddCSLuaFile()

C.Name = "painkiller"
C.Base = "base_float"
C.PrintName = "Pain reduce"

if SERVER then

	function C:Think()
		self:Add(-0.25)
		return CurTime()+1
	end

end

