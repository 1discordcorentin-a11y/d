-- oink.industries
-- lua source: lua/entities/coronet68.lua
AddCSLuaFile()

ENT.Type = "anim"
ENT.Base = "base_glide_car" 
ENT.PrintName = "Dodge Coronet W023'67"
ENT.GlideCategory = "Dodge"
ENT.ChassisModel = "models/dodge/coronet68.mdl"
ENT.ExplosionGibs = { "models/dodge/coronet68.mdl" }
ENT.Author = "Turn 10"
ENT.IconOverride = "materials/entities/coronet68.png"
if CLIENT then
    ENT.HornSound = "glide/horns/car_horn_med_3.wav"
    ENT.CameraOffset = Vector( -195, 0, 40 )
    ENT.CameraAngleOffset = Angle( 5, 0, 0 )
    ENT.ExhaustAlpha = 20
    ENT.ExhaustOffsets = {
        { pos = Vector(-98.1197,20.2665,-8.40766), scale = 2 },
        { pos = Vector(-98.1197,-20.2665,-8.40766), scale = 2 },
    }
    ENT.EngineSmokeStrips = {
        { offset = Vector( 51, 0, 16 ), angle = Angle( -20, 0, 0 ), width = 35 },
    }

    ENT.EngineFireOffsets = {
        { offset = Vector( 51, 0, 16 ), angle = Angle( 0, 90, 0 ) }, 
    }

    ENT.Headlights = {
        { offset = Vector( 114,25,1 ) },
        { offset = Vector( 114,-25,1 ) },
    }

    ENT.LightSprites = {
-- reverse lights
	{ type = "reverse", offset = Vector(-112.642,10.7804,0.496541), dir = Vector( -1, 0, 0 ), color = Color(255,255,255), size = 10},   
	{ type = "reverse", offset = Vector(-112.642,-10.7804,0.496541), dir = Vector( -1, 0, 0 ), color = Color(255,255,255), size = 10},
	{ type = "reverse", offset = Vector(-112.642,10.7804,-0.68187), dir = Vector( -1, 0, 0 ), color = Color(255,255,255), size = 10},   
	{ type = "reverse", offset = Vector(-112.642,-10.7804,-0.68187), dir = Vector( -1, 0, 0 ), color = Color(255,255,255), size = 10},   
-- brake lights 
	{ type = "brake", offset = Vector(-112.842,33.8149,11.8722), dir = Vector( -1, 0, 0 ), color = Color(255,0,0), size = 10},   
	{ type = "brake", offset = Vector(-112.842,36.6199,11.8722), dir = Vector( -1, 0, 0 ), color = Color(255,0,0), size = 10},
	{ type = "brake", offset = Vector(-112.842,30.3503,11.8722), dir = Vector( -1, 0, 0 ), color = Color(255,0,0), size = 10},   
	{ type = "brake", offset = Vector(-112.842,-33.8149,11.8722), dir = Vector( -1, 0, 0 ), color = Color(255,0,0), size = 10},   
	{ type = "brake", offset = Vector(-112.842,-36.6199,11.8722), dir = Vector( -1, 0, 0 ), color = Color(255,0,0), size = 10},
	{ type = "brake", offset = Vector(-112.842,-30.3503,11.8722), dir = Vector( -1, 0, 0 ), color = Color(255,0,0), size = 10},   	
-- rear lights 
	{ type = "taillight", offset = Vector(-112.842,33.8149,11.8722), dir = Vector( -1, 0, 0 ), color = Color(255,0,0), size = 10},   
	{ type = "taillight", offset = Vector(-112.842,36.6199,11.8722), dir = Vector( -1, 0, 0 ), color = Color(255,0,0), size = 10},
	{ type = "taillight", offset = Vector(-112.842,30.3503,11.8722), dir = Vector( -1, 0, 0 ), color = Color(255,0,0), size = 10},   
	{ type = "taillight", offset = Vector(-112.842,-33.8149,11.8722), dir = Vector( -1, 0, 0 ), color = Color(255,0,0), size = 10},   
	{ type = "taillight", offset = Vector(-112.842,-36.6199,11.8722), dir = Vector( -1, 0, 0 ), color = Color(255,0,0), size = 10},
	{ type = "taillight", offset = Vector(-112.842,-30.3503,11.8722), dir = Vector( -1, 0, 0 ), color = Color(255,0,0), size = 10},   
-- headlights		
	--low
        { type = "headlight", offset = Vector(111.592,32.1313,9.32333), dir = Vector( 1, 0, 0 ), size = 20, beamType = "low" },
        { type = "headlight", offset = Vector(111.592,-32.1313,9.32333), dir = Vector( 1, 0, 0 ), size = 20, beamType = "low"  },
        { type = "headlight", offset = Vector(111.592,23.9258,9.32333), dir = Vector( 1, 0, 0 ), size = 20, beamType = "low" },
        { type = "headlight", offset = Vector(111.592,-23.9258,9.32333), dir = Vector( 1, 0, 0 ), size = 20, beamType = "low"  },	
	--high	
        { type = "headlight", offset = Vector(111.592,32.1313,9.32333), dir = Vector( 1, 0, 0 ), size = 25, beamType = "high"   },
        { type = "headlight", offset = Vector(111.592,-32.1313,9.32333), dir = Vector( 1, 0, 0 ), size = 25, beamType = "high"   },	
        { type = "headlight", offset = Vector(111.592,23.9258,9.32333), dir = Vector( 1, 0, 0 ), size = 25, beamType = "high" },
        { type = "headlight", offset = Vector(111.592,-23.9258,9.32333), dir = Vector( 1, 0, 0 ), size = 25, beamType = "high"  },		
--signals
	{ type = "signal_left", offset = Vector(-112.842,33.8149,11.8722), dir = Vector( -1, 0, 0 ), color = Color(255,0,0), size = 10},   
	{ type = "signal_left", offset = Vector(-112.842,36.6199,11.8722), dir = Vector( -1, 0, 0 ), color = Color(255,0,0), size = 10},
	{ type = "signal_left", offset = Vector(-112.842,30.3503,11.8722), dir = Vector( -1, 0, 0 ), color = Color(255,0,0), size = 10},   
	{ type = "signal_right", offset = Vector(-112.842,-33.8149,11.8722), dir = Vector( -1, 0, 0 ), color = Color(255,0,0), size = 10},   
	{ type = "signal_right", offset = Vector(-112.842,-36.6199,11.8722), dir = Vector( -1, 0, 0 ), color = Color(255,0,0), size = 10},
	{ type = "signal_right", offset = Vector(-112.842,-30.3503,11.8722), dir = Vector( -1, 0, 0 ), color = Color(255,0,0), size = 10},  
	{ type = "signal_left", offset = Vector(111.519,28.283,-1.6321), dir = Vector( 1, 0, 0 ), color = Color(255,93,0), size = 15},
	{ type = "signal_right", offset = Vector(111.519,-28.283,-1.6321), dir = Vector( 1, 0, 0 ), color = Color(255,93,0), size = 15},			
    }

    function ENT:OnCreateEngineStream( stream )
        stream.offset = Vector( 50, 0, 50 )
        stream:LoadPreset( "chalenger70" )
    end
