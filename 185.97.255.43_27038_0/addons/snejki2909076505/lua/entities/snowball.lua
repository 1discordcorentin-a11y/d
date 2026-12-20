-- oink.industries
-- lua source: addons/snejki2909076505/lua/entities/snowball.lua
-- ============================================================================
-- SNOWBALL PROJECTILE V2.0 - 100% РАБОЧИЙ УРОН + НЕОНОВЫЕ ЭФФЕКТЫ + 0 ЛАГОВ
-- ============================================================================

AddCSLuaFile()

DEFINE_BASECLASS("base_anim")

ENT.PrintName   = "Snowball"
ENT.Author      = "ESSTX + Ironclad"
ENT.Information = ""
ENT.Editable    = false
ENT.Spawnable   = false
ENT.AdminOnly   = false

ENT.ImpactSounds = {
    "impact/snow_impact1.wav",
    "impact/snow_impact2.wav",
    "impact/snow_impact3.wav",
    "impact/snow_impact4.wav"
}

function ENT:SetupDataTables()
    self:NetworkVar("String", 0, "SBWEffect")
    self:NetworkVar("Vector", 0, "SBWColorVec")
end

function ENT:Initialize()
    if CLIENT then return end

    self:SetModel("models/weapons/winterland/w_snowball.mdl")
    self:PhysicsInit(SOLID_VPHYSICS)
    self:SetMoveType(MOVETYPE_VPHYSICS)
    self:SetSolid(SOLID_VPHYSICS)
    self:SetCollisionGroup(COLLISION_GROUP_PROJECTILE)
    self:SetTrigger(true)

    self.counter = 0
    self.HitDone = false
    self.W = false
    self.SpawnTime = CurTime()

    local phys = self:GetPhysicsObject()
    if IsValid(phys) then
        phys:Wake()
        phys:SetMass(2)
    end

    local cfg = self.SBWProfile or (_G.SBWNeon and _G.SBWNeon.Global) or {}
    local eff = tostring(cfg.effect or "neon_glow")
    local cr  = tonumber(cfg.colorR) or 0
    local cg  = tonumber(cfg.colorG) or 190
    local cb  = tonumber(cfg.colorB) or 255

    self:SetSBWEffect(eff)
    self:SetSBWColorVec(Vector(cr, cg, cb))

    -- Оптимизированный шлейф на уровне движка (0 лагов, не спавнит ParticleEmitter каждый кадр!)
    if eff == "neon" or eff == "neon_glow" or eff == "frost" or eff == "lightning" then
        util.SpriteTrail(self, 0, Color(cr, cg, cb, 230), true, 10, 1, 0.45, 0.08, "trails/laser")
    elseif eff == "rainbow" then
        local rb = HSVToColor((CurTime() * 140) % 360, 0.9, 1)
        util.SpriteTrail(self, 0, Color(rb.r, rb.g, rb.b, 235), true, 12, 1, 0.5, 0.08, "trails/laser")
    elseif eff == "fire" then
        self:Ignite(10)
        util.SpriteTrail(self, 0, Color(255, 110, 20, 230), true, 10, 1, 0.4, 0.08, "trails/smoke")
    end

    -- Авто-удаление через 8 секунд, чтобы на карте никогда не копились снежки
    SafeRemoveEntityDelayed(self, 8)
end

function ENT:ApplyHitEffects(ent, hitPos, hitNormal)
    if self.HitDone then return end
    self.HitDone = true

    local cfg = self.SBWProfile or (_G.SBWNeon and _G.SBWNeon.Global) or {}
    local attacker = IsValid(self.Thrower) and self.Thrower or (IsValid(self:GetOwner()) and self:GetOwner() or self)
    local dmgVal = tonumber(cfg.snowDamage)
    if dmgVal == nil then dmgVal = 35 end
    local pushVal = tonumber(cfg.pushForce) or 250
    local eff = tostring(cfg.effect or "none")

    if IsValid(ent) and (ent:IsPlayer() or ent:IsNPC() or ent:IsNextBot()) then
        if dmgVal > 0 then
            local d = DamageInfo()
            d:SetDamage(dmgVal)
            d:SetAttacker(attacker)
            d:SetInflictor(self)
            d:SetDamageType(DMG_CLUB)
            if hitPos then d:SetDamagePosition(hitPos) end
            local vel = self:GetVelocity()
            if vel:LengthSqr() > 1 then
                d:SetDamageForce(vel:GetNormalized() * (pushVal * 15))
            end
            ent:TakeDamageInfo(d)
        end

        if pushVal > 0 and ent:IsPlayer() then
            local dir = self:GetVelocity()
            if dir:LengthSqr() > 1 then
                dir:Normalize()
                ent:SetVelocity(dir * pushVal + Vector(0, 0, 75))
            end
        end

        if ent:IsPlayer() and (cfg.screenSplash ~= false) then
            net.Start("SSIE")
            net.Send(ent)
        end

        if eff == "fire" then
            ent:Ignite(4)
        end
    end

    if eff == "lightning" or eff == "frost" then
        local ed = EffectData()
        ed:SetOrigin(hitPos or self:GetPos())
        ed:SetMagnitude(2)
        ed:SetScale(1.5)
        util.Effect(eff == "lightning" and "cball_explode" or "GlassImpact", ed)
    end

    if hitPos and hitNormal then
        util.Decal("SnowImpact", hitPos + hitNormal, hitPos - hitNormal * 8)
    end
    self:Remove()
