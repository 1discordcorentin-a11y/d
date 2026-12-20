-- oink.industries
-- lua source: gamemodes/darkrp/gamemode/modules/gangs/admin/sh_admin.lua
Gangs.Admin = Gangs.Admin or {}

Gangs.Admin.MinRankWeight = 11

function Gangs.Admin.StaffAllowed(ply)
	if Cloud.TestMode then return true end

	if SERVER and (not IsValid(ply) or not ply:IsPlayer()) then
		return true
	end
	if not IsValid(ply) then return false end
	return ply:GetGroupWeight() >= Gangs.Admin.MinRankWeight
end

