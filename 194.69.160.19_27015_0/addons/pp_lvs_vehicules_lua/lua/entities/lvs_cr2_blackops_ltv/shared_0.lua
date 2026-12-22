-- oink.industries
-- lua source: addons/pp_lvs_vehicules_lua/lua/entities/lvs_cr2_blackops_ltv/shared.lua
ENT.Base = "lvs_tank_wheeldrive"

ENT.PrintName = "HMLTV-999C · Transport"
ENT.Author = "DarkLord20172002"
ENT.Information = "Véhicule tactique léger"
ENT.Category = "[LVS] Humains"
ENT.VehicleCategory = "Humains"
ENT.PPLVSVehicle = true
ENT.PPLVSLiveries = true
-- Le transport et sa prévisualisation partagent la caisse sans tourelle.
ENT.PPDefaultBodygroups = {[1] = 1, [2] = 2}


ENT.Spawnable			= true
ENT.AdminSpawnable		= false

ENT.MDL = "models/crysis2/blackops_ltv/blackops_ltv.mdl"
ENT.MDL_DESTROYED = "models/crysis2/blackops_ltv/blackops_ltv_destroyed.mdl"

ENT.AITEAM = 1

ENT.MaxHealth = 4350
ENT.MaxHealthFuelTank = 240

ENT.MassCenterOverride = Vector(3.86,0,20)

--damage system
ENT.DSArmorIgnoreForce = 130
ENT.PPInfantryFacing = {front = 0.94, rear = 1.08}
if SERVER then include("pp_lvs_vehicules/sv_infantry.lua") end
ENT.DSArmorIgnoreDamageType = DMG_SONIC + DMG_ENERGYBEAM
ENT.DSArmorDamageReductionType = DMG_BULLET + DMG_BUCKSHOT + DMG_CLUB
ENT.DSArmorDamageReduction = 0.24

ENT.SteerSpeed = 1
ENT.SteerReturnSpeed = 2

ENT.PhysicsWeightScale = 2
ENT.PhysicsDampingSpeed = 1500
ENT.PhysicsDampingForward = true
ENT.PhysicsDampingReverse = true
ENT.PhysicsInertia = Vector(1500,1500,1500)

ENT.MaxVelocity = 775
ENT.MaxVelocityReverse = 492

ENT.EngineCurve = 0.65
ENT.EngineTorque = 200

ENT.EngineIdleRPM = 500
ENT.EngineMaxRPM = 4000

ENT.TransGears = 6
ENT.TransGearsReverse = 1

ENT.ThrottleRate = 0.5
ENT.BrakeRate = 0.8

ENT.MouseSteerAngle = 30

ENT.WheelBrakeLockupRPM = 3

ENT.lvsShowInSpawner = true

ENT.HornSound = "crysis2/blackops_ltv/blackops_ltv_horn.wav"
ENT.HornPos = Vector(114,0,44)

ENT.WheelPhysicsTireHeight = 0

ENT.CRYSIS_VTOL_L_PICKUPABLE = true
ENT.CRYSIS_VTOL_L_DROP_IN_AIR = false
ENT.CRYSIS_VTOL_L_PICKUP_POS = Vector(-30,0,-120)
ENT.CRYSIS_VTOL_L_PICKUP_Angle = Angle(0,180,0)

