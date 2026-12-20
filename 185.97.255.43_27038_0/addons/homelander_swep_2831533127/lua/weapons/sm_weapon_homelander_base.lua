-- oink.industries
-- lua source: addons/homelander_swep_2831533127/lua/weapons/sm_weapon_homelander_base.lua
AddCSLuaFile()

SWEP.HL_HasLasers = false
SWEP.HL_HasDurability = false

if ( SERVER ) then
    SWEP.Weight                 = 0
    SWEP.AutoSwitchTo           = false
    SWEP.AutoSwitchFrom         = false
end

if ( CLIENT ) then
    SWEP.ViewModelFOV       = 10
    SWEP.WepSelectIcon      = surface.GetTextureID( "weapons/sm_weapon_homelander" )
    function SWEP:DrawWeaponSelection( x, y, wide, tall, alpha )
        surface.SetDrawColor( 255, 255, 255, alpha )
        surface.SetTexture( self.WepSelectIcon )

        local fsin = 0
            if ( self.BounceWeaponIcon == true ) then
                fsin = math.sin( CurTime() * 10 ) * 5
            end

        y = y + 10
        x = x + 10
        wide = wide - 20

        surface.DrawTexturedRect( x + (fsin), y - (fsin),  wide-fsin*2 , ( wide / 2 ) + (fsin) )
        self:PrintWeaponInfo( x + wide + 20, y + tall * 0.95, alpha )
    end
end

SWEP.ViewModel              = "models/props/ashraldrails/compoundv.mdl"
SWEP.WorldModel             = "models/props/ashraldrails/compoundv.mdl"

SWEP.Primary.ClipSize = -1
SWEP.Primary.DefaultClip    = -1
SWEP.Primary.Automatic = true
SWEP.Primary.Ammo = "none"

SWEP.DamageType = "normal"
SWEP.Secondary.ClipSize     = -1
SWEP.Secondary.DefaultClip  = -1
SWEP.Secondary.Automatic    = false
SWEP.Secondary.Ammo         = "none"

SWEP.PrintName = "Взор каителя"
SWEP.Category = "ARR - The Boys"

SWEP.Author = "AshraldRails"
SWEP.Instructions = "Зажмите ЛКМ для лазера. ПКМ - смена мощности."

SWEP.isReloading = false
SWEP.laserCharge = 0
SWEP.laserChargeShouldBe = 1
SWEP.HoldType = "normal"

function SWEP:DrawWorldModel()
    if not IsValid(self:GetOwner()) then
        self:DrawModel()
    end
end

function SWEP:DrawWorldModelTranslucent()
    if not IsValid(self:GetOwner()) then
        self:DrawModel()
    end
end

function SWEP:Deploy()
    self:SetHoldType(self.HoldType)
    self.laserCharge = 0
    
    if SERVER and IsValid(self.Owner) then
        self.Owner:DrawViewModel(false)
    end
    return true
end

function cLerp(num1, num2, num3)
    return math.Clamp((num2 + (num1 * num3)), num2, num3)
end

function SWEP:ChangeLaserCharge()
    if self.laserCharge < self.laserChargeShouldBe then
        self.laserCharge = self.laserCharge + 0.1
    end
    if self.laserCharge > self.laserChargeShouldBe then
        self.laserCharge = self.laserCharge - 0.1
    end
end

function SWEP:Holster()
    self:StopLaserSound()
    self:SetNWBool("isReloading", false)
    self.isReloading = false

    if self.DamageType == "normal" then self.laserChargeShouldBe = 1 end
    if self.DamageType == "strong" then self.laserChargeShouldBe = 1.3 end
    if self.DamageType == "stronger" then self.laserChargeShouldBe = 1.6 end
    if self.DamageType == "fire" then self.laserChargeShouldBe = 0.5 end

    return true
end

function SWEP:OnRemove()
    self:StopLaserSound()
end

