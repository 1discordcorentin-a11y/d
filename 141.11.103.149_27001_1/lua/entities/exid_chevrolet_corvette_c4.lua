-- oink.industries
-- lua source: lua/entities/exid_chevrolet_corvette_c4.lua
AddCSLuaFile()

ENT.Type = "anim"
ENT.Base = "base_glide_car" 
ENT.PrintName = "Chevrolet Corvette C4"
ENT.GlideCategory = "Exidnost - Sports"
ENT.ChassisModel = "models/glide/exid/chevrolet_corvette_c4.mdl"
ENT.ExplosionGibs = { "models/glide/exid/chevrolet_corvette_c4.mdl" }
ENT.Author = "Randomness, Exidnost"
ENT.IconOverride = "gui/glide/exid/chevrolet_corvette_c4.png"
function ENT:GetFirstPersonOffset( _, localEyePos )
    localEyePos[3] = localEyePos[3] + 7
    return localEyePos
end
if CLIENT then
        -- === ANALOG SPEEDOMETER ===
    if not surface.HasFont or not surface.HasFont("chevrolet_corvette_c4font") then
        surface.CreateFont("chevrolet_corvette_c4font", {
            font = "Roboto",
            size = 40,
            weight = 700,
            antialias = true,
        })
    end
	
    local speedometerPos = Vector(9.4, 19.2, 20.2)
    local speedometerAng = Angle(0, -90, 90)

    function ENT:DrawSpeedometer()
        if not self:GetEngineState() or self:GetEngineState() == 0 then return end

        local speed = math.floor(self:GetVelocity():Length() * 0.043)

        local pos = self:LocalToWorld(speedometerPos)
        local ang = self:LocalToWorldAngles(speedometerAng)

        cam.Start3D2D(pos, ang, 0.02)
            draw.SimpleText(speed .. "", "chevrolet_corvette_c4font", 0, 0, Color(5, 5, 5, 255), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
        cam.End3D2D()
    end

    function ENT:DrawTranslucent()
        self:DrawModel()
        self:DrawSpeedometer()
    end
    Glide.AddSoundSet( "Glide.SportsExhaust.ExhaustPop", 75, 95, 105, {
        "glide_experiments/rotary/exhaust_pop1.wav",
        "glide_experiments/rotary/exhaust_pop2.wav",
        "glide_experiments/rotary/exhaust_pop3.wav",
        "glide_experiments/rotary/exhaust_pop4.wav",
    } )
    ENT.ExhaustPopSound = "Glide.SportsExhaust.ExhaustPop"
    ENT.HornSound = "left4dead/vehicles/vic_horn.wav"
    ENT.StartSound = "left4dead/vehicles/vic_ignition_start.wav"
    ENT.StartedSound = "glide_experiments/rotary/startup.wav"
    ENT.StoppedSound = "glide_experiments/rotary/shutdown.wav"
    ENT.CameraOffset = Vector( -260, 0, 60 )
    ENT.CameraAngleOffset = Angle( 5, 0, 0 )
    ENT.ExhaustAlpha = 30
    ENT.ExhaustOffsets = {
        { pos = Vector( -107,27,0.5 ), scale = 2 },
        { pos = Vector( -107,-27,0.5 ), scale = 2 },
    }
    ENT.EngineSmokeStrips = {
        { offset = Vector( 108,0,12 ), angle = Angle( -20, 0, 0 ), width = 25 },
    }

    ENT.EngineFireOffsets = {
        { offset = Vector( 108,0,12 ), angle = Angle( 0, 90, 0 ) }, 
    }

    ENT.Headlights = {
        { offset = Vector( 112,21,4 ) },
        { offset = Vector( 112,-21,4 ) },
    }

    ENT.LightSprites = {
-- reverse lights
        { type = "reverse", offset = Vector( -108,12.5,14 ), dir = Vector( -1, 0, 0 ), size = 50, color = COLOR_REARLIGHT, spriteMaterial = Material( "models/glide/gtav/corona" ) },
        { type = "reverse", offset = Vector( -108,-12.5,14 ), dir = Vector( -1, 0, 0 ), size = 50, color = COLOR_REARLIGHT, spriteMaterial = Material( "models/glide/gtav/corona" ) },	
-- brake lights 
		{ type = "brake", offset = Vector( -107,34.5,22 ), dir = Vector( -1, 0, 0 ), color = COLOR_REARLIGHT, size = 40, spriteMaterial = Material( "models/glide/gtav/corona" ) },   
		{ type = "brake", offset = Vector( -107,-34.5,22 ), dir = Vector( -1, 0, 0 ), color = COLOR_REARLIGHT, size = 40, spriteMaterial = Material( "models/glide/gtav/corona" )},	
		{ type = "brake", offset = Vector( -108,23.5,22 ), dir = Vector( -1, 0, 0 ), color = COLOR_REARLIGHT, size = 40, spriteMaterial = Material( "models/glide/gtav/corona" ) },   
		{ type = "brake", offset = Vector( -108,-23.5,22 ), dir = Vector( -1, 0, 0 ), color = COLOR_REARLIGHT, size = 40, spriteMaterial = Material( "models/glide/gtav/corona" )},	
		{ type = "brake", offset = Vector( -108,4,25.5 ), dir = Vector( -1, 0, 0 ), color = COLOR_REARLIGHT, size = 10, spriteMaterial = Material( "models/glide/gtav/corona" ) },   
		{ type = "brake", offset = Vector( -108,-4,25.5 ), dir = Vector( -1, 0, 0 ), color = COLOR_REARLIGHT, size = 10, spriteMaterial = Material( "models/glide/gtav/corona" )},	
		{ type = "brake", offset = Vector( -108,0,25.5 ), dir = Vector( -1, 0, 0 ), color = COLOR_REARLIGHT, size = 10, spriteMaterial = Material( "models/glide/gtav/corona" )},	
-- rear lights 
		{ type = "taillight", offset = Vector( -107,34.5,22 ), dir = Vector( -1, 0, 0 ), color = COLOR_REARLIGHT, size = 50, spriteMaterial = Material( "models/glide/gtav/corona" ) },   
		{ type = "taillight", offset = Vector( -107,-34.5,22 ), dir = Vector( -1, 0, 0 ), color = COLOR_REARLIGHT, size = 50, spriteMaterial = Material( "models/glide/gtav/corona" )},	
		{ type = "taillight", offset = Vector( -108,23.5,22 ), dir = Vector( -1, 0, 0 ), color = COLOR_REARLIGHT, size = 50, spriteMaterial = Material( "models/glide/gtav/corona" ) },   
		{ type = "taillight", offset = Vector( -108,-23.5,22 ), dir = Vector( -1, 0, 0 ), color = COLOR_REARLIGHT, size = 50, spriteMaterial = Material( "models/glide/gtav/corona" )},	
-- headlights		
	--low
        { type = "headlight", offset = Vector( 98,28,17 ), dir = Vector( 1, 0, 0 ), size = 70, spriteMaterial = Material( "models/glide/gtav/corona" ) },
        { type = "headlight", offset = Vector( 98,-28,17 ), dir = Vector( 1, 0, 0 ), size = 70, spriteMaterial = Material( "models/glide/gtav/corona" )  },	
	--high
        { type = "headlight", offset = Vector( 112,21,4 ), dir = Vector( 1, 0, 0 ), size = 50, spriteMaterial = Material( "models/glide/gtav/corona" ), beamType = "high"  },
        { type = "headlight", offset = Vector( 112,-21,4 ), dir = Vector( 1, 0, 0 ), size = 50, spriteMaterial = Material( "models/glide/gtav/corona" ), beamType = "high"   },				
-- turn signals			
		--front
		{ type = "signal_left", offset = Vector( 92,40,5 ), dir = Vector( 1, 1, 0 ), color = Glide.DEFAULT_TURN_SIGNAL_COLOR, size = 30, spriteMaterial = Material( "models/glide/gtav/corona" ) },
        { type = "signal_right", offset = Vector( 92,-40,5 ), dir = Vector( 1, -1, 0 ), color = Glide.DEFAULT_TURN_SIGNAL_COLOR, size = 30, spriteMaterial = Material( "models/glide/gtav/corona" ) },
		--rear
		{ type = "signal_left", offset = Vector( -95,45,11 ), dir = Vector( -1, 1, 0 ), color = Glide.DEFAULT_TURN_SIGNAL_COLOR, size = 30, spriteMaterial = Material( "models/glide/gtav/corona" ) },
        { type = "signal_right", offset = Vector( -95,-45,11 ), dir = Vector( -1, -1, 0 ), color = Glide.DEFAULT_TURN_SIGNAL_COLOR, size = 30, spriteMaterial = Material( "models/glide/gtav/corona" ) },
    }
    function ENT:OnCreateEngineStream( stream )
        stream.offset = Vector( 50, 0, 50 )
        stream:LoadPreset( "experiment-rotary" )
    end
end
    function ENT:OnUpdateAnimations()

        if BaseClass and BaseClass.OnUpdateAnimations then
            BaseClass.OnUpdateAnimations(self)
        end
	
        -- === TACHOMETER (RPM) ===
        self.rpm = self.rpm or 0

        local targetRPM = 0
        if self:GetEngineState() then
            targetRPM = self:GetEngineRPM() / (self:GetMaxRPM() or 8000)
        end

        self.rpm = Lerp(0.05, self.rpm, targetRPM)
        self:SetPoseParameter("vehicle_tacho", self.rpm)

        self:SetPoseParameter( "vehicle_steer", self:GetSteering() )
        
        
        
        -- Headlights

        self.headlightAngle = self.headlightAngle or 0

        local headlightsOn = self:GetHeadlightState() == 1 or self:GetHeadlightState() == 2
        local targetAngle = headlightsOn and 160 or 0

        self.headlightAngle = Lerp(0.15, self.headlightAngle, targetAngle)

        local boneId = self:LookupBone("headlights")
        if boneId then
            local bonePos, boneAng = self:GetBonePosition(boneId)
            local newAng = Angle(0, 0, -self.headlightAngle)
            self:ManipulateBoneAngles(boneId, newAng)
        end

        self:InvalidateBoneCache()
    end
if SERVER then

    function ENT:InitializePhysics()
        self:SetSolid( SOLID_VPHYSICS )
        self:SetMoveType( MOVETYPE_VPHYSICS )
        self:PhysicsInit( SOLID_VPHYSICS, Vector( 0, 0, 0 ) )
    end
    ENT.LightBodygroups = {
        { type = "headlight", bodyGroupId = 1, subModelId = 1 },
        { type = "headlight", bodyGroupId = 2, subModelId = 1, beamType = "high"  },
        { type = "brake_or_taillight", bodyGroupId = 3, subModelId = 1 },
        { type = "brake", bodyGroupId = 4, subModelId = 1 },
        { type = "signal_right", bodyGroupId = 5, subModelId = 1 },
        { type = "signal_left", bodyGroupId = 6, subModelId = 1 },
        { type = "reverse", bodyGroupId = 7, subModelId = 1 },
    }
    ENT.SpawnPositionOffset = Vector( 0, 0, 20 )
    ENT.ChassisMass = 1000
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
            [2] = 1.1,
            [3] = 0.8,
            [4] = 0.6,
            [5] = 0.5,
            [6] = 0.35
        }
    end

    function ENT:CreateFeatures()
        local randomSkin = math.random(0, 2)
        self:SetSkin(randomSkin)
        self.engineBrakeTorque = 600
		
        self:SetSuspensionLength( 15 )
        self:SetSpringStrength( 800 )
        self:SetSpringDamper( 3000 )


        self:SetDifferentialRatio( 2 ) 
        self:SetTransmissionEfficiency( 0.75 )
        self:SetPowerDistribution( -0.9 )
        self:SetBrakePower( 4000 )

        self:SetMinRPMTorque( 3000 )
        self:SetMaxRPMTorque( 4000 )
        self:SetMinRPM( 2000 ) 
        self:SetMaxRPM( 16000 ) 

        self:SetMaxSteerAngle( 40 )
        self:SetSteerConeChangeRate( 5 )
        self:SetSteerConeMaxSpeed( 800 )
        self:SetSteerConeMaxAngle( 0.25 )
		self:SetCounterSteer ( 0.5 )

        self:SetForwardTractionMax( 4000 )
        self:SetSideTractionMultiplier( 30 )
        self:SetSideTractionMaxAng( 30 )
        self:SetSideTractionMax( 4000 )
        self:SetSideTractionMin( 3000 )
		
		self:SetTurboCharged( false )
		self:SetFastTransmission( false ) 

        self:CreateSeat( Vector( -38,19.5,-7 ), Angle( 0, -90, 0 ), Vector( 20.0,80,50 ), true )
		
        self:CreateSeat( Vector( -17, -20, -4 ), Angle( 0, -90, 18 ), Vector( 20.0,-80,50 ), true )       

        self:CreateWheel( Vector( 63,39,12 ), {
            model = "models/glide/exid/chevrolet_corvette_c4_wheel.mdl",
            modelAngle = Angle( 0, 0, 0 ),
            useModelSize = true,
            steerMultiplier = 1,
        } )

        self:CreateWheel( Vector( 63,-39,12 ), {
            model = "models/glide/exid/chevrolet_corvette_c4_wheel.mdl",
            modelAngle = Angle( 0, 180, 0 ),
            useModelSize = true,
            steerMultiplier = 1,
        } )

        self:CreateWheel( Vector( -59,41,12 ), {
            model = "models/glide/exid/chevrolet_corvette_c4_wheel.mdl",
            modelAngle = Angle( 0, 0, 0 ),
            useModelSize = true,
        } )

        self:CreateWheel( Vector(-59,-41,12 ), {
            model = "models/glide/exid/chevrolet_corvette_c4_wheel.mdl",
            modelAngle = Angle( 0, 180, 0 ),
            useModelSize = true,
        } )        

    end
	
end


