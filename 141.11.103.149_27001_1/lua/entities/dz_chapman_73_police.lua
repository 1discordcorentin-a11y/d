-- oink.industries
-- lua source: lua/entities/dz_chapman_73_police.lua
AddCSLuaFile()

ENT.Type = "anim"
ENT.Base = "base_glide_car" 
ENT.PrintName = "Chapman '73 Cop Сruiser"
ENT.GlideCategory = "Exidnost - Emergency"
ENT.ChassisModel = "models/glide/dz/chapman_73_police.mdl"
ENT.ExplosionGibs = { "models/glide/dz/chapman_73_police.mdl" }
ENT.Author = "Daniel Zhabotinsky, Exidnost"
ENT.IconOverride = "gui/glide/exid/chapman_73_police.png"
ENT.CanSwitchSiren = true

function ENT:GetFirstPersonOffset( _, localEyePos )
    localEyePos[3] = localEyePos[3] + 7
    return localEyePos
end
if CLIENT then
    Glide.AddSoundSet( "Glide.GautletClassic.ExhaustPop", 75, 95, 105, {
        "glide/streams/gauntlet_classic/exhaust_pop_1.wav",
        "glide/streams/gauntlet_classic/exhaust_pop_2.wav",
        "glide/streams/gauntlet_classic/exhaust_pop_3.wav"
    } )
    ENT.ExhaustPopSound = "Glide.GautletClassic.ExhaustPop"
    ENT.HornSound = "glide/horns/car_horn_med_4.wav"
    ENT.StartSound = "left4dead/vehicles/sedan_ignition_start.wav"
    ENT.StoppedSound = "left4dead/vehicles/sedan_stop.wav"
    ENT.CameraOffset = Vector( -300, 0, 50 )
    ENT.CameraAngleOffset = Angle( 5, 0, 0 )
    ENT.ExhaustAlpha = 30
    ENT.ExhaustOffsets = {
        { pos = Vector( -122,-20,-15 ), scale = 2 },
    }

    ENT.EngineSmokeStrips = {
        { offset = Vector( 120, 0, 1 ), angle = Angle( -20, 0, 0 ), width = 45 },
    }

    ENT.EngineFireOffsets = {
        { offset = Vector( 120, 0, 1 ), angle = Angle( 0, 90, 0 ) }, 
    }

    ENT.Headlights = {
        { offset = Vector( 113,34,0 ) },
        { offset = Vector( 113,-34,0 ) },
    }

    ENT.LightSprites = {
-- reverse lights
        { type = "reverse", offset = Vector( -122,26,-3 ), dir = Vector( -1, 0, 0 ), size = 50, color = COLOR_REARLIGHT, spriteMaterial = Material( "models/glide/gtav/corona" ) },
        { type = "reverse", offset = Vector( -122,-26,-3 ), dir = Vector( -1, 0, 0 ), size = 50, color = COLOR_REARLIGHT, spriteMaterial = Material( "models/glide/gtav/corona" ) },	
-- brake lights
        { type = "brake", offset = Vector( -122,34,-3 ), dir = Vector( -1, 0, 0 ), size = 50, spriteMaterial = Material( "models/glide/gtav/corona" ) },
        { type = "brake", offset = Vector( -122,-34,-3 ), dir = Vector( -1, 0, 0 ), size = 50, spriteMaterial = Material( "models/glide/gtav/corona" ) },             		
        { type = "brake", offset = Vector( -122,19,-3 ), dir = Vector( -1, 0, 0 ), size = 50, spriteMaterial = Material( "models/glide/gtav/corona" ) },
        { type = "brake", offset = Vector( -122,-19,-3 ), dir = Vector( -1, 0, 0 ), size = 50, spriteMaterial = Material( "models/glide/gtav/corona" ) },             		
-- rear lights 
		{ type = "taillight", offset = Vector( -122,34,-3 ), dir = Vector( -1, 0, 0 ), color = COLOR_REARLIGHT, size = 40, spriteMaterial = Material( "models/glide/gtav/corona" ) },   
		{ type = "taillight", offset = Vector( -122,-34,-3 ), dir = Vector( -1, 0, 0 ), color = COLOR_REARLIGHT, size = 40, spriteMaterial = Material( "models/glide/gtav/corona" )},	
		{ type = "taillight", offset = Vector( -122,19,-3 ), dir = Vector( -1, 0, 0 ), color = COLOR_REARLIGHT, size = 40, spriteMaterial = Material( "models/glide/gtav/corona" ) },   
		{ type = "taillight", offset = Vector( -122,-19,-3 ), dir = Vector( -1, 0, 0 ), color = COLOR_REARLIGHT, size = 40, spriteMaterial = Material( "models/glide/gtav/corona" )},	
-- headlights	
	--low
        { type = "headlight", offset = Vector( 113,34,0 ), dir = Vector( 1, 0, 0 ), size = 40, spriteMaterial = Material( "models/glide/gtav/corona" ) },
        { type = "headlight", offset = Vector( 113,-34,0 ), dir = Vector( 1, 0, 0 ), size = 40, spriteMaterial = Material( "models/glide/gtav/corona" )  },	
        { type = "headlight", offset = Vector( 113,27,0 ), dir = Vector( 1, 0, 0 ), size = 40, spriteMaterial = Material( "models/glide/gtav/corona" ) },
        { type = "headlight", offset = Vector( 113,-27,0 ), dir = Vector( 1, 0, 0 ), size = 40, spriteMaterial = Material( "models/glide/gtav/corona" )  },	
	--high
        { type = "headlight", offset = Vector( 113,34,0 ), dir = Vector( 1, 0, 0 ), size = 50, beamType = "high", spriteMaterial = Material( "models/glide/gtav/corona" )  },
        { type = "headlight", offset = Vector( 113,-34,0 ), dir = Vector( 1, 0, 0 ), size = 50, beamType = "high", spriteMaterial = Material( "models/glide/gtav/corona" )   },				
        { type = "headlight", offset = Vector( 113,27,0 ), dir = Vector( 1, 0, 0 ), size = 50, beamType = "high", spriteMaterial = Material( "models/glide/gtav/corona" )  },
        { type = "headlight", offset = Vector( 113,-27,0 ), dir = Vector( 1, 0, 0 ), size = 50, beamType = "high", spriteMaterial = Material( "models/glide/gtav/corona" )   },				
-- turn signals			
		--rear
		{ type = "signal_left", offset = Vector( -121,34,0 ), dir = Vector( -1, 0, 0 ), color = Glide.DEFAULT_TURN_SIGNAL_COLOR, size = 40, spriteMaterial = Material( "models/glide/gtav/corona" ) },
        { type = "signal_right", offset = Vector( -121,-34,0 ), dir = Vector( -1, 0, 0 ), color = Glide.DEFAULT_TURN_SIGNAL_COLOR, size = 40, spriteMaterial = Material( "models/glide/gtav/corona" ) },
		{ type = "signal_left", offset = Vector( -121,26.5,0 ), dir = Vector( -1, 0, 0 ), color = Glide.DEFAULT_TURN_SIGNAL_COLOR, size = 40, spriteMaterial = Material( "models/glide/gtav/corona" ) },
        { type = "signal_right", offset = Vector( -121,-26.5,0 ), dir = Vector( -1, 0, 0 ), color = Glide.DEFAULT_TURN_SIGNAL_COLOR, size = 40, spriteMaterial = Material( "models/glide/gtav/corona" ) },
		{ type = "signal_left", offset = Vector( -121,19,0 ), dir = Vector( -1, 0, 0 ), color = Glide.DEFAULT_TURN_SIGNAL_COLOR, size = 40, spriteMaterial = Material( "models/glide/gtav/corona" ) },
        { type = "signal_right", offset = Vector( -121,-19,0 ), dir = Vector( -1, 0, 0 ), color = Glide.DEFAULT_TURN_SIGNAL_COLOR, size = 40, spriteMaterial = Material( "models/glide/gtav/corona" ) },
    }
    ENT.SirenLights = {
        -- (red) lights
        { offset = Vector( -10, 23, 43 ), time = 0.25, duration = 0.5, color = Glide.DEFAULT_SIREN_COLOR_A, spriteMaterial = Material( "models/glide/gtav/corona" ) },
        { offset = Vector( -10, -23, 43 ), time = 0.5, duration = 0.5, color = Glide.DEFAULT_SIREN_COLOR_A, spriteMaterial = Material( "models/glide/gtav/corona" ) },

        { bodygroup = 6, time = 0.25, duration = 0.5 },
        { bodygroup = 7, time = 0.5, duration = 0.5 },
		}
    function ENT:OnCreateEngineStream( stream )
        stream.offset = Vector( 50, 0, 50 )
        stream:LoadPreset( "l4d_69sedan" )
    end
