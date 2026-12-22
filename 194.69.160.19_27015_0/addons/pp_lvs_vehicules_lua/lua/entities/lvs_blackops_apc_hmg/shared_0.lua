-- oink.industries
-- lua source: addons/pp_lvs_vehicules_lua/lua/entities/lvs_blackops_apc_hmg/shared.lua
ENT.Base = "lvs_tank_wheeldrive"

ENT.PrintName = "VL-90 blindé"
ENT.Author = "DarkLord20172002"
ENT.Information = "Transport de troupes blindé"
ENT.Category = "[LVS] Humains"
ENT.VehicleCategory = "Humains"
ENT.PPLVSVehicle = true
ENT.PPLVSLiveries = true


ENT.Spawnable			= true
ENT.AdminSpawnable		= false

ENT.MDL = "models/crysis2/blackops_apc/blackops_apc.mdl"
ENT.MDL_DESTROYED = "models/crysis2/blackops_apc/blackopsapc_destroyed.mdl"

ENT.AITEAM = 1

ENT.MaxHealth = 7400

--damage system
ENT.DSArmorIgnoreForce = 1100
ENT.DSArmorIgnoreDamageType = DMG_SONIC + DMG_ENERGYBEAM
ENT.DSArmorDamageReductionType = DMG_BULLET + DMG_BUCKSHOT + DMG_CLUB
ENT.DSArmorDamageReduction = 0.097
ENT.PPInfantryFacing = {front = 0.72, rear = 1.44}
if SERVER then include("pp_lvs_vehicules/sv_infantry.lua") end
ENT.BodyArmor = 34 * 100 - ENT.DSArmorIgnoreForce
ENT.UpArmor = 26 * 100 - ENT.DSArmorIgnoreForce
ENT.FrontArmor = 125 * 100 - ENT.DSArmorIgnoreForce

ENT.SteerSpeed = 1
ENT.SteerReturnSpeed = 2

ENT.PhysicsWeightScale = 2
ENT.PhysicsDampingSpeed = 1500
ENT.PhysicsInertia = Vector(1500,1500,1500)

ENT.MaxVelocity = 546
ENT.MaxVelocityReverse = 218

ENT.EngineCurve = 0.65
ENT.EngineTorque = 160

ENT.EngineIdleRPM = 500
ENT.EngineMaxRPM = 4000

ENT.TransGears = 4
ENT.TransGearsReverse = 1
ENT.TransShiftSpeed = 1.0
ENT.TransShiftTorqueFactor = 0.7
ENT.TransMinGearHoldTime = 1

ENT.ThrottleRate = 0.3
ENT.BrakeRate = 0.8

ENT.MouseSteerAngle = 30

ENT.WheelBrakeLockupRPM = 3

ENT.lvsShowInSpawner = true
ENT.AutomaticFrameAdvance = true

--ENT.HornSound = "crysis/asv/asv_horn.wav"
--ENT.HornPos = Vector(114,0,44)

ENT.WheelPhysicsTireHeight = 0

ENT.CRYSIS_VTOL_H_PICKUPABLE = true
ENT.CRYSIS_VTOL_H_DROP_IN_AIR = false
ENT.CRYSIS_VTOL_H_PICKUP_POS = Vector(-60,0,-110)
ENT.CRYSIS_VTOL_H_PICKUP_Angle = Angle(-5,180,0)

