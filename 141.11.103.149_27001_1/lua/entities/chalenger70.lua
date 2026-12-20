-- oink.industries
-- lua source: lua/entities/chalenger70.lua
AddCSLuaFile()

ENT.Type = "anim"
ENT.Base = "base_glide_car" 
ENT.PrintName = "Dodge Challenger R/T'70"
ENT.GlideCategory = "Dodge"
ENT.ChassisModel = "models/dodge/chalenger70.mdl"
ENT.ExplosionGibs = { "models/dodge/chalenger70.mdl" }
ENT.Author = "Turn 10"
ENT.IconOverride = "materials/entities/chalenger70.png"
if CLIENT then
    ENT.HornSound = "glide/horns/car_horn_med_3.wav"
    ENT.CameraOffset = Vector( -210, 0, 45 )
    ENT.CameraAngleOffset = Angle( 6, 0, 0 )
    ENT.ExhaustAlpha = 20
    ENT.ExhaustOffsets = {
        { pos = Vector(-114.709,22.3473,-1.78609), scale = 2 },
        { pos = Vector(-114.709,-22.3473,-1.78609), scale = 2 },
        { pos = Vector(-114.709,17.2274,-1.78609), scale = 2 },
        { pos = Vector(-114.709,-17.2274,-1.78609), scale = 2 },
    }
    ENT.EngineSmokeStrips = {
        { offset = Vector( 51, 0, 16 ), angle = Angle( -20, 0, 0 ), width = 35 },
    }

    ENT.EngineFireOffsets = {
        { offset = Vector( 51, 0, 16 ), angle = Angle( 0, 90, 0 ) }, 
    }

    ENT.Headlights = {
        { offset = Vector( 114,25,8 )},
        { offset = Vector( 114,-25,8 )},
    }

    ENT.LightSprites = {
-- reverse lights
        { type = "reverse", offset = Vector( -117.442,5.73225,14.4481 ), dir = Vector( -1, 0, 0 ), size = 15 },
        { type = "reverse", offset = Vector( -117.442,-5.73225,14.4481 ), dir = Vector( -1, 0, 0 ), size = 15 },
--brake
	{ type = "brake", offset = Vector( -117.39,15.3442,14.4653 ),color = Color(255,0,0), dir = Vector( -1, 0, 0 ), size = 20 },
        { type = "brake", offset = Vector( -117.39,-15.3442,14.4653 ),color = Color(255,0,0), dir = Vector( -1, 0, 0 ), size = 20 },
	{ type = "brake", offset = Vector( -117.39,33.7516,14.4653 ),color = Color(255,0,0), dir = Vector( -1, 0, 0 ), size = 20 },
        { type = "brake", offset = Vector( -117.39,-33.7516,14.4653 ),color = Color(255,0,0), dir = Vector( -1, 0, 0 ), size = 20 },
-- rear lights 
	{ type = "taillight", offset = Vector( -117.39,15.3442,14.4653 ),color = Color(255,0,0), dir = Vector( -1, 0, 0 ), size = 20 },
        { type = "taillight", offset = Vector( -117.39,-15.3442,14.4653 ),color = Color(255,0,0), dir = Vector( -1, 0, 0 ), size = 20 },
	{ type = "taillight", offset = Vector( -117.39,33.7516,14.4653 ),color = Color(255,0,0), dir = Vector( -1, 0, 0 ), size = 20 },
        { type = "taillight", offset = Vector( -117.39,-33.7516,14.4653 ),color = Color(255,0,0), dir = Vector( -1, 0, 0 ), size = 20 },
-- headlights		
        { type = "headlight", offset = Vector(112.857,38.4947,10.7539), dir = Vector( 1, 0, 0 ),size = 35,beamType = "low"},
        { type = "headlight", offset = Vector(112.857,-38.4947,10.7539), dir = Vector( 1, 0, 0 ),size = 35,beamType = "low"},
        { type = "headlight", offset = Vector(112.857,30.2588,10.7539), dir = Vector( 1, 0, 0 ),size = 35,beamType = "low"},
        { type = "headlight", offset = Vector(112.857,-30.2588,10.7539), dir = Vector( 1, 0, 0 ),size = 35,beamType = "low"},
        { type = "headlight", offset = Vector(112.857,38.4947,10.7539), dir = Vector( 1, 0, 0 ),size = 45,beamType = "high"},
        { type = "headlight", offset = Vector(112.857,-38.4947,10.7539), dir = Vector( 1, 0, 0 ),size = 45,beamType = "high"},
        { type = "headlight", offset = Vector(112.857,30.2588,10.7539), dir = Vector( 1, 0, 0 ),size = 45,beamType = "high"},
        { type = "headlight", offset = Vector(112.857,-30.2588,10.7539), dir = Vector( 1, 0, 0 ),size = 45,beamType = "high"},
-- turn signals			
	{ type = "signal_left", offset = Vector( -117.39,33.7516,14.4653 ), dir = Vector( -1, 0, 0 ),size = 15, color = Color(255,0,0) },
	{ type = "signal_right", offset = Vector( -117.39,-33.7516,14.4653 ), dir = Vector( -1, 0, 0 ),size = 15, color = Color(255,0,0) },
	{ type = "signal_left", offset = Vector( -117.39,15.3442,14.4653 ), dir = Vector( -1, 0, 0 ),size = 15, color = Color(255,0,0) },
	{ type = "signal_right", offset = Vector( -117.39,-15.3442,14.4653 ), dir = Vector( -1, 0, 0 ),size = 15, color = Color(255,0,0) },	
	{ type = "signal_left", offset = Vector( 103.15,45.5544,8.12489 ), dir = Vector( 1, 1, 1 ),size = 10, color = Color(255,93,0) },
	{ type = "signal_right", offset = Vector( 103.15,-45.5544,8.12489 ), dir = Vector( 1, 1, 1 ),size = 10, color = Color(255,93,0) },		
    }

    function ENT:OnCreateEngineStream( stream )
        stream.offset = Vector( 50, 0, 50 )
        stream:LoadPreset( "chalenger70" )
    end
