-- oink.industries
-- lua source: lua/entities/vgr_2009_ford_f350_ambulance_stretcher.lua
AddCSLuaFile()

ENT.Type = "anim"
ENT.Base = "base_glide_car" 
ENT.PrintName = "Stretcher (2009 Ford F-350 Ambulance VGR Healthcare)"
ENT.GlideCategory = "VGR Productions - Healthcare"
ENT.ChassisModel = "models/vgr_productions/ford/ford_f350ambu09_strechter_drivable.mdl"
ENT.Author = "chip599XX"
if CLIENT then
    ENT.HornSound = ""
    ENT.StartSound = ""
    ENT.StoppedSound = ""
    ENT.ReverseSound = ""
    ENT.CameraOffset = Vector( -200, 0, 70 )
	ENT.CameraCenterOffset = Vector( 0, 0, 5 )
    ENT.MaxChassisHealth = 10000
    
    local DRIVER_POSE_DATA = {
        ["ValveBiped.Bip01_Pelvis"] = Angle( 0, 0, 20 ),
        ["ValveBiped.Bip01_Spine"] = Angle( 0, 10, 0 ),
        ["ValveBiped.Bip01_Spine1"] = Angle( 0, 30, 0 ),
        ["ValveBiped.Bip01_Neck1"] = Angle( 0, 20, 0 ),
        ["ValveBiped.Bip01_Head1"] = Angle( 0, 0, 0 ),

        ["ValveBiped.Bip01_L_UpperArm"] = Angle( 10, 60, 0 ),
        ["ValveBiped.Bip01_R_UpperArm"] = Angle( 0, 60, 0 ),

        ["ValveBiped.Bip01_L_Forearm"] = Angle( 0, 5, 0 ),
        ["ValveBiped.Bip01_R_Forearm"] = Angle( -10, 5, 0 ),

        ["ValveBiped.Bip01_L_Hand"] = Angle( 0, 0, 0 ),
        ["ValveBiped.Bip01_R_Hand"] = Angle( 0, 0, 0 ),

        ["ValveBiped.Bip01_L_Thigh"] = Angle( -25, 130, 0 ),
        ["ValveBiped.Bip01_L_Calf"] = Angle( 0, -75, 0 ),
        ["ValveBiped.Bip01_L_Foot"] = Angle( 0, 0, 0 ),

        ["ValveBiped.Bip01_R_Thigh"] = Angle( 25, 130, 0 ),
        ["ValveBiped.Bip01_R_Calf"] = Angle( 0, -75, 0 ),
        ["ValveBiped.Bip01_R_Foot"] = Angle( 0, 0, 0 ),
    }

    function ENT:GetSeatBoneManipulations()
        return DRIVER_POSE_DATA
    end

    function ENT:AllowFirstPersonMuffledSound()
        return false
    end

    function ENT:AllowWindSound()
        return true, 0.5
    end
end

if SERVER then

    function ENT:InitializePhysics()
        self:SetSolid( SOLID_VPHYSICS )
        self:SetMoveType( MOVETYPE_VPHYSICS )
        self:PhysicsInit( SOLID_VPHYSICS, Vector( 7, 0, -5 ) )
    end

    ENT.SpawnPositionOffset = Vector( 0, 0, 20 )
    ENT.ChassisMass = 500
    ENT.IsHeavyVehicle = false

    ENT.BurnoutForce = 40
    ENT.UnflipForce = 20

    ENT.AirControlForce = Vector( 0.8, 0.6, 0.8 )

    ENT.AirMaxAngularVelocity = Vector( 290, 280, 290 )

    ENT.SuspensionHeavySound = ""
    ENT.SuspensionDownSound = ""
    ENT.SuspensionUpSound = ""
    ENT.ExplosionRadius = 0
    function ENT:GetGears()
        return {
            [-1] = 1.5,
            [0] = 0,
            [1] = 3.82,
            [2] = 3.07,
            [3] = 2.53,
            [4] = 2.12,
            [5] = 1.79,
            [6] = 1.52,
            [7] = 1.30,
        }
    end

    function ENT:CreateFeatures()

        BaseClass.OnPostInitialize( self )
		self:SetColor( Color( 255, 255, 255, 255 ) )
        self:SetMaxSteerAngle( 30 )
        self:SetSteerConeChangeRate( 4 )
        self:SetSteerConeMaxSpeed( 400 )
        self:SetCounterSteer( 0.0 )
        self.EngineDamageMultiplier = 0
        self.engineBreakTorque = 0
        self.LastBhop = 0
		
        self:SetTransmissionEfficiency( 1 )
        self:SetDifferentialRatio( 0.1 )
        self:SetBrakePower( 300 )

        self:SetMinRPM( 1000 )
        self:SetMaxRPM( 2000 )

        self:SetMinRPMTorque( 1000 )
        self:SetMaxRPMTorque( 2000 )

        self:SetSuspensionLength( 10.25 * 0.75 )
        self:SetSpringStrength( 50 * 10 )
        self:SetSpringDamper( 50 * 20 )
		
		self:SetTurboCharged( false )
		self:SetFastTransmission( false ) 
		self:SetPowerDistribution( 0 )

        self:CreateSeat( Vector( 10,0,31.5 ), Angle( 0, -90, 120 ), Vector( 20, 60, 0 ), true )      

        self:CreateWheel( Vector( 36,12,5 ), {
            model = "models/vgr_productions/ford/ford_f350ambu09_strechter_drivable_wheel.mdl",
            modelAngle = Angle( 0, 0, 0 ),
            useModelSize = true,
            steerMultiplier = 1,
        } )

        self:CreateWheel( Vector( 36,-12,5 ), {
            model = "models/vgr_productions/ford/ford_f350ambu09_strechter_drivable_wheel.mdl",
            modelAngle = Angle( 0, 180, 0 ),
            useModelSize = true,
            steerMultiplier = 1,
        } )

        self:CreateWheel( Vector( -34.5,12,5 ), {
            model = "models/vgr_productions/ford/ford_f350ambu09_strechter_drivable_wheel.mdl",
            modelAngle = Angle( 0, 0, 0 ),
            useModelSize = true,
        } )

        self:CreateWheel( Vector( -34.5,-12,5 ), {
            model = "models/vgr_productions/ford/ford_f350ambu09_strechter_drivable_wheel.mdl",
            modelAngle = Angle( 0, 180, 0 ),
            useModelSize = true,
        } )        

        self:ChangeWheelRadius( 2.5 )
    end
	
end


