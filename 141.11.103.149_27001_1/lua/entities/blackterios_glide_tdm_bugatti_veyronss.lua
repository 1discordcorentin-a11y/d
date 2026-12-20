-- oink.industries
-- lua source: lua/entities/blackterios_glide_tdm_bugatti_veyronss.lua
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

ENT.PrintName = "Bugatti Veyron SS" -- model name in spawnlist
ENT.GlideCategory = "BlackteriosGLIDETDMBUGATTI" -- category (defined in the lua file)
ENT.ChassisModel = "models/blackterios_glide_vehicles/tdmcars/bugatti/bugattiveyronss/bugattiveyronss.mdl" -- model 

ENT.Author = "TheDanishMaster, Blackterio" -- Author
 
ENT.IconOverride = "entities/tdmbugattiveyronss_blackterio.png" -- spawnlist icon, always in the materials/entities folder

DEFINE_BASECLASS( "base_glide_car" ) -- strictly necessary if you wanna make support for custom anims (for example speedometers or tachometers)
  
-- =========================
-- Start of plate parameters
-- =========================

local plateCustomText = ""
local platestypes = {"europeplates", "usaplates", "mercosurplates", "argold"}

ENT.LicensePlateConfigs = {
    
    { 
		id = "rear_main",
		position = Vector(-95, 0, 27),
		angles = Angle(-8, 180, 0),
		modelRotation = Angle(0, 0, 0),
		plateType = platestypes, 
		customText = plateCustomText
    },

}

-- =======================
-- End of plate parameters
-- =======================