ENT.PlayerBoneManipulate = {
	[3] = {
		["ValveBiped.Bip01_Pelvis"] = Angle(0,0,0),
		["ValveBiped.Bip01_Head1"] = Angle(0,20,0),
		["ValveBiped.Bip01_Spine1"] = Angle(0,20,0),
		
		["ValveBiped.Bip01_R_Thigh"] = Angle(0,-15,0),
		["ValveBiped.Bip01_L_Thigh"] = Angle(0,-15,0),

		["ValveBiped.Bip01_R_Calf"] = Angle(0,15,0),
		["ValveBiped.Bip01_L_Calf"] = Angle(0,15,0),
		
		["ValveBiped.Bip01_R_Foot"] = Angle(0,0,0),
		["ValveBiped.Bip01_L_Foot"] = Angle(0,0,0),
	},
	[4] = {
		["ValveBiped.Bip01_Pelvis"] = Angle(0,0,0),
		["ValveBiped.Bip01_Head1"] = Angle(0,20,0),
		["ValveBiped.Bip01_Spine1"] = Angle(0,20,0),
		
		["ValveBiped.Bip01_R_Thigh"] = Angle(0,-15,0),
		["ValveBiped.Bip01_L_Thigh"] = Angle(0,-15,0),

		["ValveBiped.Bip01_R_Calf"] = Angle(0,15,0),
		["ValveBiped.Bip01_L_Calf"] = Angle(0,15,0),
		
		["ValveBiped.Bip01_R_Foot"] = Angle(0,0,0),
		["ValveBiped.Bip01_L_Foot"] = Angle(0,0,0),
	},
	[5] = {
		["ValveBiped.Bip01_Pelvis"] = Angle(0,0,0),
		["ValveBiped.Bip01_Head1"] = Angle(0,20,0),
		["ValveBiped.Bip01_Spine1"] = Angle(0,20,0),
		
		["ValveBiped.Bip01_R_Thigh"] = Angle(0,-15,0),
		["ValveBiped.Bip01_L_Thigh"] = Angle(0,-15,0),

		["ValveBiped.Bip01_R_Calf"] = Angle(0,15,0),
		["ValveBiped.Bip01_L_Calf"] = Angle(0,15,0),
		
		["ValveBiped.Bip01_R_Foot"] = Angle(0,0,0),
		["ValveBiped.Bip01_L_Foot"] = Angle(0,0,0),
	},
	[6] = {
		["ValveBiped.Bip01_Pelvis"] = Angle(0,0,0),
		["ValveBiped.Bip01_Head1"] = Angle(0,20,0),
		["ValveBiped.Bip01_Spine1"] = Angle(0,20,0),
		
		["ValveBiped.Bip01_R_Thigh"] = Angle(0,-15,0),
		["ValveBiped.Bip01_L_Thigh"] = Angle(0,-15,0),

		["ValveBiped.Bip01_R_Calf"] = Angle(0,15,0),
		["ValveBiped.Bip01_L_Calf"] = Angle(0,15,0),
		
		["ValveBiped.Bip01_R_Foot"] = Angle(0,0,0),
		["ValveBiped.Bip01_L_Foot"] = Angle(0,0,0),
	},
	[7] = {
		["ValveBiped.Bip01_Pelvis"] = Angle(0,0,0),
		["ValveBiped.Bip01_Head1"] = Angle(0,20,0),
		["ValveBiped.Bip01_Spine1"] = Angle(0,20,0),
		
		["ValveBiped.Bip01_R_Thigh"] = Angle(0,-15,0),
		["ValveBiped.Bip01_L_Thigh"] = Angle(0,-15,0),

		["ValveBiped.Bip01_R_Calf"] = Angle(0,15,0),
		["ValveBiped.Bip01_L_Calf"] = Angle(0,15,0),
		
		["ValveBiped.Bip01_R_Foot"] = Angle(0,0,0),
		["ValveBiped.Bip01_L_Foot"] = Angle(0,0,0),
	},
	[8] = {
		["ValveBiped.Bip01_Pelvis"] = Angle(0,0,0),
		["ValveBiped.Bip01_Head1"] = Angle(0,20,0),
		["ValveBiped.Bip01_Spine1"] = Angle(0,20,0),
		
		["ValveBiped.Bip01_R_Thigh"] = Angle(0,-15,0),
		["ValveBiped.Bip01_L_Thigh"] = Angle(0,-15,0),

		["ValveBiped.Bip01_R_Calf"] = Angle(0,15,0),
		["ValveBiped.Bip01_L_Calf"] = Angle(0,15,0),
		
		["ValveBiped.Bip01_R_Foot"] = Angle(0,0,0),
		["ValveBiped.Bip01_L_Foot"] = Angle(0,0,0),
	},
}

