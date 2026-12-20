-- oink.industries
-- lua source: lua/entities/ls_brute_chieftain_police.lua
AddCSLuaFile()

ENT.Type = "anim"
ENT.Base = "base_glide_car" 
ENT.PrintName = "Brute Chieftain Police"
ENT.GlideCategory = "Los Santos - Emergency"
ENT.ChassisModel = "models/glide/gtav/brute_chieftain/brute_chieftain_police.mdl"
ENT.ExplosionGibs = { "models/glide/gtav/brute_chieftain/brute_chieftain_police.mdl" }
ENT.Author = "Exidnost, Rockstar Games, 11john11, Pieske"
ENT.IconOverride = "gui/gtav/Brute Chieftain Police.png"
ENT.CanSwitchSiren = true
if CLIENT then
    ENT.CameraOffset = Vector( -400, 0, 100 )
    ENT.CameraAngleOffset = Angle( 5, 0, 0 )
    ENT.ExhaustAlpha = 50
    ENT.ExhaustOffsets = {
        { pos = Vector( -128,36,-2 ), angle = Angle( -15, -45, 0 ), scale = 2 },
    }
    ENT.EngineSmokeStrips = {
        { offset = Vector( 123, 0, 27 ), angle = Angle( -20, 0, 0 ), width = 50 },
    }

    ENT.EngineFireOffsets = {
        { offset = Vector( 123, 0, 27 ), angle = Angle( 0, 90, 0 ) }, 
    }

    ENT.Headlights = {
        { offset = Vector( 113,37,34 ) },
        { offset = Vector( 113,-37,34 ) },
    }

    ENT.LightSprites = {
-- reverse lights
        { type = "reverse", offset = Vector( -137,41,28 ), dir = Vector( -1, 0, 0 ), size = 40, color = COLOR_REARLIGHT },
        { type = "reverse", offset = Vector( -137,-41,28 ), dir = Vector( -1, 0, 0 ), size = 40, color = COLOR_REARLIGHT },	
-- brake lights 
		{ type = "brake", offset = Vector( -137,41,35 ), dir = Vector( -1, 0, 0 ), color = COLOR_REARLIGHT, size = 50 },   
		{ type = "brake", offset = Vector( -137,-41,35 ), dir = Vector( -1, 0, 0 ), color = COLOR_REARLIGHT, size = 50},	
-- rear lights 
		{ type = "taillight", offset = Vector( -137,41,35 ), dir = Vector( -1, 0, 0 ), color = COLOR_REARLIGHT, size = 50 },   
		{ type = "taillight", offset = Vector( -137,-41,35 ), dir = Vector( -1, 0, 0 ), color = COLOR_REARLIGHT, size = 50},	
-- headlights		
	--low
        { type = "headlight", offset = Vector( 113,37,34 ), dir = Vector( 1, 0, 0 ), size = 30 },
        { type = "headlight", offset = Vector( 113,-37,34 ), dir = Vector( 1, 0, 0 ), size = 30  },	
        { type = "headlight", offset = Vector( 113,37,28 ), dir = Vector( 1, 0, 0 ), size = 30 },
        { type = "headlight", offset = Vector( 113,-37,28 ), dir = Vector( 1, 0, 0 ), size = 30  },	
	--high
        { type = "headlight", offset = Vector( 113,37,34 ), dir = Vector( 1, 0, 0 ), size = 40, beamType = "high"  },
        { type = "headlight", offset = Vector( 113,-37,34 ), dir = Vector( 1, 0, 0 ), size = 40, beamType = "high"   },				
        { type = "headlight", offset = Vector( 113,37,28 ), dir = Vector( 1, 0, 0 ), size = 40, beamType = "high"  },
        { type = "headlight", offset = Vector( 113,-37,28 ), dir = Vector( 1, 0, 0 ), size = 40, beamType = "high"   },				
-- turn signals			
		--front
		{ type = "signal_left", offset = Vector( 110,43,34 ), dir = Vector( 1, 1, 0 ), color = Glide.DEFAULT_TURN_SIGNAL_COLOR, size = 10 },
        { type = "signal_right", offset = Vector( 110,-43,34 ), dir = Vector( 1, -1, 0 ), color = Glide.DEFAULT_TURN_SIGNAL_COLOR, size = 10 },
		{ type = "signal_left", offset = Vector( 110,43,28 ), dir = Vector( 1, 1, 0 ), color = Glide.DEFAULT_TURN_SIGNAL_COLOR, size = 10 },
        { type = "signal_right", offset = Vector( 110,-43,28 ), dir = Vector( 1, -1, 0 ), color = Glide.DEFAULT_TURN_SIGNAL_COLOR, size = 10 },
		{ type = "signal_left", offset = Vector( 48,60,47 ), dir = Vector( 1, 1, 0 ), color = Glide.DEFAULT_TURN_SIGNAL_COLOR, size = 20 },
        { type = "signal_right", offset = Vector( 48,-60,47 ), dir = Vector( 1, -1, 0 ), color = Glide.DEFAULT_TURN_SIGNAL_COLOR, size = 20 },
		--rear
		{ type = "signal_left", offset = Vector( -137,41,30 ), dir = Vector( -1, 0, 0 ), color = Glide.DEFAULT_TURN_SIGNAL_COLOR, size = 20 },
        { type = "signal_right", offset = Vector( -137,-41,30 ), dir = Vector( -1, 0, 0 ), color = Glide.DEFAULT_TURN_SIGNAL_COLOR, size = 20 },
    }
    ENT.SirenLights = {
        -- (red) lights
        { offset = Vector( 17, 17, 85 ), time = 0.0, color = Glide.DEFAULT_SIREN_COLOR_A },
        { offset = Vector( 17, 17, 85 ), time = 0.25, color = Glide.DEFAULT_SIREN_COLOR_A },
        { offset = Vector( 20, 10, 85 ), time = 0.0, color = Glide.DEFAULT_SIREN_COLOR_A },
        { offset = Vector( 20, 10, 85 ), time = 0.25, color = Glide.DEFAULT_SIREN_COLOR_A },
        { offset = Vector( 24, 6, 85 ), time = 0.0, color = Glide.DEFAULT_SIREN_COLOR_A },
        { offset = Vector( 24, 6, 85 ), time = 0.25, color = Glide.DEFAULT_SIREN_COLOR_A },
        { offset = Vector( 29, 2, 85 ), time = 0.0, color = Glide.DEFAULT_SIREN_COLOR_A },
        { offset = Vector( 29, 2, 85 ), time = 0.25, color = Glide.DEFAULT_SIREN_COLOR_A },
		
		
        { offset = Vector( 30.5, 3, 79 ), time = 0.0, dir = Vector( 1, 0, 0 ), color = Glide.DEFAULT_SIREN_COLOR_A },
        { offset = Vector( 30.5, 3, 79 ), time = 0.25, dir = Vector( 1, 0, 0 ), color = Glide.DEFAULT_SIREN_COLOR_A },
        { offset = Vector( 30, 10, 79 ), time = 0.0, dir = Vector( 1, 0, 0 ), color = Glide.DEFAULT_SIREN_COLOR_A },
        { offset = Vector( 30, 10, 79 ), time = 0.25, dir = Vector( 1, 0, 0 ), color = Glide.DEFAULT_SIREN_COLOR_A },
        { offset = Vector( 29, 17, 79 ), time = 0.0, dir = Vector( 1, 0, 0 ), color = Glide.DEFAULT_SIREN_COLOR_A },
        { offset = Vector( 29, 17, 79 ), time = 0.25, dir = Vector( 1, 0, 0 ), color = Glide.DEFAULT_SIREN_COLOR_A },
        { offset = Vector( 28, 24, 79 ), time = 0.0, dir = Vector( 1, 0, 0 ), color = Glide.DEFAULT_SIREN_COLOR_A },
        { offset = Vector( 28, 24, 79 ), time = 0.25, dir = Vector( 1, 0, 0 ), color = Glide.DEFAULT_SIREN_COLOR_A },

        { offset = Vector( 127, 12, 33 ), time = 0.0, dir = Vector( 1, 0, 0 ), color = Glide.DEFAULT_SIREN_COLOR_A },
        { offset = Vector( 127, 12, 33 ), time = 0.25, dir = Vector( 1, 0, 0 ), color = Glide.DEFAULT_SIREN_COLOR_A },

        { offset = Vector( -94, 46, 77 ), time = 0.0, dir = Vector( 0, 1, 0 ), color = Glide.DEFAULT_SIREN_COLOR_A },
        { offset = Vector( -94, 46, 77 ), time = 0.25, dir = Vector( 0, 1, 0 ), color = Glide.DEFAULT_SIREN_COLOR_A },
        { offset = Vector( -94, -46, 77 ), time = 0.0, dir = Vector( 0, -1, 0 ), color = Glide.DEFAULT_SIREN_COLOR_A },
        { offset = Vector( -94, -46, 77 ), time = 0.25, dir = Vector( 0, -1, 0 ), color = Glide.DEFAULT_SIREN_COLOR_A },

        { offset = Vector( -140, 24, 79 ), time = 0.0, dir = Vector( -1, 0, 0 ), color = Glide.DEFAULT_TURN_SIGNAL_COLOR },
        { offset = Vector( -140, 24, 79 ), time = 0.25, dir = Vector( -1, 0, 0 ), color = Glide.DEFAULT_TURN_SIGNAL_COLOR },

        -- (blue) lights
        { offset = Vector( 17, -17, 85 ), time = 0.5, color = Glide.DEFAULT_SIREN_COLOR_B },
        { offset = Vector( 17, -17, 85 ), time = 0.75, color = Glide.DEFAULT_SIREN_COLOR_B },
        { offset = Vector( 20, -10, 85 ), time = 0.5, color = Glide.DEFAULT_SIREN_COLOR_B },
        { offset = Vector( 20, -10, 85 ), time = 0.75, color = Glide.DEFAULT_SIREN_COLOR_B },
        { offset = Vector( 24, -6, 85 ), time = 0.5, color = Glide.DEFAULT_SIREN_COLOR_B },
        { offset = Vector( 24, -6, 85 ), time = 0.75, color = Glide.DEFAULT_SIREN_COLOR_B },
        { offset = Vector( 29, -2, 85 ), time = 0.5, color = Glide.DEFAULT_SIREN_COLOR_B },
        { offset = Vector( 29, -2, 85 ), time = 0.75, color = Glide.DEFAULT_SIREN_COLOR_B },

		
        { offset = Vector( 30.5, -3, 79 ), time = 0.5, dir = Vector( 1, 0, 0 ), color = Glide.DEFAULT_SIREN_COLOR_B },
        { offset = Vector( 30.5, -3, 79 ), time = 0.75, dir = Vector( 1, 0, 0 ), color = Glide.DEFAULT_SIREN_COLOR_B },
        { offset = Vector( 30, -10, 79 ), time = 0.5, dir = Vector( 1, 0, 0 ), color = Glide.DEFAULT_SIREN_COLOR_B },
        { offset = Vector( 30, -10, 79 ), time = 0.75, dir = Vector( 1, 0, 0 ), color = Glide.DEFAULT_SIREN_COLOR_B },
        { offset = Vector( 29, -17, 79 ), time = 0.5, dir = Vector( 1, 0, 0 ), color = Glide.DEFAULT_SIREN_COLOR_B },
        { offset = Vector( 29, -17, 79 ), time = 0.75, dir = Vector( 1, 0, 0 ), color = Glide.DEFAULT_SIREN_COLOR_B },
        { offset = Vector( 28, -24, 79 ), time = 0.5, dir = Vector( 1, 0, 0 ), color = Glide.DEFAULT_SIREN_COLOR_B },
        { offset = Vector( 28, -24, 79 ), time = 0.75, dir = Vector( 1, 0, 0 ), color = Glide.DEFAULT_SIREN_COLOR_B },

        { offset = Vector( 127, -12, 33 ), time = 0.5, dir = Vector( 1, 0, 0 ), color = Glide.DEFAULT_SIREN_COLOR_B },
        { offset = Vector( 127, -12, 33 ), time = 0.75, dir = Vector( 1, 0, 0 ), color = Glide.DEFAULT_SIREN_COLOR_B },

        { offset = Vector( -10, 46, 77 ), time = 0.5, dir = Vector( 0, 1, 0 ), color = Glide.DEFAULT_SIREN_COLOR_B },
        { offset = Vector( -10, 46, 77 ), time = 0.75, dir = Vector( 0, 1, 0 ), color = Glide.DEFAULT_SIREN_COLOR_B },
        { offset = Vector( -10, -46, 77 ), time = 0.5, dir = Vector( 0, -1, 0 ), color = Glide.DEFAULT_SIREN_COLOR_B },
        { offset = Vector( -10, -46, 77 ), time = 0.75, dir = Vector( 0, -1, 0 ), color = Glide.DEFAULT_SIREN_COLOR_B },

        { offset = Vector( -140, -24, 79 ), time = 0.5, dir = Vector( -1, 0, 0 ), color = Glide.DEFAULT_SIREN_COLOR_B },
        { offset = Vector( -140, -24, 79 ), time = 0.75, dir = Vector( -1, 0, 0 ), color = Glide.DEFAULT_SIREN_COLOR_B },

        -- (white) lights
        { offset = Vector( -19, 46, 77 ), time = 0.5, dir = Vector( 0, 1, 0 ), color = Glide.DEFAULT_SIREN_COLOR_W },
        { offset = Vector( -19, 46, 77 ), time = 0.75, dir = Vector( 0, 1, 0 ), color = Glide.DEFAULT_SIREN_COLOR_W },
        { offset = Vector( -19, -46, 77 ), time = 0.5, dir = Vector( 0, -1, 0 ), color = Glide.DEFAULT_SIREN_COLOR_W },
        { offset = Vector( -19, -46, 77 ), time = 0.75, dir = Vector( 0, -1, 0 ), color = Glide.DEFAULT_SIREN_COLOR_W },

        { offset = Vector( -86, 46, 77 ), time = 0.0, dir = Vector( 0, 1, 0 ), color = Glide.DEFAULT_SIREN_COLOR_W },
        { offset = Vector( -86, 46, 77 ), time = 0.25, dir = Vector( 0, 1, 0 ), color = Glide.DEFAULT_SIREN_COLOR_W },
        { offset = Vector( -86, -46, 77 ), time = 0.0, dir = Vector( 0, -1, 0 ), color = Glide.DEFAULT_SIREN_COLOR_W },
        { offset = Vector( -86, -46, 77 ), time = 0.25, dir = Vector( 0, -1, 0 ), color = Glide.DEFAULT_SIREN_COLOR_W },


        { bodygroup = 6, time = 0.5 },
        { bodygroup = 6, time = 0.75 },
        { bodygroup = 7, time = 0.0 },
        { bodygroup = 7, time = 0.25 },
		}
    function ENT:OnCreateEngineStream( stream )
        stream.offset = Vector( 50, 0, 50 )
        stream:LoadPreset( "hauler" )
    end
