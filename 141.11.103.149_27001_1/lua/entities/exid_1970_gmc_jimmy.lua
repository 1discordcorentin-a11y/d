-- oink.industries
-- lua source: lua/entities/exid_1970_gmc_jimmy.lua
AddCSLuaFile()

ENT.Type = "anim"
ENT.Base = "base_glide_car" 
ENT.PrintName = "GMC Jimmy 1970"
ENT.GlideCategory = "Exidnost - SUVs/Pickups/Crossovers"
ENT.ChassisModel = "models/glide/exid/1970_gmc_jimmy.mdl"
ENT.ExplosionGibs = { "models/glide/exid/1970_gmc_jimmy.mdl" }
ENT.Author = "Artemoz5, Exidnost"
ENT.IconOverride = "gui/glide/exid/1970_gmc_jimmy.png"
if CLIENT then
    local POSE_DATA = {

        ["ValveBiped.Bip01_L_Forearm"] = Angle( -10, -50, 0 ),			

        ["ValveBiped.Bip01_R_Forearm"] = Angle( 10, -50, 0 ),	

        ["ValveBiped.Bip01_L_UpperArm"] = Angle( 5, 30, 0 ),			
		
        ["ValveBiped.Bip01_R_UpperArm"] = Angle( -5, 30, 0 ),				

    }

	
    function ENT:GetSeatBoneManipulations( seatIndex )
        if seatIndex == 1 then
            return POSE_DATA
		else
			return POSE_DATA_PASS
        end
    end
    ENT.HornSound = "left4dead/vehicles/sedan84_horn.wav"
    ENT.StartSound = "left4dead/vehicles/van_ignition_start.wav"
    ENT.StoppedSound = "left4dead/vehicles/van_stop.wav"
    ENT.CameraOffset = Vector( -290, 0, 65 )
    ENT.CameraAngleOffset = Angle( 5, 0, 0 )
    ENT.ExhaustAlpha = 30
    ENT.ExhaustOffsets = {
        { pos = Vector( -106,40,-14 ), angle = Angle( -10, -50, 0 ), scale = 2 },
    }
    ENT.EngineSmokeStrips = {
        { offset = Vector( 97, 0, 2 ), angle = Angle( -20, 0, 0 ), width = 45 },
    }

    ENT.EngineFireOffsets = {
        { offset = Vector( 97, 0, 2 ), angle = Angle( 0, 90, 0 ) }, 
    }

    ENT.Headlights = {
        { offset = Vector( 91,34.5,4 ) },
        { offset = Vector( 91,-34.5,4 ) },
    }

    ENT.LightSprites = {
-- reverse lights
        { type = "reverse", offset = Vector( -105,41,10 ), dir = Vector( -1, 0, 0 ), size = 50, color = COLOR_REARLIGHT, spriteMaterial = Material( "models/glide/gtav/corona" ) },
        { type = "reverse", offset = Vector( -105,-41,10 ), dir = Vector( -1, 0, 0 ), size = 50, color = COLOR_REARLIGHT, spriteMaterial = Material( "models/glide/gtav/corona" ) },	
-- brake lights 
		{ type = "brake", offset = Vector( -105,41,3 ), dir = Vector( -1, 0, 0 ), color = COLOR_REARLIGHT, size = 80, spriteMaterial = Material( "models/glide/gtav/corona" ) },   
		{ type = "brake", offset = Vector( -105,-41,3 ), dir = Vector( -1, 0, 0 ), color = COLOR_REARLIGHT, size = 80, spriteMaterial = Material( "models/glide/gtav/corona" )},	
-- rear lights 
		{ type = "taillight", offset = Vector( -105,41,3 ), dir = Vector( -1, 0, 0 ), color = COLOR_REARLIGHT, size = 80, spriteMaterial = Material( "models/glide/gtav/corona" ) },   
		{ type = "taillight", offset = Vector( -105,-41,3 ), dir = Vector( -1, 0, 0 ), color = COLOR_REARLIGHT, size = 80, spriteMaterial = Material( "models/glide/gtav/corona" )},	
-- headlights		
	--low
        { type = "headlight", offset = Vector( 91,34.5,4 ), dir = Vector( 1, 0, 0 ), size = 70, spriteMaterial = Material( "models/glide/gtav/corona" ) },
        { type = "headlight", offset = Vector( 91,-34.5,4 ), dir = Vector( 1, 0, 0 ), size = 70, spriteMaterial = Material( "models/glide/gtav/corona" )  },	
        { type = "headlight", offset = Vector( 91,27,4 ), dir = Vector( 1, 0, 0 ), size = 70, spriteMaterial = Material( "models/glide/gtav/corona" ) },
        { type = "headlight", offset = Vector( 91,-27,4 ), dir = Vector( 1, 0, 0 ), size = 70, spriteMaterial = Material( "models/glide/gtav/corona" )  },	
	--high
        { type = "headlight", offset = Vector( 91,34.5,4 ), dir = Vector( 1, 0, 0 ), size = 70, spriteMaterial = Material( "models/glide/gtav/corona" ), beamType = "high"  },
        { type = "headlight", offset = Vector( 91,-34.5,4 ), dir = Vector( 1, 0, 0 ), size = 70, spriteMaterial = Material( "models/glide/gtav/corona" ), beamType = "high"   },				
        { type = "headlight", offset = Vector( 91,27,4 ), dir = Vector( 1, 0, 0 ), size = 70, spriteMaterial = Material( "models/glide/gtav/corona" ), beamType = "high"  },
        { type = "headlight", offset = Vector( 91,-27,4 ), dir = Vector( 1, 0, 0 ), size = 70, spriteMaterial = Material( "models/glide/gtav/corona" ), beamType = "high"   },				
-- turn signals			
		--front
		{ type = "signal_left", offset = Vector( 92,31,-2.5 ), dir = Vector( 1, 0, 0 ), color = Glide.DEFAULT_TURN_SIGNAL_COLOR, size = 50, spriteMaterial = Material( "models/glide/gtav/corona" ) },
        { type = "signal_right", offset = Vector( 92,-31,-2.5 ), dir = Vector( 1, 0, 0 ), color = Glide.DEFAULT_TURN_SIGNAL_COLOR, size = 50, spriteMaterial = Material( "models/glide/gtav/corona" ) },
		{ type = "signal_left", offset = Vector( 83,43,6 ), dir = Vector( 0, 1, 0 ), color = Glide.DEFAULT_TURN_SIGNAL_COLOR, size = 50, spriteMaterial = Material( "models/glide/gtav/corona" ) },
        { type = "signal_right", offset = Vector( 83,-43,6 ), dir = Vector( 0, -1, 0 ), color = Glide.DEFAULT_TURN_SIGNAL_COLOR, size = 50, spriteMaterial = Material( "models/glide/gtav/corona" ) },
		--rear
		{ type = "signal_left", offset = Vector( -96,44,6 ), dir = Vector( 0, 1, 0 ), color = Glide.DEFAULT_TURN_SIGNAL_COLOR, size = 50, spriteMaterial = Material( "models/glide/gtav/corona" ) },
        { type = "signal_right", offset = Vector( -96,-44,6 ), dir = Vector( 0, -1, 0 ), color = Glide.DEFAULT_TURN_SIGNAL_COLOR, size = 50, spriteMaterial = Material( "models/glide/gtav/corona" ) },
    }
    function ENT:OnCreateEngineStream( stream )
        stream.offset = Vector( 50, 0, 50 )
        stream:LoadPreset( "l4d_van" )
    end
