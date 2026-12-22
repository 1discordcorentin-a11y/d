-- oink.industries
-- lua source: addons/pp_air_support/lua/entities/pp_air_support_bomb.lua
if SERVER then AddCSLuaFile() end

ENT.Type = "anim"
ENT.Base = "base_gmodentity"
ENT.PrintName = "Bombe de soutien aérien"
ENT.Category = "Projet Patate"
ENT.Spawnable = false
ENT.AdminOnly = true
ENT.RenderGroup = RENDERGROUP_OPAQUE

if SERVER then
    function ENT:Initialize()
        if not util.IsValidModel(self:GetModel() or "") then
            self:SetModel("models/props_phx/mk-82.mdl")
        end
        self:PhysicsInit(SOLID_VPHYSICS)
        self:SetMoveType(MOVETYPE_VPHYSICS)
        self:SetSolid(SOLID_VPHYSICS)
        self:SetCollisionGroup(COLLISION_GROUP_DEBRIS)
        self.PPAirSupportExpire = CurTime() + 30

        local phys = self:GetPhysicsObject()
        if IsValid(phys) then phys:Wake() end
    end

    function ENT:Detonate(hitPos)
        if self.PPAirSupportDetonated then return end
        self.PPAirSupportDetonated = true

        local pos = isvector(hitPos) and hitPos or self:GetPos()
        local attacker = self:GetOwner()
        if not IsValid(attacker) then attacker = game.GetWorld() end
        local damage = math.Clamp(tonumber(self.PPAirSupportDamage or 200) or 200, 0, 5000)
        local radius = math.Clamp(tonumber(self.PPAirSupportRadius or 400) or 400, 1, 5000)

        local effect = EffectData()
        effect:SetOrigin(pos)
        effect:SetScale(math.Clamp(radius / 300, 0.8, 4))
        util.Effect("Explosion", effect, true, true)
        util.BlastDamage(self, attacker, pos, radius, damage)
        util.Decal("Scorch", pos + Vector(0, 0, 12), pos - Vector(0, 0, 32), self)
        sound.Play("ambient/explosions/explode_4.wav", pos, 120, math.random(92, 105), 1)
        self:Remove()
    end

    function ENT:PhysicsCollide(data)
        self:Detonate(data and data.HitPos or self:GetPos())
    end

    function ENT:OnTakeDamage(damageInfo)
        self:TakePhysicsDamage(damageInfo)
        if damageInfo:GetDamage() >= 10 then self:Detonate(self:GetPos()) end
    end

    function ENT:Think()
        if CurTime() >= (self.PPAirSupportExpire or 0) then
            self:Remove()
            return
        end
        self:NextThink(CurTime() + 0.25)
        return true
    end
else
    function ENT:Draw()
        self:DrawModel()
    end
end