end

function ENT:StartTouch(ent)
    if CLIENT or self.HitDone or not IsValid(ent) then return end
    if ent == self.Thrower or ent == self:GetOwner() then return end
    if ent:IsPlayer() or ent:IsNPC() or ent:IsNextBot() then
        self:ApplyHitEffects(ent, self:GetPos(), Vector(0, 0, 1))
    end
end

function ENT:PhysicsCollide(data, physobj)
    if CLIENT or self.HitDone then return end
    self.counter = (self.counter or 0) + 1

    local hitEnt = data.HitEntity
    if IsValid(hitEnt) and (hitEnt == self.Thrower or hitEnt == self:GetOwner()) then return end

    if IsValid(hitEnt) and (hitEnt:IsPlayer() or hitEnt:IsNPC() or hitEnt:IsNextBot()) then
        self:ApplyHitEffects(hitEnt, data.HitPos, data.HitNormal)
        return
    end

    -- При попадании в стену/пол/проп на нормальной скорости сразу лопаемся
    if data.Speed > 80 or self.counter > 3 then
        self:ApplyHitEffects(hitEnt, data.HitPos, data.HitNormal)
    end
end

function ENT:OnRemove()
    if CLIENT then return end
    local pos = self:GetPos()
    local effectdata = EffectData()
    effectdata:SetStart(pos)
    effectdata:SetOrigin(pos)
    effectdata:SetScale(4)
    util.Effect("GlassImpact", effectdata)
    self:EmitSound(self.ImpactSounds[math.random(1, #self.ImpactSounds)], 70, math.random(95, 108))

    local cfg = self.SBWProfile or (_G.SBWNeon and _G.SBWNeon.Global) or {}
    if not self.W and cfg.explosive then
        local attacker = IsValid(self.Thrower) and self.Thrower or self
        local e = ents.Create("env_explosion")
        if IsValid(e) then
            e:SetPos(pos)
            e:SetOwner(attacker)
            e:Spawn()
            e:SetKeyValue("iMagnitude", "85")
            e:Fire("Explode", 0, 0)
        end
    end
end

function ENT:Think()
    if SERVER then
        if self:WaterLevel() > 0 and not self.W then
            self.W = true
            self:Extinguish()
            SafeRemoveEntityDelayed(self, 0.4)
        end
        return
    end

    -- CLIENT: лёгкое динамическое свечение только для режимов neon_glow / rainbow / fire / lightning
    local eff = self:GetSBWEffect()
    if eff == "neon_glow" or eff == "rainbow" or eff == "fire" or eff == "lightning" then
        local dlight = DynamicLight(self:EntIndex())
        if dlight then
            dlight.pos = self:GetPos()
            if eff == "rainbow" then
                local rb = HSVToColor((CurTime() * 200) % 360, 0.9, 1)
                dlight.r, dlight.g, dlight.b = rb.r, rb.g, rb.b
            elseif eff == "fire" then
                dlight.r, dlight.g, dlight.b = 255, 120, 30
            else
                local cv = self:GetSBWColorVec()
                dlight.r, dlight.g, dlight.b = cv.x, cv.y, cv.z
            end
            dlight.brightness = 2
            dlight.Decay = 1200
            dlight.Size = 150
            dlight.DieTime = CurTime() + 0.1
        end
    end
end

if CLIENT then
    local MAT_GLOW = Material("sprites/light_glow02_add")
    local COL_TMP  = Color(0, 190, 255, 220)

    function ENT:Draw()
        self:DrawModel()
        local eff = self:GetSBWEffect()
        if eff == "neon" or eff == "neon_glow" or eff == "rainbow" or eff == "frost" or eff == "lightning" then
            if eff == "rainbow" then
                local rb = HSVToColor((CurTime() * 200) % 360, 0.9, 1)
                COL_TMP.r, COL_TMP.g, COL_TMP.b = rb.r, rb.g, rb.b
            else
                local cv = self:GetSBWColorVec()
                COL_TMP.r, COL_TMP.g, COL_TMP.b = cv.x, cv.y, cv.z
            end
            render.SetMaterial(MAT_GLOW)
            render.DrawSprite(self:GetPos(), 24, 24, COL_TMP)
        end
    end
end