end

if SERVER then

    function ENT:InitializePhysics()
        self:SetSolid( SOLID_VPHYSICS )
        self:SetMoveType( MOVETYPE_VPHYSICS )
        self:PhysicsInit( SOLID_VPHYSICS, Vector( 0, 0, -15 ) )
    end

    ENT.SpawnPositionOffset = Vector( 0, 0, 20 )
    ENT.ChassisMass = 1700
    ENT.IsHeavyVehicle = false
    ENT.BurnoutForce = 50
    ENT.UnflipForce = 50 
    ENT.AirControlForce = Vector( 0.5, 0.3, 0.5 )
    ENT.AirMaxAngularVelocity = Vector( 50, 100, 50 )
	
	    function ENT:GetGears()
        return {

            [-1] = 2.0,
            [0] = 0,
            [1] = 2.6,
            [2] = 1.6,
            [3] = 1.0,
            [4] = 0.6,
        }
    end

    function ENT:CreateFeatures()
		
        self:SetSuspensionLength( 8 )
        self:SetSpringStrength( 800 )
        self:SetSpringDamper( 2000 )


        self:SetDifferentialRatio( 1 ) 
        self:SetTransmissionEfficiency( 0.8 )
        self:SetPowerDistribution( -0.7 )
        self:SetBrakePower( 3500 )

        self:SetMinRPMTorque( 2500 )
        self:SetMaxRPMTorque( 3500 )
        self:SetMinRPM( 2000 ) 
        self:SetMaxRPM( 12000 ) 

        self:SetMaxSteerAngle( 45 )
        self:SetSteerConeChangeRate( 6 )
        self:SetSteerConeMaxSpeed( 800 )
        self:SetSteerConeMaxAngle( 0.4 )
		self:SetCounterSteer ( 0.2 )

        self:SetForwardTractionMax( 3000 )

        self:SetSideTractionMultiplier( 45 )
        self:SetSideTractionMaxAng( 35 )
        self:SetSideTractionMax( 3000 )
        self:SetSideTractionMin( 2500 )
		
		self:SetTurboCharged( false )
		self:SetFastTransmission( false )  

        self:CreateSeat( Vector( -21,17,-7 ), Angle( 0, -90, 0 ), Vector( 20.0,80,50 ), true )
        self:CreateSeat( Vector( -12,-17,-7 ), Angle( 0, -90, 20 ), Vector( 20.0,-80,50 ), true )   

        self:CreateWheel( Vector(70.3561,34.5176,-2 ), {
            model = "models/dodge/wheel_chalenger70.mdl",
            modelAngle = Angle( 0, 0, 0 ),
            modelScale = Vector( 1.06, 0.6, 1.06 ),
           useModelSize = false,
            steerMultiplier = 1,
            radius = 18
        } )

        self:CreateWheel( Vector(70.3561,-34.5176,-2 ), {
            model = "models/dodge/wheel_chalenger70.mdl",
            modelAngle = Angle( 0, -180, 0 ),
            modelScale = Vector( 1.06, 0.6, 1.06 ),
           useModelSize = false,
            steerMultiplier = 1,
            radius = 18
        } )

        self:CreateWheel( Vector(-69.9907,34.7119,-2 ), {
            model = "models/dodge/wheel_chalenger70.mdl",
            modelAngle = Angle( 0, 0, 0 ),
            modelScale = Vector( 1.06, 0.6, 1.06 ),
           useModelSize = false,
            radius = 18
        } )

        self:CreateWheel( Vector(-69.9907,-34.7119,-2 ), {
            model = "models/dodge/wheel_chalenger70.mdl",
            modelAngle = Angle( 0, -180, 0 ),
            modelScale = Vector( 1.06, 0.6, 1.06 ),
           useModelSize = false,
            radius = 18
        } )        

    end
end

function ENT:GetSpawnColor()
    return Color( 255, 255, 255 )
end


