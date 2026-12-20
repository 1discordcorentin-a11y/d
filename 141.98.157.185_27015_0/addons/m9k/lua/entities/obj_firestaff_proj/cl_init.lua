-- oink.industries
-- lua source: addons/m9k/lua/entities/obj_firestaff_proj/cl_init.lua
include("shared.lua")

ENT.TrailPCF = "originstaff_fire_proj"
function ENT:Initialize()
	ParticleEffectAttach( self.TrailPCF, PATTACH_ABSORIGIN_FOLLOW, self, 0 )
end
