-- oink.industries
-- lua source: addons/peugeot_spinner_bladerunner_2049_glide/lua/entities/bladerunner_peugeot.lua
AddCSLuaFile()

ENT.Type = "anim"
ENT.Base = "base_glide_car"
ENT.PrintName = "Bladerunner Peugeot"
ENT.GlideCategory = "Exidnost - Sci-Fi"
ENT.Author = "Lor.Hang.Chuan, MrFunreal, Exidnost"
ENT.ChassisModel = "models/glide/scifi/bladerunner_peugeot.mdl"
ENT.IconOverride = "gui/glide/exid/bladerunner_peugeot.png"
ENT.UneditableNWVars = {
    WheelRadius = true,
    SuspensionLength = true
}

-- This is needed to play sequences from the model
ENT.AutomaticFrameAdvance = true

DEFINE_BASECLASS( "base_glide_car" )

function ENT:SetupDataTables()
    BaseClass.SetupDataTables( self )

    self:NetworkVar( "Float", "HoverValue" )
    self:NetworkVar( "Float", "FlightValue" )
end


if CLIENT then
    ENT.StartSound =      "glide/streams/bladerunner_spinner/started.wav"
    ENT.StartedSound =    ""
    ENT.StoppedSound =    "glide/streams/bladerunner_spinner/stopped.wav"
    ENT.HornSound =       "glide/streams/bladerunner_spinner/horn.wav"
    ENT.ExhaustPopSound = ""
    ENT.ExternalGearSwitchSound = "glide/streams/bladerunner_spinner/gear_up.wav"
    ENT.InternalGearSwitchSound = "glide/streams/bladerunner_spinner/gear_down.wav"
    ENT.CameraOffset = Vector( -250, 0, 50 )
    local POSE_DATA = {
        ["ValveBiped.Bip01_L_UpperArm"] = Angle( -15, 15, 0 ),			
        ["ValveBiped.Bip01_R_UpperArm"] = Angle( 15, 15, 0 ),				
        ["ValveBiped.Bip01_L_Thigh"] = Angle( 12, -24, 0 ),			
        ["ValveBiped.Bip01_R_Thigh"] = Angle( -12, -24, 0 ),	
        ["ValveBiped.Bip01_L_Calf"] = Angle( -5, 33, -10 ),			
        ["ValveBiped.Bip01_R_Calf"] = Angle( 5, 33, 10 ),	

    }

	
    function ENT:GetSeatBoneManipulations( seatIndex )
        if seatIndex == 1 then
            return POSE_DATA
		else
			return POSE_DATA_PASS
        end
    end
    ENT.EngineSmokeStrips = {
        { offset = Vector( -102, 15, 32 ), angle = Angle( 0, 180, 0 ), width = 15 },
        { offset = Vector( -102, -15, 32 ), angle = Angle( 0, 180, 0 ), width = 15 }
    }

    ENT.EngineFireOffsets = {
        { offset = Vector( -102, 15, 32 ), angle = Angle( 0, 0, 0 ), },
        { offset = Vector( -102, -15, 32 ), angle = Angle( 0, 0, 0 ), }
    }

    ENT.Headlights = {
        { offset = Vector( 101,37,8 ) },
        { offset = Vector( 101,-37,8 ) }
    }

    ENT.LightSprites = {
-- brake lights
        { type = "brake", offset = Vector( -101,31,21 ), dir = Vector( -1, 0, 0 ), size = 40, spriteMaterial = Material( "models/glide/gtav/corona" ) },
        { type = "brake", offset = Vector( -101,-31,21 ), dir = Vector( -1, 0, 0 ), size = 40, spriteMaterial = Material( "models/glide/gtav/corona" ) },             		
        { type = "brake", offset = Vector( -98,28,19 ), dir = Vector( -1, 0, 0 ), size = 40, spriteMaterial = Material( "models/glide/gtav/corona" ) },
        { type = "brake", offset = Vector( -98,-28,19 ), dir = Vector( -1, 0, 0 ), size = 40, spriteMaterial = Material( "models/glide/gtav/corona" ) },             		
        { type = "brake", offset = Vector( -95,25,16 ), dir = Vector( -1, 0, 0 ), size = 40, spriteMaterial = Material( "models/glide/gtav/corona" ) },
        { type = "brake", offset = Vector( -95,-25,16 ), dir = Vector( -1, 0, 0 ), size = 40, spriteMaterial = Material( "models/glide/gtav/corona" ) },             		
        { type = "brake", offset = Vector( -93,18,14 ), dir = Vector( -1, 0, 0 ), size = 40, spriteMaterial = Material( "models/glide/gtav/corona" ) },
        { type = "brake", offset = Vector( -93,-18,14 ), dir = Vector( -1, 0, 0 ), size = 40, spriteMaterial = Material( "models/glide/gtav/corona" ) },             		
        { type = "brake", offset = Vector( -93,12,14 ), dir = Vector( -1, 0, 0 ), size = 40, spriteMaterial = Material( "models/glide/gtav/corona" ) },
        { type = "brake", offset = Vector( -93,-12,14 ), dir = Vector( -1, 0, 0 ), size = 40, spriteMaterial = Material( "models/glide/gtav/corona" ) },             		
        { type = "brake", offset = Vector( -93,6,14 ), dir = Vector( -1, 0, 0 ), size = 40, spriteMaterial = Material( "models/glide/gtav/corona" ) },
        { type = "brake", offset = Vector( -93,-6,14 ), dir = Vector( -1, 0, 0 ), size = 40, spriteMaterial = Material( "models/glide/gtav/corona" ) },             		
        { type = "brake", offset = Vector( -93,0,14 ), dir = Vector( -1, 0, 0 ), size = 40, spriteMaterial = Material( "models/glide/gtav/corona" ) },             		
-- rear lights 
		{ type = "taillight", offset = Vector( -101,31,21 ), dir = Vector( -1, 0, 0 ), color = COLOR_REARLIGHT, size = 30, spriteMaterial = Material( "models/glide/gtav/corona" ) },   
		{ type = "taillight", offset = Vector( -101,-31,21 ), dir = Vector( -1, 0, 0 ), color = COLOR_REARLIGHT, size = 30, spriteMaterial = Material( "models/glide/gtav/corona" )},	
		{ type = "taillight", offset = Vector( -98,28,19 ), dir = Vector( -1, 0, 0 ), color = COLOR_REARLIGHT, size = 30, spriteMaterial = Material( "models/glide/gtav/corona" ) },   
		{ type = "taillight", offset = Vector( -98,-28,19 ), dir = Vector( -1, 0, 0 ), color = COLOR_REARLIGHT, size = 30, spriteMaterial = Material( "models/glide/gtav/corona" )},	
		{ type = "taillight", offset = Vector( -95,25,16 ), dir = Vector( -1, 0, 0 ), color = COLOR_REARLIGHT, size = 30, spriteMaterial = Material( "models/glide/gtav/corona" ) },   
		{ type = "taillight", offset = Vector( -95,-25,16 ), dir = Vector( -1, 0, 0 ), color = COLOR_REARLIGHT, size = 30, spriteMaterial = Material( "models/glide/gtav/corona" )},	
		{ type = "taillight", offset = Vector( -93,18,14 ), dir = Vector( -1, 0, 0 ), color = COLOR_REARLIGHT, size = 30, spriteMaterial = Material( "models/glide/gtav/corona" ) },   
		{ type = "taillight", offset = Vector( -93,-18,14 ), dir = Vector( -1, 0, 0 ), color = COLOR_REARLIGHT, size = 30, spriteMaterial = Material( "models/glide/gtav/corona" )},	
		{ type = "taillight", offset = Vector( -93,12,14 ), dir = Vector( -1, 0, 0 ), color = COLOR_REARLIGHT, size = 30, spriteMaterial = Material( "models/glide/gtav/corona" ) },   
		{ type = "taillight", offset = Vector( -93,-12,14 ), dir = Vector( -1, 0, 0 ), color = COLOR_REARLIGHT, size = 30, spriteMaterial = Material( "models/glide/gtav/corona" )},	
		{ type = "taillight", offset = Vector( -93,6,14 ), dir = Vector( -1, 0, 0 ), color = COLOR_REARLIGHT, size = 30, spriteMaterial = Material( "models/glide/gtav/corona" ) },   
		{ type = "taillight", offset = Vector( -93,-6,14 ), dir = Vector( -1, 0, 0 ), color = COLOR_REARLIGHT, size = 30, spriteMaterial = Material( "models/glide/gtav/corona" )},	
		{ type = "taillight", offset = Vector( -93,0,14 ), dir = Vector( -1, 0, 0 ), color = COLOR_REARLIGHT, size = 30, spriteMaterial = Material( "models/glide/gtav/corona" )},	
-- headlights	
	--low
        { type = "headlight", offset = Vector( 101,37,8 ), dir = Vector( 1, 0, 0 ), size = 40, spriteMaterial = Material( "models/glide/gtav/corona" ) },
        { type = "headlight", offset = Vector( 101,-37,8 ), dir = Vector( 1, 0, 0 ), size = 40, spriteMaterial = Material( "models/glide/gtav/corona" )  },	
        { type = "headlight", offset = Vector( 64.5,36.3,17.5 ), dir = Vector( 0, 1, 0 ), size = 20, spriteMaterial = Material( "models/glide/gtav/corona" ) },
        { type = "headlight", offset = Vector( 64.5,-36.3,17.5 ), dir = Vector( 0, -1, 0 ), size = 20, spriteMaterial = Material( "models/glide/gtav/corona" )  },	
        { type = "headlight", offset = Vector( -37.5,29.5,44 ), dir = Vector( 0, 1, 0 ), size = 20, spriteMaterial = Material( "models/glide/gtav/corona" ) },
        { type = "headlight", offset = Vector( -37.5,-29.5,44 ), dir = Vector( 0, -1, 0 ), size = 20, spriteMaterial = Material( "models/glide/gtav/corona" )  },	
        { type = "headlight", offset = Vector( -26,26,-12 ), dir = Vector( 0, 0, -1 ), size = 20, spriteMaterial = Material( "models/glide/gtav/corona" ) },
        { type = "headlight", offset = Vector( -26,-26,-12 ), dir = Vector( 0, 0, -1 ), size = 20, spriteMaterial = Material( "models/glide/gtav/corona" )  },	
        { type = "headlight", offset = Vector( -5,26,40.5 ), dir = Vector( 1, 0, 0 ), size = 20, spriteMaterial = Material( "models/glide/gtav/corona" ) },
        { type = "headlight", offset = Vector( -5,-26,40.5 ), dir = Vector( 1, 0, 0 ), size = 20, spriteMaterial = Material( "models/glide/gtav/corona" )  },	
        { type = "headlight", offset = Vector( 61,30,-10.5 ), dir = Vector( 0, 0, -1 ), size = 20, spriteMaterial = Material( "models/glide/gtav/corona" ) },
        { type = "headlight", offset = Vector( 61,-30,-10.5 ), dir = Vector( 0, 0, -1 ), size = 20, spriteMaterial = Material( "models/glide/gtav/corona" )  },	
        { type = "headlight", offset = Vector( 7,25,-10.5 ), dir = Vector( 0, 0, -1 ), size = 20, spriteMaterial = Material( "models/glide/gtav/corona" ) },
        { type = "headlight", offset = Vector( 7,-25,-10.5 ), dir = Vector( 0, 0, -1 ), size = 20, spriteMaterial = Material( "models/glide/gtav/corona" )  },	
        { type = "headlight", offset = Vector( -85,18.7,41 ), dir = Vector( -1, 0, 0 ), size = 20, spriteMaterial = Material( "models/glide/gtav/corona" ) },
        { type = "headlight", offset = Vector( -85,-18.7,41 ), dir = Vector( -1, 0, 0 ), size = 20, spriteMaterial = Material( "models/glide/gtav/corona" )  },	
        { type = "headlight", offset = Vector( -91,11,9.5 ), dir = Vector( -1, 0, 0 ), size = 20, spriteMaterial = Material( "models/glide/gtav/corona" ) },
        { type = "headlight", offset = Vector( -91,-11,9.5 ), dir = Vector( -1, 0, 0 ), size = 20, spriteMaterial = Material( "models/glide/gtav/corona" )  },	
	--high
        { type = "headlight", offset = Vector( 101,37,8 ), dir = Vector( 1, 0, 0 ), size = 50, beamType = "high", spriteMaterial = Material( "models/glide/gtav/corona" )  },
        { type = "headlight", offset = Vector( 101,-37,8 ), dir = Vector( 1, 0, 0 ), size = 50, beamType = "high", spriteMaterial = Material( "models/glide/gtav/corona" )   },				
-- turn signals			
		--front
		{ type = "signal_left", offset = Vector( 87,44,12 ), dir = Vector( 1, 1, 0 ), color = Glide.DEFAULT_TURN_SIGNAL_COLOR, size = 30, spriteMaterial = Material( "models/glide/gtav/corona" ) },
        { type = "signal_right", offset = Vector( 87,-44,12 ), dir = Vector( 1, -1, 0 ), color = Glide.DEFAULT_TURN_SIGNAL_COLOR, size = 30, spriteMaterial = Material( "models/glide/gtav/corona" ) },
		--rear
		{ type = "signal_left", offset = Vector( -91,29,13 ), dir = Vector( -1, 1, 0 ), color = Glide.DEFAULT_TURN_SIGNAL_COLOR, size = 30, spriteMaterial = Material( "models/glide/gtav/corona" ) },
        { type = "signal_right", offset = Vector( -91,-29,13 ), dir = Vector( -1, -1, 0 ), color = Glide.DEFAULT_TURN_SIGNAL_COLOR, size = 30, spriteMaterial = Material( "models/glide/gtav/corona" ) },
    }

    function ENT:OnCreateEngineStream( stream )
        stream.offset = Vector( -15, 0, 0 )
        stream:LoadPreset( "bladerunner_spinner" )
    end

    DEFINE_BASECLASS( "base_glide_car" )

    function ENT:OnActivateMisc()
        BaseClass.OnActivateMisc( self )

        self.steerLF = self:LookupBone( "r_steer" )
        self.steerRF = self:LookupBone( "fr_suspension" )

        self.wheelLF = self:LookupBone( "fl_wheel" )
        self.wheelRF = self:LookupBone( "fr_wheel" )
        self.wheelLR = self:LookupBone( "r_wheel" )

        self.suspLF = self:LookupBone( "fl_suspension" )
        self.suspRF = self:LookupBone( "fr_suspension" )
        self.suspLR = self:LookupBone( "r_suspension" )
    end

    local FrameTime = FrameTime
    local Clamp = math.Clamp
    local ExpDecay = Glide.ExpDecay
    local GetVolume = Glide.Config.GetVolume

    function ENT:OnUpdateSounds()
        BaseClass.OnUpdateSounds( self )

        local sounds = self.sounds
        local hover = self:GetHoverValue()

        -- Do custom sounds while in hover mode
        if hover < 0.05 then
            if sounds.hoverBass then
                sounds.hoverBass:Stop()
                sounds.hoverBass = nil
            end

            if sounds.hoverTreble then
                sounds.hoverTreble:Stop()
                sounds.hoverTreble = nil
            end

            return
        end

        local volume = GetVolume( "carVolume" ) * hover
        local throttle = self:GetEngineThrottle()

        if sounds.hoverBass then
            sounds.hoverBass:ChangePitch( 30 + throttle * 20 )
            sounds.hoverBass:ChangeVolume( volume * ( 2.0 + throttle * 2.0 ) )
        else
            local snd = self:CreateLoopingSound( "hoverBass", "glide/streams/bladerunner_spinner/fly.wav", 80, self )
            snd:PlayEx( 0.0, 100 )
        end

        local targetPitch = ( throttle * 10 ) +
            Clamp( self:GetVelocity():Length() / 45, 0, 40 )

        local hoverPitch = ExpDecay( self.hoverPitch or 0, targetPitch, 5, FrameTime() )
        self.hoverPitch = hoverPitch

        if sounds.hoverTreble then
            sounds.hoverTreble:ChangePitch( 70 + hoverPitch )
            sounds.hoverTreble:ChangeVolume( volume * ( 2.0 + throttle * 2.0 ) )
        else
            local snd = self:CreateLoopingSound( "hoverTreble", "glide/streams/bladerunner_spinner/fly.wav", 80, self )
            snd:PlayEx( 0.0, 100 )
        end

        if sounds.hoverEnergy then
            sounds.hoverEnergy:ChangeVolume( volume * ( 2.0 + self:GetFlightValue() * 2.0 ) )
        else
            local snd = self:CreateLoopingSound( "hoverEnergy", ")glide/streams/bladerunner_spinner/fly.wav", 75, self )
            snd:PlayEx( 0.0, 80 )
        end
    end

    local Lerp = Lerp
    local pos = Vector()
    local ang = Angle()

    function ENT:OnUpdateAnimations()
        self:SetPoseParameter( "vehicle_steer", self:GetSteering() )
        self:InvalidateBoneCache()

        if not self.steerLF then return end

        local hover = self:GetHoverValue()
        local invHover = 1 - hover

        -- Steer the front wheels
        ang[1] = self:GetSteering() * self:GetMaxSteerAngle() * invHover
        ang[2] = 0
        ang[3] = 0
        self:ManipulateBoneAngles( self.steerLF, ang )
        self:ManipulateBoneAngles( self.steerRF, ang )

        -- Spin the wheels
        ang[1] = 0
        ang[3] = -self:GetWheelSpin( 1 ) * invHover
        self:ManipulateBoneAngles( self.wheelLF, ang )

        ang[3] = -self:GetWheelSpin( 2 ) * invHover
        self:ManipulateBoneAngles( self.wheelRF, ang )

        ang[3] = -self:GetWheelSpin( 3 ) * invHover
        self:ManipulateBoneAngles( self.wheelLR, ang )

        -- Move the suspension, retract if we're on hover mode
        pos[2] = Lerp( hover, 5 + self:GetWheelOffset( 1 ), 1 )
        self:ManipulateBonePosition( self.suspLF, pos )

        pos[2] = Lerp( hover, 5 + self:GetWheelOffset( 2 ), 1 )
        self:ManipulateBonePosition( self.suspRF, pos )

        pos[2] = Lerp( hover, 5 + self:GetWheelOffset( 3 ), 11 )
        self:ManipulateBonePosition( self.suspLR, pos )

        ang[2] = Lerp( hover, 0, 30 )
        ang[2] = 0
        ang[3] = 0
        self:ManipulateBoneAngles( self.suspLF, ang )
        self:ManipulateBoneAngles( self.suspLR, ang )

        ang[1] = -ang[1]
        self:ManipulateBoneAngles( self.suspRF, ang )
    end
