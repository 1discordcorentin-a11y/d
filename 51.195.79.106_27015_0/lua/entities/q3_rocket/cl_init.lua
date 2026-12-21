-- oink.industries
-- lua source: lua/entities/q3_rocket/cl_init.lua
include('shared.lua')

function ENT:Initialize()
	self.Ang = self:GetAngles()
	self.Spin = 0
end

function ENT:Draw()
	if !self:ShouldDrawProjectile() then return end
	self.Spin = self.Spin + FrameTime()*130
	self:SetRenderAngles(self.Ang + Angle(0,0,self.Spin))
	self:DrawModel()
	if self.effectdelay == nil or self.effectdelay + .03 < CurTime() then
		self.effectdelay = CurTime()
		local effectdata = EffectData()
		effectdata:SetOrigin(self:GetPos() -self:GetAngles():Forward() *4)
		effectdata:SetScale(1.5)
		util.Effect("q3smoketrail", effectdata)
	end
	
	if !cvars.Bool("q3_dynlight") then return end
	local dynlight = DynamicLight(self:EntIndex())
		dynlight.Pos = self:GetPos()
		dynlight.Size = 110
		dynlight.Decay = 0
		dynlight.R = 255
		dynlight.G = 80
		dynlight.B = 0
		dynlight.Brightness = 8
		dynlight.Style = 1
		dynlight.DieTime = CurTime()+.05
end
