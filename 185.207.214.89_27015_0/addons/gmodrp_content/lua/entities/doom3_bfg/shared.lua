-- oink.industries
-- lua source: addons/gmodrp_content/lua/entities/doom3_bfg/shared.lua
ENT.Type 			= "anim"
ENT.Base 			= "base_anim"
ENT.PrintName		= "BFG Projectile"
ENT.Author			= "Upset"
ENT.Spawnable		= false

ENT.RenderGroup		= RENDERGROUP_TRANSLUCENT

ENT.SphereRadius	= 256

function ENT:ShouldBeam(ent)
    return ent:IsNPC() or ent:IsNextBot()
end

