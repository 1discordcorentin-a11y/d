-- oink.industries
-- lua source: lua/entities/exid_1998_opel_astra_g.lua
AddCSLuaFile()

ENT.Type = "anim"
ENT.Base = "base_glide_car" 
ENT.PrintName = "Opel Astra G 1998"
ENT.GlideCategory = "Exidnost - Coupes/Hatchbacks"
ENT.ChassisModel = "models/glide/exid/opel_astra_g_1998.mdl"
ENT.ExplosionGibs = { "models/glide/exid/opel_astra_g_1998.mdl" }
ENT.Author = "HUMSTER3D, Exidnost"
ENT.IconOverride = "gui/glide/exid/1998_opel_astra_g.png"

function ENT:GetFirstPersonOffset( _, localEyePos )
    localEyePos[3] = localEyePos[3] + 7
    return localEyePos
end

if CLIENT then
    ENT.HornSound = "left4dead/vehicles/hatch_horn.wav"
    ENT.StartSound = "left4dead/vehicles/hatch_ignition_start.wav"
    ENT.StoppedSound = "left4dead/vehicles/hatch_stop.wav"
    ENT.CameraOffset = Vector( -250, 0, 60 )
    ENT.CameraAngleOffset = Angle( 5, 0, 0 )
    ENT.ExhaustAlpha = 20
    ENT.ExhaustOffsets = {
        { pos = Vector( -93,21,-8 ), scale = 2 },
    }
    ENT.EngineSmokeStrips = {
        { offset = Vector( 95, 0, 13 ), angle = Angle( -20, 0, 0 ), width = 25 },
    }

    ENT.EngineFireOffsets = {
        { offset = Vector( 95, 0, 13 ), angle = Angle( 0, 90, 0 ) }, 
    }

    ENT.Headlights = {
        { offset = Vector( 86,28,12 ) },
        { offset = Vector( 86,-28,12 ) },
    }

    ENT.LightSprites = {
-- reverse lights
        { type = "reverse", offset = Vector( -87,31,18 ), dir = Vector( -1, 0, 0 ), size = 60, color = COLOR_REARLIGHT, spriteMaterial = Material( "models/glide/gtav/corona" ) },
        { type = "reverse", offset = Vector( -87,-31,18 ), dir = Vector( -1, 0, 0 ), size = 60, color = COLOR_REARLIGHT, spriteMaterial = Material( "models/glide/gtav/corona" ) },	
-- brake lights 
		{ type = "brake", offset = Vector( -87,31,15 ), dir = Vector( -1, 0, 0 ), color = COLOR_REARLIGHT, size = 70, spriteMaterial = Material( "models/glide/gtav/corona" ) },   
		{ type = "brake", offset = Vector( -87,-31,15 ), dir = Vector( -1, 0, 0 ), color = COLOR_REARLIGHT, size = 70, spriteMaterial = Material( "models/glide/gtav/corona" ) },	
-- rear lights 
		{ type = "taillight", offset = Vector( -87,31,22 ), dir = Vector( -1, 0, 0 ), color = COLOR_REARLIGHT, size = 60, spriteMaterial = Material( "models/glide/gtav/corona" ) },   
		{ type = "taillight", offset = Vector( -87,-31,22 ), dir = Vector( -1, 0, 0 ), color = COLOR_REARLIGHT, size = 60, spriteMaterial = Material( "models/glide/gtav/corona" ) },	
-- headlights		
	--low
        { type = "headlight", offset = Vector( 86,28,12 ), dir = Vector( 1, 0, 0 ), size = 60, spriteMaterial = Material( "models/glide/gtav/corona" ) },
        { type = "headlight", offset = Vector( 86,-28,12 ), dir = Vector( 1, 0, 0 ), size = 60, spriteMaterial = Material( "models/glide/gtav/corona" )  },	
	--high
        { type = "headlight", offset = Vector( 86,28,12 ), dir = Vector( 1, 0, 0 ), size = 70, beamType = "high", spriteMaterial = Material( "models/glide/gtav/corona" )  },
        { type = "headlight", offset = Vector( 86,-28,12 ), dir = Vector( 1, 0, 0 ), size = 70, beamType = "high", spriteMaterial = Material( "models/glide/gtav/corona" )   },				
-- turn signals			
		--front
		{ type = "signal_left", offset = Vector( 81,34,12 ), dir = Vector( 1, 1, 0 ), color = Glide.DEFAULT_TURN_SIGNAL_COLOR, size = 40, spriteMaterial = Material( "models/glide/gtav/corona" ) },
        { type = "signal_right", offset = Vector( 81,-34,12 ), dir = Vector( 1, -1, 0 ), color = Glide.DEFAULT_TURN_SIGNAL_COLOR, size = 40, spriteMaterial = Material( "models/glide/gtav/corona" ) },
		--rear
		{ type = "signal_left", offset = Vector( -87,31,20 ), dir = Vector( -1, 0, 0 ), color = Glide.DEFAULT_TURN_SIGNAL_COLOR, size = 60, spriteMaterial = Material( "models/glide/gtav/corona" ) },
        { type = "signal_right", offset = Vector( -87,-31,20 ), dir = Vector( -1, 0, 0 ), color = Glide.DEFAULT_TURN_SIGNAL_COLOR, size = 60, spriteMaterial = Material( "models/glide/gtav/corona" ) },
    }
    function ENT:OnCreateEngineStream( stream )
        stream.offset = Vector( 50, 0, 50 )
        stream:LoadPreset( "l4d_hatch" )
    end
