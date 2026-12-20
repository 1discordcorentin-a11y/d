-- oink.industries
-- lua source: lua/entities/daytona69.lua
AddCSLuaFile()

ENT.Type = "anim"
ENT.Base = "base_glide_car" 
ENT.PrintName = "Dodge Charger Daytona HEMI"
ENT.GlideCategory = "Dodge"
ENT.ChassisModel = "models/dodge/daytona69.mdl"
ENT.ExplosionGibs = { "models/dodge/daytona69.mdl" }
ENT.Author = "Turn 10"
ENT.IconOverride = "materials/entities/daytona69.png"
if CLIENT then
    ENT.HornSound = "glide/horns/car_horn_med_3.wav"
    ENT.CameraOffset = Vector( -205, 0, 40 )
    ENT.CameraAngleOffset = Angle( 5, 0, 0 )
    ENT.ExhaustAlpha = 20
    ENT.ExhaustOffsets = {
        { pos = Vector(-121.961,17.0245,-5.02093), scale = 2 },
        { pos = Vector(-121.961,-17.0245,-5.02093), scale = 2 },
    }
    ENT.EngineSmokeStrips = {
        { offset = Vector( 51, 0, 16 ), angle = Angle( -20, 0, 0 ), width = 35 },
    }

    ENT.EngineFireOffsets = {
        { offset = Vector( 51, 0, 16 ), angle = Angle( 0, 90, 0 ) }, 
    }

    ENT.Headlights = {
        { offset = Vector( 128,25,1 ) },
        { offset = Vector( 128,-25,1 ) },
    }

    ENT.LightSprites = {
-- reverse lights
	{ type = "reverse", offset = Vector(-123.565,16.4151,0.771428), dir = Vector( -1, 0, 0 ), color = Color(255,255,255), size = 10},   
	{ type = "reverse", offset = Vector(-123.565,-16.4151,0.771428), dir = Vector( -1, 0, 0 ), color = Color(255,255,255), size = 10},
-- brake lights 
	{ type = "brake", offset = Vector(-123.043,26.5509,13.3242), dir = Vector( -1, 0, 0 ), color = Color(255,0,0), size = 10},   
	{ type = "brake", offset = Vector(-123.043,20.3531,13.3242), dir = Vector( -1, 0, 0 ), color = Color(255,0,0), size = 10},
	{ type = "brake", offset = Vector(-123.043,10.3791,13.3242), dir = Vector( -1, 0, 0 ), color = Color(255,0,0), size = 10},   
	{ type = "brake", offset = Vector(-123.043,-26.5509,13.3242), dir = Vector( -1, 0, 0 ), color = Color(255,0,0), size = 10},   
	{ type = "brake", offset = Vector(-123.043,-20.3531,13.3242), dir = Vector( -1, 0, 0 ), color = Color(255,0,0), size = 10},
	{ type = "brake", offset = Vector(-123.043,-10.3791,13.3242), dir = Vector( -1, 0, 0 ), color = Color(255,0,0), size = 10},   	
-- rear lights 
	{ type = "taillight", offset = Vector(-123.043,26.5509,13.3242), dir = Vector( -1, 0, 0 ), color = Color(255,0,0), size = 10},   
	{ type = "taillight", offset = Vector(-123.043,20.3531,13.3242), dir = Vector( -1, 0, 0 ), color = Color(255,0,0), size = 10},
	{ type = "taillight", offset = Vector(-123.043,10.3791,13.3242), dir = Vector( -1, 0, 0 ), color = Color(255,0,0), size = 10},   
	{ type = "taillight", offset = Vector(-123.043,-26.5509,13.3242), dir = Vector( -1, 0, 0 ), color = Color(255,0,0), size = 10},   
	{ type = "taillight", offset = Vector(-123.043,-20.3531,13.3242), dir = Vector( -1, 0, 0 ), color = Color(255,0,0), size = 10},
	{ type = "taillight", offset = Vector(-123.043,-10.3791,13.3242), dir = Vector( -1, 0, 0 ), color = Color(255,0,0), size = 10},   
-- headlights		
	--low
        { type = "headlight", offset = Vector(122.757,26.2908,8.72345), dir = Vector( 1, 0, 0 ), size = 20, beamType = "low" },
        { type = "headlight", offset = Vector(122.757,18.7511,8.72345), dir = Vector( 1, 0, 0 ), size = 20, beamType = "low"  },
        { type = "headlight", offset = Vector(122.757,-26.2908,8.72345), dir = Vector( 1, 0, 0 ), size = 20, beamType = "low" },
        { type = "headlight", offset = Vector(122.757,-18.7511,8.72345), dir = Vector( 1, 0, 0 ), size = 20, beamType = "low"  },	
	--high	
        { type = "headlight", offset = Vector(122.757,26.2908,8.72345), dir = Vector( 1, 0, 0 ), size = 25, beamType = "high"   },
        { type = "headlight", offset = Vector(122.757,18.7511,8.72345), dir = Vector( 1, 0, 0 ), size = 25, beamType = "high"   },	
        { type = "headlight", offset = Vector(122.757,-26.2908,8.72345), dir = Vector( 1, 0, 0 ), size = 25, beamType = "high" },
        { type = "headlight", offset = Vector(122.757,-18.7511,8.72345), dir = Vector( 1, 0, 0 ), size = 25, beamType = "high"  },		
--signals
	{ type = "signal_left", offset = Vector(-102.697,32.4196,12.2605), dir = Vector( -1, 0, 0 ), color = Color(255,0,0), size = 10},   
	{ type = "signal_left", offset = Vector(-102.697,30.6495,12.2605), dir = Vector( -1, 0, 0 ), color = Color(255,0,0), size = 10},
	{ type = "signal_left", offset = Vector(-102.697,28.9546,12.2605), dir = Vector( -1, 0, 0 ), color = Color(255,0,0), size = 10},   
	{ type = "signal_right", offset = Vector(-102.697,-32.4196,12.2605), dir = Vector( -1, 0, 0 ), color = Color(255,0,0), size = 10},   
	{ type = "signal_right", offset = Vector(-102.697,-30.6495,12.2605), dir = Vector( -1, 0, 0 ), color = Color(255,0,0), size = 10},
	{ type = "signal_right", offset = Vector(-102.697,-28.9546,12.2605), dir = Vector( -1, 0, 0 ), color = Color(255,0,0), size = 10},   
	{ type = "signal_left", offset = Vector(92.96,17.4289,7.8675), dir = Vector( 1, 0, 0 ), color = Color(255,93,0), size = 15},
	{ type = "signal_right", offset = Vector(92.96,-17.4289,7.8675), dir = Vector( 1, 0, 0 ), color = Color(255,93,0), size = 15},			
    }

    function ENT:OnCreateEngineStream( stream )
        stream.offset = Vector( 50, 0, 50 )
        stream:LoadPreset( "chalenger70" )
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

            [-1] = 1.5,
            [0] = 0,
            [1] = 2.1,
            [2] = 1.1,
            [3] = 0.55,
            [4] = 0.35,
        }
    end

    function ENT:CreateFeatures()
		
        self.engineBrakeTorque = 600
		
        self:SetSuspensionLength( 8 )
        self:SetSpringStrength( 800 )
        self:SetSpringDamper( 2500 )


        self:SetDifferentialRatio( 1.8 ) 
        self:SetTransmissionEfficiency( 0.9 )
        self:SetPowerDistribution( -0.9 )
        self:SetBrakePower( 4500 )

        self:SetMinRPMTorque( 3500 )
        self:SetMaxRPMTorque( 4000 )
        self:SetMinRPM( 1000 ) 
        self:SetMaxRPM( 16000 ) 

        self:SetMaxSteerAngle( 45 )
        self:SetSteerConeChangeRate( 6 )
        self:SetSteerConeMaxSpeed( 800 )
        self:SetSteerConeMaxAngle( 0.30 )
		self:SetCounterSteer ( 0.4 )

        self:SetForwardTractionMax( 5500 )
        self:SetSideTractionMultiplier( 50 )
        self:SetSideTractionMaxAng( 45 )
        self:SetSideTractionMax( 3500 )
        self:SetSideTractionMin( 2500 )
		
		self:SetTurboCharged( false )
		self:SetFastTransmission( false )

        self:CreateSeat( Vector( -13,18,-9 ), Angle( 0, -90, 0 ), Vector( 20.0,80,50 ), true )
        self:CreateSeat( Vector( 8,-18,-9 ), Angle( 0, -90, 18 ), Vector( 20.0,-80,50 ), true )   

        self:CreateWheel( Vector(65.3005,34.7166,-1 ), {
            model = "models/dodge/wheel_charger69.mdl",
            modelAngle = Angle( 0, 90, 0 ),
            modelScale = Vector( 1.0, 1.0, 1.0 ),
           useModelSize = false,
            steerMultiplier = 1,
            radius = 16
        } )

        self:CreateWheel( Vector(65.3005,-34.7166,-1 ), {
            model = "models/dodge/wheel_charger69.mdl",
            modelAngle = Angle( 0, -90, 0 ),
            modelScale = Vector( 1.0, 1.0, 1.0 ),
           useModelSize = false,
            steerMultiplier = 1,
            radius = 16
        } )

        self:CreateWheel( Vector(-66.8858,35.772,-1 ), {
            model = "models/dodge/wheel_charger69.mdl",
            modelAngle = Angle( 0, 90, 0 ),
            modelScale = Vector( 1.0, 1.0, 1.0 ),
           useModelSize = false,
            radius = 16
        } )

        self:CreateWheel( Vector(-66.8858,-35.772,-1 ), {
            model = "models/dodge/wheel_charger69.mdl",
            modelAngle = Angle( 0, -90, 0 ),
            modelScale = Vector( 1.0, 1.0, 1.0 ),
           useModelSize = false,
            radius = 16
        } )        

    end
end

function ENT:GetSpawnColor()
    return Color( 255, 255, 255 )
end


