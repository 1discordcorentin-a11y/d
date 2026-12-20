-- oink.industries
-- lua source: lua/entities/vgr_2009_ford_f350_ambulance.lua
AddCSLuaFile()

ENT.Type = "anim"
ENT.Base = "base_glide_car" 
ENT.PrintName = "2009 Ford F-350 Ambulance VGR Healthcare"
ENT.GlideCategory = "VGR Productions - Healthcare"
ENT.ChassisModel = "models/vgr_productions/ford/ford_f350ambu09.mdl"
ENT.Author = "chip599XX"
ENT.CanSwitchSiren = true
if CLIENT then
    ENT.SirenLoopSound = "vgrproductions/2009_ford_f350_ambulance/van_ambulance_wail.wav"
    ENT.SirenLoopAltSound = "vgrproductions/2009_ford_f350_ambulance/van_ambulance_hilo.wav"
    ENT.SirenInterruptSound = ""
    ENT.HornSound = "vgrproductions/2009_ford_f350_ambulance/van_horn.wav"
    ENT.StartSound = "vgrproductions/2009_ford_f350_ambulance/van_ignition_start.wav"
    ENT.StoppedSound = "vgrproductions/2009_ford_f350_ambulance/van_stop.wav"
    ENT.ReverseSound = "glide/alarms/reverse_warning.wav"
    ENT.CameraOffset = Vector( -440, 0, 120 )
    ENT.CameraAngleOffset = Angle( 5, 0, 0 )
    
    ENT.ExhaustOffsets = {
        {
            pos = Vector(-128.5,-41,1),
            ang = Angle(0,52,0),
        },
    }
    ENT.EngineSmokeStrips = {
        { offset = Vector( 150, 0, 17 ), angle = Angle( -20, 0, 0 ), width = 55 },
        { offset = Vector( 150, 0, 32 ), angle = Angle( -20, 0, 0 ), width = 55 },
    }

    ENT.EngineFireOffsets = {
        { offset = Vector( 125, 0, 45 ), angle = Angle( 0, 90, 0 ) }, 
    }

    ENT.Headlights = {
        { offset = Vector( 148,37.2,31.2 ) },
        { offset = Vector( 148,-37.2,31.2 ) },
    }

    ENT.LightSprites = {
-- reverse lights
        { type = "reverse", offset = Vector( -171,35.6,9.3 ), dir = Vector( -1, 0, 0 ), size = 40, color = COLOR_REARLIGHT, spriteMaterial = Material( "models/glide/gtav/corona" ) },
        { type = "reverse", offset = Vector( -171,-41.2,9.3 ), dir = Vector( -1, 0, 0 ), size = 40, color = COLOR_REARLIGHT, spriteMaterial = Material( "models/glide/gtav/corona" ) },	
-- rear lights 
		{ type = "taillight", offset = Vector( -171,43.2,9.3 ), dir = Vector( -1, 0, 0 ), color = COLOR_REARLIGHT, size = 40, spriteMaterial = Material( "models/glide/gtav/corona" ) },   
		{ type = "taillight", offset = Vector( -171,-33.55,9.3 ), dir = Vector( -1, 0, 0 ), color = COLOR_REARLIGHT, size = 40, spriteMaterial = Material( "models/glide/gtav/corona" )},	
  
-- headlights		
        { type = "headlight", offset = Vector( 148,37.2,31.2 ), dir = Vector( 1, 0, 0 ), size = 70, spriteMaterial = Material( "models/glide/gtav/corona" ) },
        { type = "headlight", offset = Vector( 148,-37.2,31.2 ), dir = Vector( 1, 0, 0 ), size = 70, spriteMaterial = Material( "models/glide/gtav/corona" )  },
        { type = "headlight", offset = Vector( 148,37.2,21.7 ), dir = Vector( 1, 0, 0 ), size = 70, spriteMaterial = Material( "models/glide/gtav/corona" ) },
        { type = "headlight", offset = Vector( 148,-37.2,21.7 ), dir = Vector( 1, 0, 0 ), size = 70, spriteMaterial = Material( "models/glide/gtav/corona" )  },

	--high
        { type = "headlight", offset = Vector( 148,37.2,31.2 ), dir = Vector( 1, 0, 0 ), size = 90, spriteMaterial = Material( "models/glide/gtav/corona" ), beamType = "high"  },
        { type = "headlight", offset = Vector( 148,-37.2,31.2 ), dir = Vector( 1, 0, 0 ), size = 90, spriteMaterial = Material( "models/glide/gtav/corona" ), beamType = "high"   },
        { type = "headlight", offset = Vector( 148,37.2,21.7 ), dir = Vector( 1, 0, 0 ), size = 90, spriteMaterial = Material( "models/glide/gtav/corona" ), beamType = "high"  },
        { type = "headlight", offset = Vector( 148,-37.2,21.7 ), dir = Vector( 1, 0, 0 ), size = 90, spriteMaterial = Material( "models/glide/gtav/corona" ), beamType = "high"   },		
-- turn signals			
		--front
		{ type = "signal_left", offset = Vector( 148,37.2,27.05 ), dir = Vector( 1, 0, 0 ), color = Glide.DEFAULT_TURN_SIGNAL_COLOR, size = 40, spriteMaterial = Material( "models/glide/gtav/corona" ) },
        { type = "signal_right", offset = Vector( 148,-37.2,27.05 ), dir = Vector( 1, 0, 0 ), color = Glide.DEFAULT_TURN_SIGNAL_COLOR, size = 40, spriteMaterial = Material( "models/glide/gtav/corona" ) },
		{ type = "signal_left", offset = Vector( 144.3,41.7,27.05 ), dir = Vector( 0, 1, 0 ), color = Glide.DEFAULT_TURN_SIGNAL_COLOR, size = 40, spriteMaterial = Material( "models/glide/gtav/corona" ) },
        { type = "signal_right", offset = Vector( 144.3,-41.7,27.05 ), dir = Vector( 0, -1, 0 ), color = Glide.DEFAULT_TURN_SIGNAL_COLOR, size = 40, spriteMaterial = Material( "models/glide/gtav/corona" ) },
		--rear
		{ type = "signal_left", offset = Vector( -171,50.95,9.3 ), dir = Vector( -1, 0, 0 ), color = Glide.DEFAULT_TURN_SIGNAL_COLOR, size = 40, spriteMaterial = Material( "models/glide/gtav/corona" ) },
        { type = "signal_right", offset = Vector( -171,-48.8,9.3 ), dir = Vector( -1, 0, 0 ), color = Glide.DEFAULT_TURN_SIGNAL_COLOR, size = 40, spriteMaterial = Material( "models/glide/gtav/corona" ) },

    }
    ENT.SirenLights = {

        -- (red) lights
        { offset = Vector( 156.3,-14.7,27.1 ), time = 0.0, size = 80, lightRadius = 100, dir = Vector( 1, 0, 0 ), color = Glide.DEFAULT_SIREN_COLOR_A, spriteMaterial = Material( "models/glide/gtav/corona" ) },
        { offset = Vector( 156.3,-14.7,27.1 ), time = 0.25, size = 80, lightRadius = 100, dir = Vector( 1, 0, 0 ), color = Glide.DEFAULT_SIREN_COLOR_A, spriteMaterial = Material( "models/glide/gtav/corona" ) },

        { offset = Vector( 21.9,45.5,84.8 ), time = 0.0, size = 80, lightRadius = 100, dir = Vector( 1, 0, 0 ), color = Glide.DEFAULT_SIREN_COLOR_A, spriteMaterial = Material( "models/glide/gtav/corona" ) },
        { offset = Vector( 21.9,45.5,84.8 ), time = 0.25, size = 80, lightRadius = 100, dir = Vector( 1, 0, 0 ), color = Glide.DEFAULT_SIREN_COLOR_A, spriteMaterial = Material( "models/glide/gtav/corona" ) },
        { offset = Vector( 21.9,-43.5,84.8 ), time = 0.0, size = 80, lightRadius = 100, dir = Vector( 1, 0, 0 ), color = Glide.DEFAULT_SIREN_COLOR_A, spriteMaterial = Material( "models/glide/gtav/corona" ) },
        { offset = Vector( 21.9,-43.5,84.8 ), time = 0.25, size = 80, lightRadius = 100, dir = Vector( 1, 0, 0 ), color = Glide.DEFAULT_SIREN_COLOR_A, spriteMaterial = Material( "models/glide/gtav/corona" ) },

        { offset = Vector( 27.5,38.5,93.25 ), time = 0.0, size = 80, lightRadius = 100, dir = Vector( 1, 0, 0 ), color = Glide.DEFAULT_SIREN_COLOR_A, spriteMaterial = Material( "models/glide/gtav/corona" ) },
        { offset = Vector( 27.5,18.1,93.25 ), time = 0.25, size = 80, lightRadius = 100, dir = Vector( 1, 0, 0 ), color = Glide.DEFAULT_SIREN_COLOR_A, spriteMaterial = Material( "models/glide/gtav/corona" ) },
        { offset = Vector( 27.5,-17.4,93.25 ), time = 0.0, size = 80, lightRadius = 100, dir = Vector( 1, 0, 0 ), color = Glide.DEFAULT_SIREN_COLOR_A, spriteMaterial = Material( "models/glide/gtav/corona" ) },
        { offset = Vector( 27.5,-37.8,93.25 ), time = 0.25, size = 80, lightRadius = 100, dir = Vector( 1, 0, 0 ), color = Glide.DEFAULT_SIREN_COLOR_A, spriteMaterial = Material( "models/glide/gtav/corona" ) },

        { offset = Vector( -155.5,59,89.5 ), time = 0.75, size = 90, lightRadius = 100, dir = Vector( 0, 1, 0 ), color = Glide.DEFAULT_SIREN_COLOR_A, spriteMaterial = Material( "models/glide/gtav/corona" ) },
        { offset = Vector( 2.5,59,89.5 ), time = 0.15, size = 90, lightRadius = 100, dir = Vector( 0, 1, 0 ), color = Glide.DEFAULT_SIREN_COLOR_A, spriteMaterial = Material( "models/glide/gtav/corona" ) },
        { offset = Vector( 2.5,-57,89.5 ), time = 0.15, size = 90, lightRadius = 100, dir = Vector( 0, -1, 0 ), color = Glide.DEFAULT_SIREN_COLOR_A, spriteMaterial = Material( "models/glide/gtav/corona" ) },
        { offset = Vector( -155.5,-57,89.5 ), time = 0.75, size = 90, lightRadius = 100, dir = Vector( 0, -1, 0 ), color = Glide.DEFAULT_SIREN_COLOR_A, spriteMaterial = Material( "models/glide/gtav/corona" ) },

        { offset = Vector( -171.3,45.6,96.5 ), time = 0.25, size = 80, lightRadius = 100, dir = Vector( -1, 0, 0 ), color = Glide.DEFAULT_SIREN_COLOR_A, spriteMaterial = Material( "models/glide/gtav/corona" ) },
        { offset = Vector( -171.3,-43.6,96.5 ), time = 0.0, size = 80, lightRadius = 100, dir = Vector( -1, 0, 0 ), color = Glide.DEFAULT_SIREN_COLOR_A, spriteMaterial = Material( "models/glide/gtav/corona" ) },

        { offset = Vector( -173.1,17.63,95.2 ), time = 0.25, size = 90, lightRadius = 100, dir = Vector( -1, 0, 0 ), color = Glide.DEFAULT_SIREN_COLOR_A, spriteMaterial = Material( "models/glide/gtav/corona" ) },
        { offset = Vector( -173.1,0,95.2 ), time = 0.0, size = 90, lightRadius = 100, dir = Vector( -1, 0, 0 ), color = Glide.DEFAULT_SIREN_COLOR_A, spriteMaterial = Material( "models/glide/gtav/corona" ) },
        { offset = Vector( -173.1,-18.55,95.2 ), time = 0.25, size = 90, lightRadius = 100, dir = Vector( -1, 0, 0 ), color = Glide.DEFAULT_SIREN_COLOR_A, spriteMaterial = Material( "models/glide/gtav/corona" ) },

        -- (white) lights
        { offset = Vector( 156.3,14.7,27.1 ), time = 0.5, size = 80, lightRadius = 100, dir = Vector( 1, 0, 0 ), color = Glide.DEFAULT_SIREN_COLOR_C, spriteMaterial = Material( "models/glide/gtav/corona" ) },
        { offset = Vector( 156.3,14.7,27.1 ), time = 0.75, size = 80, lightRadius = 100, dir = Vector( 1, 0, 0 ), color = Glide.DEFAULT_SIREN_COLOR_C, spriteMaterial = Material( "models/glide/gtav/corona" ) },

        { offset = Vector( 21.9,45.5,81.25 ), time = 0.5, size = 80, lightRadius = 100, dir = Vector( 1, 0, 0 ), color = Glide.DEFAULT_SIREN_COLOR_C, spriteMaterial = Material( "models/glide/gtav/corona" ) },
        { offset = Vector( 21.9,45.5,81.25 ), time = 0.75, size = 80, lightRadius = 100, dir = Vector( 1, 0, 0 ), color = Glide.DEFAULT_SIREN_COLOR_C, spriteMaterial = Material( "models/glide/gtav/corona" ) },
        { offset = Vector( 21.9,-43.5,81.25 ), time = 0.5, size = 80, lightRadius = 100, dir = Vector( 1, 0, 0 ), color = Glide.DEFAULT_SIREN_COLOR_C, spriteMaterial = Material( "models/glide/gtav/corona" ) },
        { offset = Vector( 21.9,-43.5,81.25 ), time = 0.75, size = 80, lightRadius = 100, dir = Vector( 1, 0, 0 ), color = Glide.DEFAULT_SIREN_COLOR_C, spriteMaterial = Material( "models/glide/gtav/corona" ) },

        { offset = Vector( 27.5,48.3,93.25 ), time = 0.5, size = 80, lightRadius = 100, dir = Vector( 1, 0, 0 ), color = Glide.DEFAULT_SIREN_COLOR_C, spriteMaterial = Material( "models/glide/gtav/corona" ) },
        { offset = Vector( 27.5,28.75,93.25 ), time = 0.75, size = 80, lightRadius = 100, dir = Vector( 1, 0, 0 ), color = Glide.DEFAULT_SIREN_COLOR_C, spriteMaterial = Material( "models/glide/gtav/corona" ) },
        { offset = Vector( 27.5,8.33,93.25 ), time = 0.5, size = 80, lightRadius = 100, dir = Vector( 1, 0, 0 ), color = Glide.DEFAULT_SIREN_COLOR_C, spriteMaterial = Material( "models/glide/gtav/corona" ) },
        { offset = Vector( 27.5,-7.44,93.25 ), time = 0.75, size = 80, lightRadius = 100, dir = Vector( 1, 0, 0 ), color = Glide.DEFAULT_SIREN_COLOR_C, spriteMaterial = Material( "models/glide/gtav/corona" ) },
        { offset = Vector( 27.5,-27.9,93.25 ), time = 0.5, size = 80, lightRadius = 100, dir = Vector( 1, 0, 0 ), color = Glide.DEFAULT_SIREN_COLOR_C, spriteMaterial = Material( "models/glide/gtav/corona" ) },
        { offset = Vector( 27.5,-47.6,93.25 ), time = 0.75, size = 80, lightRadius = 100, dir = Vector( 1, 0, 0 ), color = Glide.DEFAULT_SIREN_COLOR_C, spriteMaterial = Material( "models/glide/gtav/corona" ) },

        { offset = Vector( -133.3,59,89.5 ), time = 0.35, size = 90, lightRadius = 100, dir = Vector( 0, 1, 0 ), color = Glide.DEFAULT_SIREN_COLOR_C, spriteMaterial = Material( "models/glide/gtav/corona" ) },
        { offset = Vector( -19.5,59.5,89.5 ), time = 0.55, size = 90, lightRadius = 100, dir = Vector( 0, 1, 0 ), color = Glide.DEFAULT_SIREN_COLOR_C, spriteMaterial = Material( "models/glide/gtav/corona" ) },
        { offset = Vector( -58.5,-57.5,89.5 ), time = 0.55, size = 90, lightRadius = 100, dir = Vector( 0, -1, 0 ), color = Glide.DEFAULT_SIREN_COLOR_C, spriteMaterial = Material( "models/glide/gtav/corona" ) },
        { offset = Vector( -133.3,-57,89.5 ), time = 0.35, size = 90, lightRadius = 100, dir = Vector( 0, -1, 0 ), color = Glide.DEFAULT_SIREN_COLOR_C, spriteMaterial = Material( "models/glide/gtav/corona" ) },

        { offset = Vector( -171.3,45.6,79.1 ), time = 0.65, size = 90, lightRadius = 100, dir = Vector( -1, 0, 0 ), color = Glide.DEFAULT_SIREN_COLOR_C, spriteMaterial = Material( "models/glide/gtav/corona" ) },
        { offset = Vector( -171.3,-43.6,79.1 ), time = 0.55, size = 90, lightRadius = 100, dir = Vector( -1, 0, 0 ), color = Glide.DEFAULT_SIREN_COLOR_C, spriteMaterial = Material( "models/glide/gtav/corona" ) },

        { offset = Vector( -171.3,45.6,92.8 ), time = 0.75, size = 80, lightRadius = 100, dir = Vector( -1, 0, 0 ), color = Glide.DEFAULT_SIREN_COLOR_C, spriteMaterial = Material( "models/glide/gtav/corona" ) },
        { offset = Vector( -171.3,-43.6,92.8 ), time = 0.5, size = 80, lightRadius = 100, dir = Vector( -1, 0, 0 ), color = Glide.DEFAULT_SIREN_COLOR_C, spriteMaterial = Material( "models/glide/gtav/corona" ) },

        { offset = Vector( -173.1,9.11,95.2), time = 0.75, size = 80, lightRadius = 100, dir = Vector( -1, 0, 0 ), color = Glide.DEFAULT_SIREN_COLOR_C, spriteMaterial = Material( "models/glide/gtav/corona" ) },
        { offset = Vector( -173.1,-9.04,95.2 ), time = 0.5, size = 80, lightRadius = 100, dir = Vector( -1, 0, 0 ), color = Glide.DEFAULT_SIREN_COLOR_C, spriteMaterial = Material( "models/glide/gtav/corona" ) },

		}
    function ENT:OnCreateEngineStream( stream )
        stream.offset = Vector( 50, 0, 50 )
        stream:LoadPreset( "2009fordf350ambulance" )
    end
