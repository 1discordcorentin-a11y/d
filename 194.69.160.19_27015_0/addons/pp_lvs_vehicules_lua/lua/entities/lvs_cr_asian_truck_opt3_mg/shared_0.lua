-- oink.industries
-- lua source: addons/pp_lvs_vehicules_lua/lua/entities/lvs_cr_asian_truck_opt3_mg/shared.lua
ENT.Base = "lvs_tank_wheeldrive"

ENT.PrintName = "Camion de transport tactique"
ENT.Author = "DarkLord20172002"
ENT.Information = "Transport tactique"
ENT.Category = "[LVS] Humains"
ENT.VehicleCategory = "Humains"
ENT.PPLVSVehicle = true
ENT.PPLVSLiveries = true


ENT.Spawnable			= true
ENT.AdminSpawnable		= false

ENT.MDL = "models/crysis/truck/truck_option_3.mdl"
ENT.MDL_DESTROYED = "models/crysis/truck/dmg/asian_truck_dmg.mdl"

ENT.AITEAM = 1

ENT.MaxHealth = 5100

--damage system
ENT.DSArmorIgnoreForce = 360
ENT.PPInfantryFacing = {front = 0.86, rear = 1.16}
if SERVER then include("pp_lvs_vehicules/sv_infantry.lua") end
ENT.DSArmorIgnoreDamageType = DMG_SONIC + DMG_ENERGYBEAM
ENT.DSArmorDamageReductionType = DMG_BULLET + DMG_BUCKSHOT + DMG_CLUB
ENT.DSArmorDamageReduction = 0.16

ENT.SteerSpeed = 1
ENT.SteerReturnSpeed = 2

ENT.PhysicsWeightScale = 2
ENT.PhysicsDampingSpeed = 1500
ENT.PhysicsDampingForward = true
ENT.PhysicsDampingReverse = true
ENT.PhysicsInertia = Vector(1500,1500,1500)

ENT.MassCenterOverride = Vector(-31,0,45)

ENT.MaxVelocity = 710
ENT.MaxVelocityReverse = 392

ENT.EngineCurve = 0.65
ENT.EngineTorque = 170

ENT.EngineIdleRPM = 500
ENT.EngineMaxRPM = 4000

ENT.TransGears = 5
ENT.TransGearsReverse = 1
ENT.TransShiftSpeed = 1.0
ENT.TransShiftTorqueFactor = 0.7
ENT.TransMinGearHoldTime = 1

ENT.ThrottleRate = 0.2
ENT.BrakeRate = 0.8

ENT.MouseSteerAngle = 30

ENT.WheelBrakeLockupRPM = 3

ENT.lvsShowInSpawner = true

ENT.WheelPhysicsTireHeight = 1

ENT.Weapons = 2

ENT.CRYSIS_VTOL_H_PICKUPABLE = true
ENT.CRYSIS_VTOL_H_DROP_IN_AIR = false
ENT.CRYSIS_VTOL_H_PICKUP_POS = Vector(-95,0,-160)
ENT.CRYSIS_VTOL_H_PICKUP_Angle = Angle(0,180,0)

ENT.PlayerBoneManipulate = {
	[1] = {
		["ValveBiped.Bip01_Pelvis"] = Angle(0,0,8),
		["ValveBiped.Bip01_Head1"] = Angle(0,0,0),
		["ValveBiped.Bip01_Spine1"] = Angle(0,0,0),
		
		["ValveBiped.Bip01_R_Thigh"] = Angle(0,0,0),
		["ValveBiped.Bip01_L_Thigh"] = Angle(0,0,0),

		["ValveBiped.Bip01_R_Calf"] = Angle(0,0,0),
		["ValveBiped.Bip01_L_Calf"] = Angle(0,0,0),
		
		["ValveBiped.Bip01_R_Foot"] = Angle(0,0,0),
		["ValveBiped.Bip01_L_Foot"] = Angle(0,0,0),
	},
	[2] = {
		["ValveBiped.Bip01_Pelvis"] = Angle(0,0,-10),
		["ValveBiped.Bip01_Head1"] = Angle(0,0,0),
		["ValveBiped.Bip01_Spine1"] = Angle(0,0,0),
		
		["ValveBiped.Bip01_R_Thigh"] = Angle(0,0,0),
		["ValveBiped.Bip01_L_Thigh"] = Angle(0,0,0),

		["ValveBiped.Bip01_R_Calf"] = Angle(0,12,0),
		["ValveBiped.Bip01_L_Calf"] = Angle(0,12,0),
		
		["ValveBiped.Bip01_R_Foot"] = Angle(0,0,0),
		["ValveBiped.Bip01_L_Foot"] = Angle(0,0,0),
	},
}

