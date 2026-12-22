-- oink.industries
-- lua source: addons/gmodrp_content/lua/weapons/weapon_lucifer_blaster.lua
if CLIENT then
    SWEP.WepSelectIcon = surface.GetTextureID("vgui/entities/weapon_lucifer_blaster")
    killicon.Add( "weapon_lucifer_blaster", "effects/killicons/weapon_lucifer_blaster", Color( 255, 255, 255, 255 ) )
    SWEP.BounceWeaponIcon = false
end

SWEP.ViewModelFOV = 90
SWEP.ViewModel = "models/weapons/c_models/c_gatling_gun/d_gatling_gun.mdl"
SWEP.WorldModel = "models/weapons/c_models/c_gatling_gun/d_gatling_gun.mdl"
SWEP.Slot = 0
SWEP.HoldType = "ar2"
SWEP.Spawnable = true
SWEP.AdminOnly = true
SWEP.AdminSpawnable = true
SWEP.DrawCrosshair = true
SWEP.DrawAmmo = false
SWEP.PrintName = "Lucifer's Soul Blaster"
SWEP.Author = ""
SWEP.Category = "Helltaker"
SWEP.base = "weapon_base"

SWEP.Primary.NumberofShots 	= 2
SWEP.Primary.ClipSize		= 200
SWEP.Primary.DefaultClip	= 200
SWEP.Primary.Automatic		= true
SWEP.Primary.Delay		= 0.05
SWEP.Primary.Ammo 		= "ar2"
SWEP.Primary.Force = 5
SWEP.Primary.Damage = 40
SWEP.Primary.Spread = 0.8
SWEP.Primary.Recoil = 0.1

SWEP.Secondary.Ammo = "none"
SWEP.Secondary.ClipSize = -1
SWEP.Secondary.DefaultClip = -1

--actual SWEP details
SWEP.ViewModelDefPos = Vector(15, -5, -20)
SWEP.ViewModelDefAng = Vector(-150, 180, 180)
SWEP.MoveToPos = Vector(15, -20, -20)
SWEP.MoveToAng = Vector(-160, 190, 150)

function SWEP:Initialize()
    self:SetHoldType(self.HoldType)
    self:SetWeaponHoldType(self.HoldType)

    --self:SetDeploySpeed(1)
    self.RSaw_Idle = CreateSound(self,"weapons/lblaster/mechwhine.wav")
    self.RSaw_Attack = CreateSound(self,"weapons/lblaster/assaultcannon_shoot.wav")
    if CLIENT then
        emitter = ParticleEmitter(self:GetPos())
    end
end

function SWEP:GetViewModelPosition (pos, ang, inv, mul) -- no swep construction kit code this time
    local mul = 1

    if self:GetNWBool("Firing",false) then
        mul = math.Rand(0.95,1.05)
    end

    --this is always applied
    local DefPos = self.ViewModelDefPos
    local DefAng = self.ViewModelDefAng

    if DefAng then
        ang = ang * 1
        ang:RotateAroundAxis (ang:Right(),         DefAng.x)
        ang:RotateAroundAxis (ang:Up(),         DefAng.y)
        ang:RotateAroundAxis (ang:Forward(),     DefAng.z)
    end

    if DefPos then
        local Right     = ang:Right()
        local Up         = ang:Up()
        local Forward     = ang:Forward()

        pos = pos + DefPos.x * Right
        pos = pos + DefPos.y * Forward
        pos = pos + DefPos.z * Up
    end

    --and some more
    local AddPos = self.MoveToPos - self.ViewModelDefPos
    local AddAng = self.MoveToAng - self.ViewModelDefAng

    if AddAng then
        ang = ang * 1
        ang:RotateAroundAxis (ang:Right(),         AddAng.x * mul)
        ang:RotateAroundAxis (ang:Up(),         AddAng.y * mul)
        ang:RotateAroundAxis (ang:Forward(),     AddAng.z * mul)
    end

    if AddPos then
        local Right     = ang:Right()
        local Up         = ang:Up()
        local Forward     = ang:Forward()

        pos = pos + AddPos.x * Right * mul
        pos = pos + AddPos.y * Forward * mul
        pos = pos + AddPos.z * Up * mul
    end

    return pos, ang
end

