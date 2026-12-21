-- oink.industries
-- lua source: lua/entities/q3_bfg/cl_init.lua
include('shared.lua')

function ENT:Initialize()
	self.Ang = self:GetAngles()
	self.Spin = 0
end

function ENT:Draw()
	if !self:ShouldDrawProjectile() then return end
	self.Spin = self.Spin + FrameTime()*-200
	self:SetRenderAngles(self.Ang + Angle(0,0,self.Spin))
	self:DrawModel()
end

