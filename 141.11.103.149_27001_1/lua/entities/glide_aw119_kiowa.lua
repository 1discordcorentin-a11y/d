-- oink.industries
-- lua source: lua/entities/glide_aw119_kiowa.lua
AddCSLuaFile()

if not Glide then return end

ENT.GlideCategory = "NPCZ"

ENT.Type = "anim"
ENT.Base = "base_glide_heli"
ENT.PrintName = "AW-119 Kiowa"
ENT.Author = "Reik_Doktr, Well-Rounded Wildcard, Redox, charity, StyledStrike"

ENT.ChassisMass = 600
ENT.ChassisModel = "models/glide/aw119_kiowa/aw119_kiowa.mdl"

ENT.MainRotorOffset = Vector( 0, 0, 91 )
ENT.TailRotorOffset = Vector( -300, 14.7, 38.5 )

-- Custom weapon offsets
ENT.BulletOffset = Vector( 22, 47, -20 )
ENT.BulletAngle = Angle( -1, -2, 0 )
ENT.MissileOffset = Vector( 22, -57, -20 )

DEFINE_BASECLASS( "base_glide_heli" )

function ENT:SetupDataTables()
    BaseClass.SetupDataTables( self )

    self:NetworkVar( "Bool", "FiringMinigun" )
end

if CLIENT then
    ENT.CameraOffset = Vector( -800, 0, 180 )

    ENT.ExhaustPositions = {
        Vector( -80, 10, 40 ),
        Vector( -80, -10, 40 )
    }

    ENT.StrobeLights = {
        { offset = Vector( -325, -7, 100 ), blinkTime = 0 },
        { offset = Vector( 52, 26, -40 ), blinkTime = 0.1 },
        { offset = Vector( 52, -26, -40 ), blinkTime = 0.6 }
    }

    ENT.StartSoundPath = "glide/aw119_kiowa/chopper_start.wav"
    ENT.EngineSoundVolume = 0.9
    ENT.RotorBeatInterval = 0.09

    ENT.JetSoundPath = "glide/aw119_kiowa/chopperblade_fly.wav"
    ENT.JetSoundLevel = 75
    ENT.JetSoundVolume = 0.9

    -- This is a stereo sound, use the ")" flag to still have
    -- the listener direction affect it's left/right volume anyway
    ENT.MinigunFireLoop = ")glide/aw119_kiowa/kiowa_gun.wav"
    ENT.MinigunSpinLoop = "glide/weapons/minigun_loop.wav"

    ENT.MinigunFireStop = ")glide/aw119_kiowa/kiowa_gun_stop_final.wav"
    ENT.MinigunSpinStop = "glide/weapons/minigun_end.wav"

    ENT.WeaponInfo = {
        {
            name = "#glide.weapons.mgs",
            icon = "glide/icons/bullets.png"
        },
        {
            name = "#glide.weapons.homing_missiles",
            icon = "glide/icons/rocket.png"
        },
        {
            name = "#glide.weapons.missiles",
            icon = "glide/icons/rocket.png"
        }
    }

    ENT.CrosshairInfo = {
        { iconType = "dot", traceOrigin = ENT.BulletOffset, traceAngle = ENT.BulletAngle },
        { iconType = "square", traceOrigin = ENT.MissileOffset },
        { iconType = "square", traceOrigin = ENT.MissileOffset }
    }

    function ENT:OnPostInitialize()
        BaseClass.OnPostInitialize( self )

        self.gunBoneId = self:LookupBone( "minigunbarrels" )
        self.gunBoneAngles = Angle()
    end

    function ENT:OnUpdateSounds()
        BaseClass.OnUpdateSounds( self )

        local sounds = self.sounds

        if self:GetFiringMinigun() then
            local ang = self.gunBoneAngles
            ang[1] = ang[1] + FrameTime() * 1000
            self:ManipulateBoneAngles( self.gunBoneId, ang )

            if not sounds.minigunFire then
                local minigunFire = self:CreateLoopingSound( "minigunFire", self.MinigunFireLoop, 85, self )
                minigunFire:PlayEx( 1.0, 100 )

                if self.MinigunSpinLoop ~= "" then
                    local minigunSpin = self:CreateLoopingSound( "minigunSpin", self.MinigunSpinLoop, 85, self )
                    minigunSpin:PlayEx( 0.5, 100 )
                end
            end

        elseif sounds.minigunFire then
            sounds.minigunFire:Stop()
            sounds.minigunFire = nil

            if sounds.minigunSpin then
                sounds.minigunSpin:Stop()
                sounds.minigunSpin = nil
            end

            self:EmitSound( self.MinigunFireStop, 85, 100, 1.0 )

            if self.MinigunSpinStop ~= "" then
                self:EmitSound( self.MinigunSpinStop, 85, 100, 0.6 )
            end
        end
    end
end

if SERVER then
    ENT.SpawnPositionOffset = Vector( 0, 0, 70 )
    ENT.AngularDrag = Vector( -10, -18, -15 )

    ENT.MainRotorRadius = 252
    ENT.TailRotorRadius = 58

    ENT.MainRotorModel = "models/glide/aw119_kiowa/rmain_slow.mdl"
    ENT.MainRotorFastModel = "models/glide/aw119_kiowa/rmain_fast.mdl"

    ENT.TailRotorModel = "models/glide/aw119_kiowa/rrear_slow.mdl"
    ENT.TailRotorFastModel = "models/glide/aw119_kiowa/rrear_fast.mdl"

    ENT.ExplosionGibs = {
        "models/glide/aw119_kiowa/aw119_kiowa.mdl"
    }

    ENT.HelicopterParams = {
        -- Add this to the power used on OnSimulatePhysics.
        -- Mostly used for things that float even while the engine is off.
        pushUpForce = 260,

        pitchForce = 1600,
        yawForce = 1500,
        rollForce = 800
    }

    ENT.WeaponSlots = {
        { maxAmmo = 0, fireRate = 0.03 },
        { maxAmmo = 0, fireRate = 1.5, ammoType = "missile", lockOn = true },
        { maxAmmo = 0, fireRate = 1.5, ammoType = "missile" }
    }

    function ENT:CreateFeatures()
        self:SetSkin( math.random( 0, 10 ) ) -- random skin

        local ang = Angle( 0, 270, 0 )

        self:CreateSeat( Vector( 49, 17, -23 ), ang, Vector( 80, 90, -20 ), true )
        self:CreateSeat( Vector( 49, -17, -23 ), ang, Vector( 80, -90, -20 ), true )

        self:CreateSeat( Vector( -2, 0, -23 ), ang, Vector( -50, 90, -20 ), true )
        self:CreateSeat( Vector( -2, -17, -23 ), ang, Vector( -50, -90, -20 ), true )
    end

    function ENT:GetSpawnColor()
        return Color( 255, 255, 255 )
    end

    function ENT:OnWeaponFire( weapon )
        local attacker = self:GetSeatDriver( 1 )

        if weapon.ammoType == "missile" then
            local target

            -- Only make the missile follow the target when
            -- using the homing missiles and with a "hard" lock-on
            if weapon.lockOn and self:GetLockOnState() == 2 then
                target = self:GetLockOnTarget()
            end

            self:FireMissile( self:LocalToWorld( self.MissileOffset ), self:GetAngles(), attacker, target )
        else
            self:SetFiringMinigun( true )

            self:FireBullet( {
                pos = self:LocalToWorld( self.BulletOffset ),
                ang = self:LocalToWorldAngles( self.BulletAngle ),
                attacker = attacker
            } )
        end
    end

    function ENT:OnWeaponStop()
        self:SetFiringMinigun( false )
    end
end