end

-- Return early if this code is not running on the server.
if not SERVER then return end

    ENT.SpawnPositionOffset = Vector( 0, 0, 40 )

    ENT.LightBodygroups = {
        { type = "headlight", bodyGroupId = 1, subModelId = 1 },
        { type = "brake_or_taillight", bodyGroupId = 2, subModelId = 1 },
        { type = "signal_right", bodyGroupId = 3, subModelId = 1 },
        { type = "signal_left", bodyGroupId = 4, subModelId = 1 },
    }
    ENT.SuspensionHeavySound = "glide/streams/bladerunner_spinner/susp1.wav"
    ENT.SuspensionDownSound =  "glide/streams/bladerunner_spinner/susp2.wav"
    ENT.SuspensionUpSound =    "glide/streams/bladerunner_spinner/susp3.wav"
    ENT.SoftCollisionSound =   "glide/streams/bladerunner_spinner/coll1.wav"
    ENT.HardCollisionSound =   "glide/streams/bladerunner_spinner/coll2.wav"
    function ENT:InitializePhysics()
        self:SetSolid( SOLID_VPHYSICS )
        self:SetMoveType( MOVETYPE_VPHYSICS )
        self:PhysicsInit( SOLID_VPHYSICS, Vector( 0, 0, -15 ) )
    end
	
