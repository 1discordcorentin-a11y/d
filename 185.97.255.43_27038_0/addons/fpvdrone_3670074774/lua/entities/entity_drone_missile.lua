-- oink.industries
-- lua source: addons/fpvdrone_3670074774/lua/entities/entity_drone_missile.lua
AddCSLuaFile()

ENT.Type = "anim"
ENT.Base = "base_gmodentity"
ENT.PrintName = "Homing Missile"
ENT.Spawnable = false

function ENT:SetTarget(target)
    self.Target = target
end

if SERVER then
    function ENT:Initialize()
        self:SetModel("models/weapons/w_missile_launch.mdl")
        self:PhysicsInit(SOLID_VPHYSICS)
        self:SetMoveType(MOVETYPE_VPHYSICS)
        self:SetSolid(SOLID_VPHYSICS)

        local phys = self:GetPhysicsObject()
        if IsValid(phys) then
            phys:Wake()
            phys:EnableGravity(false)
        end
    end

    function ENT:PhysicsUpdate(phys)
        local dir = self:GetForward()

        -- Агрессивное наведение
        if IsValid(self.Target) and self.Target:Health() > 0 then
            local targetDir = (self.Target:WorldSpaceCenter() - self:GetPos()):GetNormalized()
            dir = LerpVector(FrameTime() * 35, dir, targetDir):GetNormalized() 
        end

        self:SetAngles(dir:Angle())
        phys:SetVelocity(dir * 2500) 
    end

    function ENT:PhysicsCollide(data, phys)
        self:Explode()
    end

    function ENT:OnTakeDamage()
        self:Explode()
    end

    function ENT:Explode()
        if self.Exploded then return end
        self.Exploded = true

        local pos = self:GetPos()
        
        -- Ракеты тоже наносят урон сами от себя, чтобы админка не блочила дамаг. 
		-- Урон увеличен до 500 для гарантии.
        util.BlastDamage(self, self, pos, 300, 500)

        local ef = EffectData()
        ef:SetOrigin(pos)
        util.Effect("Explosion", ef)

        self:EmitSound("ambient/explosions/explode_" .. math.random(1, 4) .. ".wav", 100, 100)
        self:Remove()
    end
end