end

if SERVER then

    function ENT:InitializePhysics()
        self:SetSolid( SOLID_VPHYSICS )
        self:SetMoveType( MOVETYPE_VPHYSICS )
        self:PhysicsInit( SOLID_VPHYSICS, Vector( 5, 0, -5 ) )
    end
	
    ENT.LightBodygroups = {
        { type = "headlight", bodyGroupId = 1, subModelId = 1 },
        { type = "brake_or_taillight", bodyGroupId = 2, subModelId = 1 },
        { type = "signal_right", bodyGroupId = 3, subModelId = 1 },
        { type = "signal_left", bodyGroupId = 4, subModelId = 1 },
        { type = "reverse", bodyGroupId = 5, subModelId = 1 },
    }
	
    ENT.SpawnPositionOffset = Vector( 0, 0, 30 )
    ENT.ChassisMass = 1800
    ENT.IsHeavyVehicle = false
    ENT.BurnoutForce = 25
    ENT.UnflipForce = 50
    ENT.AirControlForce = Vector( 0.5, 0.3, 0.5 )
    ENT.AirMaxAngularVelocity = Vector( 50, 100, 50 )

    function ENT:GetGears()
        return {
            [-1] = 1.4,
            [0] = 0,
            [1] = 2.5,
            [2] = 1.8,
            [3] = 1.4,
            [4] = 1.0,
            [5] = 0.6,
            [6] = 0.25
        }
    end

    function ENT:CreateFeatures()
		self:SetColor( Color( 255, 255, 255, 255 ) )
        self.engineBrakeTorque = 700
		
        self:SetSuspensionLength( 15 )
        self:SetSpringStrength( 700 )
        self:SetSpringDamper( 1500 )


        self:SetDifferentialRatio( 1.1 ) 
        self:SetTransmissionEfficiency( 0.8 )
        self:SetPowerDistribution( -0.9 )
        self:SetBrakePower( 3000 )

        self:SetMinRPMTorque( 2800 )
        self:SetMaxRPMTorque( 3400 )
        self:SetMinRPM( 2000 ) 
        self:SetMaxRPM( 10000 ) 

        self:SetMaxSteerAngle( 40 )
        self:SetSteerConeChangeRate( 5 )
        self:SetSteerConeMaxSpeed( 800 )
        self:SetSteerConeMaxAngle( 0.30 )
		self:SetCounterSteer ( 0.2 )

        self:SetForwardTractionMax( 3600 )
        self:SetSideTractionMultiplier( 40 )
        self:SetSideTractionMaxAng( 30 )
        self:SetSideTractionMax( 3500 )
        self:SetSideTractionMin( 2000 )
		
		self:SetTurboCharged( false )
		self:SetFastTransmission( false ) 

        self:CreateSeat( Vector( -6,18,-18 ), Angle( 0, -90, 6 ), Vector( 20.0,80,50 ), true )
		
        self:CreateSeat( Vector( 12, -18, -12 ), Angle( 0, -90, 24 ), Vector( 20.0,-80,50 ), true )       
		self:CreateSeat( Vector( -27, -18, -12 ), Angle( 0, -90, 18 ), Vector( -38.0,-80,50 ), true )
		self:CreateSeat( Vector( -27, 18, -12 ), Angle( 0, -90, 18 ), Vector( -38.0,80,50  ), true )
		self:CreateSeat( Vector( -27, 0, -12 ), Angle( 0, -90, 18 ), Vector( -38.0,80,50  ), true )

        self:CreateWheel( Vector( 77,37,-4 ), {
            model = "models/glide/dz/chapman_73_wheel.mdl",
            modelAngle = Angle( 0, 0, 0 ),
            modelScale = Vector( 1.0, 0.4, 1.0 ),
            useModelSize = true,
            steerMultiplier = 1,
        } )

        self:CreateWheel( Vector( 77,-37,-4 ), {
            model = "models/glide/dz/chapman_73_wheel.mdl",
            modelAngle = Angle( 0, 180, 0 ),
            modelScale = Vector( 1.0, 0.4, 1.0 ),
            useModelSize = true,
            steerMultiplier = 1,
        } )

        self:CreateWheel( Vector( -65,37,-4 ), {
            model = "models/glide/dz/chapman_73_wheel.mdl",
            modelAngle = Angle( 0, 0, 0 ),
            modelScale = Vector( 1.0, 0.4, 1.0 ),
            useModelSize = true,
        } )

        self:CreateWheel( Vector(-65,-37,-4 ), {
            model = "models/glide/dz/chapman_73_wheel.mdl",
            modelAngle = Angle( 0, 180, 0 ),
            modelScale = Vector( 1.0, 0.4, 1.0 ),
            useModelSize = true,
        } )        

    end
	
end


