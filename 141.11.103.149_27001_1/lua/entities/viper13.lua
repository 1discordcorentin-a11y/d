-- oink.industries
-- lua source: lua/entities/viper13.lua
AddCSLuaFile()

ENT.Type = "anim"
ENT.Base = "base_glide_car" 
ENT.PrintName = "SRT Viper GTS"
ENT.GlideCategory = "Dodge"
ENT.ChassisModel = "models/dodge/viper13.mdl"
ENT.ExplosionGibs = { "models/dodge/viper13.mdl" }
ENT.Author = "Turn 10"
ENT.IconOverride = "materials/entities/viper13.png"
if CLIENT then
    ENT.HornSound = "glide/horns/car_horn_med_3.wav"
    ENT.CameraOffset = Vector( -195, 0, 40 )
    ENT.CameraAngleOffset = Angle( 6, 0, 0 )
    ENT.ExhaustAlpha = 20
    ENT.ExhaustOffsets = {
        { pos = Vector(-31.2909,44.5059,-6.7905),angle = Angle( 0, 0, 180 ), scale = 2 },
        { pos = Vector(-31.2909,-44.5059,-6.7905),angle = Angle( 0, 0, 180 ), scale = 2 },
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
        { type = "reverse", offset = Vector(-99.1363,31.261,19.2657), dir = Vector( -1, 0, 0 ), size = 15,color = Color(255,255,255,255) },
        { type = "reverse", offset = Vector(-99.1363,-31.261,19.2657), dir = Vector( -1, 0, 0 ), size = 15,color = Color(255,255,255,255) },	
-- brake lights 
	{ type = "brake", offset = Vector(-96.2776,36.2791,20.4398), dir = Vector( -1, 0, 0 ), color = Color(255,0,0), size = 15},   
	{ type = "brake", offset = Vector(-98.6277,31.6511,21.0588), dir = Vector( -1, 0, 0 ), color = Color(255,0,0), size = 15},
	{ type = "brake", offset = Vector(-101.227,26.9291,21.576), dir = Vector( -1, 0, 0 ), color = Color(255,0,0), size = 15},
	{ type = "brake", offset = Vector(-96.2776,36.2791,17.0796), dir = Vector( -1, 0, 0 ), color = Color(255,0,0), size = 15},   
	{ type = "brake", offset = Vector(-98.6277,31.6511,17.2066), dir = Vector( -1, 0, 0 ), color = Color(255,0,0), size = 15},
	{ type = "brake", offset = Vector(-101.227,26.9291,17.384), dir = Vector( -1, 0, 0 ), color = Color(255,0,0), size = 15},
	{ type = "brake", offset = Vector(-96.2776,-36.2791,20.4398), dir = Vector( -1, 0, 0 ), color = Color(255,0,0), size = 15},   
	{ type = "brake", offset = Vector(-98.6277,-31.6511,21.0588), dir = Vector( -1, 0, 0 ), color = Color(255,0,0), size = 15},
	{ type = "brake", offset = Vector(-101.227,-26.9291,21.576), dir = Vector( -1, 0, 0 ), color = Color(255,0,0), size = 15},
	{ type = "brake", offset = Vector(-96.2776,-36.2791,17.0796), dir = Vector( -1, 0, 0 ), color = Color(255,0,0), size = 15},   
	{ type = "brake", offset = Vector(-98.6277,-31.6511,17.2066), dir = Vector( -1, 0, 0 ), color = Color(255,0,0), size = 15},
	{ type = "brake", offset = Vector(-101.227,-26.9291,17.384), dir = Vector( -1, 0, 0 ), color = Color(255,0,0), size = 15},
	{ type = "brake", offset = Vector(-106.331,0,27.4446), dir = Vector( -1, 0, 0 ), color = Color(255,0,0), size = 20},	
-- rear lights 
	{ type = "taillight", offset = Vector(-96.2776,36.2791,20.4398), dir = Vector( -1, 0, 0 ), color = Color(255,0,0), size = 15},   
	{ type = "taillight", offset = Vector(-98.6277,31.6511,21.0588), dir = Vector( -1, 0, 0 ), color = Color(255,0,0), size = 15},
	{ type = "taillight", offset = Vector(-101.227,26.9291,21.576), dir = Vector( -1, 0, 0 ), color = Color(255,0,0), size = 15},
	{ type = "taillight", offset = Vector(-96.2776,36.2791,17.0796), dir = Vector( -1, 0, 0 ), color = Color(255,0,0), size = 15},   
	{ type = "taillight", offset = Vector(-98.6277,31.6511,17.2066), dir = Vector( -1, 0, 0 ), color = Color(255,0,0), size = 15},
	{ type = "taillight", offset = Vector(-101.227,26.9291,17.384), dir = Vector( -1, 0, 0 ), color = Color(255,0,0), size = 15},
	{ type = "taillight", offset = Vector(-96.2776,-36.2791,20.4398), dir = Vector( -1, 0, 0 ), color = Color(255,0,0), size = 15},   
	{ type = "taillight", offset = Vector(-98.6277,-31.6511,21.0588), dir = Vector( -1, 0, 0 ), color = Color(255,0,0), size = 15},
	{ type = "taillight", offset = Vector(-101.227,-26.9291,21.576), dir = Vector( -1, 0, 0 ), color = Color(255,0,0), size = 15},
	{ type = "taillight", offset = Vector(-96.2776,-36.2791,17.0796), dir = Vector( -1, 0, 0 ), color = Color(255,0,0), size = 15},   
	{ type = "taillight", offset = Vector(-98.6277,-31.6511,17.2066), dir = Vector( -1, 0, 0 ), color = Color(255,0,0), size = 15},
	{ type = "taillight", offset = Vector(-101.227,-26.9291,17.384), dir = Vector( -1, 0, 0 ), color = Color(255,0,0), size = 15},
	{ type = "taillight", offset = Vector(-106.331,0,27.4446), dir = Vector( -1, 0, 0 ), color = Color(255,0,0), size = 20},
-- headlights		
	--low
        { type = "headlight", offset = Vector(89.1483,35.8539,14.6348),color = Color(208,249,255), dir = Vector( 1, 0, 0 ), size = 20, beamType = "low" },
        { type = "headlight", offset = Vector(89.1483,-35.8539,14.6348),color = Color(208,249,255), dir = Vector( 1, 0, 0 ), size = 20, beamType = "low"  },
        { type = "headlight", offset = Vector(89.1483,35.8539,14.6348),color = Color(208,249,255), dir = Vector( 1, 0, 0 ), size = 20, beamType = "low" },
        { type = "headlight", offset = Vector(89.1483,-35.8539,14.6348),color = Color(208,249,255), dir = Vector( 1, 0, 0 ), size = 20, beamType = "low"  },	
	--high	
        { type = "headlight", offset = Vector(89.1483,35.8539,14.6348),color = Color(208,249,255), dir = Vector( 1, 0, 0 ), size = 25, beamType = "high"   },
        { type = "headlight", offset = Vector(89.1483,-35.8539,14.6348),color = Color(208,249,255), dir = Vector( 1, 0, 0 ), size = 25, beamType = "high"   },	
        { type = "headlight", offset = Vector(89.1483,35.8539,14.6348),color = Color(208,249,255), dir = Vector( 1, 0, 0 ), size = 25, beamType = "high" },
        { type = "headlight", offset = Vector(89.1483,-35.8539,14.6348),color = Color(208,249,255), dir = Vector( 1, 0, 0 ), size = 25, beamType = "high"  },		
--signals
	{ type = "signal_left", offset = Vector(-96.2776,36.2791,20.4398), dir = Vector( -1, 0, 0 ), color = Color(255,0,0), size = 15},   
	{ type = "signal_left", offset = Vector(-98.6277,31.6511,21.0588), dir = Vector( -1, 0, 0 ), color = Color(255,0,0), size = 15},
	{ type = "signal_left", offset = Vector(-101.227,26.9291,21.576), dir = Vector( -1, 0, 0 ), color = Color(255,0,0), size = 15},
	{ type = "signal_left", offset = Vector(-96.2776,36.2791,17.0796), dir = Vector( -1, 0, 0 ), color = Color(255,0,0), size = 15},   
	{ type = "signal_left", offset = Vector(-98.6277,31.6511,17.2066), dir = Vector( -1, 0, 0 ), color = Color(255,0,0), size = 15},
	{ type = "signal_left", offset = Vector(-101.227,26.9291,17.384), dir = Vector( -1, 0, 0 ), color = Color(255,0,0), size = 15},
	{ type = "signal_right", offset = Vector(-96.2776,-36.2791,20.4398), dir = Vector( -1, 0, 0 ), color = Color(255,0,0), size = 15},   
	{ type = "signal_right", offset = Vector(-98.6277,-31.6511,21.0588), dir = Vector( -1, 0, 0 ), color = Color(255,0,0), size = 15},
	{ type = "signal_right", offset = Vector(-101.227,-26.9291,21.576), dir = Vector( -1, 0, 0 ), color = Color(255,0,0), size = 15},
	{ type = "signal_right", offset = Vector(-96.2776,-36.2791,17.0796), dir = Vector( -1, 0, 0 ), color = Color(255,0,0), size = 15},   
	{ type = "signal_right", offset = Vector(-98.6277,-31.6511,17.2066), dir = Vector( -1, 0, 0 ), color = Color(255,0,0), size = 15},
	{ type = "signal_right", offset = Vector(-101.227,-26.9291,17.384), dir = Vector( -1, 0, 0 ), color = Color(255,0,0), size = 15},			
    }

    function ENT:OnCreateEngineStream( stream )
        stream.offset = Vector( 50, 0, 50 )
        stream:LoadPreset( "chalenger09" )
    end
