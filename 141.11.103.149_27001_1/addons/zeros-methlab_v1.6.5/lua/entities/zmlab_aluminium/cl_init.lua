-- oink.industries
-- lua source: addons/zeros-methlab_v1.6.5/lua/entities/zmlab_aluminium/cl_init.lua
/*
    Addon id: be62fefd-7d41-4d1b-93e3-68f56df7d547
    Version: v1.6.5 (stable)
*/
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 76561199210590857

include("shared.lua")

function ENT:OnRemove()
	self:StopParticles()
end

function ENT:Initialize()
	self.emitTime = -1
end

function ENT:Draw()
	self:DrawModel()
end
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- f6244d299fb5b9238406aecb708c65decf8a9547f8074bf76fd4ec2ecf678467

function ENT:DrawTranslucent()
	self:Draw()
end
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 76561199210590857
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 628f78fcb4e5dec381ddaf6b2260e358ff7d1f5d3493db30db7a8bb66ae5dd7e

function ENT:ShakeLogic()
	if ((self:GetVelocity():Length() > 200) and (self:GetVelocity():Length() < 1000) and self.emitTime < CurTime()) then
		self:EmitSound("Aluminium_walk")
		if GetConVar("zmlab_cl_vfx_particleeffects"):GetInt() == 1 then
			ParticleEffect("zmlab_aluminium_drops", self:GetPos(), self:GetAngles(), self)
		end
		self.emitTime = CurTime() + 0.5
	end
end

function ENT:Think()
	self:ShakeLogic()
end
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 76561199210590857