end

if SERVER then

    function ENT:InitializePhysics()
        self:SetSolid( SOLID_VPHYSICS )
        self:SetMoveType( MOVETYPE_VPHYSICS )
        self:PhysicsInit( SOLID_VPHYSICS, Vector( 0, 0, 0 ) )
    end
	
    ENT.SpawnPositionOffset = Vector( 0, 0, 20 )
    ENT.ChassisMass = 1875
    ENT.IsHeavyVehicle = false
    ENT.BurnoutForce = 15
    ENT.UnflipForce = 50
    ENT.AirControlForce = Vector( 0.5, 0.3, 0.5 )
    ENT.AirMaxAngularVelocity = Vector( 50, 100, 50 )

    function ENT:GetGears()
        return {

            [-1] = 1.2,
            [0] = 0,
            [1] = 1.4,
            [2] = 0.85,
            [3] = 0.65,
            [4] = 0.5,
            [5] = 0.4,
            [6] = 0.3
        }
    end

    function ENT:CreateFeatures()
		self:SetColor( Color( 255, 255, 255, 255 ) )
        self.engineBrakeTorque = 600
		
        self:SetSuspensionLength( 15 )
        self:SetSpringStrength( 600 )
        self:SetSpringDamper( 1800 )


        self:SetDifferentialRatio( 2 ) 
        self:SetTransmissionEfficiency( 0.75 )
        self:SetPowerDistribution( -0.9 )
        self:SetBrakePower( 4000 )

        self:SetMinRPMTorque( 2800 )
        self:SetMaxRPMTorque( 3200 )
        self:SetMinRPM( 2000 ) 
        self:SetMaxRPM( 10000 ) 

        self:SetMaxSteerAngle( 45 )
        self:SetSteerConeChangeRate( 6 )
        self:SetSteerConeMaxSpeed( 1000 )
        self:SetSteerConeMaxAngle( 0.30 )
		self:SetCounterSteer ( 0.2 )

        self:SetForwardTractionMax( 3800 )
        self:SetSideTractionMultiplier( 30 )
        self:SetSideTractionMaxAng( 35 )
        self:SetSideTractionMax( 2800 )
        self:SetSideTractionMin( 1400 )
		
		self:SetTurboCharged( false )
		self:SetFastTransmission( false ) 

        self:CreateSeat( Vector( 32,22,18 ), Angle( 0, -90, 0 ), Vector( 20.0,80,50 ), true )
        self:CreateSeat( Vector( 52,-22,21 ), Angle( 0, -90, 18 ), Vector( 20.0,-80,50 ), true )       

        self:CreateWheel( Vector( 117.5,42,13 ), {
            model = "models/vgr_productions/ford/ford_f350ambu09_frontwheel.mdl",
            modelAngle = Angle( 0, 0, 0 ),
            useModelSize = true,
            steerMultiplier = 1,
        } )

        self:CreateWheel( Vector( 117.5,-42,13 ), {
            model = "models/vgr_productions/ford/ford_f350ambu09_frontwheel.mdl",
            modelAngle = Angle( 0, 180, 0 ),
            useModelSize = true,
            steerMultiplier = 1,
        } )

        self:CreateWheel( Vector( -89,48,10.5 ), {
            model = "models/vgr_productions/ford/ford_f350ambu09_backwheel.mdl",
            modelAngle = Angle( 0, 0, 0 ),
            useModelSize = true,
        } )

        self:CreateWheel( Vector( -89,-46,10.5 ), {
            model = "models/vgr_productions/ford/ford_f350ambu09_backwheel.mdl",
            modelAngle = Angle( 0, 180, 0 ),
            useModelSize = true,
        } )        

    end
	
end

function ENT:GetSpawnColor()
    return Color( 255, 255, 255 )
end

