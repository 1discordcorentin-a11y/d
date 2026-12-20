-- oink.industries
-- lua source: gamemodes/darkrp/entities/entities/gang_package/shared.lua
ENT.Type = "anim"
ENT.Base = "base_anim"
ENT.PrintName = "Gang Package"
ENT.Author = "DarkRP"
ENT.Model = "models/props_junk/cardboard_box001a.mdl"
ENT.Spawnable = false
ENT.AdminSpawnable = false

function ENT:SetupDataTables()
	self:NetworkVar("Bool", 0, "Carried")
	self:NetworkVar("Bool", 1, "EventActive")
end

function ENT:CanCarry(ply)
	if not self:GetEventActive() then return false end
	if not ply:GetGang() then
		if SERVER then
			DarkRP.NotifyWithID(ply, "You need to be in a gang to pick this up.")
		end
		return false
	end
	if ply:isCP() or DarkRP.IsStaffJob(ply:Team()) then
		if SERVER then
			DarkRP.NotifyWithID(ply, "You cannot carry this on this job.")
		end
		return false
	end
	return true
end