ENT.PlayerBoneManipulate = {
	[1] = {
		["ValveBiped.Bip01_Pelvis"] = Angle(0,0,0),
		["ValveBiped.Bip01_Head1"] = Angle(0,0,0),
		["ValveBiped.Bip01_Spine1"] = Angle(0,0,0),
		
		["ValveBiped.Bip01_R_Thigh"] = Angle(0,-15,0),
		["ValveBiped.Bip01_L_Thigh"] = Angle(0,-15,0),

		["ValveBiped.Bip01_R_Calf"] = Angle(0,10,0),
		["ValveBiped.Bip01_L_Calf"] = Angle(0,10,0),
		
		["ValveBiped.Bip01_R_Foot"] = Angle(0,10,0),
		["ValveBiped.Bip01_L_Foot"] = Angle(0,10,0),
	},
	[2] = {
		["ValveBiped.Bip01_Pelvis"] = Angle(0,0,0),
		["ValveBiped.Bip01_Head1"] = Angle(0,0,0),
		["ValveBiped.Bip01_Spine1"] = Angle(0,0,0),
		
		["ValveBiped.Bip01_R_Thigh"] = Angle(0,-25,0),
		["ValveBiped.Bip01_L_Thigh"] = Angle(0,-25,0),

		["ValveBiped.Bip01_R_Calf"] = Angle(0,10,0),
		["ValveBiped.Bip01_L_Calf"] = Angle(0,10,0),
		
		["ValveBiped.Bip01_R_Foot"] = Angle(0,10,0),
		["ValveBiped.Bip01_L_Foot"] = Angle(0,10,0),
	},
	[3] = {
		["ValveBiped.Bip01_Pelvis"] = Angle(0,0,15),
		["ValveBiped.Bip01_Head1"] = Angle(0,0,0),
		["ValveBiped.Bip01_Spine1"] = Angle(0,0,0),
		
		["ValveBiped.Bip01_R_Thigh"] = Angle(0,-20,0),
		["ValveBiped.Bip01_L_Thigh"] = Angle(0,-20,0),

		["ValveBiped.Bip01_R_Calf"] = Angle(0,0,0),
		["ValveBiped.Bip01_L_Calf"] = Angle(0,0,0),
		
		["ValveBiped.Bip01_R_Foot"] = Angle(0,0,0),
		["ValveBiped.Bip01_L_Foot"] = Angle(0,0,0),
	},
	[4] = {
		["ValveBiped.Bip01_Pelvis"] = Angle(0,0,15),
		["ValveBiped.Bip01_Head1"] = Angle(0,0,0),
		["ValveBiped.Bip01_Spine1"] = Angle(0,0,0),
		
		["ValveBiped.Bip01_R_Thigh"] = Angle(0,-20,0),
		["ValveBiped.Bip01_L_Thigh"] = Angle(0,-20,0),

		["ValveBiped.Bip01_R_Calf"] = Angle(0,0,0),
		["ValveBiped.Bip01_L_Calf"] = Angle(0,0,0),
		
		["ValveBiped.Bip01_R_Foot"] = Angle(0,0,0),
		["ValveBiped.Bip01_L_Foot"] = Angle(0,0,0),
	},
	[5] = {
		["ValveBiped.Bip01_Pelvis"] = Angle(0,0,15),
		["ValveBiped.Bip01_Head1"] = Angle(0,0,0),
		["ValveBiped.Bip01_Spine1"] = Angle(0,0,0),
		
		["ValveBiped.Bip01_R_Thigh"] = Angle(0,-20,0),
		["ValveBiped.Bip01_L_Thigh"] = Angle(0,-20,0),

		["ValveBiped.Bip01_R_Calf"] = Angle(0,0,0),
		["ValveBiped.Bip01_L_Calf"] = Angle(0,0,0),
		
		["ValveBiped.Bip01_R_Foot"] = Angle(0,0,0),
		["ValveBiped.Bip01_L_Foot"] = Angle(0,0,0),
	},
	[6] = {
		["ValveBiped.Bip01_Pelvis"] = Angle(0,0,15),
		["ValveBiped.Bip01_Head1"] = Angle(0,0,0),
		["ValveBiped.Bip01_Spine1"] = Angle(0,0,0),
		
		["ValveBiped.Bip01_R_Thigh"] = Angle(0,-20,0),
		["ValveBiped.Bip01_L_Thigh"] = Angle(0,-20,0),

		["ValveBiped.Bip01_R_Calf"] = Angle(0,0,0),
		["ValveBiped.Bip01_L_Calf"] = Angle(0,0,0),
		
		["ValveBiped.Bip01_R_Foot"] = Angle(0,0,0),
		["ValveBiped.Bip01_L_Foot"] = Angle(0,0,0),
	},
}

ENT.EngineSounds = {	
	{
		sound = "crysis2/blackops_ltv/blackops_ltv_run_idle.wav",
		Volume = 1,
		Pitch = 70,
		PitchMul = 30,
		SoundLevel = 100,
		SoundType = LVS.SOUNDTYPE_IDLE_ONLY,
	},
	{
		sound = "crysis2/blackops_ltv/blackops_ltv_run_low.wav",
		--sound_int = "crysis2/blackops_ltv/blackops_ltv_run_low_lowpass.wav",
		Volume = 1,
		Pitch = 30,
		PitchMul = 100,
		SoundLevel = 95,
		SoundType = LVS.SOUNDTYPE_NONE,
		UseDoppler = true,
	},
}

