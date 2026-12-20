-- oink.industries
-- lua source: lua/entities/ls_brute_prison_bus_saspa.lua
AddCSLuaFile()

ENT.Type = "anim"
ENT.Base = "base_glide_car" 
ENT.PrintName = "Brute Prison Bus"
ENT.GlideCategory = "Los Santos - Emergency"
ENT.ChassisModel = "models/glide/gtav/brute_prison_bus/brute_prison_bus.mdl"
ENT.ExplosionGibs = { "models/glide/gtav/brute_prison_bus/brute_prison_bus.mdl" }
ENT.Author = "Exidnost, Rockstar Games, 11john11, Pieske"
ENT.IconOverride = "gui/gtav/Brute Prison Bus.png"
ENT.CanSwitchSiren = true
if CLIENT then
    ENT.StartSound = "Glide.Engine.TruckStart"
    ENT.StartedSound = "glide/engines/start_tail_truck.wav"
    ENT.StoppedSound = "glide/engines/shut_down_truck_1.wav"
    ENT.HornSound = "glide/horns/large_truck_horn_2.wav"
    ENT.ReverseSound = "glide/alarms/reverse_warning.wav"
    ENT.BrakeLoopSound = "glide/wheels/rig_brake_disc_1.wav"
    ENT.BrakeReleaseSound = "glide/wheels/rig_brake_release.wav"
    ENT.BrakeSqueakSound = "Glide.Brakes.Squeak"
	
    ENT.CameraOffset = Vector( -650, 0, 90 )
    ENT.CameraAngleOffset = Angle( 5, 0, 0 )
    ENT.ExhaustAlpha = 60
    ENT.ExhaustOffsets = {
        { pos = Vector( -132,16,-42 ), angle = Angle( -40, -20, 0 ), scale = 2 },
    }

    ENT.EngineSmokeStrips = {
        { offset = Vector( 148, 0, -9 ), angle = Angle( -20, 0, 0 ), width = 50 },
    }

    ENT.EngineFireOffsets = {
        { offset = Vector( 148, 0, -9 ), angle = Angle( 0, 90, 0 ) }, 
    }

    ENT.Headlights = {
        { offset = Vector( 144,42.5,-4.5 ) },
        { offset = Vector( 144,-42.5,-4.5 ) },
    }

    ENT.LightSprites = {
-- reverse lights
        { type = "reverse", offset = Vector( -316,24.5,11.5 ), dir = Vector( -1, 0, 0 ), size = 40, color = COLOR_REARLIGHT },
        { type = "reverse", offset = Vector( -316,-24.5,11.5 ), dir = Vector( -1, 0, 0 ), size = 40, color = COLOR_REARLIGHT },	
-- brake lights
        { type = "brake", offset = Vector( -316,33.5,11.5 ), dir = Vector( -1, 0, 0 ), size = 60 },
        { type = "brake", offset = Vector( -316,-33.5,11.5 ), dir = Vector( -1, 0, 0 ), size = 60 },             		
-- rear lights 
		{ type = "taillight", offset = Vector( -316,45,11.5 ), dir = Vector( -1, 0, 0 ), color = COLOR_REARLIGHT, size = 50 },   
		{ type = "taillight", offset = Vector( -316,-45,11.5), dir = Vector( -1, 0, 0 ), color = COLOR_REARLIGHT, size = 50},	
-- headlights		
        { type = "headlight", offset = Vector( 144,42.5,-4.5 ), dir = Vector( 1, 0, 0 ), size = 30 },
        { type = "headlight", offset = Vector( 144,-42.5,-4.5 ), dir = Vector( 1, 0, 0 ), size = 30  },	
	--high
        { type = "headlight", offset = Vector( 144,42.5,-4.5 ), dir = Vector( 1, 0, 0 ), size = 40, beamType = "high"  },
        { type = "headlight", offset = Vector( 144,-42.5,-4.5 ), dir = Vector( 1, 0, 0 ), size = 40, beamType = "high"   },				
-- turn signals			
		--front
		{ type = "signal_left", offset = Vector( 144,42.5,-10 ), dir = Vector( 1, 0, 0 ), color = Glide.DEFAULT_TURN_SIGNAL_COLOR, size = 40 },
        { type = "signal_right", offset = Vector( 144,-42.5,-10 ), dir = Vector( 1, 0, 0 ), color = Glide.DEFAULT_TURN_SIGNAL_COLOR, size = 40 },
		--rear
		{ type = "signal_left", offset = Vector( -315,46.5,-4.5 ), dir = Vector( -1, 0, 0 ), color = Glide.DEFAULT_TURN_SIGNAL_COLOR, size = 40 },
        { type = "signal_right", offset = Vector( -315,-46.5,-4.5 ), dir = Vector( -1, 0, 0 ), color = Glide.DEFAULT_TURN_SIGNAL_COLOR, size = 40 },
		{ type = "signal_left", offset = Vector( -315,46.5,-10 ), dir = Vector( -1, 0, 0 ), color = Glide.DEFAULT_TURN_SIGNAL_COLOR, size = 40 },
        { type = "signal_right", offset = Vector( -315,-46.5,-10 ), dir = Vector( -1, 0, 0 ), color = Glide.DEFAULT_TURN_SIGNAL_COLOR, size = 40 },
    }
    ENT.SirenLights = {
        -- (red) lights
        { offset = Vector( 82, 40, 69 ), time = 0.0, size = 30, dir = Vector( 1, 0, 0 ), color = Glide.DEFAULT_SIREN_COLOR_A },
        { offset = Vector( 82, 40, 69 ), time = 0.25, size = 30, dir = Vector( 1, 0, 0 ), color = Glide.DEFAULT_SIREN_COLOR_A },
        { offset = Vector( 82, -40, 69 ), time = 0.5, size = 30, dir = Vector( 1, 0, 0 ), color = Glide.DEFAULT_SIREN_COLOR_A },
        { offset = Vector( 82, -40, 69 ), time = 0.75, size = 30, dir = Vector( 1, 0, 0 ), color = Glide.DEFAULT_SIREN_COLOR_A },

        { offset = Vector( -312, 38, 69 ), time = 0.0, size = 30, dir = Vector( -1, 0, 0 ), color = Glide.DEFAULT_SIREN_COLOR_A },
        { offset = Vector( -312, 38, 69 ), time = 0.25, size = 30, dir = Vector( -1, 0, 0 ), color = Glide.DEFAULT_SIREN_COLOR_A },
        { offset = Vector( -312, -38, 69 ), time = 0.5, size = 30, dir = Vector( -1, 0, 0 ), color = Glide.DEFAULT_SIREN_COLOR_A },
        { offset = Vector( -312, -38, 69 ), time = 0.75, size = 30, dir = Vector( -1, 0, 0 ), color = Glide.DEFAULT_SIREN_COLOR_A },

        { bodygroup = 6, time = 0.0 },
        { bodygroup = 6, time = 0.25 },
        { bodygroup = 7, time = 0.5 },
        { bodygroup = 7, time = 0.75 },
		}
    function ENT:OnCreateEngineStream( stream )
        stream.offset = Vector( 50, 0, 50 )
        stream:LoadPreset( "airbus" )
    end
