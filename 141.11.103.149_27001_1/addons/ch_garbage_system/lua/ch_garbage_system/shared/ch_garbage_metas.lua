-- oink.industries
-- lua source: addons/ch_garbage_system/lua/ch_garbage_system/shared/ch_garbage_metas.lua
local PMETA = FindMetaTable( "Player" )
local EMETA = FindMetaTable( "Entity" )

function PMETA:CH_GARBAGE_IsGarbageCollector()
	return CH_GarbageSystem.Config.GarbageCollectorTeams[ team.GetName( self:Team() ) ]
end

function CH_GarbageSystem.UnitToMeter( unit )
	return math.Round( unit * 0.0195 ) .."m"
end
