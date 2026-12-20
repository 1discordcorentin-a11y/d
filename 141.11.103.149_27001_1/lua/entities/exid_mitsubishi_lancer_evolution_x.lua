-- oink.industries
-- lua source: lua/entities/exid_mitsubishi_lancer_evolution_x.lua
AddCSLuaFile()

ENT.Type = "anim"
ENT.Base = "base_glide_car" 
ENT.PrintName = "Mitsubishi Lancer Evolution X (FQ400)"
ENT.GlideCategory = "Exidnost - Sports"
ENT.ChassisModel = "models/glide/exid/mitsubishi_lancer_evolution_x.mdl"
ENT.ExplosionGibs = { "models/glide/exid/mitsubishi_lancer_evolution_x.mdl" }
ENT.Author = "temich, Exidnost"
ENT.IconOverride = "gui/glide/exid/mitsubishi_lancer_evolution_x.png"
function ENT:GetFirstPersonOffset( _, localEyePos )
    localEyePos[3] = localEyePos[3] + 7
    return localEyePos
end
if CLIENT then
    Glide.AddSoundSet( "Glide.SportsExhaust.ExhaustPop", 75, 95, 105, {
        "glide_experiments/sports_exhaust/exhaust_pop_1.wav",
        "glide_experiments/sports_exhaust/exhaust_pop_2.wav",
        "glide_experiments/sports_exhaust/exhaust_pop_3.wav",
        "glide_experiments/sports_exhaust/exhaust_pop_4.wav",
        "glide_experiments/sports_exhaust/exhaust_pop_5.wav",
        "glide_experiments/sports_exhaust/exhaust_pop_6.wav",
    } )
    ENT.ExhaustPopSound = "Glide.SportsExhaust.ExhaustPop"
    ENT.HornSound = "glide/horns/car_horn_med_2.wav"
    ENT.StartSound = "left4dead/vehicles/vic_ignition_start.wav"
    ENT.StoppedSound = "left4dead/vehicles/vic_stop.wav"
    ENT.CameraOffset = Vector( -250, 0, 60 )
    ENT.CameraAngleOffset = Angle( 5, 0, 0 )
    ENT.ExhaustAlpha = 20
    ENT.ExhaustOffsets = {
        { pos = Vector( -93, 0, -7 ), scale = 2 },
	}
    ENT.EngineSmokeStrips = {
        { offset = Vector( 109, 0, 8 ), angle = Angle( -20, 0, 0 ), width = 35 },
    }

    ENT.EngineFireOffsets = {
        { offset = Vector( 109, 0, 8 ), angle = Angle( 0, 0, 0 ), scale = 1 }, 
    }

    ENT.Headlights = {
        { offset = Vector( 94, 27, 10 ) },
        { offset = Vector( 94, -27, 10 ) },
    }

    ENT.LightSprites = {
-- reverse lights
        { type = "reverse", offset = Vector( -92,19,21 ), dir = Vector( -1, 0, 0 ), size = 40, color = COLOR_REARLIGHT, spriteMaterial = Material( "models/glide/gtav/corona" ) },
        { type = "reverse", offset = Vector( -92,-19,21 ), dir = Vector( -1, 0, 0 ), size = 40, color = COLOR_REARLIGHT, spriteMaterial = Material( "models/glide/gtav/corona" ) },	
-- brake lights 
		{ type = "brake", offset = Vector( -91,23.5,22 ), dir = Vector( -1, 0, 0 ), color = COLOR_REARLIGHT, size = 40, spriteMaterial = Material( "models/glide/gtav/corona" ) },   
		{ type = "brake", offset = Vector( -91,-23.5,22 ), dir = Vector( -1, 0, 0 ), color = COLOR_REARLIGHT, size = 40, spriteMaterial = Material( "models/glide/gtav/corona" )},	
-- rear lights 
		{ type = "taillight", offset = Vector( -89,28,22.5 ), dir = Vector( -1, 0, 0 ), color = COLOR_REARLIGHT, size = 40, spriteMaterial = Material( "models/glide/gtav/corona" ) },   
		{ type = "taillight", offset = Vector( -89,-28,22.5 ), dir = Vector( -1, 0, 0 ), color = COLOR_REARLIGHT, size = 40, spriteMaterial = Material( "models/glide/gtav/corona" ) },	
-- headlights		
        { type = "headlight", offset = Vector( 94, 27, 10 ), dir = Vector( 1, 0, 0 ), size = 30, spriteMaterial = Material( "models/glide/gtav/corona" ) },
        { type = "headlight", offset = Vector( 94, -27, 10 ), dir = Vector( 1, 0, 0 ), size = 30, spriteMaterial = Material( "models/glide/gtav/corona" )  },	
        { type = "headlight", offset = Vector( 102, 22.5, 9.5 ), dir = Vector( 1, 0, 0 ), size = 20, spriteMaterial = Material( "models/glide/gtav/corona" ) },
        { type = "headlight", offset = Vector( 102, -22.5, 9.5 ), dir = Vector( 1, 0, 0 ), size = 20, spriteMaterial = Material( "models/glide/gtav/corona" )  },	
        { type = "headlight", offset = Vector( 93, 32, 10.5 ), dir = Vector( 1, 0, 0 ), size = 40, spriteMaterial = Material( "models/glide/gtav/corona" ) },
        { type = "headlight", offset = Vector( 93, -32, 10.5 ), dir = Vector( 1, 0, 0 ), size = 40, spriteMaterial = Material( "models/glide/gtav/corona" )  },	
	--high
        { type = "headlight", offset = Vector( 94, 27, 10 ), dir = Vector( 1, 0, 0 ), size = 30, beamType = "high", spriteMaterial = Material( "models/glide/gtav/corona" )  },
        { type = "headlight", offset = Vector( 94, -27, 10 ), dir = Vector( 1, 0, 0 ), size = 30, beamType = "high", spriteMaterial = Material( "models/glide/gtav/corona" )   },				
        { type = "headlight", offset = Vector( 102, 22.5, 9.5 ), dir = Vector( 1, 0, 0 ), size = 20, beamType = "high", spriteMaterial = Material( "models/glide/gtav/corona" )  },
        { type = "headlight", offset = Vector( 102, -22.5, 9.5 ), dir = Vector( 1, 0, 0 ), size = 20, beamType = "high", spriteMaterial = Material( "models/glide/gtav/corona" )   },				
        { type = "headlight", offset = Vector( 93, 32, 10.5 ), dir = Vector( 1, 0, 0 ), size = 40, beamType = "high", spriteMaterial = Material( "models/glide/gtav/corona" )  },
        { type = "headlight", offset = Vector( 93, -32, 10.5 ), dir = Vector( 1, 0, 0 ), size = 40, beamType = "high", spriteMaterial = Material( "models/glide/gtav/corona" )   },				
-- turn signals			
		--front
		{ type = "signal_left", offset = Vector( 88,37,11 ), dir = Vector( 1, 1, 0 ), color = Glide.DEFAULT_TURN_SIGNAL_COLOR, size = 30, spriteMaterial = Material( "models/glide/gtav/corona" ) },
        { type = "signal_right", offset = Vector( 88,-37,11 ), dir = Vector( 1, -1, 0 ), color = Glide.DEFAULT_TURN_SIGNAL_COLOR, size = 30, spriteMaterial = Material( "models/glide/gtav/corona" ) },
		--rear
		{ type = "signal_left", offset = Vector( -87,33,22 ), dir = Vector( -1, 1, 0 ), color = Glide.DEFAULT_TURN_SIGNAL_COLOR, size = 30, spriteMaterial = Material( "models/glide/gtav/corona" ) },
        { type = "signal_right", offset = Vector( -87,-33,22 ), dir = Vector( -1, -1, 0 ), color = Glide.DEFAULT_TURN_SIGNAL_COLOR, size = 30, spriteMaterial = Material( "models/glide/gtav/corona" ) },
    }

    function ENT:OnCreateEngineStream( stream )
        stream.offset = Vector( 50, 0, 50 )
        stream:LoadPreset( "experiment-monstrociti" )
    end
