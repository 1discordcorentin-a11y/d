-- oink.industries
-- lua source: lua/entities/ls_vapid_stanier_unmarked.lua
AddCSLuaFile()

ENT.Type = "anim"
ENT.Base = "base_glide_car" 
ENT.PrintName = "Vapid Stanier Unmarked"
ENT.GlideCategory = "Los Santos - Emergency"
ENT.ChassisModel = "models/glide/gtav/vapid_stanier/vapid_stanier_unmarked.mdl"
ENT.ExplosionGibs = { "models/glide/gtav/vapid_stanier/vapid_stanier_unmarked.mdl" }
ENT.Author = "Exidnost, Rockstar Games, 11john11, Pieske"
ENT.IconOverride = "gui/gtav/Vapid Stanier Unmarked.png"
ENT.CanSwitchSiren = true
if CLIENT then
    ENT.CameraOffset = Vector( -300, 0, 40 )
    ENT.CameraAngleOffset = Angle( 5, 0, 0 )
    ENT.ExhaustAlpha = 20
    ENT.ExhaustOffsets = {
        { pos = Vector( -110,24,-16 ), angle = Angle( -10, 0, 0 ), scale = 2 },
    }
    ENT.EngineSmokeStrips = {
        { offset = Vector( 116, 0, 5 ), angle = Angle( -20, 0, 0 ), width = 35 },
    }

    ENT.EngineFireOffsets = {
        { offset = Vector( 116, 0, 5 ), angle = Angle( 0, 90, 0 ) }, 
    }

    ENT.Headlights = {
        { offset = Vector( 109,28,3 ) },
        { offset = Vector( 109,-28,3 ) },
    }

    ENT.LightSprites = {
-- reverse lights
        { type = "reverse", offset = Vector( -112,30,5 ), dir = Vector( -1, 0, 0 ), size = 40, color = COLOR_REARLIGHT },
        { type = "reverse", offset = Vector( -112,-30,5 ), dir = Vector( -1, 0, 0 ), size = 40, color = COLOR_REARLIGHT },	
-- brake lights 
		{ type = "brake", offset = Vector( -111,33,9 ), dir = Vector( -1, 0, 0 ), color = COLOR_REARLIGHT, size = 50 },   
		{ type = "brake", offset = Vector( -111,-33,9 ), dir = Vector( -1, 0, 0 ), color = COLOR_REARLIGHT, size = 50},	
-- rear lights 
		{ type = "taillight", offset = Vector( -111,33,9 ), dir = Vector( -1, 0, 0 ), color = COLOR_REARLIGHT, size = 50 },   
		{ type = "taillight", offset = Vector( -111,-33,9 ), dir = Vector( -1, 0, 0 ), color = COLOR_REARLIGHT, size = 50},	
-- headlights		
	--low
        { type = "headlight", offset = Vector( 109,28,3 ), dir = Vector( 1, 0, 0 ), size = 30 },
        { type = "headlight", offset = Vector( 109,-28,3 ), dir = Vector( 1, 0, 0 ), size = 30  },	
	--high
        { type = "headlight", offset = Vector( 109,28,3 ), dir = Vector( 1, 0, 0 ), size = 40, beamType = "high"  },
        { type = "headlight", offset = Vector( 109,-28,3 ), dir = Vector( 1, 0, 0 ), size = 40, beamType = "high"   },				
-- turn signals			
		--front
		{ type = "signal_left", offset = Vector( 104,37,3 ), dir = Vector( 1, 1, 0 ), color = Glide.DEFAULT_TURN_SIGNAL_COLOR, size = 20 },
        { type = "signal_right", offset = Vector( 104,-37,3 ), dir = Vector( 1, -1, 0 ), color = Glide.DEFAULT_TURN_SIGNAL_COLOR, size = 20 },
    }
    ENT.SirenLights = {
        -- (red) lights
        { offset = Vector( 17, -6, 33 ), dir = Vector( 1, 0, 0 ), time = 0.0, color = Glide.DEFAULT_SIREN_COLOR_A },
        { offset = Vector( 17, -6, 33 ), dir = Vector( 1, 0, 0 ), time = 0.25, color = Glide.DEFAULT_SIREN_COLOR_A },
        { offset = Vector( -52, 17, 33 ), dir = Vector( -1, 0, 0 ), time = 0.0, color = Glide.DEFAULT_SIREN_COLOR_A },
        { offset = Vector( -52, 17, 33 ), dir = Vector( -1, 0, 0 ), time = 0.25, color = Glide.DEFAULT_SIREN_COLOR_A },
        -- (blue) lights
        { offset = Vector( 17, -11, 32 ), dir = Vector( 1, 0, 0 ), time = 0.5, color = Glide.DEFAULT_SIREN_COLOR_B },
        { offset = Vector( 17, -11, 32 ), dir = Vector( 1, 0, 0 ), time = 0.75, color = Glide.DEFAULT_SIREN_COLOR_B },
        { offset = Vector( -52, 12, 33 ), dir = Vector( -1, 0, 0 ), time = 0.5, color = Glide.DEFAULT_SIREN_COLOR_B },
        { offset = Vector( -52, 12, 33 ), dir = Vector( -1, 0, 0 ), time = 0.75, color = Glide.DEFAULT_SIREN_COLOR_B },

        { bodygroup = 7, time = 0.0 },
        { bodygroup = 7, time = 0.25 },
        { bodygroup = 8, time = 0.5 },
        { bodygroup = 8, time = 0.75 },
		}
    function ENT:OnCreateEngineStream( stream )
        stream.offset = Vector( 50, 0, 50 )
        stream:LoadPreset( "police_cruiser" )
    end