ENT.EngineSounds = {	
	{
		sound = "crysis/asian_truck/asian_truck_run_idle.wav",
		Volume = 1,
		Pitch = 70,
		PitchMul = 30,
		SoundLevel = 100,
		SoundType = LVS.SOUNDTYPE_IDLE_ONLY,
	},
	{
		sound = "crysis/asian_truck/asian_truck_run_close.wav",
		sound_int = "crysis/asian_truck/asian_truck_amb.wav",
		Volume = 1,
		Pitch = 30,
		PitchMul = 100,
		SoundLevel = 95,
		SoundType = LVS.SOUNDTYPE_NONE,
		UseDoppler = true,
	},
}

ENT.ExhaustPositions = {
	{pos = Vector(-33,-23,24),effect = "lvs_truck_exhaust",ang = Angle(30,-120,0)},
}

function ENT:OnSetupDataTables()
	self:AddDT( "Entity", "GunnerSeat" )	
	self:AddDT( "Int", "Weapon" , { KeyName = "weapon",	Edit = { type = "Int",	order = 3, min = 1, max = self.Weapons, category = "Armement", title = "Sélection"} } )
	
	self:AddDT( "Bool", "IsCarried" )
	if SERVER then
		self:NetworkVarNotify( "IsCarried", self.OnIsCarried )
	end
end

function ENT:InitWeapons()
	local weapon = {}
	weapon.Icon = Material("lvs/weapons/horn.png")
	weapon.Ammo = -1
	weapon.Delay = 0.5
	weapon.HeatRateUp = 0
	weapon.HeatRateDown = 0
	weapon.UseableByAI = false
	weapon.Attack = function( ent ) end
	weapon.StartAttack = function( ent )
		if not IsValid( ent.HornSND ) then return end
		ent.HornSND:Play()
	end
	weapon.FinishAttack = function( ent )
		if not IsValid( ent.HornSND ) then return end
		ent.HornSND:Stop()
	end
	self:AddWeapon( weapon )
	
	local weapon = {}
	weapon.Icon = Material("lvs/weapons/supply.png")
	weapon.Clip = 1
	weapon.Ammo = 15
	weapon.Delay = 1
	weapon.ReloadSpeed = 20
	weapon.StartAttack = function( ent )
		local ply = ent:GetDriver()
		local base = ent:GetVehicle()
				
		local SupplyL = ents.Create("lvs_vehicle_repair")
		local SupplyR = ents.Create("lvs_vehicle_repair")
					
		SupplyL:SetPos(self:LocalToWorld( Vector (0, 180, 2) ))	
		SupplyL:SetAngles( Angle(0,base:GetAngles().y-90) )
		--Supply:SetNoDraw( true )
		SupplyL:Spawn()
		
		SupplyR:SetPos(self:LocalToWorld( Vector (0, -180, 2) ))	
		SupplyR:SetAngles( Angle(0,base:GetAngles().y-90) )
		--Supply:SetNoDraw( true )
		SupplyR:Spawn()
		
		timer.Simple(40, function()
			SupplyL:Remove()
			SupplyR:Remove()
		end )
		
		base:EmitSound( "crysis/weapons/shiten/shiten_select.wav" )
		ent:TakeAmmo(1)
	end
	weapon.OnThink = function( ent )
	end
	self:AddWeapon( weapon )

	self:AddGunnerWeapons()
end