ENT.ExhaustPositions = {
	{pos = Vector(-71,22,22),effect = "lvs_exhaust",ang = Angle(0,180,0)},
	{pos = Vector(-71,-22,22),effect = "lvs_exhaust",ang = Angle(0,180,0)},
}

function ENT:OnSetupDataTables()
	self:AddDT( "Entity", "GunnerSeat" )
	
	self:AddDT( "Bool", "IsCarried" )
	if SERVER then
		self:NetworkVarNotify( "IsCarried", self.OnIsCarried )
	end
end

function ENT:InitWeapons()	
	self:AddGunnerWeapons()
end

function ENT:AddGunnerWeapons()
end

ENT.Lights = {
	{
		Trigger = "main",
		SubMaterialID = 1,
		SubMaterialBrightness = 1,
		Sprites = {
			{ pos = Vector(92.03,21.17,46.22), colorB = 200, colorA = 150, height = 35, width = 35 },
			{ pos = Vector(92.03,-21.17,46.22), colorB = 200, colorA = 150, height = 35, width = 35 },
			{ pos = Vector(-87.34,34.97,51.74), colorG = 0, colorB = 0, colorA = 150, height = 10, width = 10 },
			{ pos = Vector(-87.34,-34.97,51.74), colorG = 0, colorB = 0, colorA = 150, height = 10, width = 10 },
			{ pos = Vector(-88.84,35.22,48.60), colorG = 0, colorB = 0, colorA = 150, height = 10, width = 10 },
			{ pos = Vector(-88.84,-35.22,48.60), colorG = 0, colorB = 0, colorA = 150, height = 10, width = 10 },
			{ pos = Vector(-88.84,34.85,45.12), colorG = 0, colorB = 0, colorA = 150, height = 10, width = 10 },
			{ pos = Vector(-88.84,-34.85,45.12), colorG = 0, colorB = 0, colorA = 150, height = 10, width = 10 },
		},
		ProjectedTextures = {
			{ pos = Vector(92.03,21.17,46.22), ang = Angle(0,5,0), colorB = 200, colorA = 150, shadows = true },
			{ pos = Vector(92.03,-21.17,46.22), ang = Angle(0,-5,0), colorB = 200, colorA = 150, shadows = true },
		},
	},
	{
		Trigger = "high",
		Sprites = {
			{ pos = Vector(92.03,21.17,46.22), colorB = 200, colorA = 150, height = 35, width = 35 },
			{ pos = Vector(92.03,-21.17,46.22), colorB = 200, colorA = 150, height = 35, width = 35 },
		},
		ProjectedTextures = {
			{ pos = Vector(92.03,21.17,46.22), ang = Angle(0,5,0), colorB = 200, colorA = 150, shadows = true },
			{ pos = Vector(92.03,-21.17,46.22), ang = Angle(0,-5,0), colorB = 200, colorA = 150, shadows = true },
		},
	},
	{
		Trigger = "main+high",
	},
	{

		Trigger = "brake",
		Sprites = {
			{ pos = Vector(-87.34,34.97,51.74), colorG = 0, colorB = 0, colorA = 150, height = 10, width = 10 },
			{ pos = Vector(-87.34,-34.97,51.74), colorG = 0, colorB = 0, colorA = 150, height = 10, width = 10 },
			{ pos = Vector(-88.84,35.22,48.60), colorG = 0, colorB = 0, colorA = 150, height = 10, width = 10 },
			{ pos = Vector(-88.84,-35.22,48.60), colorG = 0, colorB = 0, colorA = 150, height = 10, width = 10 },
			{ pos = Vector(-88.84,34.85,45.12), colorG = 0, colorB = 0, colorA = 150, height = 10, width = 10 },
			{ pos = Vector(-88.84,-34.85,45.12), colorG = 0, colorB = 0, colorA = 150, height = 10, width = 10 },
		}
	},

}