ENT.HoverTransitionTime = 0.9

ENT.HoverParams = {
    linearDrag = Vector( 0.2, 1.5, 2.0 ), -- (Forward, right, up)
    angularDrag = Vector( -2, -15, -15 ), -- (Roll, pitch, yaw)

    hoverForce = 10,         -- How strong is the hover force on each hover point?
    hoverDistance = 200,     -- How far from surfaces each hover point has to be for the `hoverForce` to fully apply?
    hoverZDrag = 0.03,       -- Extra upwards drag to apply on each hover point

    maxSpeed = 3000,        -- Stop applying `engineForce` once the vehicle hits this speed
    engineForce = 400,
    turnForce = 700,
    pitchForce = 700,
    uprightForce = 300
}

    function ENT:GetGears()
        return {
            [-1] = 1.3,
            [0] = 0,
            [1] = 1.0,
        }
    end

function ENT:CreateFeatures()
	    self:SetColor( Color( 255, 255, 255, 255 ) )
        self:SetHeadlightColor( Vector( 50, 50, 1 ) )
        self.engineBrakeTorque = 600
		
        self:SetSuspensionLength( 7 )
        self:SetSpringStrength( 800 )
        self:SetSpringDamper( 3000 )

        self:SetDifferentialRatio( 2 ) 
        self:SetTransmissionEfficiency( 0.5 )
        self:SetPowerDistribution( -0.9 )
        self:SetBrakePower( 3500 )

        self:SetMinRPMTorque( 2500 )
        self:SetMaxRPMTorque( 3000 )
        self:SetMinRPM( 1000 ) 
        self:SetMaxRPM( 12000 ) 

        self:SetMaxSteerAngle( 15 )
        self:SetSteerConeChangeRate( 8 )
        self:SetSteerConeMaxSpeed( 2000 )
        self:SetSteerConeMaxAngle( 0.2 )
		self:SetCounterSteer ( 1.0 )

        self:SetForwardTractionMax( 4000 )
        self:SetSideTractionMultiplier( 40 )
        self:SetSideTractionMaxAng( 20 )
        self:SetSideTractionMax( 5000 )
        self:SetSideTractionMin( 1500 )
		
		self:SetTurboCharged( false )
		self:SetFastTransmission( false ) 

    self:CreateSeat( Vector( -20, 21, -6 ), Angle( 0, 270, -10 ), Vector( 0, 80, 0 ), true )
    self:CreateSeat( Vector( -10, -21, -4 ), Angle( 0, 270, 18 ), Vector( 0, -80, 0 ), true )

    local params = {
        model = "models/gta5/vehicles/jb700/wheel.mdl",

        radius = 14
    }

    self:CreateWheel( Vector( 81.6, 37, -1 ), params )
    self:CreateWheel( Vector( 81.6, -37, -1 ), params )

    params.radius = 16
    params.steerMultiplier = -1

    self:CreateWheel( Vector( -68, 0, 1 ), params )

    for _, w in ipairs( self.wheels ) do
        Glide.HideEntity( w, true )
    end

    -- Make holding the headlights input toggle hover mode
    self:RegisterHoldAction( "headlights", 1.0, { name = "ToggleHoverMode" } )

    -- Setup hover mode variables and states
    self.hoverState = 0
    self.contactHoverPointCount = 0

    self:SetFlightValue( 0 )
    self:SetHoverState( 0 )

    -- Calculate local positions on the vehicle where hover forces are applied
    local phys = self:GetPhysicsObject()
    if not IsValid( phys ) then return end

    local center = phys:GetMassCenter()
    local mins, maxs = phys:GetAABB()
    local size = ( maxs - mins ) * 0.5

    local spacingX = 0.8
    local spacingY = 0.7
    local offsetZ = 1.5

    center[3] = -size[3] * 0.5

    self.hoverPoints = {
        center + Vector( size[1] * spacingX, size[2] * spacingY, offsetZ ), -- Front left
        center + Vector( size[1] * spacingX, size[2] * -spacingY, offsetZ ), -- Front right
        center + Vector( size[1] * -spacingX, size[2] * spacingY, offsetZ ), -- Rear left
        center + Vector( size[1] * -spacingX, size[2] * -spacingY, offsetZ ) -- Rear right
    }
