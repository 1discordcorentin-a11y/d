-- oink.industries
-- lua source: lua/entities/srt4.lua
AddCSLuaFile()

ENT.Type = "anim"
ENT.Base = "base_glide_car" 
ENT.PrintName = "Dodge SRT-4 ACR"
ENT.GlideCategory = "Dodge"
ENT.ChassisModel = "models/dodge/srt4.mdl"
ENT.ExplosionGibs = { "models/dodge/srt4.mdl" }
ENT.Author = "Turn 10"
ENT.IconOverride = "materials/entities/srt4.png"
if CLIENT then
    ENT.HornSound = "glide/horns/car_horn_med_3.wav"
    ENT.CameraOffset = Vector( -205, 0, 45 )
    ENT.CameraAngleOffset = Angle( 6, 0, 0 )
    ENT.ExhaustAlpha = 20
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
        { type = "reverse", offset = Vector(-95.0718,29.3023,24.813), dir = Vector( -1, 0, 0 ), size = 15,color = Color(255,255,255,255) },
        { type = "reverse", offset = Vector(-95.0718,-29.3023,24.813), dir = Vector( -1, 0, 0 ), size = 15,color = Color(255,255,255,255) },	
-- brake lights 
	{ type = "brake", offset = Vector(-96.0931,29.3372,21.5014), dir = Vector( -1, 0, 0 ), color = Color(255,0,0), size = 25},   
	{ type = "brake", offset = Vector(-96.0931,-29.3372,21.5014), dir = Vector( -1, 0, 0 ), color = Color(255,0,0), size = 25},
-- rear lights 
	{ type = "taillight", offset = Vector(-96.0931,29.3372,21.5014), dir = Vector( -1, 0, 0 ), color = Color(255,0,0), size = 25},   
	{ type = "taillight", offset = Vector(-96.0931,-29.3372,21.5014), dir = Vector( -1, 0, 0 ), color = Color(255,0,0), size = 25},
-- headlights		
	--low
        { type = "headlight", offset = Vector(90.397,28.1186,13.4301),color = Color(208,249,255), dir = Vector( 1, 0, 0 ), size = 20, beamType = "low" },
        { type = "headlight", offset = Vector(90.397,-28.1186,13.4301),color = Color(208,249,255), dir = Vector( 1, 0, 0 ), size = 20, beamType = "low"  },
        { type = "headlight", offset = Vector(90.397,28.1186,13.4301),color = Color(208,249,255), dir = Vector( 1, 0, 0 ), size = 20, beamType = "low" },
        { type = "headlight", offset = Vector(90.397,-28.1186,13.4301),color = Color(208,249,255), dir = Vector( 1, 0, 0 ), size = 20, beamType = "low"  },	
	--high	
        { type = "headlight", offset = Vector(90.397,28.1186,13.4301),color = Color(208,249,255), dir = Vector( 1, 0, 0 ), size = 25, beamType = "high"   },
        { type = "headlight", offset = Vector(90.397,-28.1186,13.4301),color = Color(208,249,255), dir = Vector( 1, 0, 0 ), size = 25, beamType = "high"   },	
        { type = "headlight", offset = Vector(90.397,28.1186,13.4301),color = Color(208,249,255), dir = Vector( 1, 0, 0 ), size = 25, beamType = "high" },
        { type = "headlight", offset = Vector(90.397,-28.1186,13.4301),color = Color(208,249,255), dir = Vector( 1, 0, 0 ), size = 25, beamType = "high"  },		
--signals
	{ type = "signal_left", offset = Vector(-96.0931,29.3372,21.5014), dir = Vector( -1, 0, 0 ), color = Color(255,0,0), size = 25 },
        { type = "signal_right", offset = Vector(-96.0931,-29.3372,21.5014), dir = Vector( -1, 0, 0 ), color = Color(255,0,0), size = 25 },
	{ type = "signal_left", offset = Vector(94.4414,23.8242,10.6842), dir = Vector( 1, 0, 0 ), color = Color(255,93,0), size = 15 },
        { type = "signal_right", offset = Vector(94.4414,-23.8242,10.6842), dir = Vector( 1, 0, 0 ), color = Color(255,93,0), size = 15 },			
    }

    function ENT:OnCreateEngineStream( stream )
        stream.offset = Vector( 50, 0, 50 )
        stream:LoadPreset( "srt4" )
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
            [1] = 1.6,
            [2] = 1.0,
            [3] = 0.7,
            [4] = 0.4,
            [5] = 0.1,
        }
    end

    function ENT:CreateFeatures()

        self.engineBrakeTorque = 600
		
        self:SetSuspensionLength( 8 )
        self:SetSpringStrength( 600 )
        self:SetSpringDamper( 2500 )


        self:SetDifferentialRatio( 2 ) 
        self:SetTransmissionEfficiency( 0.75 )
        self:SetPowerDistribution( 0.4 )
        self:SetBrakePower( 4000 )

        self:SetMinRPMTorque( 2600 )
        self:SetMaxRPMTorque( 3500 )
        self:SetMinRPM( 2000 ) 
        self:SetMaxRPM( 15000 ) 

        self:SetMaxSteerAngle( 40 )
        self:SetSteerConeChangeRate( 5 )
        self:SetSteerConeMaxSpeed( 800 )
        self:SetSteerConeMaxAngle( 0.30 )
		self:SetCounterSteer ( 0.2 )

        self:SetForwardTractionMax( 3600 )
        self:SetSideTractionMultiplier( 35 )
        self:SetSideTractionMaxAng( 40 )
        self:SetSideTractionMax( 3800 )
        self:SetSideTractionMin( 2400 )
		
		self:SetTurboCharged( true )
		self:SetFastTransmission( false )   

        self:CreateSeat( Vector( -15,17,-3 ), Angle( 0, -90, 0 ), Vector( 20.0,80,50 ), true )
        self:CreateSeat( Vector( 2,-17,-3 ), Angle( 0, -90, 18 ), Vector( 20.0,-80,50 ), true )   

        self:CreateWheel( Vector(62.114,33.3289,-1 ), {
            model = "models/bbs/wheel_bbs3.mdl",
            modelAngle = Angle( 90, 90, 0 ),
            modelScale = Vector( 1.29, 1.0, 1.0 ),
           useModelSize = false,
            steerMultiplier = 1,
            radius = 15
        } )

        self:CreateWheel( Vector(62.114,-33.3289,-1 ), {
            model = "models/bbs/wheel_bbs3.mdl",
            modelAngle = Angle( 90, -90, 0 ),
            modelScale = Vector( 1.29, 1.0, 1.0 ),
           useModelSize = false,
            steerMultiplier = 1,
            radius = 15
        } )

        self:CreateWheel( Vector(-62.1724,33.3289,1 ), {
            model = "models/bbs/wheel_bbs3.mdl",
            modelAngle = Angle( 90, 90, 0 ),
            modelScale = Vector( 1.29, 1.0, 1.0 ),
           useModelSize = false,
            radius = 15
        } )

        self:CreateWheel( Vector(-62.1724,-33.3289,1 ), {
            model = "models/bbs/wheel_bbs3.mdl",
            modelAngle = Angle( 90, -90, 0 ),
            modelScale = Vector( 1.29, 1.0, 1.0 ),
           useModelSize = false,
            radius = 15
        } )        

    end
end

function ENT:GetSpawnColor()
    return Color( 255, 255, 255 )
end


