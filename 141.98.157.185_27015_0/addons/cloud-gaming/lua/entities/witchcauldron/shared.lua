-- oink.industries
-- lua source: addons/cloud-gaming/lua/entities/witchcauldron/shared.lua
ENT.Type = "anim"
ENT.Base = "base_anim"

ENT.PrintName = "Cauldron"
ENT.Author = "wilton"
ENT.Category = "Halloween"

ENT.Spawnable = true
ENT.AdminOnly = false

ENT.Effect = "soup_bubbles01" 

function ENT:OnRestore()
	ParticleEffectAttach(self.Effect, PATTACH_POINT_FOLLOW, self, 1)
end

function ENT:OnRemove()
 	if ( self.Sound ) then
		self.Sound:Stop()
	end
	self:StopParticles()
end

function ENT:SetupDataTables()
    self:NetworkVar("Int", 0, "NextUse")
end
