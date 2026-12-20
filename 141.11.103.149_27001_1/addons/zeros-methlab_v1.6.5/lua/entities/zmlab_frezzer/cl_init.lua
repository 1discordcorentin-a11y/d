-- oink.industries
-- lua source: addons/zeros-methlab_v1.6.5/lua/entities/zmlab_frezzer/cl_init.lua
/*
    Addon id: be62fefd-7d41-4d1b-93e3-68f56df7d547
    Version: v1.6.5 (stable)
*/

include("shared.lua")

function ENT:Initialize()
	self.LastUsedPositions = -1
	self.LastFrezze = 0
end
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 76561199210590857

function ENT:Draw()
	self:DrawModel()
	if zmlab.f.InDistance(LocalPlayer():GetPos(), self:GetPos(), 1000) and GetConVar("zmlab_cl_vfx_dynamiclight"):GetInt() == 1 then

		local dlight01 = DynamicLight(self:EntIndex())

		if (dlight01 and self:GetIsFreezing()) then
			dlight01.pos = self:GetPos() + self:GetUp() * 50 + self:GetRight() * 20
			dlight01.r = 0
			dlight01.g = 200
			dlight01.b = 255
			dlight01.brightness = 2
			dlight01.Decay = 1000
			dlight01.Size = 300
			dlight01.DieTime = CurTime() + 1
		end
	end
end
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- f6244d299fb5b9238406aecb708c65decf8a9547f8074bf76fd4ec2ecf678467

function ENT:DrawTranslucent()
	self:Draw()
end

function ENT:Think()
	if zmlab.f.InDistance(LocalPlayer():GetPos(), self:GetPos(), 600) then
		local usedPos = self:GetUsedPositions()

		if self.LastUsedPositions ~= usedPos then
			if usedPos > self.LastUsedPositions then
				self:EmitSound("frezzer_addTray")
			else
				self:EmitSound("frezzer_removeTray")
			end
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 76561199210590857

			self.LastUsedPositions = usedPos
		end

		if self:GetIsFreezing() and CurTime() > self.LastFrezze then
			self:EmitSound("progress_frezzing")
			if GetConVar("zmlab_cl_vfx_particleeffects"):GetInt() == 1 then
				ParticleEffect("zmlab_frozen_tray", self:GetPos() + self:GetUp() * 25, self:GetAngles(), self)
				ParticleEffect("zmlab_frozen_tray", self:GetPos() + self:GetUp() * 35, self:GetAngles(), self)
				ParticleEffect("zmlab_frozen_tray", self:GetPos() + self:GetUp() * 45, self:GetAngles(), self)
				ParticleEffect("zmlab_frozen_tray", self:GetPos() + self:GetUp() * 55, self:GetAngles(), self)
				ParticleEffect("zmlab_frozen_tray", self:GetPos() + self:GetUp() * 65, self:GetAngles(), self)
			end
			self.LastFrezze = CurTime() + 1
		end
	end
end
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 76561199210590857
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 76561199210590857

