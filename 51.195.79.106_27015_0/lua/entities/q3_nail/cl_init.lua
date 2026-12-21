-- oink.industries
-- lua source: lua/entities/q3_nail/cl_init.lua
include('shared.lua')

function ENT:Initialize()
	self.Spin = 0
end

function ENT:Draw()
	if !self:ShouldDrawProjectile() then return end
	self.Spin = self.Spin + FrameTime()*200
	self:SetRenderAngles(self:GetLocalAngles() + Angle(0,0,self.Spin))
	self:DrawModel()
	if self.effectdelay == nil or self.effectdelay + .03 < CurTime() then
		self.effectdelay = CurTime()
		local effectdata = EffectData()
		effectdata:SetOrigin(self:GetPos() -self:GetAngles():Forward() *4)
		util.Effect("q3nailtrail", effectdata)
	end
end
