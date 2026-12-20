-- oink.industries
-- lua source: lua/entities/exid_jeep_cherokee_xj_bm.lua
AddCSLuaFile()

ENT.Type = "anim"
ENT.Base = "base_glide_car" 
ENT.PrintName = "Jeep Cherokee XJ Black Mesa"
ENT.GlideCategory = "Exidnost - Emergency"
ENT.ChassisModel = "models/glide/exid/jeep_cherokee_xj.mdl"
ENT.ExplosionGibs = { "models/glide/exid/jeep_cherokee_xj.mdl" }
ENT.Author = "codexito, Exidnost"
ENT.IconOverride = "gui/glide/exid/jeep_cherokee_xj_bm.png"

function ENT:GetFirstPersonOffset( _, localEyePos )
    localEyePos[3] = localEyePos[3] + 7
    return localEyePos
end

ENT.CanSwitchSiren = true
if CLIENT then
    ENT.HornSound = "left4dead/vehicles/van_horn.wav"
    ENT.StartSound = "left4dead/vehicles/van_ignition_start.wav"
    ENT.StoppedSound = "left4dead/vehicles/van_stop.wav"
    ENT.CameraOffset = Vector( -250, 0, 60 )
    ENT.CameraAngleOffset = Angle( 5, 0, 0 )
    ENT.ExhaustAlpha = 30
    ENT.ExhaustOffsets = {
        { pos = Vector( -85,39,-5 ), angle = Angle( -10, -70, 0 ), scale = 2 },
    }
    ENT.EngineSmokeStrips = {
        { offset = Vector( 94, 0, 10 ), angle = Angle( -20, 0, 0 ), width = 40 },
    }

    ENT.EngineFireOffsets = {
        { offset = Vector( 94, 0, 10 ), angle = Angle( 0, 90, 0 ) }, 
    }

    ENT.Headlights = {
        { offset = Vector( 90,27,14.5 ) },
        { offset = Vector( 90,-27,14.5 ) },
    }

    ENT.LightSprites = {
-- reverse lights
        { type = "reverse", offset = Vector( -93,33,9 ), dir = Vector( -1, 0, 0 ), size = 50, color = COLOR_REARLIGHT, spriteMaterial = Material( "models/glide/gtav/corona" ) },
        { type = "reverse", offset = Vector( -93,-33,9 ), dir = Vector( -1, 0, 0 ), size = 50, color = COLOR_REARLIGHT, spriteMaterial = Material( "models/glide/gtav/corona" ) },	
-- brake lights 
		{ type = "brake", offset = Vector( -93,33,17 ), dir = Vector( -1, 0, 0 ), color = COLOR_REARLIGHT, size = 50, spriteMaterial = Material( "models/glide/gtav/corona" ) },   
		{ type = "brake", offset = Vector( -93,-33,17 ), dir = Vector( -1, 0, 0 ), color = COLOR_REARLIGHT, size = 50, spriteMaterial = Material( "models/glide/gtav/corona" )},	
-- rear lights 
		{ type = "taillight", offset = Vector( -93,33,17 ), dir = Vector( -1, 0, 0 ), color = COLOR_REARLIGHT, size = 60, spriteMaterial = Material( "models/glide/gtav/corona" ) },   
		{ type = "taillight", offset = Vector( -93,-33,17 ), dir = Vector( -1, 0, 0 ), color = COLOR_REARLIGHT, size = 60, spriteMaterial = Material( "models/glide/gtav/corona" )},	
-- headlights		
	--low
        { type = "headlight", offset = Vector( 90,27,14.5 ), dir = Vector( 1, 0, 0 ), size = 50, spriteMaterial = Material( "models/glide/gtav/corona" ) },
        { type = "headlight", offset = Vector( 90,-27,14.5 ), dir = Vector( 1, 0, 0 ), size = 50, spriteMaterial = Material( "models/glide/gtav/corona" )  },	
	--high
        { type = "headlight", offset = Vector( 90,27,14.5 ), dir = Vector( 1, 0, 0 ), size = 60, spriteMaterial = Material( "models/glide/gtav/corona" ), beamType = "high"  },
        { type = "headlight", offset = Vector( 90,-27,14.5 ), dir = Vector( 1, 0, 0 ), size = 60, spriteMaterial = Material( "models/glide/gtav/corona" ), beamType = "high"   },				
-- turn signals			
		--front
		{ type = "signal_left", offset = Vector( 91,26,9 ), dir = Vector( 1, 0, 0 ), color = Glide.DEFAULT_TURN_SIGNAL_COLOR, size = 40, spriteMaterial = Material( "models/glide/gtav/corona" ) },
        { type = "signal_right", offset = Vector( 91,-26,9 ), dir = Vector( 1, 0, 0 ), color = Glide.DEFAULT_TURN_SIGNAL_COLOR, size = 40, spriteMaterial = Material( "models/glide/gtav/corona" ) },
		{ type = "signal_left", offset = Vector( 89,33,12 ), dir = Vector( 1, 1, 0 ), color = Glide.DEFAULT_TURN_SIGNAL_COLOR, size = 30, spriteMaterial = Material( "models/glide/gtav/corona" ) },
        { type = "signal_right", offset = Vector( 89,-33,12 ), dir = Vector( 1, -1, 0 ), color = Glide.DEFAULT_TURN_SIGNAL_COLOR, size = 30, spriteMaterial = Material( "models/glide/gtav/corona" ) },
		--rear
		{ type = "signal_left", offset = Vector( -93,33,11 ), dir = Vector( -1, 0, 0 ), color = Glide.DEFAULT_TURN_SIGNAL_COLOR, size = 60, spriteMaterial = Material( "models/glide/gtav/corona" ) },
        { type = "signal_right", offset = Vector( -93,-33,11 ), dir = Vector( -1, 0, 0 ), color = Glide.DEFAULT_TURN_SIGNAL_COLOR, size = 60, spriteMaterial = Material( "models/glide/gtav/corona" ) },
    }
    ENT.SirenLights = {
        -- (red) lights
        { offset = Vector( -13,11,57 ), time = 0.0, size = 80, color = Glide.DEFAULT_SIREN_COLOR_A, spriteMaterial = Material( "models/glide/gtav/corona" ) },
        { offset = Vector( -13,11,57 ), time = 0.25, size = 80, color = Glide.DEFAULT_SIREN_COLOR_A, spriteMaterial = Material( "models/glide/gtav/corona" ) },
        { offset = Vector( -13,21,57 ), time = 0.05, size = 80, color = Glide.DEFAULT_SIREN_COLOR_A, spriteMaterial = Material( "models/glide/gtav/corona" ) },
        { offset = Vector( -13,21,57 ), time = 0.3, size = 80, color = Glide.DEFAULT_SIREN_COLOR_A, spriteMaterial = Material( "models/glide/gtav/corona" ) },
        -- (blue) lights
        { offset = Vector( -13,-11,57 ), time = 0.5, size = 80, color = Glide.DEFAULT_SIREN_COLOR_B, spriteMaterial = Material( "models/glide/gtav/corona" ) },
        { offset = Vector( -13,-11,57 ), time = 0.75, size = 80, color = Glide.DEFAULT_SIREN_COLOR_B, spriteMaterial = Material( "models/glide/gtav/corona" ) },
        { offset = Vector( -13,-21,57 ), time = 0.55, size = 80, color = Glide.DEFAULT_SIREN_COLOR_B, spriteMaterial = Material( "models/glide/gtav/corona" ) },
        { offset = Vector( -13,-21,57 ), time = 0.8, size = 80, color = Glide.DEFAULT_SIREN_COLOR_B, spriteMaterial = Material( "models/glide/gtav/corona" ) },
		}
    function ENT:OnCreateEngineStream( stream )
        stream.offset = Vector( 50, 0, 50 )
        stream:LoadPreset( "l4d_van" )
    end