function SWEP:Deploy()
    self:SetNWBool("Firing",false)
    self:EmitSound("weapons/lblaster/compensator_bolt_forward.wav",42.5)
    self.Owner:SetAnimation(PLAYER_RELOAD)
    self.BeatSound = CreateSound( self.Owner, Sound( "weapons/lblaster/vitality.wav" ) )
    if ( self.BeatSound ) then self.BeatSound:Play() end
    timer.Create("rsaw_idlesound_start"..self:EntIndex(),1,1,function()
        if not IsValid(self) then return end
        self.RSaw_Idle:Play()
        self.RSaw_Idle:ChangeVolume(0.55,0.01)
    end)
end

function SWEP:Think()
    if ( self.Owner:IsPlayer() && ( self.Owner:KeyReleased( IN_ATTACK ) || !self.Owner:KeyDown( IN_ATTACK ) ) ) then
        if ( self.LoopSound ) then self.LoopSound:ChangeVolume( 0, 0.1 ) end
        if ( self.BeatSound ) then self.BeatSound:ChangeVolume( 1, 0.1 ) end
    end
    if CLIENT then
        emitter:SetPos(self:GetPos()) --Still here, yup
        local BoneIndx = self.Owner:LookupBone("ValveBiped.Bip01_R_Hand")
        local particle = emitter:Add( table.Random({"particle/smokesprites_0001","particle/smokesprites_0002","particle/smokesprites_0003","particle/smokesprites_0004","particle/smokesprites_0005","particle/smokesprites_0006","particle/smokesprites_0007","particle/smokesprites_0008","particle/smokesprites_0009","particle/smokesprites_0010","particle/smokesprites_0012","particle/smokesprites_0013","particle/smokesprites_0014","particle/smokesprites_0015","particle/smokesprites_0016"}),self.Owner:GetBonePosition(BoneIndx))
        particle:SetDieTime( 1 )
        particle:SetStartAlpha( 10 )
        particle:SetEndAlpha( 0 )
        particle:SetStartSize( 0 )
        particle:SetEndSize( math.Rand( 20, 30 ) )
        particle:SetRoll( math.Rand( 360, 480 ) )
        particle:SetRollDelta( math.Rand( -1, 1 ) )
        particle:SetColor( 180, 180, 180 )
        particle:SetVelocity(VectorRand()*10+vector_up*40)
        particle:SetGravity(Vector(math.Rand(-100,100),math.Rand(-100,100),math.Rand(150,200)))
        particle:SetAirResistance(100)
        particle:SetCollide(true)

        if self:GetNWBool("Firing",false) then
            self.Owner:GetViewModel():ManipulateBoneAngles(1,Angle(0,CurTime()*500,0))
        else
            self.Owner:GetViewModel():ManipulateBoneAngles(1,Angle(0,CurTime()*250,0))
        end
    end

    if IsValid(self.Owner) then
        if self.Owner:KeyPressed(IN_ATTACK) then
            self.RSaw_Idle:Stop()
            self.RSaw_Attack:Play()
            self.RSaw_Attack:ChangeVolume(0.55,0.01)
            self:SetNWBool("Firing",true)
        elseif self.Owner:KeyReleased(IN_ATTACK) then
            self:EmitSound("weapons/lblaster/gatling_wind_down.wav",75)
            self.RSaw_Idle:Play()
            self.RSaw_Idle:ChangeVolume(0.55,0.01)
            self.RSaw_Attack:Stop()
            self:SetNWBool("Firing",false)
        end
    end
end

