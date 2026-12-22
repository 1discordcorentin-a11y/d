-- oink.industries
-- lua source: addons/pp_arsenal/lua/entities/arc9_cod2019_proj_crossbow_locator.lua
AddCSLuaFile()
ENT.Base = "arc9_cod2019_proj_arrow_base"
ENT.PrintName = "Carreau de détection"
ENT.Model = "models/weapons/cod2019/attachs/weapons/crossbow/attachment_vm_sn_crossbow_mag_expbolt_phys.mdl"

if CLIENT then
    killicon.Add("arc9_cod2019_proj_crossbow_locator", "hud/killicons/default", Color(255, 255, 255, 255))
end

include("pp/arsenal/modules/bombs/sh_electronic_fuse.lua")(ENT, true)

ENT.ImpactDamage = 25
ENT.CanPickup = false
ENT.ImpactScorch = false
ENT.ExplodeOnImpact = false
DEFINE_BASECLASS(ENT.Base)

function ENT:OnInitialize()
    self:SetLifeTime(0.75)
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
    local fx = EffectData()
    fx:SetOrigin(self:GetPos())
    fx:SetNormal(self:GetUp())
    util.Effect("ManhackSparks", fx)
    ParticleEffect("small_smoke_effect3", self:GetPos(), Angle(0, 0, 0))
    ParticleEffect("weapon_sensorgren_detonate", self:GetPos(), Angle(0, 0, 0))
    self:EmitSound("COD2019.Snapshot.Explode")
    local owner = self:GetOwner()

    if IsValid(owner) and not PPGM.EMP.Active(self) then
        ARC9_MW19_Snapshot:FindAndSend(owner, self:GetPos(), 512, 3, self)
    end

    util.Decal("FadingScorch", self:GetPos(), self:GetPos() + self:GetUp() * -100, self:GetPos())
    self:Remove()
end

function ENT:OnRemove()
    if CLIENT then
        local dlight = DynamicLight(self:EntIndex())

        if dlight then
            dlight.pos = self:GetPos()
            dlight.r = 255
            dlight.g = 0
            dlight.b = 0
            dlight.brightness = 5
            dlight.Decay = 500
            dlight.Size = 256
            dlight.DieTime = CurTime() + 4
        end
    end
end