end

    function ENT:OnUpdateAnimations()

        if BaseClass and BaseClass.OnUpdateAnimations then
            BaseClass.OnUpdateAnimations(self)
        end

        -- === SPEEDOMETER ===
        local velocity = self:GetVelocity()
        local speed = velocity:Length()
        local targetSpeed = math.Clamp(speed / 3000, 0, 1)

        self._SmoothSpeed = self._SmoothSpeed or 0
        self._SmoothSpeed = Lerp(0.2, self._SmoothSpeed, targetSpeed)
        self:SetPoseParameter("vehicle_guage", self._SmoothSpeed)

        self:SetPoseParameter( "vehicle_steer", self:GetSteering() )
        self:InvalidateBoneCache()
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
        self:SetPowerDistribution( -0.35 )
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
        self:CreateSeat( Vector( -18,-19,-7 ), Angle( 0, -90, 18 ), Vector( 20.0,-80,50 ), true )   

        self:CreateWheel( Vector(65.5021,38.787,2 ), {
            model = "models/dodge/wheel_viper13.mdl",
            modelAngle = Angle( 0, 0, 0 ),
            modelScale = Vector( 1.06, 0.5, 1.06 ),
           useModelSize = false,
            steerMultiplier = 1,
            radius = 17
        } )

        self:CreateWheel( Vector(65.5021,-38.787,2 ), {
            model = "models/dodge/wheel_viper13.mdl",
            modelAngle = Angle( 0, -180, 0 ),
            modelScale = Vector( 1.06, 0.5, 1.06 ),
           useModelSize = false,
            steerMultiplier = 1,
            radius = 17
        } )

        self:CreateWheel( Vector(-58.2179,38.6522,2 ), {
            model = "models/dodge/wheel_viper13.mdl",
            modelAngle = Angle( 0, 0, 0 ),
            modelScale = Vector( 1.06, 0.5, 1.06 ),
           useModelSize = false,
            radius = 18
        } )

        self:CreateWheel( Vector(-58.2179,-38.6522,2 ), {
            model = "models/dodge/wheel_viper13.mdl",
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