ENT.EngineSounds = {	
	{
		sound = "crysis2/blackops_apc/blackops_apc_run_idle.wav",
		Volume = 1,
		Pitch = 70,
		PitchMul = 30,
		SoundLevel = 100,
		SoundType = LVS.SOUNDTYPE_IDLE_ONLY,
	},
	{
		sound = "crysis2/blackops_apc/blackops_apc_run_high.wav",
		sound_int = "crysis2/blackops_apc/blackops_apc_in_amb.wav",
		Volume = 1,
		Pitch = 30,
		PitchMul = 100,
		SoundLevel = 95,
		SoundType = LVS.SOUNDTYPE_NONE,
		UseDoppler = true,
	},
}

ENT.ExhaustPositions = {
	--{pos = Vector(-97,-21,44),effect = "lvs_truck_exhaust",ang = Angle(30,180,0)},
	--{pos = Vector(-97,-28,44),effect = "lvs_truck_exhaust",ang = Angle(30,180,0)},
	--{pos = Vector(-97,-36,44),effect = "lvs_truck_exhaust",ang = Angle(30,180,0)},
}

function ENT:OnSetupDataTables()
	self:AddDT( "Entity", "GunnerSeat" )
	self:AddDT( "Bool", "DoorBack" )
	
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
	weapon.OnSelect = function( ent )
		if ent.SetTurretEnabled then
			ent:SetTurretEnabled( false )
		end
	end
	weapon.OnDeselect = function( ent )
		if ent.SetTurretEnabled then
			ent:SetTurretEnabled( true )
		end
	end
	weapon.OnThink = function( ent, active )
		ent:SetHeat( self.WEAPONS[1][ 1 ]._CurHeat or 0 )
	end
	self:AddWeapon( weapon )

	local Ramp = {}
	Ramp.Icon = Material("lvs/weapons/gunship_reardoor.png")
	Ramp.Ammo = -1
	Ramp.Delay = 0
	Ramp.HeatRateUp = 0
	Ramp.HeatRateDown = 0
	Ramp.StartAttack = function( ent )
		local T = CurTime()

		if (ent.NextDoor or 0) > T then return end

		ent.NextDoor = T + 1

		local ToggleDoorBack = not ent:GetDoorBack()

		ent:SetDoorBack( ToggleDoorBack )
		
		if ToggleDoorBack then
			ent:EmitSound( "crysis/vtol/us_vtol_backdoor_close_2.wav" )
		else
			ent:EmitSound( "crysis/vtol/us_vtol_backdoor_close_2.wav" )
		end

		ent:OnDoorBackChanged()
	end
	self:AddWeapon( Ramp )

	self:AddGunnerWeapons()
end

