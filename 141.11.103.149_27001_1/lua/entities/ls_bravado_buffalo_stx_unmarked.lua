-- oink.industries
-- lua source: lua/entities/ls_bravado_buffalo_stx_unmarked.lua
AddCSLuaFile()

ENT.Type = "anim"
ENT.Base = "base_glide_car" 
ENT.PrintName = "Bravado Buffalo STX Unmarked"
ENT.GlideCategory = "Los Santos - Emergency"
ENT.ChassisModel = "models/glide/gtav/bravado_buffalo_stx/bravado_buffalo_stx_unmarked.mdl"
ENT.ExplosionGibs = { "models/glide/gtav/bravado_buffalo_stx/bravado_buffalo_stx_unmarked.mdl" }
ENT.Author = "Exidnost, Rockstar Games, 11john11, Pieske"
ENT.IconOverride = "gui/gtav/Bravado Buffalo STX Unmarked.png"
ENT.CanSwitchSiren = true
if CLIENT then
    ENT.CameraOffset = Vector( -280, 0, 45 )
    ENT.CameraAngleOffset = Angle( 5, 0, 0 )
    ENT.ExhaustAlpha = 30
    ENT.ExhaustOffsets = {
        { pos = Vector( -114,20,-11 ), scale = 2 },
        { pos = Vector( -114,-20,-11 ), scale = 2 },
    }
    ENT.EngineSmokeStrips = {
        { offset = Vector( 107, 0, 5 ), angle = Angle( -20, 0, 0 ), width = 50 },
    }

    ENT.EngineFireOffsets = {
        { offset = Vector( 107, 0, 5 ), angle = Angle( 0, 90, 0 ) }, 
    }

    ENT.Headlights = {
        { offset = Vector( 91,35,8 ) },
        { offset = Vector( 91,-35,8 ) },
    }

    ENT.LightSprites = {
-- reverse lights
        { type = "reverse", offset = Vector( -108,22,18 ), dir = Vector( -1, 0, 0 ), size = 40, color = COLOR_REARLIGHT },
        { type = "reverse", offset = Vector( -108,-22,18 ), dir = Vector( -1, 0, 0 ), size = 40, color = COLOR_REARLIGHT },	
-- brake lights 
		{ type = "brake", offset = Vector( -109,20,19 ), dir = Vector( -1, 0, 0 ), color = COLOR_REARLIGHT, size = 50 },   
		{ type = "brake", offset = Vector( -109,-20,19 ), dir = Vector( -1, 0, 0 ), color = COLOR_REARLIGHT, size = 50},	
-- rear lights 
		{ type = "taillight", offset = Vector( -105,32,18 ), dir = Vector( -1, 0, 0 ), color = COLOR_REARLIGHT, size = 50 },   
		{ type = "taillight", offset = Vector( -105,-32,18 ), dir = Vector( -1, 0, 0 ), color = COLOR_REARLIGHT, size = 50},	
-- headlights		
	--low
        { type = "headlight", offset = Vector( 91,35,8 ), dir = Vector( 1, 0, 0 ), size = 30 },
        { type = "headlight", offset = Vector( 91,-35,8 ), dir = Vector( 1, 0, 0 ), size = 30  },	
	--high
        { type = "headlight", offset = Vector( 91,35,8 ), dir = Vector( 1, 0, 0 ), size = 40, beamType = "high"  },
        { type = "headlight", offset = Vector( 91,-35,8 ), dir = Vector( 1, 0, 0 ), size = 40, beamType = "high"   },				
-- turn signals			
		--rear
		{ type = "signal_left", offset = Vector( -106,28,18 ), dir = Vector( -1, 1, 0 ), color = Glide.DEFAULT_TURN_SIGNAL_COLOR, size = 20 },
        { type = "signal_right", offset = Vector( -106,-28,18 ), dir = Vector( -1, -1, 0 ), color = Glide.DEFAULT_TURN_SIGNAL_COLOR, size = 20 },
    }
    ENT.SirenLights = {
        -- (red) lights
        { offset = Vector( 15.5, 8, 36 ), time = 0.0, dir = Vector( 1, 0, 0 ), color = Glide.DEFAULT_SIREN_COLOR_A },
        { offset = Vector( 15.5, 8, 36 ), time = 0.25, dir = Vector( 1, 0, 0 ), color = Glide.DEFAULT_SIREN_COLOR_A },
        { offset = Vector( 15, 13, 36 ), time = 0.0, dir = Vector( 1, 0, 0 ), color = Glide.DEFAULT_SIREN_COLOR_A },
        { offset = Vector( 15, 13, 36 ), time = 0.25, dir = Vector( 1, 0, 0 ), color = Glide.DEFAULT_SIREN_COLOR_A },
        { offset = Vector( 15, 18, 36 ), time = 0.0, dir = Vector( 1, 0, 0 ), color = Glide.DEFAULT_SIREN_COLOR_A },
        { offset = Vector( 15, 18, 36 ), time = 0.25, dir = Vector( 1, 0, 0 ), color = Glide.DEFAULT_SIREN_COLOR_A },
        { offset = Vector( 14, 22, 36 ), time = 0.0, dir = Vector( 1, 0, 0 ), color = Glide.DEFAULT_SIREN_COLOR_A },
        { offset = Vector( 14, 22, 36 ), time = 0.25, dir = Vector( 1, 0, 0 ), color = Glide.DEFAULT_SIREN_COLOR_A },

        { offset = Vector( -74, 16, 27 ), time = 0.0, dir = Vector( -1, 0, 0 ), color = Glide.DEFAULT_SIREN_COLOR_A },
        { offset = Vector( -74, 16, 27 ), time = 0.25, dir = Vector( -1, 0, 0 ), color = Glide.DEFAULT_SIREN_COLOR_A },
        { offset = Vector( -74, 11, 27 ), time = 0.0, dir = Vector( -1, 0, 0 ), color = Glide.DEFAULT_SIREN_COLOR_A },
        { offset = Vector( -74, 11, 27 ), time = 0.25, dir = Vector( -1, 0, 0 ), color = Glide.DEFAULT_SIREN_COLOR_A },
        { offset = Vector( -74, 7, 27 ), time = 0.0, dir = Vector( -1, 0, 0 ), color = Glide.DEFAULT_SIREN_COLOR_A },
        { offset = Vector( -74, 7, 27 ), time = 0.25, dir = Vector( -1, 0, 0 ), color = Glide.DEFAULT_SIREN_COLOR_A },
        { offset = Vector( -74, 2, 27 ), time = 0.0, dir = Vector( -1, 0, 0 ), color = Glide.DEFAULT_SIREN_COLOR_A },
        { offset = Vector( -74, 2, 27 ), time = 0.25, dir = Vector( -1, 0, 0 ), color = Glide.DEFAULT_SIREN_COLOR_A },

        { offset = Vector( 103, 9, 4 ), time = 0.0, dir = Vector( 1, 0, 0 ), color = Glide.DEFAULT_SIREN_COLOR_A },
        { offset = Vector( 103, 9, 4 ), time = 0.25, dir = Vector( 1, 0, 0 ), color = Glide.DEFAULT_SIREN_COLOR_A },

        -- (blue) lights
        { offset = Vector( 15.5, -8, 36 ), time = 0.5, dir = Vector( 1, 0, 0 ), color = Glide.DEFAULT_SIREN_COLOR_B },
        { offset = Vector( 15.5, -8, 36 ), time = 0.75, dir = Vector( 1, 0, 0 ), color = Glide.DEFAULT_SIREN_COLOR_B },
        { offset = Vector( 15, -13, 36 ), time = 0.5, dir = Vector( 1, 0, 0 ), color = Glide.DEFAULT_SIREN_COLOR_B },
        { offset = Vector( 15, -13, 36 ), time = 0.75, dir = Vector( 1, 0, 0 ), color = Glide.DEFAULT_SIREN_COLOR_B },
        { offset = Vector( 15, -18, 36 ), time = 0.5, dir = Vector( 1, 0, 0 ), color = Glide.DEFAULT_SIREN_COLOR_B },
        { offset = Vector( 15, -18, 36 ), time = 0.75, dir = Vector( 1, 0, 0 ), color = Glide.DEFAULT_SIREN_COLOR_B },
        { offset = Vector( 14, -22, 36 ), time = 0.5, dir = Vector( 1, 0, 0 ), color = Glide.DEFAULT_SIREN_COLOR_B },
        { offset = Vector( 14, -22, 36 ), time = 0.75, dir = Vector( 1, 0, 0 ), color = Glide.DEFAULT_SIREN_COLOR_B },

        { offset = Vector( -74, -16, 27 ), time = 0.5, dir = Vector( -1, 0, 0 ), color = Glide.DEFAULT_SIREN_COLOR_B },
        { offset = Vector( -74, -16, 27 ), time = 0.75, dir = Vector( -1, 0, 0 ), color = Glide.DEFAULT_SIREN_COLOR_B },
        { offset = Vector( -74, -11, 27 ), time = 0.5, dir = Vector( -1, 0, 0 ), color = Glide.DEFAULT_SIREN_COLOR_B },
        { offset = Vector( -74, -11, 27 ), time = 0.75, dir = Vector( -1, 0, 0 ), color = Glide.DEFAULT_SIREN_COLOR_B },
        { offset = Vector( -74, -7, 27 ), time = 0.5, dir = Vector( -1, 0, 0 ), color = Glide.DEFAULT_SIREN_COLOR_B },
        { offset = Vector( -74, -7, 27 ), time = 0.75, dir = Vector( -1, 0, 0 ), color = Glide.DEFAULT_SIREN_COLOR_B },
        { offset = Vector( -74, -2, 27 ), time = 0.5, dir = Vector( -1, 0, 0 ), color = Glide.DEFAULT_SIREN_COLOR_B },
        { offset = Vector( -74, -2, 27 ), time = 0.75, dir = Vector( -1, 0, 0 ), color = Glide.DEFAULT_SIREN_COLOR_B },
 
        { offset = Vector( 103, -9, 4 ), time = 0.5, dir = Vector( 1, 0, 0 ), color = Glide.DEFAULT_SIREN_COLOR_B },
        { offset = Vector( 103, -9, 4 ), time = 0.75, dir = Vector( 1, 0, 0 ), color = Glide.DEFAULT_SIREN_COLOR_B },

        { bodygroup = 6, time = 0.0 },
        { bodygroup = 6, time = 0.25 },
        { bodygroup = 7, time = 0.5 },
        { bodygroup = 7, time = 0.75 },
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

        self:SetMinRPMTorque( 3200 )
        self:SetMaxRPMTorque( 4200 )
        self:SetMinRPM( 2000 ) 
        self:SetMaxRPM( 16000 ) 

        self:SetMaxSteerAngle( 40 )
        self:SetSteerConeChangeRate( 5 )
        self:SetSteerConeMaxSpeed( 800 )
        self:SetSteerConeMaxAngle( 0.30 )
		self:SetCounterSteer ( 0.2 )

        self:SetForwardTractionMax( 4100 )
        self:SetSideTractionMultiplier( 35 )
        self:SetSideTractionMaxAng( 40 )
        self:SetSideTractionMax( 3800 )
        self:SetSideTractionMin( 2400 )
		
		self:SetTurboCharged( false )
		self:SetFastTransmission( false ) 

        self:CreateSeat( Vector( -16,17,-11 ), Angle( 0, -90, 0 ), Vector( 20.0,80,50 ), true )
		
        self:CreateSeat( Vector( 0, -18, -7 ), Angle( 0, -90, 18 ), Vector( 20.0,-80,50 ), true )       
		self:CreateSeat( Vector( -40, -18, -7 ), Angle( 0, -90, 18 ), Vector( -38.0,-80,50 ), true )
		self:CreateSeat( Vector( -40, 18, -7 ), Angle( 0, -90, 18 ), Vector( -38.0,80,50  ), true )
		self:CreateSeat( Vector( -40, 0, -7 ), Angle( 0, -90, 18 ), Vector( -38.0,80,50  ), true )

        self:CreateWheel( Vector( 68,36,3 ), {
            model = "models/glide/gtav/bravado_buffalo/bravado_buffalo_wheel_1.mdl",
            modelAngle = Angle( 0, 0, 0 ),
           useModelSize = true,
            steerMultiplier = 1,
        } )

        self:CreateWheel( Vector( 68,-36,3 ), {
            model = "models/glide/gtav/bravado_buffalo/bravado_buffalo_wheel_1.mdl",
            modelAngle = Angle( 0, 180, 0 ),
           useModelSize = true,
            steerMultiplier = 1,
        } )

        self:CreateWheel( Vector( -68,36,3 ), {
            model = "models/glide/gtav/bravado_buffalo/bravado_buffalo_wheel_1.mdl",
            modelAngle = Angle( 0, 0, 0 ),
           useModelSize = true,
        } )

        self:CreateWheel( Vector(-68,-36,3 ), {
            model = "models/glide/gtav/bravado_buffalo/bravado_buffalo_wheel_1.mdl",
            modelAngle = Angle( 0, 180, 0 ),
           useModelSize = true,
        } )        

    end
	
end