end

    DEFINE_BASECLASS( "base_glide_car" )

    function ENT:OnActivateMisc()
        BaseClass.OnActivateMisc( self )

        self.suspLF = self:LookupBone( "suspension_lf" )
        self.suspRF = self:LookupBone( "suspension_rf" )
        self.suspLR = self:LookupBone( "suspension_lr" )
        self.suspRR = self:LookupBone( "suspension_rr" )
    end

    local pos = Vector()
    local ang = Angle()

    function ENT:OnUpdateAnimations()

        if BaseClass and BaseClass.OnUpdateAnimations then
            BaseClass.OnUpdateAnimations(self)
        end

        self:SetPoseParameter( "vehicle_steer", self:GetSteering() )
        self:InvalidateBoneCache()
		
        -- Move the suspension
		
        pos[3] = 10 + self:GetWheelOffset( 1 )
        self:ManipulateBonePosition( self.suspLF, pos )

        pos[3] = 10 + self:GetWheelOffset( 2 )
        self:ManipulateBonePosition( self.suspRF, pos )

        pos[3] = 10 + self:GetWheelOffset( 3 )
        self:ManipulateBonePosition( self.suspLR, pos )

        pos[3] = 10 + self:GetWheelOffset( 4 )
        self:ManipulateBonePosition( self.suspRR, pos ) 
    end

