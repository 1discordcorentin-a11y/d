-- oink.industries
-- lua source: addons/pp_arsenal/lua/entities/arc9_cod2019_proj_40mm_sticky.lua
AddCSLuaFile()

if CLIENT then
    killicon.Add( "arc9_cod2019_proj_40mm_sticky", "VGUI/killicons/cod2019_nade_he", Color(251, 85, 25, 255))
end

include("pp/arsenal/modules/bombs/sh_electronic_fuse.lua")(ENT, true)

ENT.Base                     = "arc9_cod2019_proj_40mm_hel"
ENT.PrintName                = "40 mm Semtex"
ENT.Spawnable                = false
ENT.Model                    = "models/weapons/cod2019/m32_nade.mdl"

ENT.ExplosionRadius = 208
ENT.ImpactFuse = false -- projectile explodes on impact.
ENT.Sticky = true -- projectile sticks on impact
ENT.StickyFuse = false -- projectile becomes timed after sticking.

ENT.RocketTrail = false
ENT.Flare = false

DEFINE_BASECLASS(ENT.Base)

function ENT:OnInitialize()
    if SERVER then self:SetLifeTime(2) end
    self:AddFlags(FL_GRENADE)
    self:AddFlags(FL_ONFIRE)
    self.nextBeep = 2
    self.isPinned = false
end 

-- Keep the warning point outside the contacted surface, including moving parents.
function ENT:PhysicsCollide(data, collider, physobj)
    local normal = data.HitNormal
    if normal:Dot(data.OurOldVelocity - data.TheirOldVelocity) > 0 then normal = -normal end
    self:SetNWVector("ARC9SemtexLEDOffset", self:WorldToLocal(self:GetPos() + normal * 4))
    return BaseClass.PhysicsCollide(self, data, collider, physobj)
end

function ENT:GetSemtexLEDPosition()
    return self:LocalToWorld(self:GetNWVector("ARC9SemtexLEDOffset", Vector(0, 0, 4)))
end

function ENT:DrawTranslucent(flags)
    self:DrawModel()
end

function ENT:Impact(data, collider)
    local attacker = self.Attacker or self:GetOwner() or self
	local ang = data.OurOldVelocity:Angle()
	self.isPinned = true
	--self:StopParticles()
    self:EmitSound("weapons/cod2019/shared/bullet_small_crossbow_bolt_swt_01.ogg",75, 100, 1, CHAN_AUTO)
	self:FireBullets({ -- leave a bullet hole. Also may be able to hit things it can't collide with (like stuck C4)
      Attacker = attacker,
      Damage = self.Damage,
      Force = 1,
      Distance = 4,
      HullSize = 4,
      Tracer = 0,
      Dir = ang:Forward(),
      Src = data.HitPos - ang:Forward(),
      IgnoreEntity = self,
      Callback = function(atk, tr, dmginfo)
         dmginfo:SetDamageType(DMG_SLASH)
         dmginfo:SetInflictor(PPLimbo and next(PPLimbo.Members) and self or attacker)
		 
         if (tr.HitSky) then
			self:Remove()
			return
         end
      end
	})
end

function ENT:Think()
    if CLIENT or self.PPFusePaused then return end
    local parent = self:GetParent()
    if IsValid(parent) and parent:Health() <= 0 and parent:GetMaxHealth() > 1 then
        self:PreDetonate()
        return
    end
    local remaining = self:GetLifeTime()
    if remaining <= 0 then self:PreDetonate() return end
    if remaining > 0.1 and remaining <= self.nextBeep then
        sound.EmitHint(SOUND_DANGER, self:GetPos(), self.ExplosionRadius * 2, 1, nil)
        self.nextBeep = remaining * 0.75
        local effectData = EffectData()
        effectData:SetEntity(self)
        effectData:SetOrigin(self:GetPos())
        util.Effect("cod2019_effect_semtex", effectData)
    end
    self:NextThink(CurTime())
    BaseClass.Think(self)
    return true
end

local hitVehicle = SERVER and include("pp/arsenal/modules/bombs/sv_vehicle_contact.lua").Blast

function ENT:Detonate()
	if SERVER and self.isPinned then hitVehicle(self, self:GetParent(), 380) end
    local attacker = self.Attacker or self:GetOwner()
    local dir = self:GetForward()
    local src = self:GetPos() - dir * 64

    local dmg = DamageInfo()
    dmg:SetAttacker(attacker)
    dmg:SetDamageType(DMG_AIRBOAT + DMG_SNIPER + DMG_BLAST)
    dmg:SetInflictor(self)
    dmg:SetDamageForce(dir * 9500)
    dmg:SetDamagePosition(src)
    dmg:SetDamage(168)
    util.BlastDamageInfo(dmg, self:GetPos(), self.ExplosionRadius)

    local fx = EffectData()
    fx:SetOrigin(self:GetPos())

    if self:WaterLevel() > 0 then
        util.Effect("WaterSurfaceExplosion", fx)
    else
        ParticleEffect("grenade_final", self:GetPos(), Angle(-90, 0, 0))
    end

    self:EmitSound("Cod2019.Frag.Explode")
	ARC9.PPShake(self, self:GetPos(), 25, 4, 0.75, self.ExplosionRadius * 4)
	util.Decal("Scorch", self:GetPos(), self:GetPos() + self:GetUp() * -100, {self})
    self:Remove()
end

function ENT:OnRemove()
	if (self:WaterLevel() <= 0) then
     if CLIENT then
		local dlight = DynamicLight(self:EntIndex())
		if (dlight) then
			dlight.pos = self:GetPos()
			dlight.r = 255
			dlight.g = 75
			dlight.b = 0
			dlight.brightness = 5
			dlight.Decay = 2000
			dlight.Size = 512
			dlight.DieTime = CurTime() + 5
		end
	 end
	end
	self:StopParticles()
end
