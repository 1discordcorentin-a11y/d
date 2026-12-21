-- oink.industries
-- lua source: lua/entities/ent_present_bomb.lua
AddCSLuaFile()

ENT.Base="base_anim"
game.AddParticles("particles/present_particles.pcf")



































































do
 function ENT:Initialize()
ParticleEffectAttach("presentstars",1,self,1)
end
end
