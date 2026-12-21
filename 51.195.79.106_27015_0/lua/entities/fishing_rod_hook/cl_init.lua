-- oink.industries
-- lua source: lua/entities/fishing_rod_hook/cl_init.lua
include("shared.lua")

function ENT:Initialize()
	self:SetModelScale(0.3, 0)
end

function ENT:Draw()
	self:DrawModel()
end

