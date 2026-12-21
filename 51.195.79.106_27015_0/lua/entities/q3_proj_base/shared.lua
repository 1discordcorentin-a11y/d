-- oink.industries
-- lua source: lua/entities/q3_proj_base/shared.lua
ENT.Type 			= "anim"
ENT.Base 			= "base_anim"
ENT.Author			= "Upset"
ENT.Spawnable		= false

function ENT:IsCreature(ent)
	return ent:IsPlayer() or ent:IsNPC() or ent:IsNextBot()
end

function ENT:ImpactEffect(tr)
	if !IsFirstTimePredicted() then return end
	local e = EffectData()
	e:SetOrigin(tr.HitPos)
	e:SetStart(tr.StartPos)
	e:SetSurfaceProp(tr.SurfaceProps)
	e:SetDamageType(DMG_BULLET)
	e:SetHitBox(tr.HitBox)
	if CLIENT then
		e:SetEntity(tr.Entity)
	else
		e:SetEntIndex(tr.Entity:EntIndex())
	end
	
	local effect = "Impact"
	if self:IsCreature(tr.Entity) then
		effect = "BloodImpact"
	end

	util.Effect(effect, e, true, true)
end
