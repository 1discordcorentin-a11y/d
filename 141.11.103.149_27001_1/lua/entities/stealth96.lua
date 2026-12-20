-- oink.industries
-- lua source: lua/entities/stealth96.lua
AddCSLuaFile()

ENT.Type = "anim"
ENT.Base = "base_glide_car" 
ENT.PrintName = "Dodge Stealth R/T Turbo'96"
ENT.GlideCategory = "Dodge"
ENT.ChassisModel = "models/dodge/stealth96.mdl"
ENT.ExplosionGibs = { "models/dodge/stealth96.mdl" }
ENT.Author = "Turn 10"
ENT.IconOverride = "materials/entities/stealth96.png"
if CLIENT then
    ENT.HornSound = "glide/horns/car_horn_med_3.wav"
    ENT.CameraOffset = Vector( -205, 0, 45 )
    ENT.CameraAngleOffset = Angle( 6, 0, 0 )
    ENT.ExhaustAlpha = 20
    ENT.ExhaustOffsets = {
        { pos = Vector(-103.421,29.531,-3.41385), scale = 2 },
        { pos = Vector(-103.421,-29.531,-3.41385), scale = 2 },
        { pos = Vector(-103.421,25.0986,-3.41385), scale = 2 },
        { pos = Vector(-103.421,-25.0986,-3.41385), scale = 2 },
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
-- brake lights 
	{ type = "brake", offset = Vector(-99.3206,30.7426,22.7473), dir = Vector( -1, 0, 0 ), color = Color(255,0,0), size = 25},   
	{ type = "brake", offset = Vector(-99.3206,-30.7426,22.7473), dir = Vector( -1, 0, 0 ), color = Color(255,0,0), size = 25},
	{ type = "brake", offset = Vector(-105.024,26.9484,7.55589), dir = Vector( -1, 0, 0 ), color = Color(255,0,0), size = 15},   
	{ type = "brake", offset = Vector(-105.024,-26.9484,7.55589), dir = Vector( -1, 0, 0 ), color = Color(255,0,0), size = 15},	
-- rear lights 
	{ type = "taillight", offset = Vector(-99.3206,30.7426,22.7473), dir = Vector( -1, 0, 0 ), color = Color(255,0,0), size = 25},   
	{ type = "taillight", offset = Vector(-99.3206,-30.7426,22.7473), dir = Vector( -1, 0, 0 ), color = Color(255,0,0), size = 25},
-- headlights		
	--low
        { type = "headlight", offset = Vector(92.4881,28.3874,10.6749), dir = Vector( 1, 0, 0 ), size = 20, beamType = "low" },
        { type = "headlight", offset = Vector(92.4881,-28.3874,10.6749), dir = Vector( 1, 0, 0 ), size = 20, beamType = "low"  },
        { type = "headlight", offset = Vector(93.9692,23.2167,10.8476), dir = Vector( 1, 0, 0 ), size = 20, beamType = "low" },
        { type = "headlight", offset = Vector(93.9692,-23.2167,10.8476), dir = Vector( 1, 0, 0 ), size = 20, beamType = "low"  },	
	--high	
        { type = "headlight", offset = Vector(92.4881,28.3874,10.6749), dir = Vector( 1, 0, 0 ), size = 25, beamType = "high"   },
        { type = "headlight", offset = Vector(92.4881,-28.3874,10.6749), dir = Vector( 1, 0, 0 ), size = 25, beamType = "high"   },	
        { type = "headlight", offset = Vector(93.9692,23.2167,10.8476), dir = Vector( 1, 0, 0 ), size = 25, beamType = "high" },
        { type = "headlight", offset = Vector(93.9692,-23.2167,10.8476), dir = Vector( 1, 0, 0 ), size = 25, beamType = "high"  },		
--signals
	{ type = "signal_left", offset = Vector(-99.3206,30.7426,22.7473), dir = Vector( -1, 0, 0 ), color = Color(255,0,0), size = 25 },
        { type = "signal_right", offset = Vector(-99.3206,-30.7426,22.7473), dir = Vector( -1, 0, 0 ), color = Color(255,0,0), size = 25 },
	{ type = "signal_left", offset = Vector(91.2716,36.1369,11.8998), dir = Vector( 1, 0, 0 ), color = Color(255,93,0), size = 35 },
        { type = "signal_right", offset = Vector(91.2716,-36.1369,11.8998), dir = Vector( 1, 0, 0 ), color = Color(255,93,0), size = 35 },			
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


        -- === TACHOMETER (RPM) ===
        self.rpm = self.rpm or 0

        local targetRPM = 0
        if self:GetEngineState() then
            targetRPM = self:GetEngineRPM() / (self:GetMaxRPM() or 8000)
        end

        self.rpm = Lerp(0.15, self.rpm, targetRPM)
        self:SetPoseParameter("vehicle_tacho", self.rpm)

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
		
            [-1] = 1.4,
            [0] = 0,
            [1] = 1.4,
            [2] = 0.9,
            [3] = 0.6,
            [4] = 0.5,
            [5] = 0.4,
            [6] = 0.25
        }
    end

    function ENT:CreateFeatures()

        self.engineBrakeTorque = 600
		
        self:SetSuspensionLength( 10 )
        self:SetSpringStrength( 700 )
        self:SetSpringDamper( 3000 )


        self:SetDifferentialRatio( 2 ) 
        self:SetTransmissionEfficiency( 0.75 )
        self:SetPowerDistribution( -0.9 )
        self:SetBrakePower( 4000 )

        self:SetMinRPMTorque( 3200 )
        self:SetMaxRPMTorque( 4000 )
        self:SetMinRPM( 2000 ) 
        self:SetMaxRPM( 12000 ) 

        self:SetMaxSteerAngle( 40 )
        self:SetSteerConeChangeRate( 5 )
        self:SetSteerConeMaxSpeed( 800 )
        self:SetSteerConeMaxAngle( 0.30 )
		self:SetCounterSteer ( 0.2 )

        self:SetForwardTractionMax( 4000 )
        self:SetSideTractionMultiplier( 45 )
        self:SetSideTractionMaxAng( 40 )
        self:SetSideTractionMax( 4000 )
        self:SetSideTractionMin( 2500 )
		
		self:SetTurboCharged( false )
		self:SetFastTransmission( false )   

        self:CreateSeat( Vector( -15,17,-8 ), Angle( 0, -90, 0 ), Vector( 20.0,80,50 ), true )
        self:CreateSeat( Vector( 2,-17,-8 ), Angle( 0, -90, 18 ), Vector( 20.0,-80,50 ), true )   

        self:CreateWheel( Vector(59.2985,34.9455,3 ), {
            model = "models/dodge/wheel_stealth96.mdl",
            modelAngle = Angle( 0, 0, 0 ),
            modelScale = Vector( 1.14, 0.5, 1.14 ),
           useModelSize = false,
            steerMultiplier = 1,
            radius = 17
        } )

        self:CreateWheel( Vector(59.2985,-34.9455,3 ), {
            model = "models/dodge/wheel_stealth96.mdl",
            modelAngle = Angle( 0, -180, 0 ),
            modelScale = Vector( 1.14, 0.5, 1.14 ),
           useModelSize = false,
            steerMultiplier = 1,
            radius = 17
        } )

        self:CreateWheel( Vector(-58.2169,36.7012,4 ), {
            model = "models/dodge/wheel_stealth96.mdl",
            modelAngle = Angle( 0, 0, 0 ),
            modelScale = Vector( 1.14, 0.5, 1.14 ),
           useModelSize = false,
            radius = 17
        } )

        self:CreateWheel( Vector(-58.2169,-36.7012,4 ), {
            model = "models/dodge/wheel_stealth96.mdl",
            modelAngle = Angle( 0, -180, 0 ),
            modelScale = Vector( 1.14, 0.5, 1.14 ),
           useModelSize = false,
            radius = 17
        } )        

    end
end

function ENT:GetSpawnColor()
    return Color( 255, 255, 255 )
end


