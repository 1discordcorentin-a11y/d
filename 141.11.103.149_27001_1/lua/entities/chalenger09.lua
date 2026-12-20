-- oink.industries
-- lua source: lua/entities/chalenger09.lua
AddCSLuaFile()

ENT.Type = "anim"
ENT.Base = "base_glide_car" 
ENT.PrintName = "Dodge Challenger SRT8'09"
ENT.GlideCategory = "Dodge"
ENT.ChassisModel = "models/dodge/chalenger09.mdl"
ENT.ExplosionGibs = { "models/dodge/chalenger09.mdl" }
ENT.Author = "Turn 10"
ENT.IconOverride = "materials/entities/chalenger09.png"
if CLIENT then
    ENT.HornSound = "glide/horns/car_horn_med_3.wav"
    ENT.CameraOffset = Vector( -205, 0, 45 )
    ENT.CameraAngleOffset = Angle( 6, 0, 0 )
    ENT.ExhaustAlpha = 20
    ENT.ExhaustOffsets = {
        { pos = Vector(-106.152,24.1813,-1.85292), scale = 2 },
        { pos = Vector(-106.152,-24.1813,-1.85292), scale = 2 },
    }
    ENT.EngineSmokeStrips = {
        { offset = Vector( 51, 0, 16 ), angle = Angle( -20, 0, 0 ), width = 35 },
    }

    ENT.EngineFireOffsets = {
        { offset = Vector( 51, 0, 16 ), angle = Angle( 0, 90, 0 ) }, 
    }

    ENT.Headlights = {
        { offset = Vector( 114,25,8 ),color = Color(208,249,255) },
        { offset = Vector( 114,-25,8 ),color = Color(208,249,255) },
    }

    ENT.LightSprites = {
-- reverse lights
        { type = "reverse", offset = Vector(-107.617,7.73136,25.0814), dir = Vector( -1, 0, 0 ), size = 15,color = Color(255,255,255,255) },
        { type = "reverse", offset = Vector(-107.617,5.63031,25.0814), dir = Vector( -1, 0, 0 ), size = 15,color = Color(255,255,255,255) },	
        { type = "reverse", offset = Vector(-107.617,3.39543,25.0814), dir = Vector( -1, 0, 0 ), size = 15,color = Color(255,255,255,255) },
        { type = "reverse", offset = Vector(-107.617,1.13467,25.0814), dir = Vector( -1, 0, 0 ), size = 15,color = Color(255,255,255,255) },
        { type = "reverse", offset = Vector(-107.617,-7.73136,25.0814), dir = Vector( -1, 0, 0 ), size = 15,color = Color(255,255,255,255) },
        { type = "reverse", offset = Vector(-107.617,-5.63031,25.0814), dir = Vector( -1, 0, 0 ), size = 15,color = Color(255,255,255,255) },	
        { type = "reverse", offset = Vector(-107.617,-3.39543,25.0814), dir = Vector( -1, 0, 0 ), size = 15,color = Color(255,255,255,255) },
        { type = "reverse", offset = Vector(-107.617,-1.13467,25.0814), dir = Vector( -1, 0, 0 ), size = 15,color = Color(255,255,255,255) },
-- brake lights 
	{ type = "brake", offset = Vector(-106.366,28.4776,24.8979), dir = Vector( -1, 0, 0 ), color = Color(255,0,0), size = 25},   
	{ type = "brake", offset = Vector(-106.366,16.209,24.8979), dir = Vector( -1, 0, 0 ), color = Color(255,0,0), size = 25},
	{ type = "brake", offset = Vector(-106.366,-28.4776,24.8979), dir = Vector( -1, 0, 0 ), color = Color(255,0,0), size = 25},   
	{ type = "brake", offset = Vector(-106.366,-16.209,24.8979), dir = Vector( -1, 0, 0 ), color = Color(255,0,0), size = 25},	
-- rear lights 
	{ type = "taillight", offset = Vector(-106.366,28.4776,24.8979), dir = Vector( -1, 0, 0 ), color = Color(255,0,0), size = 25},   
	{ type = "taillight", offset = Vector(-106.366,16.209,24.8979), dir = Vector( -1, 0, 0 ), color = Color(255,0,0), size = 25},
	{ type = "taillight", offset = Vector(-106.366,-28.4776,24.8979), dir = Vector( -1, 0, 0 ), color = Color(255,0,0), size = 25},   
	{ type = "taillight", offset = Vector(-106.366,-16.209,24.8979), dir = Vector( -1, 0, 0 ), color = Color(255,0,0), size = 25},
-- headlights		
	--low
        { type = "headlight", offset = Vector(103.847,34.2956,16.1253),color = Color(208,249,255), dir = Vector( 1, 0, 0 ), size = 20, beamType = "low" },
        { type = "headlight", offset = Vector(103.847,-34.2956,16.1253),color = Color(208,249,255), dir = Vector( 1, 0, 0 ), size = 20, beamType = "low"  },
        { type = "headlight", offset = Vector(103.847,25.7916,16.1253),color = Color(255,93,0), dir = Vector( 1, 0, 0 ), size = 20, beamType = "low" },
        { type = "headlight", offset = Vector(103.847,-25.7916,16.1253),color = Color(255,93,0), dir = Vector( 1, 0, 0 ), size = 20, beamType = "low"  },
        { type = "headlight", offset = Vector(103.847,25.7916,16.1253),color = Color(255,93,0), dir = Vector( 1, 0, 0 ), size = 20, beamType = "low" },
        { type = "headlight", offset = Vector(103.847,-25.7916,16.1253),color = Color(255,93,0), dir = Vector( 1, 0, 0 ), size = 20, beamType = "low"  },	
	--high	
        { type = "headlight", offset = Vector(103.847,34.2956,16.1253),color = Color(208,249,255), dir = Vector( 1, 0, 0 ), size = 25, beamType = "high"   },
        { type = "headlight", offset = Vector(103.847,-34.2956,16.1253),color = Color(208,249,255), dir = Vector( 1, 0, 0 ), size = 25, beamType = "high"   },	
        { type = "headlight", offset = Vector(103.847,25.7916,16.1253),color = Color(255,93,0), dir = Vector( 1, 0, 0 ), size = 25, beamType = "high" },
        { type = "headlight", offset = Vector(103.847,-25.7916,16.1253),color = Color(255,93,0), dir = Vector( 1, 0, 0 ), size = 25, beamType = "high"  },
        { type = "headlight", offset = Vector(103.847,25.7916,16.1253),color = Color(255,93,0), dir = Vector( 1, 0, 0 ), size = 25, beamType = "high" },
        { type = "headlight", offset = Vector(103.847,-25.7916,16.1253),color = Color(255,93,0), dir = Vector( 1, 0, 0 ), size = 25, beamType = "high"  },		
--signals
	{ type = "signal_left", offset = Vector(-106.366,28.4776,24.8979), dir = Vector( -1, 0, 0 ), color = Color(255,0,0), size = 25 },
        { type = "signal_right", offset = Vector(-106.366,-28.4776,24.8979), dir = Vector( -1, 0, 0 ), color = Color(255,0,0), size = 25 },
	{ type = "signal_left", offset = Vector(-106.366,16.209,24.8979), dir = Vector( -1, 0, 0 ), color = Color(255,0,0), size = 25 },
        { type = "signal_right", offset = Vector(-106.366,-16.209,24.8979), dir = Vector( -1, 0, 0 ), color = Color(255,0,0), size = 25 },
	{ type = "signal_left", offset = Vector(103.847,25.7916,16.1253), dir = Vector( 1, 0, 0 ), color = Color(255,93,0), size = 35 },
        { type = "signal_right", offset = Vector(103.847,-25.7916,16.1253), dir = Vector( 1, 0, 0 ), color = Color(255,93,0), size = 35 },			
    }

    function ENT:OnCreateEngineStream( stream )
        stream.offset = Vector( 50, 0, 50 )
        stream:LoadPreset( "chalenger09" )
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
            [1] = 2.5,
            [2] = 1.1,
            [3] = 0.8,
            [4] = 0.6,
            [5] = 0.5,
            [6] = 0.3
        }
    end

    function ENT:CreateFeatures()

        self.engineBrakeTorque = 600
		
        self:SetSuspensionLength( 8 )
        self:SetSpringStrength( 800 )
        self:SetSpringDamper( 2000 )


        self:SetDifferentialRatio( 2 ) 
        self:SetTransmissionEfficiency( 0.9 )
        self:SetPowerDistribution( -0.4 )
        self:SetBrakePower( 4500 )

        self:SetMinRPMTorque( 4000 )
        self:SetMaxRPMTorque( 4500 )
        self:SetMinRPM( 1000 ) 
        self:SetMaxRPM( 14000 ) 

        self:SetMaxSteerAngle( 45 )
        self:SetSteerConeChangeRate( 6 )
        self:SetSteerConeMaxSpeed( 800 )
        self:SetSteerConeMaxAngle( 0.30 )
		self:SetCounterSteer ( 0.2 )

        self:SetForwardTractionMax( 4800 )
        self:SetSideTractionMultiplier( 55 )
        self:SetSideTractionMaxAng( 45 )
        self:SetSideTractionMax( 4200 )
        self:SetSideTractionMin( 2500 )
		
		self:SetTurboCharged( false )
		self:SetFastTransmission( false )  

        self:CreateSeat( Vector( -15,17,-3 ), Angle( 0, -90, 0 ), Vector( 20.0,80,50 ), true )
        self:CreateSeat( Vector( 2,-17,-3 ), Angle( 0, -90, 18 ), Vector( 20.0,-80,50 ), true )   

        self:CreateWheel( Vector(71.0861,35.0547,3 ), {
            model = "models/dodge/wheel_chalenger09.mdl",
            modelAngle = Angle( 0, 0, 0 ),
            modelScale = Vector( 1.05, 0.5, 1.05 ),
           useModelSize = false,
            steerMultiplier = 1,
            radius = 18
        } )

        self:CreateWheel( Vector(71.0861,-35.0547,3 ), {
            model = "models/dodge/wheel_chalenger09.mdl",
            modelAngle = Angle( 0, -180, 0 ),
            modelScale = Vector( 1.05, 0.5, 1.05 ),
           useModelSize = false,
            steerMultiplier = 1,
            radius = 18
        } )

        self:CreateWheel( Vector(-64.0059,36.0185,4 ), {
            model = "models/dodge/wheel_chalenger09.mdl",
            modelAngle = Angle( 0, 0, 0 ),
            modelScale = Vector( 1.05, 0.5, 1.05 ),
           useModelSize = false,
            radius = 18
        } )

        self:CreateWheel( Vector(-64.0059,-36.0185,4 ), {
            model = "models/dodge/wheel_chalenger09.mdl",
            modelAngle = Angle( 0, -180, 0 ),
            modelScale = Vector( 1.05, 0.5, 1.05 ),
           useModelSize = false,
            radius = 18
        } )        

    end
end

function ENT:GetSpawnColor()
    return Color( 255, 255, 255 )
end


