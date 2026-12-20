-- oink.industries
-- lua source: lua/entities/vipercc03.lua
AddCSLuaFile()

ENT.Type = "anim"
ENT.Base = "base_glide_car" 
ENT.PrintName = "Dodge Viper Competition Coupe"
ENT.GlideCategory = "Dodge"
ENT.ChassisModel = "models/dodge/vipercc03.mdl"
ENT.ExplosionGibs = { "models/dodge/vipercc03.mdl" }
ENT.Author = "Turn 10"
ENT.IconOverride = "materials/entities/vipercc03.png"
if CLIENT then
    ENT.HornSound = "glide/horns/car_horn_med_3.wav"
    ENT.CameraOffset = Vector( -195, 0, 40 )
    ENT.CameraAngleOffset = Angle( 6, 0, 0 )
    ENT.ExhaustAlpha = 20
    ENT.ExhaustOffsets = {
        { pos = Vector(-33.4982,48.0018,-4.69299),angle = Angle( 0, 0, 180 ), scale = 2 },
        { pos = Vector(-33.4982,-48.0018,-4.69299),angle = Angle( 0, 0, 180 ), scale = 2 },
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
-- brake lights 
	{ type = "brake", offset = Vector(-103.451,23.5012,20.556), dir = Vector( -1, 0, 0 ), color = Color(255,0,0), size = 15},   
	{ type = "brake", offset = Vector(-103.451,-23.5012,20.556), dir = Vector( -1, 0, 0 ), color = Color(255,0,0), size = 15},
	{ type = "brake", offset = Vector(-103.451,30.346,20.556), dir = Vector( -1, 0, 0 ), color = Color(255,0,0), size = 15},
	{ type = "brake", offset = Vector(-103.451,-30.346,20.556), dir = Vector( -1, 0, 0 ), color = Color(255,0,0), size = 15},   	
-- rear lights 
	{ type = "taillight", offset = Vector(-103.451,23.5012,20.556), dir = Vector( -1, 0, 0 ), color = Color(255,0,0), size = 15},   
	{ type = "taillight", offset = Vector(-103.451,-23.5012,20.556), dir = Vector( -1, 0, 0 ), color = Color(255,0,0), size = 15},
	{ type = "taillight", offset = Vector(-103.451,30.346,20.556), dir = Vector( -1, 0, 0 ), color = Color(255,0,0), size = 15},
	{ type = "taillight", offset = Vector(-103.451,-30.346,20.556), dir = Vector( -1, 0, 0 ), color = Color(255,0,0), size = 15},   
-- headlights		
	--low
        { type = "headlight", offset = Vector(91.2879,31.3974,12.5183),color = Color(208,249,255), dir = Vector( 1, 0, 0 ), size = 20, beamType = "low" },
        { type = "headlight", offset = Vector(91.2879,-31.3974,12.5183),color = Color(208,249,255), dir = Vector( 1, 0, 0 ), size = 20, beamType = "low"  },
        { type = "headlight", offset = Vector(91.2879,31.3974,12.5183),color = Color(208,249,255), dir = Vector( 1, 0, 0 ), size = 20, beamType = "low" },
        { type = "headlight", offset = Vector(91.2879,-31.3974,12.5183),color = Color(208,249,255), dir = Vector( 1, 0, 0 ), size = 20, beamType = "low"  },	
	--high	
        { type = "headlight", offset = Vector(91.2879,31.3974,12.5183),color = Color(208,249,255), dir = Vector( 1, 0, 0 ), size = 25, beamType = "high"   },
        { type = "headlight", offset = Vector(91.2879,-31.3974,12.5183),color = Color(208,249,255), dir = Vector( 1, 0, 0 ), size = 25, beamType = "high"   },	
        { type = "headlight", offset = Vector(91.2879,31.3974,12.5183),color = Color(208,249,255), dir = Vector( 1, 0, 0 ), size = 25, beamType = "high" },
        { type = "headlight", offset = Vector(91.2879,-31.3974,12.5183),color = Color(208,249,255), dir = Vector( 1, 0, 0 ), size = 25, beamType = "high"  },					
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
            [1] = 2.8,
            [2] = 1.5,
            [3] = 1.1,
            [4] = 0.8,
            [5] = 0.6,
            [6] = 0.4
        }
    end

    function ENT:CreateFeatures()

        self.engineBrakeTorque = 600
		
        self:SetSuspensionLength( 8 )
        self:SetSpringStrength( 600 )
        self:SetSpringDamper( 2500 )


        self:SetDifferentialRatio( 0.7 ) 
        self:SetTransmissionEfficiency( 0.75 )
        self:SetPowerDistribution( -0.3 )
        self:SetBrakePower( 4000 )

        self:SetMinRPMTorque( 10000 )
        self:SetMaxRPMTorque( 12800 )
        self:SetMinRPM( 1000 ) 
        self:SetMaxRPM( 10000 ) 

        self:SetMaxSteerAngle( 40 )
        self:SetSteerConeChangeRate( 5 )
        self:SetSteerConeMaxSpeed( 800 )
        self:SetSteerConeMaxAngle( 0.30 )
		self:SetCounterSteer ( 0.2 )

        self:SetForwardTractionMax( 5500 )
        self:SetSideTractionMultiplier( 55 )
        self:SetSideTractionMaxAng( 40 )
        self:SetSideTractionMax( 5800 )
        self:SetSideTractionMin( 1000 )
		
		self:SetTurboCharged( true )
		self:SetFastTransmission( false )   

        self:CreateSeat( Vector( -28,19,-7 ), Angle( 0, -90, 0 ), Vector( 20.0,80,50 ), true )  

        self:CreateWheel( Vector(67.2021,38.787,3 ), {
            model = "models/dodge/wheel_vipercc03.mdl",
            modelAngle = Angle( 0, 0, 0 ),
            modelScale = Vector( 1.06, 0.5, 1.06 ),
           useModelSize = false,
            steerMultiplier = 1,
            radius = 17
        } )

        self:CreateWheel( Vector(67.2021,-38.787,3 ), {
            model = "models/dodge/wheel_vipercc03.mdl",
            modelAngle = Angle( 0, -180, 0 ),
            modelScale = Vector( 1.06, 0.5, 1.06 ),
           useModelSize = false,
            steerMultiplier = 1,
            radius = 17
        } )

        self:CreateWheel( Vector(-56.2179,38.6522,3 ), {
            model = "models/dodge/wheel_vipercc03.mdl",
            modelAngle = Angle( 0, 0, 0 ),
            modelScale = Vector( 1.06, 0.5, 1.06 ),
           useModelSize = false,
            radius = 18
        } )

        self:CreateWheel( Vector(-56.2179,-38.6522,3 ), {
            model = "models/dodge/wheel_vipercc03.mdl",
            modelAngle = Angle( 0, -180, 0 ),
            modelScale = Vector( 1.06, 0.5, 1.06 ),
           useModelSize = false,
            radius = 18
        } )        

    end
end

function ENT:GetSpawnColor()
    return Color( 255, 255, 255 )
end


