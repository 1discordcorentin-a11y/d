-- oink.industries
-- lua source: addons/pp_equipment/lua/pp/equipment/modules/disguise/sh_disguise.lua
PPChar = PPChar or {}
PPChar.Disguise = PPChar.Disguise or {}
local disguise = PPChar.Disguise

disguise.Class = "pp_disguise"
disguise.Message = "pp/disguise/projection"
disguise.Uncovered = "PP.Disguise.Uncovered"
disguise.Projections = disguise.Projections or {}

function disguise.GetProjection(ply)
	if not IsValid(ply) or not ply:IsPlayer() then return end

	return disguise.Projections[ply:UserID()]
end

function PPChar.GetPresentationIdentity(ply, viewer, staffView)
	if staffView and PPStaffSafety and PPStaffSafety.IsRosterStaff
		and PPStaffSafety.IsRosterStaff(viewer) then return end
	local state = disguise.GetProjection(ply)
	return state and state.identity
end

return disguise