function SWEP:PrimaryAttack()
    if ( !self:CanPrimaryAttack() ) then return end

    local bullet = {}
    bullet.Num = math.random(1,2)
    bullet.Src = self.Owner:GetShootPos()
    bullet.Dir = self.Owner:GetAimVector()
    bullet.Spread = Vector( self.Primary.Spread * 0.1 , self.Primary.Spread * 0.1, 0)
    bullet.Tracer = 1
    bullet.Force = self.Primary.Force
    bullet.Damage = self.Primary.Damage
    bullet.AmmoType = self.Primary.Ammo
    bullet.TracerName = "lazor_red"
    bullet.Callback = function(attacker, trace, dmginfo)
        local g = math.random( 1, 3 )
        if ( g == 1 ) then
            dmginfo:SetDamageType(DMG_AIRBOAT)
        elseif ( g == 2 ) then
            dmginfo:SetDamageType(DMG_BLAST)
        elseif ( g == 3 ) then
            dmginfo:SetDamageType(DMG_DISSOLVE)
        end
    end

    if self.Owner:IsPlayer() then
        if ( self.LoopSound ) then
            self.LoopSound:ChangeVolume( 1, 0.1 )
        else
            self.LoopSound = CreateSound( self.Owner, Sound( "weapons/lblaster/vitality_smw.mp3" ) )
            if ( self.LoopSound ) then self.LoopSound:Play() end
        end
        if ( self.BeatSound ) then self.BeatSound:ChangeVolume( 0, 0.1 ) end
    end

    local rnda = self.Primary.Recoil * -1
    local rndb = self.Primary.Recoil * math.random(-1, 1)
    self:ShootEffects()
    self.Owner:FireBullets( bullet )
    if math.random() < 0.5 then
        self.Owner:EmitSound("weapons/lblaster/compensator_shoot.wav",75,math.random(90,110),0.2)
    end
    --self.Owner:EmitSound(Sound("ambient/machines/thumper_hit.wav"))
    --self.Owner:EmitSound(Sound("ambient/machines/thumper_dust.wav",65))
    self.Owner:ViewPunch( Angle( rnda,rndb,rnda ) )
    self.Owner:SetVelocity(self.Owner:GetAimVector()*-5)

    --self:SendWeaponAnim(ACT_VM_HITCENTER)
    self.Owner:SetAnimation(PLAYER_ATTACK1)
    self.RSaw_Attack:ChangePitch(100,0.75)

    self:SetNextPrimaryFire( CurTime() + 0.02)
end

function SWEP:SecondaryAttack()
end

function SWEP:KillSounds()
    if ( self.BeatSound ) then self.BeatSound:Stop() self.BeatSound = nil end
    if ( self.LoopSound ) then self.LoopSound:Stop() self.LoopSound = nil end
end

function SWEP:Holster()
    self:KillSounds()
    self:SetNWBool("Firing",false)
    if IsValid(self.Owner) then
        if IsValid(self.Owner:GetViewModel()) then
            self.Owner:GetViewModel():ManipulateBoneAngles(1,Angle(0,0,0))
        end
    end
    if SERVER then
        self:EmitSound("weapons/lblaster/compensator_bolt_back.wav",75)
    end

    timer.Destroy("rsaw_idlesound_start"..self:EntIndex())
    if not self.RSaw_Idle then return end
    self.RSaw_Idle:Stop()
    self.RSaw_Attack:Stop()
    return true
end

function SWEP:OnRemove()
    self:Holster()
end

function SWEP:DoImpactEffect( tr )
    if (tr.HitSky) then return end
    if tr.Entity:IsNPC() then
        local v = tr.Entity
        if v:IsNPC() or v:IsPlayer() then
            if ((v:GetClass():find("zombi") or v:GetClass():find("human") or
            v:GetClass():find("scientist") or v:GetClass():find("rebel") or
            v:GetClass():find("citizen") or v:GetClass():find("combine_s") or
            v:GetClass():find("alyx") or v:GetClass():find("barney") or
            v:GetClass():find("mossman") or v:GetClass():find("kleiner") or
            v:GetClass():find("eli") or v:GetClass():find("metropolice") or
            v:GetClass():find("stalker") or v:GetClass():find("odessa") or
            v:GetClass():find("gman") or v:GetClass():find("breen") or
            v:GetClass():find("magnusson") or v:GetClass():find("human_grunt") or
            v:GetClass():find("human_assassin") or v:GetClass():find("conquestgear")) and not v:GetClass():find("heli")) or v:IsPlayer() then
                local BLOOOD = EffectData()
                BLOOOD:SetOrigin(tr.HitPos)
                BLOOOD:SetMagnitude(math.random(1,3))
                BLOOOD:SetEntity(tr.Entity)
                util.Effect("bloodstream",BLOOOD)
            else
                local effect = EffectData();
                effect:SetOrigin(tr.HitPos);
                effect:SetNormal( tr.HitNormal );
                util.Effect("cball_explode", effect);
            end
        end
    else
        local effect = EffectData();
        effect:SetOrigin(tr.HitPos);
        effect:SetNormal( tr.HitNormal );
        util.Effect("cball_explode", effect);
    end

    return true
end

if CLIENT then
    function SWEP:DrawWorldModel()

    end
end

