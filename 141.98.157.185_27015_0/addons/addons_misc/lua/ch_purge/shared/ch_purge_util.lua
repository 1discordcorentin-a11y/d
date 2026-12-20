-- oink.industries
-- lua source: addons/addons_misc/lua/ch_purge/shared/ch_purge_util.lua
local PMETA = FindMetaTable( "Player" )

--[[
	Language functions
--]]
function CH_Purge.LangString( text )
	local translation = text .." (Translation missing)"
	local lang = CH_Purge.Config.Language or "en"
	
	if CH_Purge.Config.Lang[ text ] then
		translation = CH_Purge.Config.Lang[ text ][ lang ]
	end
	
	return translation
end

--[[
	Returns true if the purge is currently active
--]]
function CH_Purge.IsActive()
	return CH_Purge.CurrentPhase == 2
end

function CH_Purge.IsCountdown()
	return CH_Purge.CurrentPhase == 1
end

--[[
	Team util functions
--]]
function PMETA:CH_Purge_IsGodModeTeam()
	if CH_Purge.Config.GodModeTeams[ team.GetName( self:Team() ) ] then
		return true
	elseif MRS then
		local group = MRS.GetNWdata( self, "Group" )
		if group then
			local rank = MRS.GetNWdata( self, "Rank" )
			local rank_info = MRS.Ranks[group].ranks[rank]
			
			return CH_Purge.Config.GodModeTeams[ rank_info.name ]
		end
	end
	
	return false
end

function PMETA:CH_Purge_IsForbiddenTeam()
	return CH_Purge.Config.DemoteOnStart[ team.GetName( self:Team() ) ]
end

--[[
	Is in admin table.
--]]
function PMETA:CH_Purge_IsAdmin()
	return CH_Purge.Config.AdminUsergroups[ self:GetUserGroup() ]
end