end

function ENT:OnHoldInputAction( _action, data )
    if data.name ~= "ToggleHoverMode" then return end
    if self:GetEngineHealth() <= 0 then return end

    if self.hoverState == 0 or self.hoverState == 3 then
        self:SetHoverState( 1 )
    else
        self:SetHoverState( 3 )
    end
end

local stateSounds = {
    [1] = { "glide/streams/bladerunner_spinner/flyup.wav", 80, 100, 0.9 },
    [3] = { "glide/streams/bladerunner_spinner/flydown.wav", 80, 100, 0.9 }
}

function ENT:SetHoverState( state )
    -- Do transition sounds
    if state ~= self.hoverState then
        local soundParams = stateSounds[state]

        if soundParams then
            self:EmitSound( unpack( soundParams ) )
        end
    end

    if state == 1 then
        -- Transition to hover mode
        self.hoverState = 1
        self:TurnOff()
        self:ResetSequence( "cover_retract" )
        self:ResetSequenceInfo()

    elseif state == 2 then
        -- Set to hover mode now
        self.hoverState = 2
        self:SetHoverValue( 1 )
        self:ChangeSuspensionLengthMultiplier( 0 )
        self:ResetSequence( "cover_retracted" )

    elseif state == 3 then
        -- Transition to ground mode
        self.hoverState = 3
        self:TurnOn()
        self:ResetSequence( "cover_extend" )
        self:ResetSequenceInfo()

    else
        -- Set to ground mode now
        self.hoverState = 0
        self:SetHoverValue( 0 )
        self:ChangeSuspensionLengthMultiplier( 1 )
        self:ResetSequence( "cover_extended" )
    end