function ENT:AddGunnerWeapons()
	local weapon = {}
	weapon.Icon = Material("lvs/weapons/mg.png")
	weapon.Ammo = 800
	weapon.Delay = 0.112
	weapon.HeatRateUp = 0.25
	weapon.HeatRateDown = 0.3
	weapon.OnOverheat = function( ent ) ent:EmitSound("lvs/overheat.wav") end
	weapon.OnSelect = function( ent ) ent:EmitSound("crysis2/weapons/hmg/hmg_select.wav") end
	weapon.OnDeselect = function( ent ) ent:EmitSound("crysis2/weapons/hmg/hmg_deselect.wav") end
	weapon.Attack = function( ent )
		local base = ent:GetVehicle()

		if not IsValid( base ) then return end

		local ID = base:LookupAttachment( "hmg_muzzle" )

		local Muzzle = base:GetAttachment( ID )

		if not Muzzle then return end

		local bullet = {}
		bullet.Src 	= Muzzle.Pos
		bullet.Dir 	= Muzzle.Ang:Forward()
		bullet.Spread 	= Vector(0.01,0.01,0)
		bullet.TracerName = "lvs_tracer_yellow"
		bullet.EnableBallistics = false
		bullet.Force	= 4500
		bullet.Force1km	= 2550
		bullet.HullSize 	= 1
		bullet.Damage	= 68
		bullet.Velocity = 30000
		bullet.SplashDamage = 12
		bullet.SplashDamageRadius = 54
		bullet.Attacker 	= ent:GetDriver()
		ent:LVSFireBullet( bullet )

		local effectdata = EffectData()
		effectdata:SetOrigin( bullet.Src )
		effectdata:SetNormal( bullet.Dir )
		effectdata:SetEntity( ent )
		util.Effect( "lvs_muzzle", effectdata )

		ent:TakeAmmo( 1 )
		
		if not IsValid( base.SND_HMG ) then return end
		base.SND_HMG:Play()
	end
	weapon.FinishAttack = function( ent )
		local base = ent:GetVehicle()
		if not IsValid( base ) then return end
					
		if not IsValid( base.SND_HMG ) then return end
		base.SND_HMG:Stop()
		base.SND_HMGLast:PlayOnce()
	end
	weapon.OnThink = function( ent, active )
		local base = ent:GetVehicle()
		if not IsValid( base ) then return end
		
		local SelectWeapon = ent:GetSelectedWeapon() ~= 1
		if SelectWeapon then return end

		local pod = base:GetGunnerSeat()

		if not base:GetAI() and (not IsValid( pod ) or not IsValid( pod:GetDriver() )) then return end

		local Ang = base:WorldToLocalAngles( ent:GetAimVector():Angle() ) - Angle(0,0,0)
		Ang:Normalize()
	
		local Yaw = math.Clamp( Ang.y,-180,180)
		local Pitch = math.Clamp( Ang.p,-40,10)
	
		self.sm_pp_yaw = self.sm_pp_yaw and math.ApproachAngle( self.sm_pp_yaw, Yaw, 120 * FrameTime() ) or 0
		self.sm_pp_pitch = self.sm_pp_pitch and math.ApproachAngle( self.sm_pp_pitch, Pitch, 120 * FrameTime() ) or 0
	
		self:SetPoseParameter("turret_yaw", self.sm_pp_yaw)
		self:SetPoseParameter("turret_pitch", -self.sm_pp_pitch)		
	end
	weapon.HudPaint = function( ent, X, Y, ply )
		local base = ent:GetVehicle()
		if not IsValid( base ) then return end
		local ID = base:LookupAttachment(  "hmg_muzzle" )

		local Muzzle = base:GetAttachment( ID )

		if Muzzle then
			local traceTurret = util.TraceLine( {
				start = Muzzle.Pos,
				endpos = Muzzle.Pos + Muzzle.Ang:Forward() * 5000000,
				filter = base:GetCrosshairFilterEnts()

			} )

			local MuzzlePos2D = traceTurret.HitPos:ToScreen() 

			base:PaintCrosshairCenter( MuzzlePos2D, COLOR_WHITE )
			base:LVSPaintHitMarker( MuzzlePos2D )
		end
	end
	self:AddWeapon( weapon, 2 )
	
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
	self:AddWeapon( weapon, 2 )
end

