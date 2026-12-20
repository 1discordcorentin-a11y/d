-- oink.industries
-- lua source: gamemodes/darkrp/entities/entities/dodgeball_missile/cl_init.lua
include("shared.lua")

function ENT:Initialize()
	self.LoopSound = CreateSound(self, "ambient/fire/mtov_flame2.wav")
	if self.LoopSound then
		self.LoopSound:PlayEx(0.35, 110)
	end
end

function ENT:Draw()
	self:DrawModel()
	local target = self:GetHomingTarget()
	if !IsValid(target) then return end

	local pos = self:GetPos() + self:GetForward() * 6
	render.SetMaterial(Material("sprites/light_glow02_add"))
	render.DrawSprite(pos, 22, 22, Color(255, 90, 30, 220))
end

function ENT:OnRemove()
	if self.LoopSound then
		self.LoopSound:Stop()
		self.LoopSound = nil
	end
end

function ENT:Think()
	if self.LoopSound and self.LoopSound:IsPlaying() then
		local speed = self:GetVelocity():Length()
		if speed < 1 then
			speed = self.Speed or 0
		end
		self.LoopSound:ChangePitch(100 + math.Clamp(speed / 14, 0, 70), 0.15)
	end
	self:NextThink(CurTime() + 0.1)
	return true
end