function SWEP:PrimaryAttack()
    if not self.HL_HasLasers then return end
    
    if IsValid(self.Owner) and self.Owner:HasGodMode() then 
        if SERVER then
            self.Owner:PrintMessage(HUD_PRINTCENTER, "Оружие отключено в God Mode!")
        end
        return 
    end
    
    self:SetNWBool("isReloading", true)
    self.isReloading = true
end

function SWEP:LaserProcess()
    if self.isReloading == true then
        self:FireBeam()
        self.isReloading = false
        self:SetNWBool("isReloading", false)
    end
end

function SWEP:FireBeam()
    local aimVec = self.Owner:GetAimVector()
    
    local tr = util.TraceLine({
        start = self.Owner:EyePos(),
        endpos = self.Owner:EyePos() + (aimVec * 15000),
        filter = self.Owner,
        mask = MASK_SHOT
    })

    local isFlesh = false
    if IsValid(tr.Entity) and (tr.Entity:IsPlayer() or tr.Entity:IsNPC() or tr.Entity:IsNextBot()) then
        isFlesh = true
    elseif tr.MatType == MAT_FLESH or tr.MatType == MAT_ALIENFLESH or tr.MatType == MAT_ANTLION then
        isFlesh = true
    end

    if isFlesh then
        util.Decal("Blood", tr.HitPos + tr.HitNormal, tr.HitPos - tr.HitNormal, self.Owner)
        local bloodFx = EffectData()
        bloodFx:SetOrigin(tr.HitPos)
        bloodFx:SetNormal(tr.HitNormal)
        bloodFx:SetColor(BLOOD_COLOR_RED)
        util.Effect("BloodImpact", bloodFx)
    else
        util.Decal("FadingScorch", tr.HitPos + tr.HitNormal, tr.HitPos - tr.HitNormal, self.Owner)
        if self.Owner:GetNWBool("HLLASER_IMPACT", false) then
            if (self.NextSparkSound or 0) <= CurTime() then
                self.NextSparkSound = CurTime() + 0.12
                sound.Play("ambient/energy/spark"..tostring(math.random(1,4))..".wav", tr.HitPos, 82, 100)
            end
        end
    end
    
    if IsValid(tr.Entity) then
        if self.DamageType ~= "fire" then
            self:PowerDamage(tr.Entity, tr, aimVec)
        else
            self:FlareDamage(tr.Entity)
        end
    end
end

function SWEP:FlareDamage(entity)
    if SERVER then
        if entity:IsPlayer() or entity:IsNPC() or entity:GetClass() == "prop_physics" then
            entity:Ignite(2, 0)
        end
    end
end

function SWEP:PowerDamage(ent, tr, aimVec)
    local requestedDmg = self.Owner:GetNWFloat("HLLASER_DAMAGE", 15)
    local maxDmg = math.Clamp(requestedDmg, 0, 30) 
    
    if (self.NextDamageTick or 0) > CurTime() then return end
    self.NextDamageTick = CurTime() + 0.5 

    local tickDamage = maxDmg * 0.5 

    if self.DamageType == "normal" then
        self:ShootPerson(ent, tr, aimVec, tickDamage * 0.25) 
        
    elseif self.DamageType == "strong" then
        self:ShootPerson(ent, tr, aimVec, tickDamage * 0.50) 
        
    elseif self.DamageType == "stronger" then
        self:ShootPerson(ent, tr, aimVec, tickDamage)        
    end
end

function SWEP:ShootPerson(ent, tr, aimVec, damage)
    local requestedKb = self.Owner:GetNWFloat("HLLASER_KNOCKBACK", 1.0)
    local kbMult = math.Clamp(requestedKb, 0, 1.0)
    
    if SERVER then
        local dmginfo = DamageInfo()
        dmginfo:SetAttacker(self.Owner)
        dmginfo:SetInflictor(self)
        dmginfo:SetDamage(math.max(1, damage))
        
        dmginfo:SetDamageType(bit.bor(DMG_ENERGYBEAM, DMG_BURN, DMG_BULLET))
        dmginfo:SetDamagePosition(tr.HitPos)
        
        dmginfo:SetDamageForce(aimVec * (damage * 250 * kbMult))

        ent:DispatchTraceAttack(dmginfo, tr, aimVec)
    end

    local phys = ent:GetPhysicsObjectNum(tr.PhysicsBone or 0)
    if IsValid(phys) then
        phys:Wake()
        phys:ApplyForceOffset(aimVec * (damage * 100 * kbMult), tr.HitPos)
    end
