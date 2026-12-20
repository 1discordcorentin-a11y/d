-- oink.industries
-- lua source: lua/entities/viper99.lua
AddCSLuaFile()

ENT.Type = "anim"
ENT.Base = "base_glide_car" 
ENT.PrintName = "Dodge Viper GTS ACR"
ENT.GlideCategory = "Dodge"
ENT.ChassisModel = "models/dodge/viper99.mdl"
ENT.ExplosionGibs = { "models/dodge/viper99.mdl" }
ENT.Author = "Turn 10"
ENT.IconOverride = "materials/entities/viper99.png"
if CLIENT then
    ENT.HornSound = "glide/horns/car_horn_med_3.wav"
    ENT.CameraOffset = Vector( -195, 0, 40 )
    ENT.CameraAngleOffset = Angle( 6, 0, 0 )
    ENT.ExhaustAlpha = 20
    ENT.ExhaustOffsets = {
        { pos = Vector(-101.09,3.35004,-2.23283),angle = Angle( 0, 0, 180 ), scale = 2 },
        { pos = Vector(-101.09,-3.35004,-2.23283),angle = Angle( 0, 0, 180 ), scale = 2 },
    }
    ENT.EngineSmokeStrips = {
        { offset = Vector( 51, 0, 16 ), angle = Angle( -20, 0, 0 ), width = 35 },
    }

    ENT.EngineFireOffsets = {
        { offset = Vector( 51, 0, 16 ), angle = Angle( 0, 90, 0 ) }, 
    }

    ENT.Headlights = {
        { offset = Vector( 114,25,8 ) },
        { offset = Vector( 114,-25,8 ) },
    }

    ENT.LightSprites = {
-- reverse lights
        { type = "reverse", offset = Vector(-99.7281,24.869,11.7087), dir = Vector( -1, 0, 0 ), size = 15,color = Color(255,255,255,255) },
        { type = "reverse", offset = Vector(-99.7281,-24.869,11.7087), dir = Vector( -1, 0, 0 ), size = 15,color = Color(255,255,255,255) },	
-- brake lights 
	{ type = "brake", offset = Vector(-94.7588,34.308,16.6387), dir = Vector( -1, 0, 0 ), color = Color(255,0,0), size = 20},   
	{ type = "brake", offset = Vector(-97.6031,29.8986,17.084), dir = Vector( -1, 0, 0 ), color = Color(255,0,0), size = 20},
	{ type = "brake", offset = Vector(-99.2257,25.0132,17.0116), dir = Vector( -1, 0, 0 ), color = Color(255,0,0), size = 20},
	{ type = "brake", offset = Vector(-94.7588,-34.308,16.6387), dir = Vector( -1, 0, 0 ), color = Color(255,0,0), size = 20},   
	{ type = "brake", offset = Vector(-97.6031,-29.8986,17.084), dir = Vector( -1, 0, 0 ), color = Color(255,0,0), size = 20},
	{ type = "brake", offset = Vector(-99.2257,-25.0132,17.0116), dir = Vector( -1, 0, 0 ), color = Color(255,0,0), size = 20},   
	{ type = "brake", offset = Vector(-100.942,0,24.5489), dir = Vector( -1, 0, 0 ), color = Color(255,0,0), size = 20},	
-- rear lights 
	{ type = "taillight", offset = Vector(-94.7588,34.308,16.6387), dir = Vector( -1, 0, 0 ), color = Color(255,0,0), size = 20},   
	{ type = "taillight", offset = Vector(-97.6031,29.8986,17.084), dir = Vector( -1, 0, 0 ), color = Color(255,0,0), size = 20},
	{ type = "taillight", offset = Vector(-99.2257,25.0132,17.0116), dir = Vector( -1, 0, 0 ), color = Color(255,0,0), size = 20},  
	{ type = "taillight", offset = Vector(-94.7588,-34.308,16.6387), dir = Vector( -1, 0, 0 ), color = Color(255,0,0), size = 20},   
	{ type = "taillight", offset = Vector(-97.6031,-29.8986,17.084), dir = Vector( -1, 0, 0 ), color = Color(255,0,0), size = 20},
	{ type = "taillight", offset = Vector(-99.2257,-25.0132,17.0116), dir = Vector( -1, 0, 0 ), color = Color(255,0,0), size = 20},  
-- headlights		
	--low
        { type = "headlight", offset = Vector(87.275,29.1157,15.2346), dir = Vector( 1, 0, 0 ), size = 20, beamType = "low" },
        { type = "headlight", offset = Vector(87.275,-29.1157,15.2346), dir = Vector( 1, 0, 0 ), size = 20, beamType = "low" },	
	--high	
        { type = "headlight", offset = Vector(87.275,29.1157,15.2346), dir = Vector( 1, 0, 0 ), size = 25, beamType = "high" },
        { type = "headlight", offset = Vector(87.275,-29.1157,15.2346), dir = Vector( 1, 0, 0 ), size = 25, beamType = "high" },			
--signals
	{ type = "signal_left", offset = Vector(84.7633,36.0269,15.2451), dir = Vector( 1, 0, 0 ), color = Color(255,93,0), size = 20 },
        { type = "signal_right", offset = Vector(84.7633,-36.0269,15.2451), dir = Vector( 1, 0, 0 ), color = Color(255,93,0), size = 20 },
	{ type = "signal_left", offset = Vector(-98.0998,30.3589,11.7068), dir = Vector( -1, 0, 0 ), color = Color(255,93,0), size = 20 },
        { type = "signal_right", offset = Vector(-98.0998,-30.3589,11.7068), dir = Vector( -1, 0, 0 ), color = Color(255,93,0), size = 20 },			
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
		
        self:SetSuspensionLength( 10 )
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
		
		self:SetTurboCharged( false )
		self:SetFastTransmission( false )   

        self:CreateSeat( Vector( -38,20,-9 ), Angle( 0, -90, 0 ), Vector( 20.0,80,50 ), true )
        self:CreateSeat( Vector( -20,-20,-9 ), Angle( 0, -90, 18 ), Vector( 20.0,-80,50 ), true )   

        self:CreateWheel( Vector(62.819,36.0771,5 ), {
            model = "models/dodge/wheel_viper99.mdl",
            modelAngle = Angle( 0, 0, 0 ),
            modelScale = Vector( 1.12, 0.4, 1.12 ),
           useModelSize = false,
            steerMultiplier = 1,
            radius = 17
        } )

        self:CreateWheel( Vector(62.819,-36.0771,5 ), {
            model = "models/dodge/wheel_viper99.mdl",
            modelAngle = Angle( 0, -180, 0 ),
            modelScale = Vector( 1.12, 0.4, 1.12 ),
           useModelSize = false,
            steerMultiplier = 1,
            radius = 17
        } )

        self:CreateWheel( Vector(-57.1172,37.1523,4 ), {
            model = "models/dodge/wheel_viper99.mdl",
            modelAngle = Angle( 0, 0, 0 ),
            modelScale = Vector( 1.12, 0.4, 1.12 ),
           useModelSize = false,
            radius = 18
        } )

        self:CreateWheel( Vector(-57.1172,-37.1523,4 ), {
            model = "models/dodge/wheel_viper99.mdl",
            modelAngle = Angle( 0, -180, 0 ),
            modelScale = Vector( 1.12, 0.4, 1.12 ),
           useModelSize = false,
            radius = 18
        } )        

    end
end

function ENT:GetSpawnColor()
    return Color( 255, 255, 255 )
end


