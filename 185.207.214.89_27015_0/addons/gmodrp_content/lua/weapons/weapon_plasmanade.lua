-- oink.industries
-- lua source: addons/gmodrp_content/lua/weapons/weapon_plasmanade.lua
-- Plasma Grenade
-- By Anya O'Quinn / Slade Xanthas

AddCSLuaFile()

SWEP.Base					= "weapon_base"

SWEP.PrintName				= "Plasma Grenade"
SWEP.Author					= "Anya O'Quinn"
SWEP.Category				= "Anya O'Quinn"
SWEP.Instructions			= "Left click to throw, right click to toss."

SWEP.Spawnable				= true
SWEP.AdminOnly				= false

SWEP.Slot					= 3
SWEP.SlotPos				= 1
SWEP.AutoSwitchTo			= false
SWEP.AutoSwitchFrom			= false

SWEP.ViewModel				= "models/weapons/c_grenade.mdl"
SWEP.WorldModel				= "models/weapons/w_grenade.mdl"
SWEP.ViewModelFOV			= 55
SWEP.ViewModelFlip			= false
SWEP.UseHands 				= true

SWEP.DrawAmmo				= true
SWEP.DrawCrosshair			= true

SWEP.HoldType				= "grenade"

SWEP.Primary.Delay			= 0.75
SWEP.Primary.ClipSize		= 1
SWEP.Primary.DefaultClip	= 32
SWEP.Primary.Automatic		= true
SWEP.Primary.Ammo			= "grenade"

SWEP.Secondary.ClipSize		= -1
SWEP.Secondary.DefaultClip	= -1
SWEP.Secondary.Automatic	= false
SWEP.Secondary.Ammo			= "none"

SWEP.Throwing 				= false
SWEP.StartThrow 			= false
SWEP.ResetThrow 			= false
SWEP.Tossed 				= false
SWEP.ThrowVel 				= 1500
SWEP.NextThrow 				= CurTime()
SWEP.NextAnimation 			= CurTime()

function SWEP:Initialize()
    self:SetHoldType(self.HoldType)
end

function SWEP:Deploy()

    self.StartThrow = false
    self.Throwing = false
    self.ResetThrow = false

    if not self.Throwing then

        if IsValid(self.Weapon) and IsValid(self.Owner) then
            self.Weapon:SendWeaponAnim(ACT_VM_DRAW)
            if IsValid(self.Owner:GetViewModel()) then
                self.Weapon:SetNextPrimaryFire(CurTime() + self.Owner:GetViewModel():SequenceDuration())
                self.Weapon:SetNextSecondaryFire(CurTime() + self.Owner:GetViewModel():SequenceDuration())
                self.NextThrow = CurTime() + self.Owner:GetViewModel():SequenceDuration()
            end
            if self.Owner:GetAmmoCount(self.Primary.Ammo) > 0 and self:Clip1() <= 0 then
                self.Owner:RemoveAmmo(1, self.Primary.Ammo)
                self:SetClip1(self:Clip1() + 1)
            end
        end
    end

    return true

end

function SWEP:Holster()
    self.StartThrow = false
    self.Throwing = false
    self.ResetThrow = false
    return true
end

function SWEP:CreateGrenade()

    if IsValid(self.Owner) and IsValid(self.Weapon) and SERVER then

        local ent = ents.Create("rj_plasmanade")
        if not ent then return end
        ent.Owner = self.Owner
        ent.Inflictor = self.Weapon
        ent:SetOwner(self.Owner)
        local eyeang = self.Owner:GetAimVector():Angle()
        local right = eyeang:Right()
        local up = eyeang:Up()
        if self.Tossed then
            ent:SetPos(self.Owner:GetShootPos() + right * 4 - up * 4)
        else
            ent:SetPos(self.Owner:GetShootPos() + right * 4 + up * 4)
        end
        ent:SetAngles(self.Owner:GetAngles())
        ent:SetPhysicsAttacker(self.Owner)
        ent:Spawn()

        local phys = ent:GetPhysicsObject()
        if IsValid(phys) then
            phys:SetVelocity(self.Owner:GetAimVector() * self.ThrowVel + (self.Owner:GetVelocity() * 0.75))
        end

    end

end

