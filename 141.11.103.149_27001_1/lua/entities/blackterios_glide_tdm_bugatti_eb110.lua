-- oink.industries
-- lua source: lua/entities/blackterios_glide_tdm_bugatti_eb110.lua
AddCSLuaFile()
AddCSLuaFile()

-- Load Blackterio's Glide Extra Functions LUA file
local function LoadExtraFunctions()
    local paths = {
        "autorun/shared/blackterio_extra_functions.lua",
        "lua/autorun/shared/blackterio_extra_functions.lua",
        "blackterio_extra_functions.lua"
    }
      
    for _, path in ipairs(paths) do
        if file.Exists(path, "LUA") then
            if SERVER then
                AddCSLuaFile(path)
            end
            include(path)
            return true
        end
    end
    return false
end

local extraFunctionsLoaded = LoadExtraFunctions()

local ItHasExtraFunctions = true -- with this you can activate the custom extra functions on this vehicle (pedals, gauges, etc)  
--
ENT.Type = "anim"
ENT.Base = "base_glide_car" -- type of glide vehicle

ENT.PrintName = "Bugatti EB110" -- model name in spawnlist
ENT.GlideCategory = "BlackteriosGLIDETDMBUGATTI" -- category (defined in the lua file)
ENT.ChassisModel = "models/blackterios_glide_vehicles/tdmcars/bugatti/bugattieb110/bugattieb110.mdl" -- model 

ENT.Author = "TheDanishMaster, Blackterio" -- Author
 
ENT.IconOverride = "entities/tdmbugattieb110_blackterio.png" -- spawnlist icon, always in the materials/entities folder

DEFINE_BASECLASS( "base_glide_car" ) -- strictly necessary if you wanna make support for custom anims (for example speedometers or tachometers)
 
-- =========================
-- Start of plate parameters
-- =========================

local plateCustomText = ""
local platestypes = {"europeplates", "usaplates", "mercosurplates", "argold"}

ENT.LicensePlateConfigs = {
    
    { 
		id = "rear_main",
		position = Vector(-104.2, 0, 33),
		angles = Angle(-11, 180, 0),
		modelRotation = Angle(0, 0, 0),
		plateType = platestypes, 
		customText = plateCustomText
    },

}

-- =======================
-- End of plate parameters
-- =======================

local POSE_DATA = {
    ["ValveBiped.Bip01_L_Thigh"] = Angle( -0, 3, 0 ),
    ["ValveBiped.Bip01_L_Calf"] = Angle( -1, -25, 20 ),
    ["ValveBiped.Bip01_R_Thigh"] = Angle( -0, 3, 0  ),
    ["ValveBiped.Bip01_R_Calf"] = Angle( -1, -25, -20 ),
}
local DRIVER_POSE_DATA = {
    ["ValveBiped.Bip01_L_Thigh"] = Angle( 2, 0, 0 ),
    ["ValveBiped.Bip01_L_Calf"] = Angle( -0, -0, 0 ),
    ["ValveBiped.Bip01_R_Thigh"] = Angle( -10, 0, 0  ),
    ["ValveBiped.Bip01_R_Calf"] = Angle( -0, -0, -0 ),
}
local POSE2_DATA = {
    ["ValveBiped.Bip01_L_Thigh"] = Angle( -0, -15, 0 ),
    ["ValveBiped.Bip01_L_Calf"] = Angle( -1, 12, 20 ),
    ["ValveBiped.Bip01_R_Thigh"] = Angle( -0, -15, 0  ),
    ["ValveBiped.Bip01_R_Calf"] = Angle( -1, 12, -20 ),
}
if CLIENT then


function ENT:GetSeatBoneManipulations( seatIndex )
    if seatIndex == 2 then
        return POSE_DATA
    end   
	if seatIndex > 2 then
        return POSE2_DATA
    end
     return DRIVER_POSE_DATA  
end
    ENT.CameraOffset = Vector( -180, 0, 30 ) -- camera position (x,y,z)
    ENT.CameraAngleOffset = Angle( 5, 0, 0 ) -- camera angle
	ENT.CameraCenterOffset = Vector( 0, 0, 32 )
    ENT.ExhaustAlpha = 20 -- exhaust smoke transparency (lower = more transparent)
	
	ENT.HornSound = "glide/horns/car_horn_med_7.wav"
