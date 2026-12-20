-- oink.industries
-- lua source: addons/addons_misc/lua/entities/zpn_fireball/cl_init.lua
/*
    Addon id: 5d8b797b-05d3-45b1-9efb-d4bfab61cce1
    Version: v3.4.5 (stable)
*/

include("shared.lua")

function ENT:Initialize()
	zclib.Effect.ParticleEffectAttach(zpn.Theme.Projectile.fly_effect, PATTACH_POINT_FOLLOW, self, 0)
	self:EmitSound("zpn_projectile_fly")
end
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 76561198089950198

function ENT:DrawTranslucent()
	self:Draw()
end
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 03c78d3f69b10b5977526611a49a348ef2457a417cd5bb6708e294318ffc3cfc

function ENT:Draw()
	//self:DrawModel()
end
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 76561198089950198

function ENT:OnRemove()
	self:StopParticles()
	zclib.Effect.ParticleEffect(zpn.Theme.Projectile.explo_effect, self:GetPos(), self:GetAngles(), Entity(1))
	sound.Play(zpn.Sounds[zpn.Theme.Projectile.explo_sound], self:GetPos(), 75, 100, 0.5)
end
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 0cc19f78859fd6e5f660b9c6cd03822e699b4191cf02a9c6f92ad3f8398e5a45
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 03c78d3f69b10b5977526611a49a348ef2457a417cd5bb6708e294318ffc3cfc

