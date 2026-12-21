-- oink.industries
-- lua source: lua/entities/q3_grenade/cl_init.lua
include('shared.lua')

function ENT:Draw()
	if !self:ShouldDrawProjectile() then return end
	self:DrawModel()
	if self.effectdelay == nil or self.effectdelay + .03 < CurTime() then
		self.effectdelay = CurTime()
		local effectdata = EffectData()
		effectdata:SetOrigin(self:GetPos())
		effectdata:SetScale(.5)
		util.Effect("q3smoketrail", effectdata)
	end
end
