-- oink.industries
-- lua source: lua/entities/q3_proj_base/cl_init.lua
include("shared.lua")

function ENT:ShouldDrawProjectile()
	return !self:GetVelocity():IsZero() or (CurTime() - self:GetCreationTime()) >= 1
end