end

if SERVER then

    function ENT:InitializePhysics()
        self:SetSolid( SOLID_VPHYSICS )
        self:SetMoveType( MOVETYPE_VPHYSICS )
        self:PhysicsInit( SOLID_VPHYSICS, Vector( 0, 0, -15 ) )
    end

    ENT.SpawnPositionOffset = Vector( 0, 0, 20 )
    ENT.ChassisMass = 1700
    ENT.IsHeavyVehicle = false
    ENT.BurnoutForce = 50
    ENT.UnflipForce = 50 
    ENT.AirControlForce = Vector( 0.5, 0.3, 0.5 )
    ENT.AirMaxAngularVelocity = Vector( 50, 100, 50 )
	
	    function ENT:GetGears()
        return {

            [-1] = 2.0,
            [0] = 0,
            [1] = 2.6,
            [2] = 1.6,
            [3] = 1.0,
            [4] = 0.6,
        }
    end

    function ENT:CreateFeatures()
		
        self:SetSuspensionLength( 8 )
        self:SetSpringStrength( 800 )
        self:SetSpringDamper( 2000 )


        self:SetDifferentialRatio( 1 ) 
        self:SetTransmissionEfficiency( 0.8 )
        self:SetPowerDistribution( -0.7 )
        self:SetBrakePower( 3500 )

        self:SetMinRPMTorque( 2500 )
        self:SetMaxRPMTorque( 3500 )
        self:SetMinRPM( 2000 ) 
        self:SetMaxRPM( 12000 ) 

        self:SetMaxSteerAngle( 45 )
        self:SetSteerConeChangeRate( 6 )
        self:SetSteerConeMaxSpeed( 800 )
        self:SetSteerConeMaxAngle( 0.4 )
		self:SetCounterSteer ( 0.2 )

        self:SetForwardTractionMax( 3000 )

        self:SetSideTractionMultiplier( 45 )
        self:SetSideTractionMaxAng( 35 )
        self:SetSideTractionMax( 3000 )
        self:SetSideTractionMin( 2500 )
		
		self:SetTurboCharged( false )
		self:SetFastTransmission( false )

        self:CreateSeat( Vector( -3,17,-10 ), Angle( 0, -90, 0 ), Vector( 20.0,80,50 ), true )
        self:CreateSeat( Vector( 12,-17,-10 ), Angle( 0, -90, 18 ), Vector( 20.0,-80,50 ), true )   

        self:CreateWheel( Vector(77.3493,34.4795,-3 ), {
            model = "models/dodge/wheel_dart68.mdl",
            modelAngle = Angle( 0, 0, 0 ),
            modelScale = Vector( 1.35, 0.5, 1.35 ),
           useModelSize = false,
            steerMultiplier = 1,
            radius = 15
        } )

        self:CreateWheel( Vector(77.3493,-34.4795,-3 ), {
            model = "models/dodge/wheel_dart68.mdl",
            modelAngle = Angle( 0, -180, 0 ),
            modelScale = Vector( 1.35, 0.5, 1.35 ),
           useModelSize = false,
            steerMultiplier = 1,
            radius = 15
        } )

        self:CreateWheel( Vector(-54.7969,33.1482,-3 ), {
            model = "models/dodge/wheel_dart68.mdl",
            modelAngle = Angle( 0, 0, 0 ),
            modelScale = Vector( 1.35, 0.5, 1.35 ),
           useModelSize = false,
            radius = 16
        } )

        self:CreateWheel( Vector(-54.7969,-33.1482,-3 ), {
            model = "models/dodge/wheel_dart68.mdl",
            modelAngle = Angle( 0, -180, 0 ),
            modelScale = Vector( 1.35, 0.5, 1.35 ),
           useModelSize = false,
            radius = 16
        } )        

    end
end

function ENT:GetSpawnColor()
    return Color( 255, 255, 255 )
end