if SERVER then

    function ENT:InitializePhysics()
        self:SetSolid( SOLID_VPHYSICS )
        self:SetMoveType( MOVETYPE_VPHYSICS )
        self:PhysicsInit( SOLID_VPHYSICS, Vector( 0, 0, -15 ) )
    end
    ENT.LightBodygroups = {
        { type = "headlight", bodyGroupId = 1, subModelId = 1 },
        { type = "brake_or_taillight", bodyGroupId = 2, subModelId = 1 },
        { type = "signal_right", bodyGroupId = 3, subModelId = 1 },
        { type = "signal_left", bodyGroupId = 4, subModelId = 1 },
        { type = "reverse", bodyGroupId = 5, subModelId = 1 },
    }
    ENT.SpawnPositionOffset = Vector( 0, 0, 40 )
    ENT.ChassisMass = 1500
    ENT.IsHeavyVehicle = false
    ENT.BurnoutForce = 30
    ENT.UnflipForce = 50
    ENT.AirControlForce = Vector( 0.5, 0.3, 0.5 )
    ENT.AirMaxAngularVelocity = Vector( 50, 100, 50 )

    function ENT:GetGears()
        return {
            [-1] = 1.6,
            [0] = 0,
            [1] = 1.5,
            [2] = 0.8,
            [3] = 0.45,
            [4] = 0.2,
            [5] = 0.1,
            [6] = 0.05
        }
    end

    function ENT:CreateFeatures()

        self.engineBrakeTorque = 600
		
        self:SetSuspensionLength( 15 )
        self:SetSpringStrength( 600 )
        self:SetSpringDamper( 2000 )


        self:SetDifferentialRatio( 3 ) 
        self:SetTransmissionEfficiency( 0.75 )
        self:SetPowerDistribution( -0.9 )
        self:SetBrakePower( 3500 )

        self:SetMinRPMTorque( 2500 )
        self:SetMaxRPMTorque( 4000 )
        self:SetMinRPM( 2000 ) 
        self:SetMaxRPM( 8000 ) 

        self:SetMaxSteerAngle( 40 )
        self:SetSteerConeChangeRate( 5 )
        self:SetSteerConeMaxSpeed( 800 )
        self:SetSteerConeMaxAngle( 0.30 )
		self:SetCounterSteer ( 0.2 )

        self:SetForwardTractionMax( 7000 )
        self:SetSideTractionMultiplier( 45 )
        self:SetSideTractionMaxAng( 25 )
        self:SetSideTractionMax( 3500 )
        self:SetSideTractionMin( 2000 )
		
		self:SetTurboCharged( false )
		self:SetFastTransmission( false ) 

        self:CreateSeat( Vector( -17,20,-4 ), Angle( 0, -90, 0 ), Vector( 20.0,80,50 ), true )
		
        self:CreateSeat( Vector( 1, -19, -3 ), Angle( 0, -90, 18 ), Vector( 20.0,-80,50 ), true )       
		self:CreateSeat( Vector( -53, 18, 1 ), Angle( 0, -90, 12 ), Vector( -38.0,-80,50 ), true )
		self:CreateSeat( Vector( -53, -18, 1 ), Angle( 0, -90, 12 ), Vector( -38.0,80,50  ), true )

        self:CreateWheel( Vector( 60,37,-10 ), {
            model = "models/glide/exid/1970_gmc_jimmy_wheel.mdl",
            modelAngle = Angle( 0, 0, 0 ),
            useModelSize = true,
            steerMultiplier = 1,
        } )

        self:CreateWheel( Vector( 60,-37,-10 ), {
            model = "models/glide/exid/1970_gmc_jimmy_wheel.mdl",
            modelAngle = Angle( 0, 180, 0 ),
            useModelSize = true,
            steerMultiplier = 1,
        } )

        self:CreateWheel( Vector( -58,37,-10 ), {
            model = "models/glide/exid/1970_gmc_jimmy_wheel.mdl",
            modelAngle = Angle( 0, 0, 0 ),
            useModelSize = true,
        } )

        self:CreateWheel( Vector( -58,-37,-10 ), {
            model = "models/glide/exid/1970_gmc_jimmy_wheel.mdl",
            modelAngle = Angle( 0, 180, 0 ),
            useModelSize = true,
        } )        

    end
	
end