end

if SERVER then

    function ENT:InitializePhysics()
        self:SetSolid( SOLID_VPHYSICS )
        self:SetMoveType( MOVETYPE_VPHYSICS )
        self:PhysicsInit( SOLID_VPHYSICS, Vector( 0, 0, -10 ) )
    end
    ENT.LightBodygroups = {
        { type = "headlight", bodyGroupId = 1, subModelId = 1 },
        { type = "brake_or_taillight", bodyGroupId = 2, subModelId = 1 },
        { type = "signal_right", bodyGroupId = 3, subModelId = 1 },
        { type = "signal_left", bodyGroupId = 4, subModelId = 1 },
        { type = "reverse", bodyGroupId = 5, subModelId = 1 },
    }
    ENT.SpawnPositionOffset = Vector( 0, 0, 20 )
    ENT.ChassisMass = 1500
    ENT.IsHeavyVehicle = false
    ENT.BurnoutForce = 30
    ENT.UnflipForce = 50
    ENT.AirControlForce = Vector( 0.5, 0.3, 0.5 )
    ENT.AirMaxAngularVelocity = Vector( 50, 100, 50 )

    function ENT:GetGears()
        return {
            [-1] = 1.4,
            [0] = 0,
            [1] = 1.4,
            [2] = 0.7,
            [3] = 0.5,
            [4] = 0.3,
            [5] = 0.1,
            [6] = 0.05
        }
    end

    function ENT:CreateFeatures()
		self:SetColor( Color( 255, 255, 255, 255 ) )
        self:SetSkin(2)
        self:SetBodygroup(6,1)
        self:SetBodygroup(7,1)
        self.engineBrakeTorque = 600
		
        self:SetSuspensionLength( 15 )
        self:SetSpringStrength( 600 )
        self:SetSpringDamper( 3000 )


        self:SetDifferentialRatio( 3 ) 
        self:SetTransmissionEfficiency( 0.75 )
        self:SetPowerDistribution( -0.9 )
        self:SetBrakePower( 3500 )

        self:SetMinRPMTorque( 2500 )
        self:SetMaxRPMTorque( 3500 )
        self:SetMinRPM( 2000 ) 
        self:SetMaxRPM( 10000 ) 

        self:SetMaxSteerAngle( 40 )
        self:SetSteerConeChangeRate( 5 )
        self:SetSteerConeMaxSpeed( 800 )
        self:SetSteerConeMaxAngle( 0.25 )
		self:SetCounterSteer ( 0.5 )

        self:SetForwardTractionMax( 7000 )
        self:SetSideTractionMultiplier( 30 )
        self:SetSideTractionMaxAng( 30 )
        self:SetSideTractionMax( 4000 )
        self:SetSideTractionMin( 2000 )
		
		self:SetTurboCharged( false )
		self:SetFastTransmission( false ) 

        self:CreateSeat( Vector( -11,16,-1 ), Angle( 0, -90, 0 ), Vector( 20.0,80,50 ), true )
		
        self:CreateSeat( Vector( 5, -18, 1 ), Angle( 0, -90, 18 ), Vector( 20.0,-80,50 ), true )       
		self:CreateSeat( Vector( -35,18,3 ), Angle( 0, -90, 18 ), Vector( -38.0,-80,50 ), true )
		self:CreateSeat( Vector( -35,-18,3 ), Angle( 0, -90, 18 ), Vector( -38.0,80,50  ), true )
		self:CreateSeat( Vector( -35,0,3 ), Angle( 0, -90, 18 ), Vector( -38.0,80,50  ), true )

        self:CreateWheel( Vector( 63,34,6 ), {
            model = "models/glide/exid/jeep_cherokee_xj_wheel.mdl",
            modelAngle = Angle( 0, 0, 0 ),
            useModelSize = true,
            steerMultiplier = 1,
        } )

        self:CreateWheel( Vector( 63,-34,6 ), {
            model = "models/glide/exid/jeep_cherokee_xj_wheel.mdl",
            modelAngle = Angle( 0, 180, 0 ),
            useModelSize = true,
            steerMultiplier = 1,
        } )

        self:CreateWheel( Vector( -57,34,6 ), {
            model = "models/glide/exid/jeep_cherokee_xj_wheel.mdl",
            modelAngle = Angle( 0, 0, 0 ),
            useModelSize = true,
        } )

        self:CreateWheel( Vector(-57,-34,6 ), {
            model = "models/glide/exid/jeep_cherokee_xj_wheel.mdl",
            modelAngle = Angle( 0, 180, 0 ),
            useModelSize = true,
        } )        

    end
	
end