end

if SERVER then

    function ENT:InitializePhysics()
        self:SetSolid( SOLID_VPHYSICS )
        self:SetMoveType( MOVETYPE_VPHYSICS )
        self:PhysicsInit( SOLID_VPHYSICS, Vector( -30, 0, -5 ) )
    end
	
    ENT.LightBodygroups = {
        { type = "headlight", bodyGroupId = 1, subModelId = 1 },
        { type = "brake", bodyGroupId = 2, subModelId = 1 },
        { type = "signal_right", bodyGroupId = 3, subModelId = 1 },
        { type = "signal_left", bodyGroupId = 4, subModelId = 1 },
        { type = "reverse", bodyGroupId = 5, subModelId = 1 },
    }
	
    ENT.SpawnPositionOffset = Vector( -50, 0, 20 )
    ENT.ChassisMass = 3000
    ENT.IsHeavyVehicle = true
    ENT.BurnoutForce = 10
    ENT.UnflipForce = 50
    ENT.AirControlForce = Vector( 0.5, 0.3, 0.5 )
    ENT.AirMaxAngularVelocity = Vector( 50, 100, 50 )

    function ENT:GetGears()
        return {

            [-1] = 1.5,
            [0] = 0,
            [1] = 1.2,
            [2] = 1.0,
            [3] = 0.7,
            [4] = 0.5,
            [5] = 0.3,
            [6] = 0.2
        }
    end

    function ENT:CreateFeatures()
		self:SetColor( Color( 65, 100, 90, 255 ) )

        self.engineBrakeTorque = 800
		
        self:SetSuspensionLength( 15 )
        self:SetSpringStrength( 1000 )
        self:SetSpringDamper( 2500 )


        self:SetDifferentialRatio( 2 ) 
        self:SetTransmissionEfficiency( 0.75 )
        self:SetPowerDistribution( -0.9 )
        self:SetBrakePower( 4500 )

        self:SetMinRPMTorque( 2200 )
        self:SetMaxRPMTorque( 3000 )
        self:SetMinRPM( 2000 ) 
        self:SetMaxRPM( 14000 ) 

        self:SetMaxSteerAngle( 45 )
        self:SetSteerConeChangeRate( 6 )
        self:SetSteerConeMaxSpeed( 1000 )
        self:SetSteerConeMaxAngle( 0.30 )
		self:SetCounterSteer ( 0.2 )

        self:SetForwardTractionMax( 4000 )
        self:SetSideTractionMultiplier( 30 )
        self:SetSideTractionMaxAng( 35 )
        self:SetSideTractionMax( 3000 )
        self:SetSideTractionMin( 1800 )
		
		self:SetTurboCharged( false )
		self:SetFastTransmission( false ) 

        self:CreateSeat( Vector( 36,18,1 ), Angle( 0, -90, 0 ), Vector( 40.0,-100,0 ), true )
		
        self:CreateSeat( Vector( 2, -34, 2 ), Angle( 0, -90, 8 ), Vector( 40.0,-100,0 ), true )  		
        self:CreateSeat( Vector( 2,34,2 ), Angle( 0, -90, 8 ), Vector( 40.0,-100,0 ), true )
        self:CreateSeat( Vector( -38, -34, 2 ), Angle( 0, -90, 8 ), Vector( 40.0,-100,0 ), true )  		
        self:CreateSeat( Vector( -38,34,2 ), Angle( 0, -90, 8 ), Vector( 40.0,-100,0 ), true )

        self:CreateSeat( Vector( -118, -34, 2 ), Angle( 0, -90, 8 ), Vector( 40.0,-100,0 ), true )  		
        self:CreateSeat( Vector( -118,34,2 ), Angle( 0, -90, 8 ), Vector( 40.0,-100,0 ), true )

        self:CreateSeat( Vector( -192, -34, 2 ), Angle( 0, -90, 8 ), Vector( 40.0,-100,0 ), true )  		

        self:CreateSeat( Vector( -274, 34, 2 ), Angle( 0, -90, 8 ), Vector( 40.0,-100,0 ), true )  		
        self:CreateSeat( Vector( -274, -34, 2 ), Angle( 0, -90, 8 ), Vector( 40.0,-100,0 ), true )  		

        self:CreateWheel( Vector( 104,44,-25 ), {
            model = "models/glide/gtav/brute_prison_bus/brute_prison_bus_wheel_1.mdl",
            modelAngle = Angle( 0, 0, 0 ),
           useModelSize = true,
            steerMultiplier = 1,
        } )

        self:CreateWheel( Vector( 104,-44,-25 ), {
            model = "models/glide/gtav/brute_prison_bus/brute_prison_bus_wheel_1.mdl",
            modelAngle = Angle( 0, 180, 0 ),
           useModelSize = true,
            steerMultiplier = 1,
        } )

        self:CreateWheel( Vector( -171,47,-25 ), {
            model = "models/glide/gtav/brute_prison_bus/brute_prison_bus_wheel_2.mdl",
            modelAngle = Angle( 0, 0, 0 ),
           useModelSize = true,
        } )

        self:CreateWheel( Vector( -171,-47,-25 ), {
            model = "models/glide/gtav/brute_prison_bus/brute_prison_bus_wheel_2.mdl",
            modelAngle = Angle( 0, 180, 0 ),
           useModelSize = true,
        } )        

    end
	
end


