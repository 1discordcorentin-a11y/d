-- oink.industries
-- lua source: addons/script_igscore/lua/igs/extensions/evolve.lua
local ITEM = FindMetaTable("IGSItem")

function ITEM:SetEvolveRank(rank)
	return self:SetInstaller(function(pl)
		evolve.PlayerInfo[pl:UniqueID()]["Rank"] = rank
	end):SetValidator(function(pl)
		return evolve.PlayerInfo[pl:UniqueID()]["Rank"] == rank
	end):SetMeta("ev_rank", rank)
end