end

if SERVER then

    function ENT:InitializePhysics()
        self:SetSolid( SOLID_VPHYSICS )
        self:SetMoveType( MOVETYPE_VPHYSICS )
        self:PhysicsInit( SOLID_VPHYSICS, Vector( 0, 0, -5 ) )
    end

    ENT.SpawnPositionOffset = Vector( 0, 0, 20 )
    ENT.ChassisMass = 1100
    ENT.IsHeavyVehicle = false
    ENT.BurnoutForce = 30
    ENT.UnflipForce = 50
    ENT.AirControlForce = Vector( 0.5, 0.3, 0.5 )
    ENT.AirMaxAngularVelocity = Vector( 50, 100, 50 )

    function ENT:GetGears()
        return {
            [-1] = 1.4,
            [0] = 0,
            [1] = 1.4,
            [2] = 0.9,
            [3] = 0.6,
            [4] = 0.5,
            [5] = 0.4,
            [6] = 0.3
        }
    end

    function ENT:CreateFeatures()

        self.engineBrakeTorque = 600
		
        self:SetSuspensionLength( 15 )
        self:SetSpringStrength( 600 )
        self:SetSpringDamper( 3000 )

        self:SetDifferentialRatio( 2 ) 
        self:SetTransmissionEfficiency( 0.75 )
        self:SetPowerDistribution( 0.9 )
        self:SetBrakePower( 4000 )

        self:SetMinRPMTorque( 2000 )
        self:SetMaxRPMTorque( 3000 )
        self:SetMinRPM( 2000 ) 
        self:SetMaxRPM( 8000 ) 

        self:SetMaxSteerAngle( 40 )
        self:SetSteerConeChangeRate( 4 )
        self:SetSteerConeMaxSpeed( 1000 )
        self:SetSteerConeMaxAngle( 0.25 )
		self:SetCounterSteer ( 0.5 )

        self:SetForwardTractionMax( 4000 )
        self:SetSideTractionMultiplier( 25 )
        self:SetSideTractionMaxAng( 20 )
        self:SetSideTractionMax( 3500 )
        self:SetSideTractionMin( 2000 )
		
		self:SetTurboCharged( false )
		self:SetFastTransmission( false ) 

        self:CreateSeat( Vector( -11,17.5,-3 ), Angle( 0, -90, 0 ), Vector( 20.0,80,50 ), true )
		
        self:CreateSeat( Vector( 2, -18, 0 ), Angle( 0, -90, 18 ), Vector( 20.0,-80,50 ), true )       
		self:CreateSeat( Vector( -34, -19, 0 ), Angle( 0, -90, 18 ), Vector( -38.0,-80,50 ), true )
		self:CreateSeat( Vector( -34, 19, 0 ), Angle( 0, -90, 18 ), Vector( -38.0,80,50  ), true )
		self:CreateSeat( Vector( -34, 0, 0 ), Angle( 0, -90, 18 ), Vector( -38.0,80,50  ), true )

        self:CreateWheel( Vector( 61,33,7 ), {
            model = "models/glide/exid/opel_astra_g_1998_wheel.mdl",
            modelAngle = Angle( 0, 0, 0 ),
            modelScale = Vector( 1.1, 0.45, 1.1 ),
            steerMultiplier = 1,
        } )

        self:CreateWheel( Vector( 61,-33,7 ), {
            model = "models/glide/exid/opel_astra_g_1998_wheel.mdl",
            modelAngle = Angle( 0, 180, 0 ),
            modelScale = Vector( 1.1, 0.45, 1.1 ),
            steerMultiplier = 1,
        } )

        self:CreateWheel( Vector( -64,33,7 ), {
            model = "models/glide/exid/opel_astra_g_1998_wheel.mdl",
            modelAngle = Angle( 0, 0, 0 ),
            modelScale = Vector( 1.1, 0.45, 1.1 ),
        } )

        self:CreateWheel( Vector(-64,-33,7 ), {
            model = "models/glide/exid/opel_astra_g_1998_wheel.mdl",
            modelAngle = Angle( 0, 180, 0 ),
            modelScale = Vector( 1.1, 0.45, 1.1 ),
        } )        

    end
	
end