end

function SWEP:SecondaryAttack()
    if not self.HL_HasLasers then return end
    
    if IsValid(self.Owner) and self.Owner:HasGodMode() then return end
    
    if self.DamageType == "normal" and CurTime() > self.changemode then
        self.changemode = CurTime() + 1
        self.DamageType = ("strong")        
        self.Owner:PrintMessage(HUD_PRINTCENTER,"Мощность: 50% (3/4)")
        self.laserChargeShouldBe = 1.3
    end
    
    if self.DamageType == "strong" and CurTime() > self.changemode then
        self.changemode = CurTime() + 1
        self.DamageType = ("stronger")
        self.Owner:PrintMessage(HUD_PRINTCENTER,"Мощность: 100% (4/4)")
        self.laserChargeShouldBe = 1.6
    end
    
    if self.DamageType == "stronger" and CurTime() > self.changemode then
        self.changemode = CurTime() + 1
        self.DamageType = ("fire")
        self.Owner:PrintMessage(HUD_PRINTCENTER,"Мощность: Поджог (1/4)")
        self.laserChargeShouldBe = 0.5
    end
    
    if self.DamageType == "fire" and CurTime() > self.changemode then
        self.changemode = CurTime() + 1
        self.DamageType = ("normal")
        self.Owner:PrintMessage(HUD_PRINTCENTER,"Мощность: 25% (2/4)")
        self.laserChargeShouldBe = 1
    end
end

function SWEP:Think()
    if IsValid(self.Owner) and self.Owner:HasGodMode() then
        if self.isReloading then
            self.isReloading = false
            self:SetNWBool("isReloading", false)
        end
        self:StopLaserSound()
        return 
    end

    self:SetNWFloat("laserCharge", self.laserCharge)
    
    self:LaserProcess()
    self:ChangeLaserCharge()
    
    if IsValid(self.Owner) then
        if self.HL_HasLasers and self.Owner:KeyDown(IN_ATTACK) then
            self:StartLaserSound()
        else
            self:StopLaserSound()
        end
    end
end

function SWEP:CalcView(ply, pos, ang, fov)
    if not CLIENT then return end
    return pos, ang, fov
end

function SWEP:Initialize()
    self.changemode = 0
end

function SWEP:StartLaserSound()
    local owner = self:GetOwner()
    if not IsValid(owner) then return end
    if self.LaserLoopSound then return end 
    
    local soundStyle = owner:GetNWInt("HLLASER_SOUND", 2)
    local soundPath = "ashraldrails/laser.wav"
    
    if soundStyle == 2 then 
        soundPath = "ashraldrails/laser2.wav" 
    end

    self.LaserLoopSound = CreateSound(owner, soundPath)
    if self.LaserLoopSound then
        self.LaserLoopSound:PlayEx(0.85, 100)
    end
end

function SWEP:StopLaserSound()
    if self.LaserLoopSound then
        self.LaserLoopSound:Stop()
        self.LaserLoopSound = nil
    end
end

hook.Add("GetFallDamage", "Homelander_NoFallDamage", function(ply, speed)
    local wep = ply:GetActiveWeapon()
    if IsValid(wep) and wep.HL_HasDurability then
        return 0
    end
end)

hook.Add("EntityTakeDamage", "Homelander_GlobalDurability", function(target, dmginfo)
    if not IsValid(target) or not target:IsPlayer() then return end
    
    local wep = target:GetActiveWeapon()
    if IsValid(wep) and wep.HL_HasDurability then
        
        if dmginfo:IsFallDamage() or dmginfo:IsDamageType(DMG_BURN) then
            dmginfo:ScaleDamage(0)
            target:SetBloodColor(-1)
            return
        end
        
        dmginfo:ScaleDamage(0.5)
        target:SetBloodColor(0)
    end
end)