function SWEP:Think()

    if self.Owner:KeyDown(IN_ATTACK2) then
        self.ThrowVel = 700
        self.Tossed = true
    elseif self.Owner:KeyDown(IN_ATTACK) then
        self.ThrowVel = 1500
        self.Tossed = false
    end

    if self.StartThrow and not self.Owner:KeyDown(IN_ATTACK) and not self.Owner:KeyDown(IN_ATTACK2) and self.NextThrow < CurTime() then

        self.StartThrow = false
        self.Throwing = true
        if self.Tossed then
            self.Weapon:SendWeaponAnim(ACT_VM_SECONDARYATTACK)
        else
            self.Weapon:SendWeaponAnim(ACT_VM_THROW)
        end
        self.Owner:SetAnimation(PLAYER_ATTACK1)
        self:CreateGrenade(self.Owner, self.Weapon)
        self:TakePrimaryAmmo(1)
        self.NextAnimation = CurTime() + self.Primary.Delay
        self.ResetThrow = true

    end

    if self.Throwing and self.ResetThrow and self.NextAnimation < CurTime() then

        if self.Owner:GetAmmoCount(self.Primary.Ammo) > 0 and self:Clip1() <= 0 then

            self.Owner:RemoveAmmo(1, self.Primary.Ammo)
            self:SetClip1(self:Clip1() + 1)
            self.Weapon:SendWeaponAnim(ACT_VM_DRAW)
            if IsValid(self.Owner:GetViewModel()) then
                self.NextThrow = CurTime() + self.Owner:GetViewModel():SequenceDuration()
                self.Weapon:SetNextPrimaryFire(CurTime() + self.Owner:GetViewModel():SequenceDuration())
                self.Weapon:SetNextSecondaryFire(CurTime() + self.Owner:GetViewModel():SequenceDuration())
            end

        elseif self.Owner:GetAmmoCount(self.Primary.Ammo) == 0 and self:Clip1() == 0 then
            self.Owner:ConCommand("lastinv")
        end

        self.ResetThrow = false
        self.Throwing = false

    end

end

function SWEP:CanPrimaryAttack()
    if self.Throwing or (self.Owner:GetAmmoCount(self.Primary.Ammo) <= 0 and self:Clip1() <= 0) then
        return false
    end

    return true
end

function SWEP:PrimaryAttack()
    if not self:CanPrimaryAttack() then return end
    if not self.Throwing and not self.StartThrow then
        self.StartThrow = true
        self.Weapon:SendWeaponAnim(ACT_VM_PULLBACK_HIGH)
        if IsValid(self.Owner:GetViewModel()) then
            self.Weapon:SetNextPrimaryFire(CurTime() + self.Owner:GetViewModel():SequenceDuration())
            self.Weapon:SetNextSecondaryFire(CurTime() + self.Owner:GetViewModel():SequenceDuration())
            self.NextThrow = CurTime() + self.Owner:GetViewModel():SequenceDuration()
        end
    end
end

function SWEP:SecondaryAttack()
    if not self:CanPrimaryAttack() then return end
    if not self.Throwing and not self.StartThrow then
        self.StartThrow = true
        self.Weapon:SendWeaponAnim(ACT_VM_PULLBACK_LOW)
        if IsValid(self.Owner:GetViewModel()) then
            self.Weapon:SetNextPrimaryFire(CurTime() + self.Owner:GetViewModel():SequenceDuration())
            self.Weapon:SetNextSecondaryFire(CurTime() + self.Owner:GetViewModel():SequenceDuration())
            self.NextThrow = CurTime() + self.Owner:GetViewModel():SequenceDuration()
        end
    end
end

function SWEP:Reload()
end

function SWEP:ShouldDropOnDie()
    return false
end

local ENT = {}

ENT.Type = "anim"
ENT.Base = "base_anim"

if CLIENT then
    ENT.Mat = Material("sprites/light_glow02_add")
    ENT.Scaled = false

    function ENT:Draw()
        self:DrawModel()
        render.SetMaterial(self.Mat)
        render.DrawSprite(self:GetPos(), 72 + 16 * math.sin(CurTime() * 5), 72 + 16 * math.sin(CurTime() * 5), Color(50,150,255,255))
        render.DrawSprite(self:GetPos(), 64 + 16 * math.sin(CurTime() * 5), 64 + 16 * math.sin(CurTime() * 5), Color(50,255,255,255))
    end
end

