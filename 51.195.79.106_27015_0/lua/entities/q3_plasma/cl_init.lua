-- oink.industries
-- lua source: lua/entities/q3_plasma/cl_init.lua
include('shared.lua')

local mat = Material("sprites/q3/plasmaa")

function ENT:Draw()
	if !self:ShouldDrawProjectile() then return end
	render.SetMaterial(mat)
	render.DrawSprite(self:GetPos(), 78, 78)
end
