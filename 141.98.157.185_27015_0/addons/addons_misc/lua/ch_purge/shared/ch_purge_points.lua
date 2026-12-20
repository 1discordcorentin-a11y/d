-- oink.industries
-- lua source: addons/addons_misc/lua/ch_purge/shared/ch_purge_points.lua
local PMETA = FindMetaTable( "Player" )

function PMETA:CH_Purge_GetPoints()
	return self.CH_Purge_Points and self.CH_Purge_Points or 0
end

function PMETA:CH_Purge_GetPointsMultiplier()
	return CH_Purge.Config.RankPointsMultiplier[ self:GetUserGroup() ] or 1
end