if SERVER then

    function ENT:Initialize()

        self:SetModel("models/dav0r/hoverball.mdl")
        self:PhysicsInitBox(Vector(-1,-1,-1), Vector(1,1,1))
        self:SetMoveType(MOVETYPE_VPHYSICS)
        self:SetSolid(SOLID_VPHYSICS)
        self:SetTrigger(true)
        self:SetMaterial("models/weapons/v_grenade/grenade body")
        self:SetModelScale(self:GetModelScale() * 0.5,0)
        self:SetColor(Color(0,200,255,255))
        self:DrawShadow(false)

        local phys = self:GetPhysicsObject()
        if IsValid(phys) then
            phys:Wake()
            phys:EnableDrag(false)
            phys:AddGameFlag(FVPHYSICS_NO_IMPACT_DMG)
            phys:SetBuoyancyRatio(0)
        end

        self.CurrentPitch = 100
        self.SpawnDelay = CurTime() + 0.5

        self.Trail = util.SpriteTrail(self, 0, Color(0,100,255), false, 32, 1, 0.3, 0.01, "trails/plasma.vmt")
        self.WhirrSound = CreateSound(self, "ambient/energy/force_field_loop1.wav")
        self.WhirrSound:Play()

        self:Fire("kill", 1, 60)

    end

    function ENT:Think()

        if self.Hit and self.CurrentPitch then
            self.CurrentPitch = math.Clamp(self.CurrentPitch + 5,100,255)
            if self.WhirrSound then self.WhirrSound:ChangePitch(self.CurrentPitch, 0) end
        end

        if self.Hit and self.Splodetimer and self.Splodetimer < CurTime() then

            util.ScreenShake(self:GetPos(), 50, 50, 1, 250)
            if IsValid(self.Owner) then
                if IsValid(self.Inflictor) then
                    util.BlastDamage(self.Inflictor, self.Owner, self:GetPos(), 250, 150)
                    else
                    util.BlastDamage(self, self.Owner, self:GetPos(), 250, 150)
                end
            end

            local fx = EffectData()
            fx:SetOrigin(self:GetPos())
            util.Effect("plasmasplode", fx)

            self:EmitSound("ambient/energy/ion_cannon_shot"..math.random(1,3)..".wav", 90, 100)
            self:EmitSound("ambient/explosions/explode_"..math.random(7,9)..".wav", 90, 100)
            self:EmitSound("weapons/explode"..math.random(3,5)..".wav", 90, 85)

            self:Remove()

        end

    end

    function ENT:OnRemove()
        if self.WhirrSound then
            self.WhirrSound:Stop()
        end
    end

    function ENT:PhysicsUpdate(phys)
        if not self.Hit then
            self:SetLocalAngles(phys:GetVelocity():Angle())
        else
            phys:SetVelocity(Vector(phys:GetVelocity().x * 0.95,phys:GetVelocity().y * 0.95,phys:GetVelocity().z))
        end
    end

    function ENT:Touch(ent)
        if IsValid(ent) and not self.Stuck then
            if ent:IsNPC() or ent:IsNextBot() or (ent:IsPlayer() and ent ~= self:GetOwner()) or (ent == self:GetOwner() and self.SpawnDelay < CurTime()) or ent:IsVehicle() then
                self:SetSolid(SOLID_NONE)
                self:SetMoveType(MOVETYPE_NONE)
                self:SetParent(ent)
                if not self.Splodetimer then
                    self.Splodetimer = CurTime() + 2
                end
                self.Stuck = true
                self.Hit = true
            end
        end
    end

    function ENT:PhysicsCollide(data,phys)
        if IsValid(self) and not self.Hit then
            self:SetCollisionGroup(COLLISION_GROUP_DEBRIS)
            if not self.Splodetimer then
                self.Splodetimer = CurTime() + 2
            end
            self.Hit = true
        end
    end

end

scripted_ents.Register(ENT, "rj_plasmanade", true)

