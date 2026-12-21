-- oink.industries
-- lua source: lua/entities/q3_pickup_base/cl_init.lua
include('shared.lua')

function ENT:Initialize()
	self.Spin = 0
	self.SpinTime = CurTime()
end

function ENT:DoBounce()
	if self:GetEnableBounce() then
		self:SetRenderOrigin(self:GetLocalPos() + Vector(0, 0, math.sin(CurTime() * 6) *6))
	end
end

function ENT:DoSpin()
	self.Spin = (CurTime() - self.SpinTime)*180 %360
	self:SetAngles(Angle(0, self.Spin, 0))
end

function ENT:Draw()
	self:DoBounce()
	self:DoSpin()
	self:SetupBones()
	self:DrawModel()
end