local ColorHeadlightModern = (Color(220,255,255))
 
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
	
        { pos = Vector( -94.491,4.675,15.719 ), scale = 1 },
        { pos = Vector( -94.491,-4.675,15.719 ), scale = 1 },
    }

    ENT.EngineSmokeStrips = { -- engine damage smoke positions (can be multiple)
	
        { offset = Vector( -28.236, 8.999, 40.203 ), angle = Angle( -90, -90, 0 ), width = 10 },
        { offset = Vector( -28.236, -8.999, 40.203 ), angle = Angle( -90, -90, 0 ), width = 10 },	
		
        { offset = Vector( -28.236, 2.899, 40.203 ), angle = Angle( -90, -90, 0 ), width = 10 },
        { offset = Vector( -28.236, -2.899, 40.203 ), angle = Angle( -90, -90, 0 ), width = 10 },

    }

    ENT.EngineFireOffsets = { -- engine damage fire positions (can be multiple)

        { offset = Vector( -35.383, 0, 41.657 ), angle = Angle( 0, 90, 0 ) }, 
    }

    ENT.Headlights = { -- headlight positions (light source) (can be multiple)
	
        { offset = Vector( 96.245,33.023,27.555 ), color = ColorHeadlightModern }, -- left
        { offset = Vector( 96.245,-33.023,27.555 ), color = ColorHeadlightModern }, -- right		


    }

    ENT.LightSprites = { -- lights positions (light sprites)

-- brake lights

		{ type = "brake", offset = Vector( -91.021,20.934,34.43 ), dir = Vector( -1, 0, 0.2 ), color = COLOR_REARLIGHT, size = 20, lightRadius = 5 },   
		{ type = "brake", offset = Vector( -91.021,-20.934,34.43 ), dir = Vector( -1, -0.3, 0.2 ), color = COLOR_REARLIGHT, size = 20, lightRadius = 5},	
		
		{ type = "brake", offset = Vector( -92.893,18.493,32.037 ), dir = Vector( -1, 0, 0.2 ), color = COLOR_REARLIGHT, size = 20, lightRadius = 5 },   
		{ type = "brake", offset = Vector( -92.893,-18.493,32.037 ), dir = Vector( -1, -0.3, 0.2 ), color = COLOR_REARLIGHT, size = 20, lightRadius = 5},	
		
		{ type = "brake", offset = Vector( -92.221,16.034,34.53 ), dir = Vector( -1, 0, 0.2 ), color = COLOR_REARLIGHT, size = 20 },   
		{ type = "brake", offset = Vector( -92.221,-16.034,34.53 ), dir = Vector( -1, -0.3, 0.2 ), color = COLOR_REARLIGHT, size = 20},		
		
		{ type = "brake", offset = Vector( -90.193,18.393,36.737 ), dir = Vector( -1, 0, 0.2 ), color = COLOR_REARLIGHT, size = 20, lightRadius = 5 },   
		{ type = "brake", offset = Vector( -90.193,-18.393,36.737 ), dir = Vector( -1, -0.3, 0.2 ), color = COLOR_REARLIGHT, size = 20, lightRadius = 5},	         
 		
	--bar
	
		{ type = "brake", offset = Vector( -90.701,8.633,39.095 ), dir = Vector( -1, 0, 0.2 ), color = COLOR_REARLIGHT, size = 15, lightRadius = 5 },   
		{ type = "brake", offset = Vector( -90.701,-8.633,39.095 ), dir = Vector( -1, 0, 0.2 ), color = COLOR_REARLIGHT, size = 15, lightRadius = 5},	
		
		{ type = "brake", offset = Vector( -90.901,6.633,39.095 ), dir = Vector( -1, 0, 0.2 ), color = COLOR_REARLIGHT, size = 15 },   
		{ type = "brake", offset = Vector( -90.901,-6.633,39.095 ), dir = Vector( -1, 0, 0.2 ), color = COLOR_REARLIGHT, size = 15},		
		
		{ type = "brake", offset = Vector( -91.101,4.633,39.095 ), dir = Vector( -1, 0, 0.2 ), color = COLOR_REARLIGHT, size = 15, lightRadius = 5 },   
		{ type = "brake", offset = Vector( -91.101,-4.633,39.095 ), dir = Vector( -1, 0, 0.2 ), color = COLOR_REARLIGHT, size = 15, lightRadius = 5},			
		
		{ type = "brake", offset = Vector( -91.301,2.633,39.095 ), dir = Vector( -1, 0, 0.2 ), color = COLOR_REARLIGHT, size = 15 },   
		{ type = "brake", offset = Vector( -91.301,-2.633,39.095 ), dir = Vector( -1, 0, 0.2 ), color = COLOR_REARLIGHT, size = 15},	
		
		{ type = "brake", offset = Vector( -91.501,0.633,39.095 ), dir = Vector( -1, 0, 0.2 ), color = COLOR_REARLIGHT, size = 15, lightRadius = 5 },   
		{ type = "brake", offset = Vector( -91.501,-0.633,39.095 ), dir = Vector( -1, 0, 0.2 ), color = COLOR_REARLIGHT, size = 15, lightRadius = 5},	



-- reverse lights

        { type = "reverse", offset = Vector( -91.781,18.473,34.51 ), dir = Vector( -1, 0, 0 ), size = 20, lightRadius = 45 },
        { type = "reverse", offset = Vector( -91.781,-18.473,34.51 ), dir = Vector( -1, 0, 0 ), size = 20, lightRadius = 45 },
       
	
		
-- headlights
			
        { type = "headlight", offset = Vector( 93.945,33.023,27.555 ), color = ColorHeadlightModern, dir = Vector( 1, 0, 0 ), size = 25 },
        { type = "headlight", offset = Vector( 93.945,-33.023,27.555 ), color = ColorHeadlightModern, dir = Vector( 1, 0, 0 ), size = 25  },	

	--leds
	
        { type = "headlight", offset = Vector( 100.822,21.506,27.479 ), color = ColorHeadlightModern, dir = Vector( 1, 0, 0 ), size = 20 },
        { type = "headlight", offset = Vector( 100.822,-21.506,27.479 ), color = ColorHeadlightModern, dir = Vector( 1, 0, 0 ), size = 20  },   
		
        { type = "headlight", offset = Vector( 98.739,22.835,28.873 ), color = ColorHeadlightModern, dir = Vector( 1, 0, 0 ), size = 20 },
        { type = "headlight", offset = Vector( 98.739,-22.835,28.873 ), color = ColorHeadlightModern, dir = Vector( 1, 0, 0 ), size = 20  },  		
		
        { type = "headlight", offset = Vector( 97.846,25.986,29.206 ), color = ColorHeadlightModern, dir = Vector( 1, 0, 0 ), size = 20 },
        { type = "headlight", offset = Vector( 97.846,-25.986,29.206 ), color = ColorHeadlightModern, dir = Vector( 1, 0, 0 ), size = 20  },  
		
        { type = "headlight", offset = Vector( 96.886,29.258,29.283 ), color = ColorHeadlightModern, dir = Vector( 1, 0, 0 ), size = 20 },
        { type = "headlight", offset = Vector( 96.886,-29.258,29.283 ), color = ColorHeadlightModern, dir = Vector( 1, 0, 0 ), size = 20  },    
		
        { type = "headlight", offset = Vector( 95.811,32.689,29.242 ), color = ColorHeadlightModern, dir = Vector( 1, 0, 0 ), size = 20 },
        { type = "headlight", offset = Vector( 95.811,-32.689,29.242 ), color = ColorHeadlightModern, dir = Vector( 1, 0, 0 ), size = 20  },  	
		
        { type = "headlight", offset = Vector( 94.684,36.146,28.757 ), color = ColorHeadlightModern, dir = Vector( 1, 0, 0 ), size = 20 },
        { type = "headlight", offset = Vector( 94.684,-36.146,28.757 ), color = ColorHeadlightModern, dir = Vector( 1, 0, 0 ), size = 20  }, 
	
        { type = "headlight", offset = Vector( 99.134,23.619,27.449 ), color = ColorHeadlightModern, dir = Vector( 1, 0, 0 ), size = 20 },
        { type = "headlight", offset = Vector( 99.134,-23.619,27.449 ), color = ColorHeadlightModern, dir = Vector( 1, 0, 0 ), size = 20  },    
		
        { type = "headlight", offset = Vector( 97.543,25.807,27.512 ), color = ColorHeadlightModern, dir = Vector( 1, 0, 0 ), size = 20 },
        { type = "headlight", offset = Vector( 97.543,-25.807,27.512 ), color = ColorHeadlightModern, dir = Vector( 1, 0, 0 ), size = 20  },       
	 
	-- high beams	
		{ type = "headlight", offset = Vector( 92.18,36.376,27.302 ), color = ColorHeadlightModern, dir = Vector( 1, 0, 0 ), size = 50, beamType = "high" },
        { type = "headlight", offset = Vector( 92.18,-36.376,27.302 ), color = ColorHeadlightModern, dir = Vector( 1, 0, 0 ), size = 50, beamType = "high"  },		
		
		{ type = "headlight", offset = Vector( 92.31,29.668,27.39 ), color = ColorHeadlightModern, dir = Vector( 1, 0, 0 ), size = 50, beamType = "high" },
        { type = "headlight", offset = Vector( 92.31,-29.668,27.39 ), color = ColorHeadlightModern, dir = Vector( 1, 0, 0 ), size = 50, beamType = "high"  },		
		

		
-- rear lights 

		{ type = "taillight", offset = Vector( -88.321,28.534,34.53 ), dir = Vector( -1, 0, 0.2 ), color = COLOR_REARLIGHT, size = 20 },   
		{ type = "taillight", offset = Vector( -88.321,-28.534,34.53 ), dir = Vector( -1, -0.3, 0.2 ), color = COLOR_REARLIGHT, size = 20},	
		
		{ type = "taillight", offset = Vector( -90.693,26.193,32.037 ), dir = Vector( -1, 0, 0.2 ), color = COLOR_REARLIGHT, size = 20 },   
		{ type = "taillight", offset = Vector( -90.693,-26.193,32.037 ), dir = Vector( -1, -0.3, 0.2 ), color = COLOR_REARLIGHT, size = 20},	
		
		{ type = "taillight", offset = Vector( -90.221,23.434,34.53 ), dir = Vector( -1, 0, 0.2 ), color = COLOR_REARLIGHT, size = 20 },   
		{ type = "taillight", offset = Vector( -90.221,-23.434,34.53 ), dir = Vector( -1, -0.3, 0.2 ), color = COLOR_REARLIGHT, size = 20},		
		
		{ type = "taillight", offset = Vector( -87.693,25.793,36.837 ), dir = Vector( -1, 0, 0.2 ), color = COLOR_REARLIGHT, size = 20 },   
		{ type = "taillight", offset = Vector( -87.693,-25.793,36.837 ), dir = Vector( -1, -0.3, 0.2 ), color = COLOR_REARLIGHT, size = 20},		

	
		
-- turn signals		

	--front
	
		
		--mirrors
		{ type = "signal_left", offset = Vector( 32.632,49.295,44.014 ), dir = Vector( 0.5, 1, 0 ), color = Glide.DEFAULT_TURN_SIGNAL_COLOR, size = 20, lightRadius = 35 },
        { type = "signal_right", offset = Vector( 32.632,-49.295,44.014 ), dir = Vector( 0.5, -1, 0 ), color = Glide.DEFAULT_TURN_SIGNAL_COLOR, size = 20, lightRadius = 35 },	
		
		
		--leds	
		{ type = "signal_left", offset = Vector( 98.819,31.147,25.4 ), dir = Vector( 1, 0.5, 0 ), color = Glide.DEFAULT_TURN_SIGNAL_COLOR, size = 10, lightRadius = 5 },
        { type = "signal_right", offset = Vector( 98.819,-31.147,25.4 ), dir = Vector( 1, -0.5, 0 ), color = Glide.DEFAULT_TURN_SIGNAL_COLOR, size = 10, lightRadius = 5 },				
				
		{ type = "signal_left", offset = Vector( 98.377,31.998,25.4 ), dir = Vector( 1, 0.5, 0 ), color = Glide.DEFAULT_TURN_SIGNAL_COLOR, size = 10, lightRadius = 5 },
        { type = "signal_right", offset = Vector( 98.377,-31.998,25.4 ), dir = Vector( 1, -0.5, 0 ), color = Glide.DEFAULT_TURN_SIGNAL_COLOR, size = 10, lightRadius = 5 },				
				
		{ type = "signal_left", offset = Vector( 97.88,32.921,25.4 ), dir = Vector( 1, 0.5, 0 ), color = Glide.DEFAULT_TURN_SIGNAL_COLOR, size = 10, lightRadius = 5 },
        { type = "signal_right", offset = Vector( 97.88,-32.921,25.4 ), dir = Vector( 1, -0.5, 0 ), color = Glide.DEFAULT_TURN_SIGNAL_COLOR, size = 10, lightRadius = 5 },				
				
		{ type = "signal_left", offset = Vector( 97.424,33.816,25.4 ), dir = Vector( 1, 0.5, 0 ), color = Glide.DEFAULT_TURN_SIGNAL_COLOR, size = 10, lightRadius = 5 },
        { type = "signal_right", offset = Vector( 97.424,-33.816,25.4 ), dir = Vector( 1, -0.5, 0 ), color = Glide.DEFAULT_TURN_SIGNAL_COLOR, size = 10, lightRadius = 5 },				
				
		{ type = "signal_left", offset = Vector( 96.917,34.708,25.4 ), dir = Vector( 1, 0.5, 0 ), color = Glide.DEFAULT_TURN_SIGNAL_COLOR, size = 10, lightRadius = 5 },
        { type = "signal_right", offset = Vector( 96.917,-34.708,25.4 ), dir = Vector( 1, -0.5, 0 ), color = Glide.DEFAULT_TURN_SIGNAL_COLOR, size = 10, lightRadius = 5 },				
				
		{ type = "signal_left", offset = Vector( 96.428,35.545,25.4 ), dir = Vector( 1, 0.5, 0 ), color = Glide.DEFAULT_TURN_SIGNAL_COLOR, size = 10, lightRadius = 5 },
        { type = "signal_right", offset = Vector( 96.428,-35.545,25.4 ), dir = Vector( 1, -0.5, 0 ), color = Glide.DEFAULT_TURN_SIGNAL_COLOR, size = 10, lightRadius = 5 },				
				
		{ type = "signal_left", offset = Vector( 95.963,36.396,25.4 ), dir = Vector( 1, 0.5, 0 ), color = Glide.DEFAULT_TURN_SIGNAL_COLOR, size = 10, lightRadius = 5 },
        { type = "signal_right", offset = Vector( 95.963,-36.396,25.4 ), dir = Vector( 1, -0.5, 0 ), color = Glide.DEFAULT_TURN_SIGNAL_COLOR, size = 10, lightRadius = 5 },				
				
		{ type = "signal_left", offset = Vector( 95.531,37.205,25.4 ), dir = Vector( 1, 0.5, 0 ), color = Glide.DEFAULT_TURN_SIGNAL_COLOR, size = 10, lightRadius = 5 },
        { type = "signal_right", offset = Vector( 95.531,-37.205,25.4 ), dir = Vector( 1, -0.5, 0 ), color = Glide.DEFAULT_TURN_SIGNAL_COLOR, size = 10, lightRadius = 5 },		
		
		--side
		{ type = "signal_left", offset = Vector( 88.923,45.948,20.024 ), dir = Vector( 1, 1, 0 ), color = Glide.DEFAULT_TURN_SIGNAL_COLOR, size = 10, lightRadius = 5 },
        { type = "signal_right", offset = Vector( 88.923,-45.948,20.024 ), dir = Vector( 1, -1, 0 ), color = Glide.DEFAULT_TURN_SIGNAL_COLOR, size = 10, lightRadius = 5 },				
		
		
		
	--rear
		{ type = "signal_left", offset = Vector( -89.318,26.027,34.623 ), dir = Vector( -1, 0, 0 ), color = Glide.DEFAULT_TURN_SIGNAL_COLOR, size = 20, lightRadius = 45 },	
        { type = "signal_right", offset = Vector( -89.318,-26.027,34.623 ), dir = Vector( -1, 0, 0 ), color = Glide.DEFAULT_TURN_SIGNAL_COLOR, size = 20, lightRadius = 45 },			

		{ type = "signal_left", offset = Vector( -89.318,26.027,34.623 ), dir = Vector( -1, 0, 0 ), color = Glide.DEFAULT_TURN_SIGNAL_COLOR, size = 20, lightRadius = 45 },	
        { type = "signal_right", offset = Vector( -89.318,-26.027,34.623 ), dir = Vector( -1, 0, 0 ), color = Glide.DEFAULT_TURN_SIGNAL_COLOR, size = 20, lightRadius = 45 },		
		--side	
		{ type = "signal_left", offset = Vector( -78.09,46.077,22.59 ), dir = Vector( -0.5, 1, 0 ), color = Glide.DEFAULT_TURN_SIGNAL_COLOR, size = 20, lightRadius = 5 },	
        { type = "signal_right", offset = Vector( -78.09,-46.077,22.59 ), dir = Vector( -0.5, -1, 0 ), color = Glide.DEFAULT_TURN_SIGNAL_COLOR, size = 20, lightRadius = 5 },		

		 
    }

    function ENT:OnCreateEngineStream( stream )
        stream.offset = Vector( -35.383, 0, 41.657 ) -- vehicle position where sounds are emited
        stream:LoadPreset( "TDMBugattiVeyronSS_Blackterio" ) -- sounds .json file NAME (located on the data_static/glide/stream_presets/ folder)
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
    rpmCalibration = 0,
	
    -- Speedometer calibration and multiplier	
    speedCalibration = 50,
    speedMultiplier = 0.3,
    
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
    ENT.ChassisMass = 1000 -- weight of the vehicle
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
            [1] = 2,
            [2] = 1.25,
            [3] = 0.9,
            [4] = 0.7,
            [5] = 0.6,
            [6] = 0.5,
            [7] = 0.4,
			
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

        self:SetSuspensionLength( 9 ) -- suspension height

        self:SetDifferentialRatio( 0.9 ) -- higher = shorter
        self:SetTransmissionEfficiency( 1 )
        self:SetPowerDistribution( 0 ) -- 1 = front, 0 = all, -1 = back
        self:SetBrakePower( 5000 ) -- brakes intensity

        self:SetMinRPMTorque( 8500 )
        self:SetMaxRPMTorque( 10500 )
        self:SetMinRPM( 1100 ) 
        self:SetMaxRPM( 8000 ) 

        self:SetMaxSteerAngle( 45 ) -- max steer angle
        self:SetSteerConeChangeRate( 4 ) -- steer speed
        self:SetSteerConeMaxSpeed( 1000 ) -- steer max speed in high speeds
        self:SetSteerConeMaxAngle( 0.45 ) -- steer angle in high speeds
		self:SetCounterSteer ( 1 )

        self:SetForwardTractionMax( 7000 ) -- max forward traction
        self:SetForwardTractionBias( 0 ) 
        self:SetSideTractionMultiplier( 50 ) -- side traction multiplier
        self:SetSideTractionMaxAng( 15 ) -- side traction max angle
        self:SetSideTractionMax( 5500 ) -- max side traction 
        self:SetSideTractionMin( 1800 ) -- min side traction
		
		self:SetTurboCharged( true ) -- turbo: false = disabled, true = enabled
		self:SetFastTransmission( true ) 