ENT.Lights = {
	{
		Trigger = "main",
		SubMaterialID = 1,
		SubMaterialBrightness = 1,
		Sprites = {
			{ pos = Vector(113.71,31.71,51.17), colorB = 200, colorA = 150, height = 10, width = 10 },
			{ pos = Vector(113.71,-31.71,51.17), colorB = 200, colorA = 150, height = 10, width = 10 },
			{ pos = Vector(113.71,33.71,51.17), colorB = 200, colorA = 150, height = 10, width = 10 },
			{ pos = Vector(113.71,-33.71,51.17), colorB = 200, colorA = 150, height = 10, width = 10 },
			{ pos = Vector(113.71,35.71,51.17), colorB = 200, colorA = 150, height = 10, width = 10 },
			{ pos = Vector(113.71,-35.71,51.17), colorB = 200, colorA = 150, height = 10, width = 10 },
			
			{ pos = Vector(-111.14,39.72,63.55), colorG = 0, colorB = 0, colorA = 150, height = 10, width = 10 },
			{ pos = Vector(-111.14,-39.72,63.55), colorG = 0, colorB = 0, colorA = 150, height = 10, width = 10 },
			{ pos = Vector(-111.14,41.72,63.55), colorG = 0, colorB = 0, colorA = 150, height = 10, width = 10 },
			{ pos = Vector(-111.14,-41.72,63.55), colorG = 0, colorB = 0, colorA = 150, height = 10, width = 10 },
			{ pos = Vector(-111.14,43.72,63.55), colorG = 0, colorB = 0, colorA = 150, height = 10, width = 10 },
			{ pos = Vector(-111.14,-43.72,63.55), colorG = 0, colorB = 0, colorA = 150, height = 10, width = 10 },
			{ pos = Vector(-111.14,45.72,63.55), colorG = 0, colorB = 0, colorA = 150, height = 10, width = 10 },
			{ pos = Vector(-111.14,-45.72,63.55), colorG = 0, colorB = 0, colorA = 150, height = 10, width = 10 },
			{ pos = Vector(-111.14,47.72,63.55), colorG = 0, colorB = 0, colorA = 150, height = 10, width = 10 },
			{ pos = Vector(-111.14,-47.72,63.55), colorG = 0, colorB = 0, colorA = 150, height = 10, width = 10 },
		},
		ProjectedTextures = {
			{ pos = Vector(113.71,33.71,51.17), ang = Angle(0,10,0), colorB = 200, colorA = 150, shadows = true },
			{ pos = Vector(113.71,-33.71,51.17), ang = Angle(0,-10,0), colorB = 200, colorA = 150, shadows = true },
		},
	},
	{
		Trigger = "high",
		Sprites = {
			{ pos = Vector(113.71,31.71,51.17), colorB = 200, colorA = 150, height = 10, width = 10 },
			{ pos = Vector(113.71,-31.71,51.17), colorB = 200, colorA = 150, height = 10, width = 10 },
			{ pos = Vector(113.71,33.71,51.17), colorB = 200, colorA = 150, height = 10, width = 10 },
			{ pos = Vector(113.71,-33.71,51.17), colorB = 200, colorA = 150, height = 10, width = 10 },
			{ pos = Vector(113.71,35.71,51.17), colorB = 200, colorA = 150, height = 10, width = 10 },
			{ pos = Vector(113.71,-35.71,51.17), colorB = 200, colorA = 150, height = 10, width = 10 },
		},
		ProjectedTextures = {
			{ pos = Vector(113.71,33.71,51.17), ang = Angle(0,0,0), colorB = 200, colorA = 150, shadows = true },
			{ pos = Vector(113.71,-33.71,51.17), ang = Angle(0,0,0), colorB = 200, colorA = 150, shadows = true },
		},
	},
	{
		Trigger = "main+high",
	},
	{

		Trigger = "brake",
		Sprites = {
			{ pos = Vector(-111.14,39.72,63.55), colorG = 0, colorB = 0, colorA = 150, height = 10, width = 10 },
			{ pos = Vector(-111.14,-39.72,63.55), colorG = 0, colorB = 0, colorA = 150, height = 10, width = 10 },
			{ pos = Vector(-111.14,41.72,63.55), colorG = 0, colorB = 0, colorA = 150, height = 10, width = 10 },
			{ pos = Vector(-111.14,-41.72,63.55), colorG = 0, colorB = 0, colorA = 150, height = 10, width = 10 },
			{ pos = Vector(-111.14,43.72,63.55), colorG = 0, colorB = 0, colorA = 150, height = 10, width = 10 },
			{ pos = Vector(-111.14,-43.72,63.55), colorG = 0, colorB = 0, colorA = 150, height = 10, width = 10 },
			{ pos = Vector(-111.14,45.72,63.55), colorG = 0, colorB = 0, colorA = 150, height = 10, width = 10 },
			{ pos = Vector(-111.14,-45.72,63.55), colorG = 0, colorB = 0, colorA = 150, height = 10, width = 10 },
			{ pos = Vector(-111.14,47.72,63.55), colorG = 0, colorB = 0, colorA = 150, height = 10, width = 10 },
			{ pos = Vector(-111.14,-47.72,63.55), colorG = 0, colorB = 0, colorA = 150, height = 10, width = 10 },
		},
	},

}