end

if SERVER then

    function ENT:InitializePhysics()
        self:SetSolid( SOLID_VPHYSICS )
        self:SetMoveType( MOVETYPE_VPHYSICS )
        self:PhysicsInit( SOLID_VPHYSICS, Vector( 0, 0, -15 ) )
    end
    ENT.LightBodygroups = {
        { type = "headlight", bodyGroupId = 1, subModelId = 1 },
        { type = "brake_or_taillight", bodyGroupId = 2, subModelId = 1 },
        { type = "brake", bodyGroupId = 3, subModelId = 1 },
        { type = "signal_right", bodyGroupId = 4, subModelId = 1 },
        { type = "signal_left", bodyGroupId = 5, subModelId = 1 },
        { type = "reverse", bodyGroupId = 6, subModelId = 1 },
    }

    ENT.SpawnPositionOffset = Vector( 0, 0, 20 )
    ENT.ChassisMass = 1200
    ENT.IsHeavyVehicle = false
    ENT.BurnoutForce = 30
    ENT.UnflipForce = 50
    ENT.AirControlForce = Vector( 0.5, 0.3, 0.5 )
    ENT.AirMaxAngularVelocity = Vector( 50, 100, 50 )

    function ENT:GetGears()
        return {
            [-1] = 1.4,
            [0] = 0,
            [1] = 1.5,
            [2] = 1.0,
            [3] = 0.7,
            [4] = 0.6,
            [5] = 0.4,
            [6] = 0.3
        }
    end

    function ENT:CreateFeatures()
		self:SetColor( Color( 25, 25, 25, 255 ) )
        local randomSkin = math.random(0, 1)
        self:SetSkin(randomSkin)
        self.engineBrakeTorque = 600
		
        self:SetSuspensionLength( 15 )
        self:SetSpringStrength( 600 )
        self:SetSpringDamper( 2500 )


        self:SetDifferentialRatio( 2 ) 
        self:SetTransmissionEfficiency( 0.75 )
        self:SetPowerDistribution( -0.9 )
        self:SetBrakePower( 4000 )

        self:SetMinRPMTorque( 2600 )
        self:SetMaxRPMTorque( 3400 )
        self:SetMinRPM( 2000 ) 
        self:SetMaxRPM( 14000 ) 

        self:SetMaxSteerAngle( 40 )
        self:SetSteerConeChangeRate( 5 )
        self:SetSteerConeMaxSpeed( 800 )
        self:SetSteerConeMaxAngle( 0.30 )
		self:SetCounterSteer ( 0.2 )

        self:SetForwardTractionMax( 3500 )
        self:SetSideTractionMultiplier( 35 )
        self:SetSideTractionMaxAng( 40 )
        self:SetSideTractionMax( 3800 )
        self:SetSideTractionMin( 2400 )
		
		self:SetTurboCharged( false )
		self:SetFastTransmission( false ) 

        self:CreateSeat( Vector( -5,19,-13 ), Angle( 0, -90, 0 ), Vector( 20.0,80,50 ), true )
		
        self:CreateSeat( Vector( 9, -20, -10 ), Angle( 0, -90, 18 ), Vector( 20.0,-80,50 ), true )       
		self:CreateSeat( Vector( -34, -22, -10 ), Angle( 0, -90, 18 ), Vector( -38.0,-80,50 ), true )
		self:CreateSeat( Vector( -34, 22, -10 ), Angle( 0, -90, 18 ), Vector( -38.0,80,50  ), true )
		self:CreateSeat( Vector( -34, 0, -10 ), Angle( 0, -90, 18 ), Vector( -38.0,80,50  ), true )

        self:CreateWheel( Vector( 74,36,-2 ), {
            model = "models/glide/gtav/vapid_stanier/vapid_stanier_wheel.mdl",
            modelAngle = Angle( 0, 0, 0 ),
           useModelSize = true,
            steerMultiplier = 1,
        } )

        self:CreateWheel( Vector( 74,-36,-2 ), {
            model = "models/glide/gtav/vapid_stanier/vapid_stanier_wheel.mdl",
            modelAngle = Angle( 0, 180, 0 ),
           useModelSize = true,
            steerMultiplier = 1,
        } )

        self:CreateWheel( Vector( -57,36,-2 ), {
            model = "models/glide/gtav/vapid_stanier/vapid_stanier_wheel.mdl",
            modelAngle = Angle( 0, 0, 0 ),
           useModelSize = true,
        } )

        self:CreateWheel( Vector(-57,-36,-2 ), {
            model = "models/glide/gtav/vapid_stanier/vapid_stanier_wheel.mdl",
            modelAngle = Angle( 0, 180, 0 ),
           useModelSize = true,
        } )        

    end
	
end