-- seats (can be multiple). FIRST IS ALWAYS THE DRIVER SEAT

	-- positions, angle and exit point position.
	
        self:CreateSeat( Vector( -1,18,8 ), Angle( 0, -90, 0 ), Vector( -0.0,75,50 ), true ) -- driver
		
        self:CreateSeat( Vector( 15, -18, 8	), Angle( 0, -90, 12 ), Vector( -0.0,-75,50 ), true )     


-- wheels

	-- if you want the wheel to steer put steerMultiplier = number on the desired wheel (as seen on the front wheels)

        -- Front left
        self:CreateWheel( Vector( 69.5,41,24.0 ), {
            model = "models/blackterios_glide_vehicles/tdmcars/bugatti/bugattiveyronss/bugattiveyronsswheel.mdl",
            modelAngle = Angle( 0, 0, 0 ),
            useModelSize = true,
            steerMultiplier = 1,
        } )

        -- Front right
        self:CreateWheel( Vector( 69.5,-41,24.0 ), {
            model = "models/blackterios_glide_vehicles/tdmcars/bugatti/bugattiveyronss/bugattiveyronsswheel.mdl",
            modelAngle = Angle( 0, 180, 0 ),
            useModelSize = true,
            steerMultiplier = 1,
        } )

        -- Rear left 
        self:CreateWheel( Vector( -58,41,24.0 ), {
            model = "models/blackterios_glide_vehicles/tdmcars/bugatti/bugattiveyronss/bugattiveyronsswheel.mdl",
            modelAngle = Angle( 0, 0, 0 ),
            useModelSize = true,

        } )

        -- Rear right 
        self:CreateWheel( Vector( -58,-41,24.0 ), {
            model = "models/blackterios_glide_vehicles/tdmcars/bugatti/bugattiveyronss/bugattiveyronsswheel.mdl",
            modelAngle = Angle( 0, 180, 0 ),
            useModelSize = true,

        } )        

    end
	
end



function ENT:GetFirstPersonOffset( _, localEyePos )
    if self:GetDriver() == LocalPlayer() then
        return Vector(16,18,47)
    else return localEyePos
    end
end
