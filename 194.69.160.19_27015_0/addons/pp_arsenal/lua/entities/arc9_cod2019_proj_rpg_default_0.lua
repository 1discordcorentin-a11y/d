-- oink.industries
-- lua source: addons/pp_arsenal/lua/entities/arc9_cod2019_proj_rpg_default.lua
AddCSLuaFile()

ENT.Base                     = "arc9_cod2019_proj_base"
ENT.PrintName                = "Roquette RPG"
ENT.Spawnable                = false

ENT.Model                    = "models/weapons/cod2019/mags/w_eq_rpg_rocket.mdl"

ENT.IsRocket = true // projectile has a booster and will not drop.

ENT.InstantFuse = false // projectile is armed immediately after firing.
ENT.RemoteFuse = false // allow this projectile to be triggered by remote detonator.
ENT.ImpactFuse = true // projectile explodes on impact.

ENT.ExplodeOnDamage = true
ENT.ExplodeUnderwater = false

ENT.Delay = 0
ENT.SafetyFuse = 0.05

ENT.AudioLoop = "weapons/cod2019/rpg/move_rpapa7_proj_flame_cls.ogg"

ENT.SmokeTrail = false
ENT.RocketTrail = true -- leaves trail of a particle effct

ENT.FlareColor = Color(255, 155, 0)
ENT.Radius = 305

function ENT:OnInitialize()
    self:EmitSound("weapons/cod2019/jokr/weap_juliet_proj_ignite_01.ogg",75, 100, 1, CHAN_AUTO)
end

function ENT:Impact(data, collider)
    if self.SpawnTime + self.SafetyFuse > CurTime() then
        local attacker = self.Attacker or self:GetOwner()
        local ang = data.OurOldVelocity:Angle()
        local fx = EffectData()
        fx:SetOrigin(data.HitPos)
        fx:SetNormal(-ang:Forward())
        fx:SetAngles(-ang)
        util.Effect("ManhackSparks", fx)

        if IsValid(data.HitEntity) then
            local dmginfo = DamageInfo()
            dmginfo:SetAttacker(attacker)
            dmginfo:SetInflictor(self)
            dmginfo:SetDamageType(DMG_CRUSH + DMG_CLUB)
            dmginfo:SetDamage(56)
            dmginfo:SetDamageForce(data.OurOldVelocity * 25)
            dmginfo:SetDamagePosition(data.HitPos)
            data.HitEntity:TakeDamageInfo(dmginfo)
        end

        self:EmitSound("weapons/rpg/shotdown.wav", 80)

        for i = 1, 1 do
            local pos, angles = self:GetPos(), self:GetAngles()
            local liminal = PPLimbo and PPLimbo.InDimension(self)
            timer.Simple(0, function()
            local prop = ents.Create("prop_physics")
            prop:SetPos(pos)
            prop:SetAngles(angles)
            prop:SetModel("models/weapons/cod2019/mags/w_eq_rpg_rocket.mdl")
            if liminal then PPLimbo.SetPlane(prop, true) end
            prop:Spawn()
            prop:GetPhysicsObject():SetVelocityInstantaneous(data.OurNewVelocity * 0.5 + VectorRand() * 75)
            prop:SetCollisionGroup(COLLISION_GROUP_DEBRIS)
            SafeRemoveEntityDelayed(prop, 3)
            end)
        end
        self:Remove()
        return true
    end
    util.Decal("Scorch", data.HitPos + data.HitNormal, data.HitPos - data.HitNormal)
end

function ENT:Detonate(data)
    local attacker = self.Attacker or self:GetOwner()
    local dir = self:GetVelocity():GetNormalized()
    local src = self:GetPos() - dir * 64

    local dmg = DamageInfo()
    dmg:SetAttacker(attacker)
    dmg:SetDamageType(DMG_BLAST)
    dmg:SetInflictor(self)
    dmg:SetDamageForce(self:GetForward() * 5000)
    dmg:SetDamagePosition(src)
    dmg:SetDamage(170)
    util.BlastDamageInfo(dmg, self:GetPos(), self.Radius)
    if istable(data) then
        self:ImpactTraceAttack(data.HitEntity, 1440, 26000, 78)
    end


    local fx = EffectData()
    fx:SetOrigin(self:GetPos())
    fx:SetStart(self:GetPos() + self:GetUp())
    fx:SetRadius(300)
    fx:SetEntity(self)
    if self:WaterLevel() > 0 then
        util.Effect("WaterSurfaceExplosion", fx)
    else
        util.Effect("cod2019_grenade_explosion", fx)
        self:EmitSound("Cod2019.Frag.Explode")
    end

    for i, e in pairs(ents.FindInSphere(self:GetPos(), 32)) do
        if PPLimbo and PPLimbo.IsSeparated(self, e) then continue end
        if (e:GetClass() == "npc_strider") then
            e:Fire("Explode")
        end
    end
    timer.Simple(0, function() self:Remove() end)
end
