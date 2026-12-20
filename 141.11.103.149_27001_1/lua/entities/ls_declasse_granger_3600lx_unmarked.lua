-- oink.industries
-- lua source: lua/entities/ls_declasse_granger_3600lx_unmarked.lua
AddCSLuaFile()

ENT.Type = "anim"
ENT.Base = "base_glide_car" 
ENT.PrintName = "Declasse Granger 3600LX Unmarked"
ENT.GlideCategory = "Los Santos - Emergency"
ENT.ChassisModel = "models/glide/gtav/declasse_alamo/declasse_alamo_unmarked.mdl"
ENT.ExplosionGibs = { "models/glide/gtav/declasse_alamo/declasse_alamo_unmarked.mdl" }
ENT.Author = "Exidnost, Rockstar Games, 11john11, Pieske"
ENT.IconOverride = "gui/gtav/Declasse Granger 3600LX Unmarked.png"
ENT.CanSwitchSiren = true
if CLIENT then
    ENT.CameraOffset = Vector( -320, 0, 60 )
    ENT.CameraAngleOffset = Angle( 5, 0, 0 )
    ENT.ExhaustAlpha = 30
    ENT.ExhaustOffsets = {
        { pos = Vector( -115,29.5,-13 ), scale = 2 },
        { pos = Vector( -115,-29.5,-13 ), scale = 2 },
        { pos = Vector( -115,24.5,-13 ), scale = 2 },
        { pos = Vector( -115,-24.5,-13 ), scale = 2 },
    }
    ENT.EngineSmokeStrips = {
        { offset = Vector( 116, 0, 7 ), angle = Angle( -20, 0, 0 ), width = 50 },
    }

    ENT.EngineFireOffsets = {
        { offset = Vector( 116, 0, 7 ), angle = Angle( 0, 90, 0 ) }, 
    }

    ENT.Headlights = {
        { offset = Vector( 103,37,12 ) },
        { offset = Vector( 103,-37,12 ) },
    }

    ENT.LightSprites = {
-- reverse lights
        { type = "reverse", offset = Vector( -110,37,21 ), dir = Vector( -1, 0.5, 0 ), size = 30, color = COLOR_REARLIGHT },
        { type = "reverse", offset = Vector( -110,-37,21 ), dir = Vector( -1, -0.5, 0 ), size = 30, color = COLOR_REARLIGHT },	
-- brake lights 
		{ type = "brake", offset = Vector( -110,38,25 ), dir = Vector( -1, 0.5, 0 ), color = COLOR_REARLIGHT, size = 50 },   
		{ type = "brake", offset = Vector( -110,-38,25 ), dir = Vector( -1, -0.5, 0 ), color = COLOR_REARLIGHT, size = 50},	
-- rear lights 
		{ type = "taillight", offset = Vector( -110,39,15 ), dir = Vector( -1, 0.5, 0 ), color = COLOR_REARLIGHT, size = 40 },   
		{ type = "taillight", offset = Vector( -110,-39,15 ), dir = Vector( -1, -0.5, 0 ), color = COLOR_REARLIGHT, size = 40},	
-- headlights		
	--low
        { type = "headlight", offset = Vector( 103,37,12 ), dir = Vector( 1, 0, 0 ), size = 30 },
        { type = "headlight", offset = Vector( 103,-37,12 ), dir = Vector( 1, 0, 0 ), size = 30  },	
	--high
        { type = "headlight", offset = Vector( 103,37,12 ), dir = Vector( 1, 0, 0 ), size = 40, beamType = "high"  },
        { type = "headlight", offset = Vector( 103,-37,12 ), dir = Vector( 1, 0, 0 ), size = 40, beamType = "high"   },				
-- turn signals			
		--front
		{ type = "signal_left", offset = Vector( 100,39,19 ), dir = Vector( 1, 1, 0 ), color = Glide.DEFAULT_TURN_SIGNAL_COLOR, size = 10 },
        { type = "signal_right", offset = Vector( 100,-39,19 ), dir = Vector( 1, -1, 0 ), color = Glide.DEFAULT_TURN_SIGNAL_COLOR, size = 10 },
		--rear
		{ type = "signal_left", offset = Vector( -109,41,21 ), dir = Vector( -1, 0.5, 0 ), color = Glide.DEFAULT_TURN_SIGNAL_COLOR, size = 30 },
        { type = "signal_right", offset = Vector( -109,-41,21 ), dir = Vector( -1, -0.5, 0 ), color = Glide.DEFAULT_TURN_SIGNAL_COLOR, size = 30 },
    }
    ENT.SirenLights = {
        -- (red) lights
        { offset = Vector( 30.5, 9, 46 ), time = 0.0, size = 30, dir = Vector( 1, 0, 0 ), color = Glide.DEFAULT_SIREN_COLOR_A },
        { offset = Vector( 30.5, 9, 46 ), time = 0.25, size = 30, dir = Vector( 1, 0, 0 ), color = Glide.DEFAULT_SIREN_COLOR_A },
        { offset = Vector( 30, 13, 46 ), time = 0.0, size = 30, dir = Vector( 1, 0, 0 ), color = Glide.DEFAULT_SIREN_COLOR_A },
        { offset = Vector( 30, 13, 46 ), time = 0.25, size = 30, dir = Vector( 1, 0, 0 ), color = Glide.DEFAULT_SIREN_COLOR_A },
        { offset = Vector( 30, 17, 46 ), time = 0.0, size = 30, dir = Vector( 1, 0, 0 ), color = Glide.DEFAULT_SIREN_COLOR_A },
        { offset = Vector( 30, 17, 46 ), time = 0.25, size = 30, dir = Vector( 1, 0, 0 ), color = Glide.DEFAULT_SIREN_COLOR_A },
        { offset = Vector( 29, 21, 46 ), time = 0.0, size = 30, dir = Vector( 1, 0, 0 ), color = Glide.DEFAULT_SIREN_COLOR_A },
        { offset = Vector( 29, 21, 46 ), time = 0.25, size = 30, dir = Vector( 1, 0, 0 ), color = Glide.DEFAULT_SIREN_COLOR_A },
        { offset = Vector( 28.5, 26, 46 ), time = 0.0, size = 30, dir = Vector( 1, 0, 0 ), color = Glide.DEFAULT_SIREN_COLOR_A },
        { offset = Vector( 28.5, 26, 46 ), time = 0.25, size = 30, dir = Vector( 1, 0, 0 ), color = Glide.DEFAULT_SIREN_COLOR_A },

        { offset = Vector( -102, 17, 43 ), time = 0.0, size = 30, dir = Vector( -1, 0, 0 ), color = Glide.DEFAULT_SIREN_COLOR_A },
        { offset = Vector( -102, 17, 43 ), time = 0.25, size = 30, dir = Vector( -1, 0, 0 ), color = Glide.DEFAULT_SIREN_COLOR_A },
        { offset = Vector( -102, 12, 43 ), time = 0.0, size = 30, dir = Vector( -1, 0, 0 ), color = Glide.DEFAULT_SIREN_COLOR_A },
        { offset = Vector( -102, 12, 43 ), time = 0.25, size = 30, dir = Vector( -1, 0, 0 ), color = Glide.DEFAULT_SIREN_COLOR_A },
        { offset = Vector( -102, 7, 43 ), time = 0.0, size = 30, dir = Vector( -1, 0, 0 ), color = Glide.DEFAULT_SIREN_COLOR_A },
        { offset = Vector( -102, 7, 43 ), time = 0.25, size = 30, dir = Vector( -1, 0, 0 ), color = Glide.DEFAULT_SIREN_COLOR_A },
        { offset = Vector( -102, 2, 43 ), time = 0.0, size = 30, dir = Vector( -1, 0, 0 ), color = Glide.DEFAULT_SIREN_COLOR_A },
        { offset = Vector( -102, 2, 43 ), time = 0.25, size = 30, dir = Vector( -1, 0, 0 ), color = Glide.DEFAULT_SIREN_COLOR_A },

        -- (blue) lights
        { offset = Vector( 30.5, -9, 46 ), time = 0.5, size = 30, dir = Vector( 1, 0, 0 ), color = Glide.DEFAULT_SIREN_COLOR_B },
        { offset = Vector( 30.5, -9, 46 ), time = 0.75, size = 30, dir = Vector( 1, 0, 0 ), color = Glide.DEFAULT_SIREN_COLOR_B },
        { offset = Vector( 30, -13, 46 ), time = 0.5, size = 30, dir = Vector( 1, 0, 0 ), color = Glide.DEFAULT_SIREN_COLOR_B },
        { offset = Vector( 30, -13, 46 ), time = 0.75, size = 30, dir = Vector( 1, 0, 0 ), color = Glide.DEFAULT_SIREN_COLOR_B },
        { offset = Vector( 30, -17, 46 ), time = 0.5, size = 30, dir = Vector( 1, 0, 0 ), color = Glide.DEFAULT_SIREN_COLOR_B },
        { offset = Vector( 30, -17, 46 ), time = 0.75, size = 30, dir = Vector( 1, 0, 0 ), color = Glide.DEFAULT_SIREN_COLOR_B },
        { offset = Vector( 29, -21, 46 ), time = 0.5, size = 30, dir = Vector( 1, 0, 0 ), color = Glide.DEFAULT_SIREN_COLOR_B },
        { offset = Vector( 29, -21, 46 ), time = 0.75, size = 30, dir = Vector( 1, 0, 0 ), color = Glide.DEFAULT_SIREN_COLOR_B },
        { offset = Vector( 28.5, -26, 46 ), time = 0.5, size = 30, dir = Vector( 1, 0, 0 ), color = Glide.DEFAULT_SIREN_COLOR_B },
        { offset = Vector( 28.5, -26, 46 ), time = 0.75, size = 30, dir = Vector( 1, 0, 0 ), color = Glide.DEFAULT_SIREN_COLOR_B },

        { offset = Vector( -102, -17, 43 ), time = 0.5, size = 30, dir = Vector( -1, 0, 0 ), color = Glide.DEFAULT_SIREN_COLOR_B },
        { offset = Vector( -102, -17, 43 ), time = 0.75, size = 30, dir = Vector( -1, 0, 0 ), color = Glide.DEFAULT_SIREN_COLOR_B },
        { offset = Vector( -102, -12, 43 ), time = 0.5, size = 30, dir = Vector( -1, 0, 0 ), color = Glide.DEFAULT_SIREN_COLOR_B },
        { offset = Vector( -102, -12, 43 ), time = 0.75, size = 30, dir = Vector( -1, 0, 0 ), color = Glide.DEFAULT_SIREN_COLOR_B },
        { offset = Vector( -102, -7, 43 ), time = 0.5, size = 30, dir = Vector( -1, 0, 0 ), color = Glide.DEFAULT_SIREN_COLOR_B },
        { offset = Vector( -102, -7, 43 ), time = 0.75, size = 30, dir = Vector( -1, 0, 0 ), color = Glide.DEFAULT_SIREN_COLOR_B },
        { offset = Vector( -102, -2, 43 ), time = 0.5, size = 30, dir = Vector( -1, 0, 0 ), color = Glide.DEFAULT_SIREN_COLOR_B },
        { offset = Vector( -102, -2, 43 ), time = 0.75, size = 30, dir = Vector( -1, 0, 0 ), color = Glide.DEFAULT_SIREN_COLOR_B },

        { bodygroup = 6, time = 0.0 },
        { bodygroup = 6, time = 0.25 },
        { bodygroup = 7, time = 0.5 },
        { bodygroup = 7, time = 0.75 },
		}
    function ENT:OnCreateEngineStream( stream )
        stream.offset = Vector( 50, 0, 50 )
        stream:LoadPreset( "insurgent" )
    end