function ENT:AddGunnerWeapons()
	local weapon = {}
	weapon.Icon = Material("lvs/weapons/mg.png")
	weapon.Ammo = 760
	weapon.Delay = 0.117
	weapon.HeatRateUp = 0.15
	weapon.HeatRateDown = 0.3
	weapon.OnSelect = function( ent ) ent:EmitSound("crysis/weapons/shiten/shiten_select.wav") end
	weapon.OnDeselect = function( ent ) ent:EmitSound("crysis/weapons/shiten/shiten_deselect.wav") end
	weapon.OnThink = function( ent, active )
		local base = ent:GetVehicle()
		if not IsValid( base ) then return end
		
		local SelectWeapon = ent:GetSelectedWeapon() ~= 1
		if SelectWeapon then return end

		local pod = base:GetGunnerSeat()
		if not base:GetAI() and (not IsValid( pod ) or not IsValid( pod:GetDriver() )) then return end

		local EyeAngles = base:WorldToLocalAngles( ent:GetAimVector():Angle() ) - Angle(0,0,0)
		EyeAngles:RotateAroundAxis( EyeAngles:Up(), 0 )
		EyeAngles.y = EyeAngles.y
		EyeAngles:Normalize()
	
		local YawMG = math.Clamp( EyeAngles.y,-180,180)
		local PitchMG = math.Clamp( EyeAngles.p,-50,15)
	
		self.sm_mg_yaw = self.sm_mg_yaw and math.ApproachAngle( self.sm_mg_yaw, YawMG, 120 * FrameTime() ) or 0
		self.sm_mg_pitch = self.sm_mg_pitch and math.ApproachAngle( self.sm_mg_pitch, PitchMG, 120 * FrameTime() ) or 0
	
		self:SetPoseParameter("turret_yaw", self.sm_mg_yaw)
		self:SetPoseParameter("turret_pitch", -self.sm_mg_pitch)		
	end
	weapon.HudPaint = function( ent, X, Y, ply )
		local base = ent:GetVehicle()
		if not IsValid( base ) then return end
		local ID = base:LookupAttachment(  "muzzle_shiten" )

		local Muzzle = base:GetAttachment( ID )

		if Muzzle then
			local traceTurret = util.TraceLine( {
				start = Muzzle.Pos,
				endpos = Muzzle.Pos + Muzzle.Ang:Forward() * 500000,
				filter = base:GetCrosshairFilterEnts()

			} )

			local MuzzlePos2D = traceTurret.HitPos:ToScreen() 

			base:PaintCrosshairCenter( MuzzlePos2D, COLOR_WHITE )
			base:LVSPaintHitMarker( MuzzlePos2D )
		end
	end
	self:AddWeapon( weapon, 3 )
	
	local weapon = {}
	weapon.Icon = Material("lvs/weapons/tank_noturret.png")
	weapon.UseableByAI = false
	weapon.Ammo = -1
	weapon.Delay = 0
	weapon.HeatRateUp = 0
	weapon.HeatRateDown = 0
	weapon.OnSelect = function( ent, old, new  )
	end
	weapon.OnDeselect = function( ent, old, new  )
	end
	weapon.OnThink = function( ent )		
	end
	self:AddWeapon( weapon, 3 )
end

ENT.Lights = {
	{
		Trigger = "main",
		SubMaterialID = 14,
		SubMaterialBrightness = 1,
		Sprites = {
			{ pos = Vector(131.30,33.16,54.99), colorB = 200, colorA = 150, height = 45, width = 45 },
			{ pos = Vector(131.30,-33.16,54.99), colorB = 200, colorA = 150, height = 45, width = 45 },
			{ pos = Vector(-173.57,33.16,39.90), colorG = 0, colorB = 0, colorA = 150, height = 20, width = 20 },
			{ pos = Vector(-173.57,-33.16,39.90), colorG = 0, colorB = 0, colorA = 150, height = 20, width = 20 },
		},
		ProjectedTextures = {
			{ pos = Vector(131.30,33.16,54.99), ang = Angle(0,5,0), colorB = 200, colorA = 150, shadows = true },
			{ pos = Vector(131.30,-33.16,54.99), ang = Angle(0,-5,0), colorB = 200, colorA = 150, shadows = true },
		},
	},
	{
		Trigger = "high",
		Sprites = {
			{ pos = Vector(132.39,31.04,38.41), colorB = 200, colorA = 150, height = 35, width = 35 },
			{ pos = Vector(132.39,-31.04,38.41), colorB = 200, colorA = 150, height = 35, width = 35 },
		},
		ProjectedTextures = {
			{ pos = Vector(132.39,31.04,38.41), ang = Angle(10,5,0), colorB = 200, colorA = 150, shadows = true },
			{ pos = Vector(132.39,-31.04,38.41), ang = Angle(10,-5,0), colorB = 200, colorA = 150, shadows = true },
		},
	},
	{
		Trigger = "main+high",
	},
	{

		Trigger = "brake",
		Sprites = {
			{ pos = Vector(-173.57,33.16,39.90), colorG = 0, colorB = 0, colorA = 150, height = 20, width = 20},
			{ pos = Vector(-173.57,-33.16,39.90), colorG = 0, colorB = 0, colorA = 150, height = 20, width = 20},
		}
	},
	
	{
		Trigger = "active",
		SubMaterialID = 13,
		SubMaterialBrightness = 1,
		Sprites = {
			{ pos = Vector(123.86,13.49,112.63),colorG = 200, colorB = 50, colorA = 50,width = 15, height = 15 },
			{ pos = Vector(124.03,6.74,112.63),colorG = 200, colorB = 50, colorA = 50,width = 15, height = 15 },
			{ pos = Vector(124.22,0,112.63),colorG = 200, colorB = 50, colorA = 50,width = 15, height = 15 },
			{ pos = Vector(124.03,-6.74,112.63),colorG = 200, colorB = 50, colorA = 50,width = 15, height = 15 },
			{ pos = Vector(123.86,-13.49,112.63),colorG = 200, colorB = 50, colorA = 50,width = 15, height = 15 },
		},
	},

}

