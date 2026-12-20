-- oink.industries
-- lua source: lua/entities/exid_plymouth_roadrunner_383.lua
AddCSLuaFile()

ENT.Type = "anim"
ENT.Base = "base_glide_car" 
ENT.PrintName = "Plymouth Roadrunner 383"
ENT.GlideCategory = "Exidnost - Muscle"
ENT.ChassisModel = "models/glide/exid/plymouth_roadrunner_383.mdl"
ENT.ExplosionGibs = { "models/glide/exid/plymouth_roadrunner_383.mdl" }
ENT.Author = "Exidnost"
ENT.IconOverride = "gui/glide/exid/plymouth_roadrunner_383.png"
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
    ENT.StartedSound = "glide/streams/stallion/started_1.wav"
    ENT.StoppedSound = "glide/streams/stallion/stop_1.wav"
    ENT.CameraOffset = Vector( -280, 0, 55 )
    ENT.CameraAngleOffset = Angle( 5, 0, 0 )
    ENT.ExhaustAlpha = 30
    ENT.ExhaustOffsets = {
        { pos = Vector( -124, 18, -3.5 ), scale = 2 },
        { pos = Vector( -124, -18, -3.5 ), scale = 2 },
	}
    ENT.EngineSmokeStrips = {
        { offset = Vector( 123, 0, 9 ), angle = Angle( -20, 0, 0 ), width = 45 },
    }

    ENT.EngineFireOffsets = {
        { offset = Vector( 123, 0, 9 ), angle = Angle( 0, 0, 0 ), scale = 1 }, 
    }

    ENT.Headlights = {
        { offset = Vector( 119, 36, 9 ) },
        { offset = Vector( 119, -36, 9 ) },
    }

    ENT.LightSprites = {
-- reverse lights
        { type = "reverse", offset = Vector( -123,13.5,1 ), dir = Vector( -1, 0, 0 ), size = 50, color = COLOR_REARLIGHT, spriteMaterial = Material( "models/glide/gtav/corona" ) },
        { type = "reverse", offset = Vector( -123,-13.5,1 ), dir = Vector( -1, 0, 0 ), size = 50, color = COLOR_REARLIGHT, spriteMaterial = Material( "models/glide/gtav/corona" ) },	
-- brake lights 
		{ type = "brake", offset = Vector( -122,37,16 ), dir = Vector( -1, 0, 0 ), color = COLOR_REARLIGHT, size = 50, spriteMaterial = Material( "models/glide/gtav/corona" ) },   
		{ type = "brake", offset = Vector( -122,-37,16 ), dir = Vector( -1, 0, 0 ), color = COLOR_REARLIGHT, size = 50, spriteMaterial = Material( "models/glide/gtav/corona" )},	
-- rear lights 
		{ type = "taillight", offset = Vector( -122,37,16 ), dir = Vector( -1, 0, 0 ), color = COLOR_REARLIGHT, size = 60, spriteMaterial = Material( "models/glide/gtav/corona" ) },   
		{ type = "taillight", offset = Vector( -122,-37,16 ), dir = Vector( -1, 0, 0 ), color = COLOR_REARLIGHT, size = 60, spriteMaterial = Material( "models/glide/gtav/corona" ) },	
-- headlights		
        { type = "headlight", offset = Vector( 119, 36, 9 ), dir = Vector( 1, 0, 0 ), size = 60, spriteMaterial = Material( "models/glide/gtav/corona" ) },
        { type = "headlight", offset = Vector( 119, -36, 9 ), dir = Vector( 1, 0, 0 ), size = 60, spriteMaterial = Material( "models/glide/gtav/corona" )  },	
        { type = "headlight", offset = Vector( 118, 27.5, 9 ), dir = Vector( 1, 0, 0 ), size = 60, spriteMaterial = Material( "models/glide/gtav/corona" ) },
        { type = "headlight", offset = Vector( 118, -27.5, 9 ), dir = Vector( 1, 0, 0 ), size = 60, spriteMaterial = Material( "models/glide/gtav/corona" )  },	
	--high
        { type = "headlight", offset = Vector( 119, 36, 9 ), dir = Vector( 1, 0, 0 ), size = 60, beamType = "high", spriteMaterial = Material( "models/glide/gtav/corona" )  },
        { type = "headlight", offset = Vector( 119, -36, 9 ), dir = Vector( 1, 0, 0 ), size = 60, beamType = "high", spriteMaterial = Material( "models/glide/gtav/corona" )   },				
        { type = "headlight", offset = Vector( 118, 27.5, 9 ), dir = Vector( 1, 0, 0 ), size = 60, beamType = "high", spriteMaterial = Material( "models/glide/gtav/corona" )  },
        { type = "headlight", offset = Vector( 118, -27.5, 9 ), dir = Vector( 1, 0, 0 ), size = 60, beamType = "high", spriteMaterial = Material( "models/glide/gtav/corona" )   },				
-- turn signals			
		--front
		{ type = "signal_left", offset = Vector( 120,28,-4 ), dir = Vector( 1, 0, 0 ), color = Glide.DEFAULT_TURN_SIGNAL_COLOR, size = 40, spriteMaterial = Material( "models/glide/gtav/corona" ) },
        { type = "signal_right", offset = Vector( 120,-28,-4 ), dir = Vector( 1, 0, 0 ), color = Glide.DEFAULT_TURN_SIGNAL_COLOR, size = 40, spriteMaterial = Material( "models/glide/gtav/corona" ) },
		{ type = "signal_left", offset = Vector( 113,42,-1 ), dir = Vector( 0, 1, 0 ), color = Glide.DEFAULT_TURN_SIGNAL_COLOR, size = 50, spriteMaterial = Material( "models/glide/gtav/corona" ) },
        { type = "signal_right", offset = Vector( 113,-42,-1 ), dir = Vector( 0, -1, 0 ), color = Glide.DEFAULT_TURN_SIGNAL_COLOR, size = 50, spriteMaterial = Material( "models/glide/gtav/corona" ) },
		--rear
		{ type = "signal_left", offset = Vector( -114,43,6.5 ), dir = Vector( 0, 1, 0 ), color = Glide.DEFAULT_TURN_SIGNAL_COLOR, size = 50, spriteMaterial = Material( "models/glide/gtav/corona" ) },
        { type = "signal_right", offset = Vector( -114,-43,6.5 ), dir = Vector( 0, -1, 0 ), color = Glide.DEFAULT_TURN_SIGNAL_COLOR, size = 50, spriteMaterial = Material( "models/glide/gtav/corona" ) },
    }

    function ENT:OnCreateEngineStream( stream )
        stream.offset = Vector( 50, 0, 50 )
        stream:LoadPreset( "stallion" )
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
	
    ENT.SpawnPositionOffset = Vector( 0, 0, 30 )
    ENT.ChassisMass = 1600
    ENT.IsHeavyVehicle = false
    ENT.BurnoutForce = 30
    ENT.UnflipForce = 50
    ENT.AirControlForce = Vector( 0.5, 0.3, 0.5 )
    ENT.AirMaxAngularVelocity = Vector( 50, 100, 50 )

    function ENT:GetGears()
        return {

            [-1] = 1.5,
            [0] = 0,
            [1] = 2.0,
            [2] = 1.3,
            [3] = 0.9,
            [4] = 0.5,
            [5] = 0.25,
            [6] = 0.1
        }
    end

    function ENT:CreateFeatures()

        local randomSkin = math.random(0, 1)
        self:SetSkin(randomSkin)

        self.engineBrakeTorque = 600
		
        self:SetSuspensionLength( 15 )
        self:SetSpringStrength( 600 )
        self:SetSpringDamper( 3000 )


        self:SetDifferentialRatio( 2 ) 
        self:SetTransmissionEfficiency( 0.9 )
        self:SetPowerDistribution( -0.9 )
        self:SetBrakePower( 4500 )

        self:SetMinRPMTorque( 3000 )
        self:SetMaxRPMTorque( 4500 )
        self:SetMinRPM( 2000 ) 
        self:SetMaxRPM( 12000 ) 

        self:SetMaxSteerAngle( 40 )
        self:SetSteerConeChangeRate( 5 )
        self:SetSteerConeMaxSpeed( 800 )
        self:SetSteerConeMaxAngle( 0.25 )
		self:SetCounterSteer ( 0.5 )

        self:SetForwardTractionMax( 6000 )
        self:SetSideTractionMultiplier( 30 )
        self:SetSideTractionMaxAng( 50 )
        self:SetSideTractionMax( 4000 )
        self:SetSideTractionMin( 2000 )
		
		self:SetTurboCharged( false )
		self:SetFastTransmission( false ) 

        self:CreateSeat( Vector( -5,18.3,-9 ), Angle( 0, -90, 0 ), Vector( 20.0,80,50 ), true )
		
        self:CreateSeat( Vector( 11, -20, -7 ), Angle( 0, -90, 18 ), Vector( 20.0,-80,50 ), true )       
		self:CreateSeat( Vector( -28, -20, -7 ), Angle( 0, -90, 18 ), Vector( -38.0,-80,50 ), true )
		self:CreateSeat( Vector( -28, 20, -7 ), Angle( 0, -90, 18 ), Vector( -38.0,80,50  ), true )
		self:CreateSeat( Vector( -28, 0, -7 ), Angle( 0, -90, 18 ), Vector( -38.0,80,50  ), true )

        self:CreateWheel( Vector( 81,37,3 ), {
            model = "models/glide/exid/plymouth_roadrunner_383_wheel.mdl",
            modelAngle = Angle( 0, 0, 0 ),
            useModelSize = true,
            steerMultiplier = 1,
        } )

        self:CreateWheel( Vector( 81,-37,3 ), {
            model = "models/glide/exid/plymouth_roadrunner_383_wheel.mdl",
            modelAngle = Angle( 0, 180, 0 ),
            useModelSize = true,
            steerMultiplier = 1,
        } )

        self:CreateWheel( Vector( -62,37,3 ), {
            model = "models/glide/exid/plymouth_roadrunner_383_wheel.mdl",
            modelAngle = Angle( 0, 0, 0 ),
            useModelSize = true,
        } )

        self:CreateWheel( Vector( -62,-37,3 ), {
            model = "models/glide/exid/plymouth_roadrunner_383_wheel.mdl",
            modelAngle = Angle( 0, 180, 0 ),
            useModelSize = true,
        } )        

    end
	
end