end

if SERVER then

    function ENT:InitializePhysics()
        self:SetSolid( SOLID_VPHYSICS )
        self:SetMoveType( MOVETYPE_VPHYSICS )
        self:PhysicsInit( SOLID_VPHYSICS, Vector( 5, 0, -10 ) )
    end
    ENT.LightBodygroups = {
        { type = "headlight", bodyGroupId = 1, subModelId = 1 },
        { type = "brake", bodyGroupId = 2, subModelId = 1 },
        { type = "signal_right", bodyGroupId = 3, subModelId = 1 },
        { type = "signal_left", bodyGroupId = 4, subModelId = 1 },
        { type = "reverse", bodyGroupId = 5, subModelId = 1 },
    }

    ENT.SpawnPositionOffset = Vector( 0, 0, 20 )
    ENT.ChassisMass = 1700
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

        self:SetMinRPMTorque( 3000 )
        self:SetMaxRPMTorque( 4200 )
        self:SetMinRPM( 2000 ) 
        self:SetMaxRPM( 16000 ) 

        self:SetMaxSteerAngle( 40 )
        self:SetSteerConeChangeRate( 5 )
        self:SetSteerConeMaxSpeed( 800 )
        self:SetSteerConeMaxAngle( 0.30 )
		self:SetCounterSteer ( 0.2 )

        self:SetForwardTractionMax( 4500 )
        self:SetSideTractionMultiplier( 35 )
        self:SetSideTractionMaxAng( 40 )
        self:SetSideTractionMax( 3800 )
        self:SetSideTractionMin( 2400 )
		
		self:SetTurboCharged( false )
		self:SetFastTransmission( false ) 

        self:CreateSeat( Vector( 0,21,-1 ), Angle( 0, -90, 0 ), Vector( 20.0,80,50 ), true )
		
        self:CreateSeat( Vector( 18, -21, 1 ), Angle( 0, -90, 18 ), Vector( 20.0,-80,50 ), true )       
		self:CreateSeat( Vector( -32, -21, -1 ), Angle( 0, -90, 10 ), Vector( -38.0,-80,50 ), true )
		self:CreateSeat( Vector( -32, 21, -1 ), Angle( 0, -90, 10 ), Vector( -38.0,80,50  ), true )
		self:CreateSeat( Vector( -32, 0, -1 ), Angle( 0, -90, 10 ), Vector( -38.0,80,50  ), true )

        self:CreateWheel( Vector( 76,38,-3 ), {
            model = "models/glide/gtav/declasse_alamo/declasse_alamo_wheel.mdl",
            modelAngle = Angle( 0, 0, 0 ),
           useModelSize = true,
            steerMultiplier = 1,
        } )

        self:CreateWheel( Vector( 76,-38,-3 ), {
            model = "models/glide/gtav/declasse_alamo/declasse_alamo_wheel.mdl",
            modelAngle = Angle( 0, 180, 0 ),
           useModelSize = true,
            steerMultiplier = 1,
        } )

        self:CreateWheel( Vector( -62,38,-3 ), {
            model = "models/glide/gtav/declasse_alamo/declasse_alamo_wheel.mdl",
            modelAngle = Angle( 0, 0, 0 ),
           useModelSize = true,
        } )

        self:CreateWheel( Vector(-62,-38,-3 ), {
            model = "models/glide/gtav/declasse_alamo/declasse_alamo_wheel.mdl",
            modelAngle = Angle( 0, 180, 0 ),
           useModelSize = true,
        } )        

    end
	
end