end

function ENT:ChangeSuspensionLengthMultiplier( multiplier )
    self.wheelsEnabled = multiplier > 0.05

    for _, w in Glide.EntityPairs( self.wheels ) do
        w.state.suspensionLengthMult = multiplier

        if not self.wheelsEnabled then
            w.state.angularVelocity = 0
            w:SetForwardSlip( 0 )
            w:SetSideSlip( 0 )
        end
    end

    local phys = self:GetPhysicsObject()

    if IsValid( phys ) then
        phys:Wake()
    end
end

function ENT:TurnOn()
    -- Don't allow turning on while in hover mode
    local state = self.hoverState
    if state > 0 and state ~= 3 then return end

    BaseClass.TurnOn( self )
end

local Clamp = math.Clamp
local ExpDecay = Glide.ExpDecay

function ENT:OnPostThink( dt, selfTbl )
    BaseClass.OnPostThink( self, dt, selfTbl )

    local state = self.hoverState

    if state == 1 then -- Is it changing to hover mode?
        local value = self:GetHoverValue() + dt / selfTbl.HoverTransitionTime

        if value > 1 then
            self:SetHoverState( 2 )
        else
            self:SetHoverValue( value )
            self:ChangeSuspensionLengthMultiplier( 1 - value )
        end

    elseif state == 3 then -- Is it changing to ground mode?
        local value = self:GetHoverValue() - dt / selfTbl.HoverTransitionTime

        if value < 0 then
            self:SetHoverState( 0 )
        else
            self:SetHoverValue( value )
            self:ChangeSuspensionLengthMultiplier( 1 - value )
        end
    end

    local flight = self:GetFlightValue()

    if state == 2 then
        local pitchInput = self:GetInputFloat( 1, "lean_pitch" )

        -- If the user is trying to fly up...
        if pitchInput < -0.1 then
            -- Increase the flight strength
            self:SetFlightValue( Clamp( flight + dt, 0, 1 ) )

        elseif selfTbl.contactHoverPointCount > 1 then
            -- If no pitch up input, and we have at least one hover
            -- point trace hitting a surface, then reduce the flight strength
            self:SetFlightValue( Clamp( flight - dt * 2, 0, 1 ) )
        end

        self:SetEngineThrottle( ExpDecay( self:GetEngineThrottle(), self:GetInputFloat( 1, "accelerate" ), 8, dt ) )

        if self:GetEngineHealth() <= 0 then
            self:SetHoverState( 3 )
        end
    else
        self:SetFlightValue( Clamp( flight - dt, 0, 1 ) )
    end
