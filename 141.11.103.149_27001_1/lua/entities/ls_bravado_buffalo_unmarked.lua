-- oink.industries
-- lua source: lua/entities/ls_bravado_buffalo_unmarked.lua
AddCSLuaFile()

ENT.Type = "anim"
ENT.Base = "base_glide_car" 
ENT.PrintName = "Bravado Buffalo Unmarked"
ENT.GlideCategory = "Los Santos - Emergency"
ENT.ChassisModel = "models/glide/gtav/bravado_buffalo/bravado_buffalo_unmarked.mdl"
ENT.ExplosionGibs = { "models/glide/gtav/bravado_buffalo/bravado_buffalo_unmarked.mdl" }
ENT.Author = "Exidnost, Rockstar Games, 11john11, Pieske"
ENT.IconOverride = "gui/gtav/Bravado Buffalo Unmarked.png"
ENT.CanSwitchSiren = true
if CLIENT then
    ENT.CameraOffset = Vector( -280, 0, 45 )
    ENT.CameraAngleOffset = Angle( 5, 0, 0 )
    ENT.ExhaustAlpha = 30
    ENT.ExhaustOffsets = {
        { pos = Vector( -111,23,-15 ), scale = 2 },
        { pos = Vector( -111,-23,-15 ), scale = 2 },
    }
    ENT.EngineSmokeStrips = {
        { offset = Vector( 108, 0, -2 ), angle = Angle( -20, 0, 0 ), width = 40 },
    }

    ENT.EngineFireOffsets = {
        { offset = Vector( 108, 0, -2 ), angle = Angle( 0, 90, 0 ) }, 
    }

    ENT.Headlights = {
        { offset = Vector( 97,31,5 ) },
        { offset = Vector( 97,-31,5 ) },
    }

    ENT.LightSprites = {
-- reverse lights
        { type = "reverse", offset = Vector( -104,32,6 ), dir = Vector( -1, 0, 0 ), size = 40, color = COLOR_REARLIGHT },
        { type = "reverse", offset = Vector( -104,-32,6 ), dir = Vector( -1, 0, 0 ), size = 40, color = COLOR_REARLIGHT },	
-- brake lights 
		{ type = "brake", offset = Vector( -102,32,10 ), dir = Vector( -1, 0, 0 ), color = COLOR_REARLIGHT, size = 50 },   
		{ type = "brake", offset = Vector( -102,-32,10 ), dir = Vector( -1, 0, 0 ), color = COLOR_REARLIGHT, size = 50},	
-- rear lights 
		{ type = "taillight", offset = Vector( -101,37,10 ), dir = Vector( -1, 0, 0 ), color = COLOR_REARLIGHT, size = 50 },   
		{ type = "taillight", offset = Vector( -101,-37,10 ), dir = Vector( -1, 0, 0 ), color = COLOR_REARLIGHT, size = 50},	
-- headlights		
	--low
        { type = "headlight", offset = Vector( 97,31,5 ), dir = Vector( 1, 0, 0 ), size = 30 },
        { type = "headlight", offset = Vector( 97,-31,5 ), dir = Vector( 1, 0, 0 ), size = 30  },	
	--high
        { type = "headlight", offset = Vector( 97,31,5 ), dir = Vector( 1, 0, 0 ), size = 40, beamType = "high"  },
        { type = "headlight", offset = Vector( 97,-31,5 ), dir = Vector( 1, 0, 0 ), size = 40, beamType = "high"   },				
-- turn signals			
		--front
		{ type = "signal_left", offset = Vector( 101,33,-5 ), dir = Vector( 1, 1, 0 ), color = Glide.DEFAULT_TURN_SIGNAL_COLOR, size = 20 },
        { type = "signal_right", offset = Vector( 101,-33,-5 ), dir = Vector( 1, -1, 0 ), color = Glide.DEFAULT_TURN_SIGNAL_COLOR, size = 20 },
		--rear
		{ type = "signal_left", offset = Vector( -101,33,15 ), dir = Vector( -1, 1, 0 ), color = Glide.DEFAULT_TURN_SIGNAL_COLOR, size = 20 },
        { type = "signal_right", offset = Vector( -101,-33,15 ), dir = Vector( -1, -1, 0 ), color = Glide.DEFAULT_TURN_SIGNAL_COLOR, size = 20 },
    }
    ENT.SirenLights = {
        -- (red) lights
        { offset = Vector( 21, 3, 29 ), time = 0.0, dir = Vector( 1, 0, 0 ), color = Glide.DEFAULT_SIREN_COLOR_A },
        { offset = Vector( 21, 3, 29 ), time = 0.25, dir = Vector( 1, 0, 0 ), color = Glide.DEFAULT_SIREN_COLOR_A },
        { offset = Vector( 20, 7, 29 ), time = 0.0, dir = Vector( 1, 0, 0 ), color = Glide.DEFAULT_SIREN_COLOR_A },
        { offset = Vector( 20, 7, 29 ), time = 0.25, dir = Vector( 1, 0, 0 ), color = Glide.DEFAULT_SIREN_COLOR_A },
        { offset = Vector( 21, 11, 29 ), time = 0.0, dir = Vector( 1, 0, 0 ), color = Glide.DEFAULT_SIREN_COLOR_A },
        { offset = Vector( 21, 11, 29 ), time = 0.25, dir = Vector( 1, 0, 0 ), color = Glide.DEFAULT_SIREN_COLOR_A },
        { offset = Vector( 20, 16, 29 ), time = 0.0, dir = Vector( 1, 0, 0 ), color = Glide.DEFAULT_SIREN_COLOR_A },
        { offset = Vector( 20, 16, 29 ), time = 0.25, dir = Vector( 1, 0, 0 ), color = Glide.DEFAULT_SIREN_COLOR_A },

        { offset = Vector( -74, 23, 21 ), time = 0.0, dir = Vector( -1, 0, 0 ), color = Glide.DEFAULT_SIREN_COLOR_A },
        { offset = Vector( -74, 23, 21 ), time = 0.25, dir = Vector( -1, 0, 0 ), color = Glide.DEFAULT_SIREN_COLOR_A },
        { offset = Vector( -74, 18, 21 ), time = 0.0, dir = Vector( -1, 0, 0 ), color = Glide.DEFAULT_SIREN_COLOR_A },
        { offset = Vector( -74, 18, 21 ), time = 0.25, dir = Vector( -1, 0, 0 ), color = Glide.DEFAULT_SIREN_COLOR_A },

        -- (blue) lights
        { offset = Vector( 21, -3, 29 ), time = 0.5, dir = Vector( 1, 0, 0 ), color = Glide.DEFAULT_SIREN_COLOR_B },
        { offset = Vector( 21, -3, 29 ), time = 0.75, dir = Vector( 1, 0, 0 ), color = Glide.DEFAULT_SIREN_COLOR_B },
        { offset = Vector( 20, -7, 29 ), time = 0.5, dir = Vector( 1, 0, 0 ), color = Glide.DEFAULT_SIREN_COLOR_B },
        { offset = Vector( 20, -7, 29 ), time = 0.75, dir = Vector( 1, 0, 0 ), color = Glide.DEFAULT_SIREN_COLOR_B },
        { offset = Vector( 21, -11, 29 ), time = 0.5, dir = Vector( 1, 0, 0 ), color = Glide.DEFAULT_SIREN_COLOR_B },
        { offset = Vector( 21, -11, 29 ), time = 0.75, dir = Vector( 1, 0, 0 ), color = Glide.DEFAULT_SIREN_COLOR_B },
        { offset = Vector( 20, -16, 29 ), time = 0.5, dir = Vector( 1, 0, 0 ), color = Glide.DEFAULT_SIREN_COLOR_B },
        { offset = Vector( 20, -16, 29 ), time = 0.75, dir = Vector( 1, 0, 0 ), color = Glide.DEFAULT_SIREN_COLOR_B },

        { offset = Vector( -74, -23, 21 ), time = 0.5, dir = Vector( -1, 0, 0 ), color = Glide.DEFAULT_SIREN_COLOR_B },
        { offset = Vector( -74, -23, 21 ), time = 0.75, dir = Vector( -1, 0, 0 ), color = Glide.DEFAULT_SIREN_COLOR_B },
        { offset = Vector( -74, -18, 21 ), time = 0.5, dir = Vector( -1, 0, 0 ), color = Glide.DEFAULT_SIREN_COLOR_B },
        { offset = Vector( -74, -18, 21 ), time = 0.75, dir = Vector( -1, 0, 0 ), color = Glide.DEFAULT_SIREN_COLOR_B },
 
        { bodygroup = 6, time = 0.5 },
        { bodygroup = 6, time = 0.75 },
        { bodygroup = 7, time = 0.0 },
        { bodygroup = 7, time = 0.25 },
		}
    function ENT:OnCreateEngineStream( stream )
        stream.offset = Vector( 50, 0, 50 )
        stream:LoadPreset( "dukes" )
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
        { type = "brake", bodyGroupId = 2, subModelId = 1 },
        { type = "signal_right", bodyGroupId = 3, subModelId = 1 },
        { type = "signal_left", bodyGroupId = 4, subModelId = 1 },
        { type = "reverse", bodyGroupId = 5, subModelId = 1 },
    }

    ENT.SpawnPositionOffset = Vector( 0, 0, 20 )
    ENT.ChassisMass = 1300
    ENT.IsHeavyVehicle = false
    ENT.BurnoutForce = 30
    ENT.UnflipForce = 50
    ENT.AirControlForce = Vector( 0.5, 0.3, 0.5 )
    ENT.AirMaxAngularVelocity = Vector( 50, 100, 50 )

    function ENT:GetGears()
        return {
            [-1] = 2.0,
            [0] = 0,
            [1] = 1.8,
            [2] = 1.4,
            [3] = 1.0,
            [4] = 0.7,
            [5] = 0.6,
            [6] = 0.3
        }
    end

    function ENT:CreateFeatures()
		self:SetColor( Color( 25, 25, 25, 255 ) )
        local randomSkin = math.random(0, 3)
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
        self:SetMaxRPMTorque( 4000 )
        self:SetMinRPM( 2000 ) 
        self:SetMaxRPM( 12000 ) 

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
		
		self:SetTurboCharged( false )
		self:SetFastTransmission( false ) 

        self:CreateSeat( Vector( -9,19,-16 ), Angle( 0, -90, 0 ), Vector( 20.0,80,50 ), true )
		
        self:CreateSeat( Vector( 7, -19, -13 ), Angle( 0, -90, 18 ), Vector( 20.0,-80,50 ), true )       
		self:CreateSeat( Vector( -35, -19, -11 ), Angle( 0, -90, 18 ), Vector( -38.0,-80,50 ), true )
		self:CreateSeat( Vector( -35, 19, -11 ), Angle( 0, -90, 18 ), Vector( -38.0,80,50  ), true )
		self:CreateSeat( Vector( -35, 0, -11 ), Angle( 0, -90, 18 ), Vector( -38.0,80,50  ), true )

        self:CreateWheel( Vector( 72,36,-2 ), {
            model = "models/glide/gtav/bravado_buffalo/bravado_buffalo_wheel_1.mdl",
            modelAngle = Angle( 0, 0, 0 ),
           useModelSize = true,
            steerMultiplier = 1,
        } )

        self:CreateWheel( Vector( 72,-36,-2 ), {
            model = "models/glide/gtav/bravado_buffalo/bravado_buffalo_wheel_1.mdl",
            modelAngle = Angle( 0, 180, 0 ),
           useModelSize = true,
            steerMultiplier = 1,
        } )

        self:CreateWheel( Vector( -65,36,-2 ), {
            model = "models/glide/gtav/bravado_buffalo/bravado_buffalo_wheel_1.mdl",
            modelAngle = Angle( 0, 0, 0 ),
           useModelSize = true,
        } )

        self:CreateWheel( Vector(-65,-36,-2 ), {
            model = "models/glide/gtav/bravado_buffalo/bravado_buffalo_wheel_1.mdl",
            modelAngle = Angle( 0, 180, 0 ),
           useModelSize = true,
        } )        

    end
	
end