end

if SERVER then

    function ENT:InitializePhysics()
        self:SetSolid( SOLID_VPHYSICS )
        self:SetMoveType( MOVETYPE_VPHYSICS )
        self:PhysicsInit( SOLID_VPHYSICS, Vector( 5, 0, 5 ) )
    end
    ENT.LightBodygroups = {
        { type = "headlight", bodyGroupId = 1, subModelId = 1 },
        { type = "brake_or_taillight", bodyGroupId = 2, subModelId = 1 },
        { type = "signal_right", bodyGroupId = 3, subModelId = 1 },
        { type = "signal_left", bodyGroupId = 4, subModelId = 1 },
        { type = "reverse", bodyGroupId = 5, subModelId = 1 },
    }

    ENT.SpawnPositionOffset = Vector( 0, 0, 20 )
    ENT.ChassisMass = 2500
    ENT.IsHeavyVehicle = false
    ENT.BurnoutForce = 30
    ENT.UnflipForce = 50
    ENT.AirControlForce = Vector( 0.5, 0.3, 0.5 )
    ENT.AirMaxAngularVelocity = Vector( 50, 100, 50 )

    function ENT:GetGears()
        return {
            [-1] = 1.4,
            [0] = 0,
            [1] = 1.3,
            [2] = 0.8,
            [3] = 0.7,
            [4] = 0.6,
            [5] = 0.5,
            [6] = 0.2
        }
    end

    function ENT:CreateFeatures()
		self:SetColor( Color( 45, 45, 45, 255 ) )

        self.engineBrakeTorque = 600
		
        self:SetSuspensionLength( 15 )
        self:SetSpringStrength( 800 )
        self:SetSpringDamper( 2500 )


        self:SetDifferentialRatio( 2 ) 
        self:SetTransmissionEfficiency( 0.75 )
        self:SetPowerDistribution( -0.9 )
        self:SetBrakePower( 4500 )

        self:SetMinRPMTorque( 2800 )
        self:SetMaxRPMTorque( 3600 )
        self:SetMinRPM( 2000 ) 
        self:SetMaxRPM( 16000 ) 

        self:SetMaxSteerAngle( 40 )
        self:SetSteerConeChangeRate( 5 )
        self:SetSteerConeMaxSpeed( 800 )
        self:SetSteerConeMaxAngle( 0.30 )
		self:SetCounterSteer ( 0.2 )

        self:SetForwardTractionMax( 5000 )
        self:SetSideTractionMultiplier( 35 )
        self:SetSideTractionMaxAng( 40 )
        self:SetSideTractionMax( 3800 )
        self:SetSideTractionMin( 2400 )
		
		self:SetTurboCharged( false )
		self:SetFastTransmission( false ) 

        self:CreateSeat( Vector( -4,21,21 ), Angle( 0, -90, 0 ), Vector( 20.0,80,50 ), true )
		
        self:CreateSeat( Vector( 17, -23, 27 ), Angle( 0, -90, 18 ), Vector( 20.0,-80,50 ), true )       
		self:CreateSeat( Vector( -24, -23, 27 ), Angle( 0, -90, 18 ), Vector( -38.0,-80,50 ), true )
		self:CreateSeat( Vector( -24, 23, 27 ), Angle( 0, -90, 18 ), Vector( -38.0,80,50  ), true )

		self:CreateSeat( Vector( -70, -33, 29 ), Angle( 0, 0, 8 ), Vector( -180.0,-20,50 ), true )
		self:CreateSeat( Vector( -70, 33, 29 ), Angle( 0, 180, 8 ), Vector( -180.0,20,50  ), true )
		self:CreateSeat( Vector( -110, -33, 29 ), Angle( 0, 0, 8 ), Vector( -180.0,-20,50 ), true )
		self:CreateSeat( Vector( -110, 33, 29 ), Angle( 0, 180, 8 ), Vector( -180.0,20,50  ), true )

        self:CreateWheel( Vector( 81,42,9 ), {
            model = "models/glide/gtav/brute_chieftain/brute_chieftain_wheel.mdl",
            modelAngle = Angle( 0, 0, 0 ),
           useModelSize = true,
            steerMultiplier = 1,
        } )

        self:CreateWheel( Vector( 81,-42,9 ), {
            model = "models/glide/gtav/brute_chieftain/brute_chieftain_wheel.mdl",
            modelAngle = Angle( 0, 180, 0 ),
           useModelSize = true,
            steerMultiplier = 1,
        } )

        self:CreateWheel( Vector( -68,46,9 ), {
            model = "models/glide/gtav/brute_chieftain/brute_chieftain_wheel_1.mdl",
            modelAngle = Angle( 0, 0, 0 ),
           useModelSize = true,
        } )

        self:CreateWheel( Vector(-68,-46,9 ), {
            model = "models/glide/gtav/brute_chieftain/brute_chieftain_wheel_1.mdl",
            modelAngle = Angle( 0, 180, 0 ),
           useModelSize = true,
        } )        

    end
	
end