end

    function ENT:OnUpdateAnimations()

        if BaseClass and BaseClass.OnUpdateAnimations then
            BaseClass.OnUpdateAnimations(self)
        end

        -- === SPEEDOMETER ===
        local velocity = self:GetVelocity()
        local speed = velocity:Length()
        local targetSpeed = math.Clamp(speed / 5000, 0, 1)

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
	
    ENT.LightBodygroups = {
        { type = "headlight", bodyGroupId = 1, subModelId = 1 },
        { type = "headlight", bodyGroupId = 2, subModelId = 1 },
        { type = "brake", bodyGroupId = 3, subModelId = 1 },
        { type = "signal_right", bodyGroupId = 4, subModelId = 1 },
        { type = "signal_left", bodyGroupId = 5, subModelId = 1 },
        { type = "reverse", bodyGroupId = 6, subModelId = 1 },
    }
	
    ENT.SpawnPositionOffset = Vector( 0, 0, 30 )
    ENT.ChassisMass = 1000
    ENT.IsHeavyVehicle = false
    ENT.BurnoutForce = 40
    ENT.UnflipForce = 50
    ENT.AirControlForce = Vector( 0.5, 0.3, 0.5 )
    ENT.AirMaxAngularVelocity = Vector( 50, 100, 50 )

    function ENT:GetGears()
        return {

            [-1] = 1.5,
            [0] = 0,
            [1] = 1.7,
            [2] = 0.8,
            [3] = 0.55,
            [4] = 0.35,
            [5] = 0.25,
            [6] = 0.1
        }
    end

    function ENT:CreateFeatures()
        self:SetHeadlightColor( Vector( 1, 1, 1 ) )
		self:SetBodygroup(7, math.random(0, 1))
		
        self.engineBrakeTorque = 600
		
        self:SetSuspensionLength( 15 )
        self:SetSpringStrength( 600 )
        self:SetSpringDamper( 3000 )

        self:SetDifferentialRatio( 2.5 ) 
        self:SetTransmissionEfficiency( 0.9 )
        self:SetPowerDistribution( -0.01 )
        self:SetBrakePower( 4000 )

        self:SetMinRPMTorque( 4000 )
        self:SetMaxRPMTorque( 6000 )
        self:SetMinRPM( 2000 ) 
        self:SetMaxRPM( 14000 ) 

        self:SetMaxSteerAngle( 40 )
        self:SetSteerConeChangeRate( 4 )
        self:SetSteerConeMaxSpeed( 1000 )
        self:SetSteerConeMaxAngle( 0.25 )
		self:SetCounterSteer ( 0.5 )

        self:SetForwardTractionMax( 6000 )
        self:SetSideTractionMultiplier( 30 )
        self:SetSideTractionMaxAng( 30 )
        self:SetSideTractionMax( 4500 )
        self:SetSideTractionMin( 3000 )
		
		self:SetTurboCharged( false )
		self:SetFastTransmission( false ) 

        self:CreateSeat( Vector( -9,-16,-6 ), Angle( 0, -90, 0 ), Vector( 20.0,-80,50 ), true )
		
        self:CreateSeat( Vector( 5, 16, -4 ), Angle( 0, -90, 18 ), Vector( 20.0,80,50 ), true )       
		self:CreateSeat( Vector( -33,16,-4 ), Angle( 0, -90, 18 ), Vector( -38.0,-80,50 ), true )
		self:CreateSeat( Vector( -33,-16,-4 ), Angle( 0, -90, 18 ), Vector( -38.0,80,50  ), true )

        self:CreateWheel( Vector( 66,34.5,5 ), {
            model = "models/glide/exid/mitsubishi_lancer_evolution_x_wheel.mdl",
            modelAngle = Angle( 0, 0, 0 ),
            useModelSize = true,
            steerMultiplier = 1,
        } )

        self:CreateWheel( Vector( 66,-34.5,5 ), {
            model = "models/glide/exid/mitsubishi_lancer_evolution_x_wheel.mdl",
            modelAngle = Angle( 0, 180, 0 ),
            useModelSize = true,
            steerMultiplier = 1,
        } )

        self:CreateWheel( Vector( -54,34.5,5 ), {
            model = "models/glide/exid/mitsubishi_lancer_evolution_x_wheel.mdl",
            modelAngle = Angle( 0, 0, 0 ),
            useModelSize = true,
        } )

        self:CreateWheel( Vector( -54,-34.5,5 ), {
            model = "models/glide/exid/mitsubishi_lancer_evolution_x_wheel.mdl",
            modelAngle = Angle( 0, 180, 0 ),
            useModelSize = true,
        } )        
        self:ChangeWheelRadius( 15.5 )
    end
	
end