end

local Abs = math.abs
local TraceLine = util.TraceLine
local GetGravity = physenv.GetGravity

local function LimitInputWithAngle( value, ang, maxAng )
    if ang > maxAng then
        value = value * ( 1 - Clamp( ( ang - maxAng ) / 20, 0, 1 ) )
    end

    return value
end

local mass

local function AddForce( out, f )
    out[1] = out[1] + f[1] * mass
    out[2] = out[2] + f[2] * mass
    out[3] = out[3] + f[3] * mass
end

local linearImp, angularImp

local function AddForceOffset( outLin, outAng, phys, dt, pos, f )
    linearImp, angularImp = phys:CalculateForceOffset( f * mass, pos )

    outLin[1] = outLin[1] + linearImp[1] / dt
    outLin[2] = outLin[2] + linearImp[2] / dt
    outLin[3] = outLin[3] + linearImp[3] / dt

    outAng[1] = outAng[1] + angularImp[1] / dt
    outAng[2] = outAng[2] + angularImp[2] / dt
    outAng[3] = outAng[3] + angularImp[3] / dt
end

local ray = {}
local traceData = { output = ray, endpos = Vector(), mask = MASK_SOLID + CONTENTS_WATER + CONTENTS_SLIME }
local fw, rt, up, vel, speed
local WORLD_UP = Vector( 0, 0, 1 )