--	ENT.ExhaustPopSound = ""	-- remove this if you want to enable exhaust pop


	
    ENT.ExhaustOffsets = { -- exhaust smoke positions (can be multiple)
	
        { pos = Vector( -106.456,12.722,19.339 ), scale = 1 },
        { pos = Vector( -106.456,-12.722,19.339 ), scale = 1 },
    }

    ENT.EngineSmokeStrips = { -- engine damage smoke positions (can be multiple)
	
        { offset = Vector( -49.150, 19.56, 49 ), angle = Angle( -50, 95, -10 ), width = 30 },
        { offset = Vector( -49.150, -19.56, 49 ), angle = Angle( -50, -95, 10 ), width = 30 },

    }

    ENT.EngineFireOffsets = { -- engine damage fire positions (can be multiple)

        { offset = Vector( -48.189, 0, 39.849 ), angle = Angle( 0, 90, 0 ) }, 
    }

    ENT.Headlights = { -- headlight positions (light source) (can be multiple)
	
        { offset = Vector( 93,25.318,28.559 ) }, -- left
        { offset = Vector( 93,-25.318,28.559 ) }, -- right		


    }

    ENT.LightSprites = { -- lights positions (light sprites)

-- brake lights

        { type = "brake", offset = Vector( -105.231,29.217,34.172 ), dir = Vector( -1, 0, 0 ), size = 20 },
        { type = "brake", offset = Vector( -105.231,-29.217,34.172 ), dir = Vector( -1, 0, 0 ), size = 20 },     
		
        { type = "brake", offset = Vector( -107.37,0,24.769 ), dir = Vector( -1, 0, 0 ), size = 40 },           
   


-- reverse lights

        { type = "reverse", offset = Vector( -102.986,24.173,36.494 ), dir = Vector( -1, 0, 0 ), size = 30 },
        { type = "reverse", offset = Vector( -102.986,-24.173,36.494 ), dir = Vector( -1, 0, 0 ), size = 30 },	       
	
		
-- headlights		
			
        { type = "headlight", offset = Vector( 80,25.318,28.559 ), dir = Vector( 1, 0, 0 ), size = 60 },
        { type = "headlight", offset = Vector( 80,-25.318,28.559 ), dir = Vector( 1, 0, 0 ), size = 60  },			
        { type = "headlight", offset = Vector( 80,25.318,28.559 ), dir = Vector( 1, 0, 0 ), size = 40 },
        { type = "headlight", offset = Vector( 80,-25.318,28.559 ), dir = Vector( 1, 0, 0 ), size = 40  },		
		
		{ type = "headlight", offset = Vector( 80,17.599,28.559 ), dir = Vector( 1, 0, 0 ), size = 70, beamType = "high" },
        { type = "headlight", offset = Vector( 80,-17.599,28.559 ), dir = Vector( 1, 0, 0 ), size = 70, beamType = "high"  },		
		{ type = "headlight", offset = Vector( 80,17.599,28.559 ), dir = Vector( 1, 0, 0 ), size = 40, beamType = "high" },
        { type = "headlight", offset = Vector( 80,-17.599,28.559 ), dir = Vector( 1, 0, 0 ), size = 40, beamType = "high"  },		
		

		
-- rear lights 

		{ type = "taillight", offset = Vector( -102.986,30.073,36.494 ), dir = Vector( -1, 0, 0.5 ), color = COLOR_REARLIGHT, size = 30 },   
		{ type = "taillight", offset = Vector( -102.986,-30.073,36.494 ), dir = Vector( -1, 0, 0.5 ), color = COLOR_REARLIGHT, size = 30},		

		
-- turn signals		

		--front
		{ type = "signal_left", offset = Vector( 85.864,32.846,26.868 ), dir = Vector( 1, 0.1, 0 ), color = Glide.DEFAULT_TURN_SIGNAL_COLOR, size = 20, lightRadius = 35 },
        { type = "signal_right", offset = Vector( 85.864,-32.846,26.868 ), dir = Vector( 1, -0.1, 0 ), color = Glide.DEFAULT_TURN_SIGNAL_COLOR, size = 20, lightRadius = 35 },		
		
		--rear
		{ type = "signal_left", offset = Vector( -102.986,35.773,36.494 ), dir = Vector( -1, 0.1, 0 ), color = Glide.DEFAULT_TURN_SIGNAL_COLOR, size = 30, lightRadius = 45 },	
        { type = "signal_right", offset = Vector( -102.986,-35.773,36.494 ), dir = Vector( -1, -0.1, 0 ), color = Glide.DEFAULT_TURN_SIGNAL_COLOR, size = 30, lightRadius = 45 },
		
    }

    function ENT:OnCreateEngineStream( stream )
        stream.offset = Vector( -48.189, 0, 39.849 ) -- vehicle position where sounds are emited
        stream:LoadPreset( "TDMBugattiEB110_Blackterio" ) -- sounds .json file NAME (located on the data_static/glide/stream_presets/ folder)
    end
	

    function ENT:Initialize()
        BaseClass.Initialize(self)
    
		-- Extra functions activator
		self.HasExtraFunctions = ItHasExtraFunctions

    end

