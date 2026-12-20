-- oink.industries
-- lua source: lua/entities/charger69.lua
AddCSLuaFile()

ENT.Type = "anim"
ENT.Base = "base_glide_car" 
ENT.PrintName = "Dodge Charger R/T'69"
ENT.GlideCategory = "Dodge"
ENT.ChassisModel = "models/dodge/charger69.mdl"
ENT.ExplosionGibs = { "models/dodge/charger69.mdl" }
ENT.Author = "Turn 10"
ENT.IconOverride = "materials/entities/charger69.png"
if CLIENT then
    ENT.HornSound = "glide/horns/car_horn_med_3.wav"
    ENT.CameraOffset = Vector( -225, 0, 45 )
    ENT.CameraAngleOffset = Angle( 6, 0, 0 )
    ENT.ExhaustAlpha = 20
    ENT.ExhaustOffsets = {
        { pos = Vector(-126.799,20.1189,-3.41723), scale = 2 },
        { pos = Vector(-126.799,-20.1189,-3.41723), scale = 2 },
    }
    ENT.EngineSmokeStrips = {
        { offset = Vector( 51, 0, 16 ), angle = Angle( -20, 0, 0 ), width = 35 },
    }

    ENT.EngineFireOffsets = {
        { offset = Vector( 51, 0, 16 ), angle = Angle( 0, 90, 0 ) }, 
    }

    ENT.Headlights = {
        { offset = Vector( 124,25,1 ) },
        { offset = Vector( 124,-25,1 ) },
    }

    ENT.LightSprites = {
-- reverse lights
        { type = "reverse", offset = Vector(-127.243,21.0003,1.07765), dir = Vector( -1, 0, 0 ), size = 15,color = Color(255,255,255,255) },
        { type = "reverse", offset = Vector(-127.243,-21.0003,1.07765), dir = Vector( -1, 0, 0 ), size = 15,color = Color(255,255,255,255) },	
-- brake lights 
	{ type = "brake", offset = Vector(-128.231,37.9542,17.0673), dir = Vector( -1, 0, 0 ), color = Color(255,0,0), size = 25},   
	{ type = "brake", offset = Vector(-128.231,31.2834,17.0673), dir = Vector( -1, 0, 0 ), color = Color(255,0,0), size = 25},
	{ type = "brake", offset = Vector(-128.231,23.9972,17.0673), dir = Vector( -1, 0, 0 ), color = Color(255,0,0), size = 25},   
	{ type = "brake", offset = Vector(-128.231,16.6453,17.0673), dir = Vector( -1, 0, 0 ), color = Color(255,0,0), size = 25},
	{ type = "brake", offset = Vector(-128.231,10.7981,17.0673), dir = Vector( -1, 0, 0 ), color = Color(255,0,0), size = 25},
	{ type = "brake", offset = Vector(-128.231,-37.9542,17.0673), dir = Vector( -1, 0, 0 ), color = Color(255,0,0), size = 25},   
	{ type = "brake", offset = Vector(-128.231,-31.2834,17.0673), dir = Vector( -1, 0, 0 ), color = Color(255,0,0), size = 25},
	{ type = "brake", offset = Vector(-128.231,-23.9972,17.0673), dir = Vector( -1, 0, 0 ), color = Color(255,0,0), size = 25},   
	{ type = "brake", offset = Vector(-128.231,-16.6453,17.0673), dir = Vector( -1, 0, 0 ), color = Color(255,0,0), size = 25},
	{ type = "brake", offset = Vector(-128.231,-10.7981,17.0673), dir = Vector( -1, 0, 0 ), color = Color(255,0,0), size = 25},	
-- rear lights 
	{ type = "taillight", offset = Vector(-128.231,37.9542,17.0673), dir = Vector( -1, 0, 0 ), color = Color(255,0,0), size = 25},   
	{ type = "taillight", offset = Vector(-128.231,31.2834,17.0673), dir = Vector( -1, 0, 0 ), color = Color(255,0,0), size = 25},
	{ type = "taillight", offset = Vector(-128.231,23.9972,17.0673), dir = Vector( -1, 0, 0 ), color = Color(255,0,0), size = 25},   
	{ type = "taillight", offset = Vector(-128.231,16.6453,17.0673), dir = Vector( -1, 0, 0 ), color = Color(255,0,0), size = 25},
	{ type = "taillight", offset = Vector(-128.231,10.7981,17.0673), dir = Vector( -1, 0, 0 ), color = Color(255,0,0), size = 25},
	{ type = "taillight", offset = Vector(-128.231,-37.9542,17.0673), dir = Vector( -1, 0, 0 ), color = Color(255,0,0), size = 25},   
	{ type = "taillight", offset = Vector(-128.231,-31.2834,17.0673), dir = Vector( -1, 0, 0 ), color = Color(255,0,0), size = 25},
	{ type = "taillight", offset = Vector(-128.231,-23.9972,17.0673), dir = Vector( -1, 0, 0 ), color = Color(255,0,0), size = 25},   
	{ type = "taillight", offset = Vector(-128.231,-16.6453,17.0673), dir = Vector( -1, 0, 0 ), color = Color(255,0,0), size = 25},
	{ type = "taillight", offset = Vector(-128.231,-10.7981,17.0673), dir = Vector( -1, 0, 0 ), color = Color(255,0,0), size = 25},
-- headlights		
	--low
        { type = "headlight", offset = Vector(124.728,34.813,-1.50715), dir = Vector( 1, 0, 0 ), size = 20, beamType = "low" },
        { type = "headlight", offset = Vector(124.728,-34.813,-1.50715), dir = Vector( 1, 0, 0 ), size = 20, beamType = "low"  },
        { type = "headlight", offset = Vector(124.728,34.813,-1.50715), dir = Vector( 1, 0, 0 ), size = 20, beamType = "low" },
        { type = "headlight", offset = Vector(124.728,-34.813,-1.50715), dir = Vector( 1, 0, 0 ), size = 20, beamType = "low"  },	
	--high	
        { type = "headlight", offset = Vector(124.728,34.813,-1.50715), dir = Vector( 1, 0, 0 ), size = 25, beamType = "high"   },
        { type = "headlight", offset = Vector(124.728,-34.813,-1.50715), dir = Vector( 1, 0, 0 ), size = 25, beamType = "high"   },	
        { type = "headlight", offset = Vector(124.728,34.813,-1.50715), dir = Vector( 1, 0, 0 ), size = 25, beamType = "high" },
        { type = "headlight", offset = Vector(124.728,-34.813,-1.50715), dir = Vector( 1, 0, 0 ), size = 25, beamType = "high"  },		
--signals
	{ type = "signal_left", offset = Vector(-128.231,37.9542,17.0673), dir = Vector( -1, 0, 0 ), color = Color(255,0,0), size = 25},   
	{ type = "signal_left", offset = Vector(-128.231,31.2834,17.0673), dir = Vector( -1, 0, 0 ), color = Color(255,0,0), size = 25},
	{ type = "signal_left", offset = Vector(-128.231,23.9972,17.0673), dir = Vector( -1, 0, 0 ), color = Color(255,0,0), size = 25},   
	{ type = "signal_left", offset = Vector(-128.231,16.6453,17.0673), dir = Vector( -1, 0, 0 ), color = Color(255,0,0), size = 25},
	{ type = "signal_left", offset = Vector(-128.231,10.7981,17.0673), dir = Vector( -1, 0, 0 ), color = Color(255,0,0), size = 25},
	{ type = "signal_right", offset = Vector(-128.231,-37.9542,17.0673), dir = Vector( -1, 0, 0 ), color = Color(255,0,0), size = 25},   
	{ type = "signal_right", offset = Vector(-128.231,-31.2834,17.0673), dir = Vector( -1, 0, 0 ), color = Color(255,0,0), size = 25},
	{ type = "signal_right", offset = Vector(-128.231,-23.9972,17.0673), dir = Vector( -1, 0, 0 ), color = Color(255,0,0), size = 25},   
	{ type = "signal_right", offset = Vector(-128.231,-16.6453,17.0673), dir = Vector( -1, 0, 0 ), color = Color(255,0,0), size = 25},
	{ type = "signal_right", offset = Vector(-128.231,-10.7981,17.0673), dir = Vector( -1, 0, 0 ), color = Color(255,0,0), size = 25},			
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

        self:CreateSeat( Vector( -13,22,-6 ), Angle( 0, -90, 0 ), Vector( 20.0,80,50 ), true )
        self:CreateSeat( Vector( 4,-22,-6 ), Angle( 0, -90, 18 ), Vector( 20.0,-80,50 ), true )   

        self:CreateWheel( Vector(85.1796,42.006,-1 ), {
            model = "models/dodge/wheel_charger69.mdl",
            modelAngle = Angle( 0, 90, 0 ),
            modelScale = Vector( 1.0, 1.0, 1.0 ),
           useModelSize = false,
            steerMultiplier = 1,
            radius = 17
        } )

        self:CreateWheel( Vector(85.1796,-42.006,-1 ), {
            model = "models/dodge/wheel_charger69.mdl",
            modelAngle = Angle( 0, -90, 0 ),
            modelScale = Vector( 1.0, 1.0, 1.0 ),
           useModelSize = false,
            steerMultiplier = 1,
            radius = 17
        } )

        self:CreateWheel( Vector(-65.7897,43.2695,-1 ), {
            model = "models/dodge/wheel_charger69.mdl",
            modelAngle = Angle( 0, 90, 0 ),
            modelScale = Vector( 1.0, 1.0, 1.0 ),
           useModelSize = false,
            radius = 18
        } )

        self:CreateWheel( Vector(-65.7897,-43.2695,-1 ), {
            model = "models/dodge/wheel_charger69.mdl",
            modelAngle = Angle( 0, -90, 0 ),
            modelScale = Vector( 1.0, 1.0, 1.0 ),
           useModelSize = false,
            radius = 18
        } )        

    end
end

function ENT:GetSpawnColor()
    return Color( 255, 255, 255 )
end