if CLIENT then

    local EFFECT = {}

    function EFFECT:Init(ed)

        local vOrig = ed:GetOrigin()
        self.Emitter = ParticleEmitter(vOrig)

        for i=1,24 do

            local smoke = self.Emitter:Add("particle/particle_smokegrenade", vOrig)

            if smoke then

                smoke:SetColor(25, 125, 200)
                smoke:SetVelocity(VectorRand():GetNormal() * math.random(100, 300))
                smoke:SetRoll(math.Rand(0, 360))
                smoke:SetRollDelta(math.Rand(-2, 2))
                smoke:SetDieTime(1)
                smoke:SetLifeTime(0)
                smoke:SetStartSize(50)
                smoke:SetStartAlpha(255)
                smoke:SetEndSize(100)
                smoke:SetEndAlpha(0)
                smoke:SetGravity(Vector(0,0,0))

            end

            local smoke2 = self.Emitter:Add("particle/particle_smokegrenade", vOrig)

            if smoke2 then

                smoke2:SetColor(25, 125, 200)
                smoke2:SetVelocity(VectorRand():GetNormal() * math.random(50, 100))
                smoke2:SetRoll(math.Rand(0, 360))
                smoke2:SetRollDelta(math.Rand(-2, 2))
                smoke2:SetDieTime(5)
                smoke2:SetLifeTime(0)
                smoke2:SetStartSize(50)
                smoke2:SetStartAlpha(255)
                smoke2:SetEndSize(100)
                smoke2:SetEndAlpha(0)
                smoke2:SetGravity(Vector(0,0,0))

            end

            local smoke3 = self.Emitter:Add("particle/particle_smokegrenade", vOrig + Vector(math.random(-150,150),math.random(-150,150),0))

            if smoke3 then

                smoke3:SetColor(0, 25, 50)
                smoke3:SetVelocity(VectorRand():GetNormal() * math.random(50, 100))
                smoke3:SetRoll(math.Rand(0, 360))
                smoke3:SetRollDelta(math.Rand(-2, 2))
                smoke3:SetDieTime(5)
                smoke3:SetLifeTime(0)
                smoke3:SetStartSize(50)
                smoke3:SetStartAlpha(255)
                smoke3:SetEndSize(100)
                smoke3:SetEndAlpha(0)
                smoke3:SetGravity(Vector(0,0,0))

            end

            local heat = self.Emitter:Add("sprites/heatwave", vOrig + Vector(math.random(-150,150),math.random(-150,150),0))

            if heat then

                heat:SetColor(0, 25, 50)
                heat:SetVelocity(VectorRand():GetNormal() * math.random(50, 100))
                heat:SetRoll(math.Rand(0, 360))
                heat:SetRollDelta(math.Rand(-2, 2))
                heat:SetDieTime(3)
                heat:SetLifeTime(0)
                heat:SetStartSize(100)
                heat:SetStartAlpha(255)
                heat:SetEndSize(0)
                heat:SetEndAlpha(0)
                heat:SetGravity(Vector(0,0,0))

            end

        end

        for i=1,72 do

            local sparks = self.Emitter:Add("effects/spark", vOrig)

            if sparks then

                sparks:SetColor(0, 200, 255)
                sparks:SetVelocity(VectorRand():GetNormal() * math.random(300, 500))
                sparks:SetRoll(math.Rand(0, 360))
                sparks:SetRollDelta(math.Rand(-2, 2))
                sparks:SetDieTime(2)
                sparks:SetLifeTime(0)
                sparks:SetStartSize(3)
                sparks:SetStartAlpha(255)
                sparks:SetStartLength(15)
                sparks:SetEndLength(3)
                sparks:SetEndSize(3)
                sparks:SetEndAlpha(255)
                sparks:SetGravity(Vector(0,0,-800))

            end

            local sparks2 = self.Emitter:Add("effects/spark", vOrig)

            if sparks2 then

                sparks2:SetColor(0, 200, 255)
                sparks2:SetVelocity(VectorRand():GetNormal() * math.random(400, 800))
                sparks2:SetRoll(math.Rand(0, 360))
                sparks2:SetRollDelta(math.Rand(-2, 2))
                sparks2:SetDieTime(0.4)
                sparks2:SetLifeTime(0)
                sparks2:SetStartSize(5)
                sparks2:SetStartAlpha(255)
                sparks2:SetStartLength(80)
                sparks2:SetEndLength(0)
                sparks2:SetEndSize(5)
                sparks2:SetEndAlpha(0)
                sparks2:SetGravity(Vector(0,0,0))

            end

        end

        for i=1,8 do

            local flash = self.Emitter:Add("effects/combinemuzzle2_dark", vOrig)

            if flash then

                flash:SetColor(255, 255, 255)
                flash:SetVelocity(VectorRand():GetNormal() * math.random(10, 30))
                flash:SetRoll(math.Rand(0, 360))
                flash:SetDieTime(0.10)
                flash:SetLifeTime(0)
                flash:SetStartSize(150)
                flash:SetStartAlpha(255)
                flash:SetEndSize(240)
                flash:SetEndAlpha(0)
                flash:SetGravity(Vector(0,0,0))

            end

            local quake = self.Emitter:Add("effects/splashwake3", vOrig)

            if quake then

                quake:SetColor(0, 175, 255)
                quake:SetVelocity(VectorRand():GetNormal() * math.random(10, 30))
                quake:SetRoll(math.Rand(0, 360))
                quake:SetDieTime(0.10)
                quake:SetLifeTime(0)
                quake:SetStartSize(160)
                quake:SetStartAlpha(200)
                quake:SetEndSize(270)
                quake:SetEndAlpha(0)
                quake:SetGravity(Vector(0,0,0))

            end

            local wave = self.Emitter:Add("sprites/heatwave", vOrig)

            if wave then

                wave:SetColor(0, 175, 255)
                wave:SetVelocity(VectorRand():GetNormal() * math.random(10, 30))
                wave:SetRoll(math.Rand(0, 360))
                wave:SetDieTime(0.25)
                wave:SetLifeTime(0)
                wave:SetStartSize(160)
                wave:SetStartAlpha(255)
                wave:SetEndSize(270)
                wave:SetEndAlpha(0)
                wave:SetGravity(Vector(0,0,0))

            end

        end

    end

    function EFFECT:Think()
        return false
    end

    function EFFECT:Render()
    end

    effects.Register(EFFECT, "plasmasplode", true)

end

-- 37062385