-- Extra functions (animations)

function ENT:OnUpdateAnimations()
 if BlackterioExtraFunctions and extraFunctionsLoaded then
    if self.HasExtraFunctions then

        -- Use a custom configuration for this vehicle in particular, or use the default configuration
		-- I highly recommend using a custom one
		
        BlackterioExtraFunctions:UpdateAnimations(self, self.AnimationConfig)
		
	    -- Optional: Configure special parameters for this vehicle
        self.AnimationConfig = BlackterioExtraFunctions:CreateConfig({
					
    -- Activate/deactivate functions		
    pedals = false,
    clutch = false,
    speedo = true,
    fuel = true,
    tacho = true,
    oil = false,
    temp = false,
    battery = false,
    wipers = false,	

    -- RPM calibration
    rpmCalibration = 0.01,
	
    -- Speedometer calibration and multiplier	
    speedCalibration = 50,
    speedMultiplier = 0.25,
    
    -- Fuel lerp
    fuelLerpRate = 0.09,

    
   --[[ Pose parameters names. You can change them if they're different than these ones
    poseParameters = {
        gas = "gas",
        brake = "brake",
        clutch = "clutch",
        speedo = "speedo",
        tacho = "tacho",
        fuel = "fuel",
        oil = "oil",
        temp = "temp",
        battery = "battery",
        wipers1 = "wipers1",
        wipers2 = "wipers2",
        wipers3 = "wipers3",
        wipers4 = "wipers4"
    }
	]]
        })
	
		
    else
        BaseClass.OnUpdateAnimations(self)
    end
	else
	BaseClass.OnUpdateAnimations(self) 
end

end
end
	
	