function ENT:SimulateHovercraft( strength, flightStrength, phys, dt, outLin, outAng )
    mass = phys:GetMass()
    fw = self:GetForward()
    rt = self:GetRight()
    up = self:GetUp()

    vel = phys:GetVelocity()
    speed = self:WorldToLocal( phys:GetPos() + vel )[1]

    local params = self.HoverParams

    -- Hover forces
    local hoverDist = params.hoverDistance
    local hoverForce, upVel, avgNormal = 0, 0, Vector()
    local contactHoverPointCount = 0

    traceData.filter = self

    for _, point in ipairs( self.hoverPoints ) do
        point = self:LocalToWorld( point )

        -- Check how far from a surface this point is
        traceData.start = point
        traceData.endpos[1] = point[1] - up[1] * hoverDist
        traceData.endpos[2] = point[2] - up[2] * hoverDist
        traceData.endpos[3] = point[3] - up[3] * hoverDist

        TraceLine( traceData )

        if ray.Hit then
            upVel = up:Dot( phys:GetVelocityAtPoint( point ) )

            hoverForce = params.hoverForce * ( 0.5 - ray.Fraction ) * strength
            hoverForce = hoverForce - upVel * params.hoverZDrag

            -- Don't push down if flightStrength is not 0
            if hoverForce > 0 then
                hoverForce = hoverForce * ( 1 - flightStrength )
            end

            AddForceOffset( outLin, outAng, phys, dt, point, up * hoverForce )

            avgNormal[1] = avgNormal[1] + ray.HitNormal[1]
            avgNormal[2] = avgNormal[2] + ray.HitNormal[2]
            avgNormal[3] = avgNormal[3] + ray.HitNormal[3]

            contactHoverPointCount = contactHoverPointCount + 1
        else
            avgNormal[3] = avgNormal[3] + 1
        end
    end

    local count = #self.hoverPoints

    avgNormal[1] = avgNormal[1] / count
    avgNormal[2] = avgNormal[2] / count
    avgNormal[3] = avgNormal[3] / count
    avgNormal:Normalize()

    -- Lift & keep upright forces
    AddForce( outLin, -flightStrength * GetGravity()[3] * WORLD_UP )

    outAng[1] = outAng[1] + rt:Dot( avgNormal ) * params.uprightForce * strength * mass
    outAng[2] = outAng[2] + fw:Dot( avgNormal ) * params.uprightForce * strength * mass

    -- Drag forces
    AddForce( outLin, Clamp( speed, -500, 500 ) * -params.linearDrag[1] * strength * fw )
    AddForce( outLin, rt:Dot( vel ) * -params.linearDrag[2] * strength * rt )
    AddForce( outLin, up:Dot( vel ) * -params.linearDrag[3] * strength * flightStrength * up )

    local angDrag = params.angularDrag
    local angVel = phys:GetAngleVelocity()

    outAng[1] = outAng[1] + angVel[1] * angDrag[1] * mass * strength
    outAng[2] = outAng[2] + angVel[2] * angDrag[2] * mass * strength
    outAng[3] = outAng[3] + angVel[3] * angDrag[3] * mass * strength

    -- Engine force
    local throttle = self:GetInputFloat( 1, "accelerate" ) - self:GetInputFloat( 1, "brake" )

    if throttle > 0 and speed < params.maxSpeed then
        AddForce( outLin, params.engineForce * throttle * strength * fw )

    elseif throttle < 0 and speed > params.maxSpeed * -0.25 then
        AddForce( outLin, params.engineForce * throttle * strength * fw )
    end

    -- Steering force
    local steer = self:GetInputFloat( 1, "steer" )

    if speed < -100 then
        steer = -steer
    end

    outAng[3] = outAng[3] - params.turnForce * steer * mass * strength

    -- Pitch force
    local pitchInput = self:GetInputFloat( 1, "lean_pitch" )
    pitchInput = LimitInputWithAngle( pitchInput, Abs( self:GetAngles()[1] ), 5 )
    outAng[2] = outAng[2] + params.pitchForce * mass * pitchInput * flightStrength

    return contactHoverPointCount
end

function ENT:OnSimulatePhysics( phys, dt, outLin, outAng )
    if self:IsPlayerHolding() then return end

    local strength = self:GetHoverValue()

    if strength > 0.05 then
        self.contactHoverPointCount = self:SimulateHovercraft( strength, self:GetFlightValue(), phys, dt, outLin, outAng )
    end
end

