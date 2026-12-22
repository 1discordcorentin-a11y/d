-- oink.industries
-- lua source: addons/pp_arsenal/lua/entities/arc9_cod2019_proj_crossbow_semtex.lua
AddCSLuaFile()

ENT.Base = "arc9_cod2019_proj_arrow_base"
ENT.PrintName = "Carreau Semtex"
ENT.Model = "models/weapons/cod2019/attachs/weapons/crossbow/attachment_vm_sn_crossbow_mag_expbolt_phys.mdl"

if CLIENT then
    killicon.Add( "arc9_cod2019_proj_crossbow_he", "hud/killicons/default", Color( 255, 255, 255, 255 ) )
end

include("pp/arsenal/modules/bombs/sh_electronic_fuse.lua")(ENT, true)

ENT.ImpactDamage = 25
ENT.CanPickup = false
ENT.ImpactScorch = false
ENT.ExplosionRadius = 203

DEFINE_BASECLASS(ENT.Base)

function ENT:OnInitialize()
    self:SetLifeTime(1.5)
    self:AddFlags(FL_GRENADE)
    self:AddFlags(FL_ONFIRE)
    self.nextBeep = self:GetLifeTime()
end 

function ENT:Think()
    if CLIENT or self.PPFusePaused then return end
    local parent = self:GetParent()
    local remaining = self:GetLifeTime()
    if remaining <= 0 or IsValid(parent) and parent:Health() <= 0 and parent:GetMaxHealth() > 1 then
        self:Explode()
        return
    end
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

function ENT:Explode()
    self:EmitSound("Cod2019.Frag.Explode")

    local dmgInfo = DamageInfo()
    dmgInfo:SetAttacker(self:GetOwner())
    dmgInfo:SetDamage(155)
    dmgInfo:SetDamageType(DMG_AIRBOAT + DMG_SNIPER + DMG_BLAST)
    dmgInfo:SetInflictor(self)
    util.BlastDamageInfo(dmgInfo, self:GetPos(), self.ExplosionRadius)

    ParticleEffect("Generic_explo_high", self:GetPos(), Angle(-90, 0, 0))
	ARC9.PPShake(self, self:GetPos(), 25, 4, 0.75, self.ExplosionRadius * 4)
	self:Remove()
end

function ENT:OnRemove()
if CLIENT then
	local dlight = DynamicLight(self:EntIndex())
	if (dlight) then
		dlight.pos = self:GetPos()
		dlight.r = 255
		dlight.g = 75
		dlight.b = 0
		dlight.brightness = 5
		dlight.Decay = 500
		dlight.Size = 256
		dlight.DieTime = CurTime() + 6
	end
    util.Decal("Scorch", self:GetPos(), self:GetPos() + self:GetUp() * -100, {self, self.arrow})
end
end