if SERVER then
    function ENT:InitializePhysics()
        self:SetSolid( SOLID_VPHYSICS )
        self:SetMoveType( MOVETYPE_VPHYSICS )
        self:PhysicsInit( SOLID_VPHYSICS, Vector( 5, 0, 0 ) ) -- Center of mass (X Y Z)
    end
	
    ENT.SpawnPositionOffset = Vector( 0, 0, 20 ) -- spawn offset 
    ENT.ChassisMass = 1100 -- weight of the vehicle
    ENT.IsHeavyVehicle = false -- if it is a heavy vehicle set this to true

    ENT.BurnoutForce = 60
    ENT.UnflipForce = 50 -- force when unflipping the vehicle

    -- force to apply when trying to spin the vehicle while in air (jumping from a ramp for example)
    ENT.AirControlForce = Vector( 0.5, 0.3, 0.5 ) -- Roll, pitch, yaw

    -- velocity of the above
    ENT.AirMaxAngularVelocity = Vector( 220, 200, 220 ) -- Roll, pitch, yaw

    function ENT:GetGears() -- gears
        return {
		
		-- higher = shorter
		
            [-1] = 4, -- Reverse
            [0] = 0, -- Neutral (this number has no effect)
            [1] = 2.5,
            [2] = 1.25,
            [3] = 0.9,
            [4] = 0.7,
            [5] = 0.6,
            [6] = 0.5,
			
        } 

    end
	
	    ENT.LightBodygroups = {
        { type = "brake", bodyGroupId = 4, subModelId = 1 },
        { type = "reverse", bodyGroupId = 5, subModelId = 1 },
        { type = "headlight", bodyGroupId = 3, subModelId = 1 }, -- Tail lights
        { type = "headlight", bodyGroupId = 1, subModelId = 1 },  -- Headlights
        { type = "headlight", bodyGroupId = 2, subModelId = 1, beamType = "high" },  -- High Beams
        { type = "signal_left", bodyGroupId = 6, subModelId = 1 },
        { type = "signal_right", bodyGroupId = 7, subModelId = 1 }
    }
	
    function ENT:CreateFeatures()
	

        self.engineBrakeTorque = 2000

		-- self:SetColor( Color( 255, 255, 255, 255 ) ) -- set the default color (also disables random colors on spawn) (RGBA)

        self:SetSpringStrength( 1800 ) -- suspension strength
        self:SetSpringDamper( 5000 ) -- suspension bounciness

        self:SetSuspensionLength( 8.5 ) -- suspension height

        self:SetDifferentialRatio( 1 ) -- higher = shorter
        self:SetTransmissionEfficiency( 1 )
        self:SetPowerDistribution( 0 ) -- 1 = front, 0 = all, -1 = back
        self:SetBrakePower( 5000 ) -- brakes intensity

        self:SetMinRPMTorque( 6500 )
        self:SetMaxRPMTorque( 8500 )
        self:SetMinRPM( 1100 ) 
        self:SetMaxRPM( 10000 ) 

        self:SetMaxSteerAngle( 45 ) -- max steer angle
        self:SetSteerConeChangeRate( 4 ) -- steer speed
        self:SetSteerConeMaxSpeed( 1000 ) -- steer max speed in high speeds
        self:SetSteerConeMaxAngle( 0.45 ) -- steer angle in high speeds
		self:SetCounterSteer ( 1 )

        self:SetForwardTractionMax( 5500 ) -- max forward traction
        self:SetForwardTractionBias( 0 ) 
        self:SetSideTractionMultiplier( 50 ) -- side traction multiplier
        self:SetSideTractionMaxAng( 15 ) -- side traction max angle
        self:SetSideTractionMax( 5500 ) -- max side traction 
        self:SetSideTractionMin( 1100 ) -- min side traction
		
		self:SetTurboCharged( true ) -- turbo: false = disabled, true = enabled
		self:SetFastTransmission( true ) 



-- seats (can be multiple). FIRST IS ALWAYS THE DRIVER SEAT

	-- positions, angle and exit point position.
	
        self:CreateSeat( Vector( -17.0,17,8 ), Angle( 0, -90, 0 ), Vector( -0.0,80,8 ), true ) -- driver
		
        self:CreateSeat( Vector( 0, -17, 10 ), Angle( 0, -90, 12 ), Vector( -0.0,-80,8 ), true )     
		
-- wheels

	-- if you want the wheel to steer put steerMultiplier = number on the desired wheel (as seen on the front wheels)

        -- Front left
        self:CreateWheel( Vector( 57.5,36.5,23.0 ), {
            model = "models/blackterios_glide_vehicles/tdmcars/bugatti/bugattieb110/bugattieb110wheel.mdl",
            modelAngle = Angle( 0, 180, 0 ),
            useModelSize = true,
            steerMultiplier = 1,
        } )

        -- Front right
        self:CreateWheel( Vector( 57.5,-36.5,23.0 ), {
            model = "models/blackterios_glide_vehicles/tdmcars/bugatti/bugattieb110/bugattieb110wheel.mdl",
            modelAngle = Angle( 0, 0, 0 ),
            useModelSize = true,
            steerMultiplier = 1,
        } )

        -- Rear left 
        self:CreateWheel( Vector( -69,40,25.0 ), {
            model = "models/blackterios_glide_vehicles/tdmcars/bugatti/bugattieb110/bugattieb110wheel.mdl",
            modelAngle = Angle( 0, 180, 0 ),
            useModelSize = true,

        } )

        -- Rear right 
        self:CreateWheel( Vector( -69,-40,25.0 ), {
            model = "models/blackterios_glide_vehicles/tdmcars/bugatti/bugattieb110/bugattieb110wheel.mdl",
            modelAngle = Angle( 0, 0, 0 ),
            useModelSize = true,

        } )        

    end
	
end

function ENT:GetFirstPersonOffset( _, localEyePos )
    if self:GetDriver() == LocalPlayer() then
        return Vector(0,15,46)
    else return localEyePos
    end
end
