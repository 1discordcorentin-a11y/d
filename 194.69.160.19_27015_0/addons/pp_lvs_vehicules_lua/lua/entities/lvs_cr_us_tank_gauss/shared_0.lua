-- oink.industries
-- lua source: addons/pp_lvs_vehicules_lua/lua/entities/lvs_cr_us_tank_gauss/shared.lua

ENT.Base = "lvs_tank_wheeldrive"

ENT.PrintName = "M5A2 Atlas"
ENT.Author = "DarkLord20172002"
ENT.Information = "Char de combat M5A2 Atlas"
ENT.Category = "[LVS] Humains"
ENT.VehicleCategory = "Humains"
ENT.PPLVSVehicle = true
ENT.PPLVSLiveries = true


ENT.Spawnable			= true
ENT.AdminSpawnable		= false

ENT.MDL = "models/crysis/us_tank/us_tank.mdl"
ENT.MDL_DESTROYED = "models/crysis/us_tank/us_tank_damaged.mdl"

ENT.GibModels = {
	"models/crysis/us_tank/turret_debris.mdl",
	"models/crysis/us_tank/cannon_debris.mdl",
}

ENT.AITEAM = 2

ENT.MaxHealth = 10800

--damage system
ENT.DSArmorIgnoreForce = 1350
ENT.DSArmorIgnoreDamageType = DMG_SONIC + DMG_ENERGYBEAM
ENT.DSArmorDamageReductionType = DMG_BULLET + DMG_BUCKSHOT + DMG_CLUB
ENT.DSArmorDamageReduction = 0.069
ENT.PPInfantryFacing = {front = 0.64, rear = 1.62}
if SERVER then include("pp_lvs_vehicules/sv_infantry.lua") end
ENT.FrontArmorUp = 515 * 100 - ENT.DSArmorIgnoreForce
ENT.FrontArmorDown = 250 * 100 - ENT.DSArmorIgnoreForce
ENT.SideArmor = 104 * 100 - ENT.DSArmorIgnoreForce
ENT.SkirtArmor = 48 * 100 - ENT.DSArmorIgnoreForce
ENT.ReactiveArmor = 210 * 100 - ENT.DSArmorIgnoreForce
ENT.BodyArmor = 33 * 100 - ENT.DSArmorIgnoreForce
ENT.BackArmor = 24 * 100 - ENT.DSArmorIgnoreForce
--damage turret system
ENT.TurretArmor = 94 * 100 - ENT.DSArmorIgnoreForce
ENT.TurretSideArmor = 184 * 100 - ENT.DSArmorIgnoreForce
ENT.TurretBackArmor = 55 * 100 - ENT.DSArmorIgnoreForce
ENT.TurretFrontArmor = 480 * 100 - ENT.DSArmorIgnoreForce
ENT.TurretGunArmor = 195 * 100 - ENT.DSArmorIgnoreForce

ENT.TrackArmor = 26 * 100 - ENT.DSArmorIgnoreForce

ENT.CannonArmorPenetration = 62500
ENT.CannonArmorPenetration1km = 49100

ENT.ProjectileVelocityCoaxial = 30000
ENT.ProjectileVelocityArmorPiercing = 99999999999

ENT.SteerSpeed = 1
ENT.SteerReturnSpeed = 2

ENT.PhysicsWeightScale = 2
ENT.PhysicsDampingSpeed = 1000
ENT.PhysicsInertia = Vector(6000,6000,1500)

ENT.MaxVelocity = 621
ENT.MaxVelocityReverse = 218

ENT.ThrottleRate = 0.3

ENT.EngineCurve = 0.1
ENT.EngineTorque = 150

ENT.TransMinGearHoldTime = 0.1
ENT.TransShiftSpeed = 0

ENT.TransGears = 6
ENT.TransGearsReverse = 1

ENT.MouseSteerAngle = 45

ENT.lvsShowInSpawner = true

ENT.Weapons = 2

ENT.CRYSIS_VTOL_H_PICKUPABLE = true
ENT.CRYSIS_VTOL_H_DROP_IN_AIR = false
ENT.CRYSIS_VTOL_H_PICKUP_POS = Vector(-75,0,-120)
ENT.CRYSIS_VTOL_H_PICKUP_Angle = Angle(0,180,0)

ENT.EngineSounds = {
	{
		sound = "",
		sound_int = "crysis/us_tank/us_tank_amb.wav",
		Volume = 1,
		Pitch = 85,
		PitchMul = 25,
		SoundLevel = 85,
		SoundType = LVS.SOUNDTYPE_ALL,
		UseDoppler = false,
	},
	{
		sound = "crysis/us_tank/us_tank_run_idle.wav",
		sound_int = "",
		Volume = 1,
		Pitch = 80,
		PitchMul = 25,
		SoundLevel = 100,
		SoundType = LVS.SOUNDTYPE_IDLE_ONLY,
	},
	{
		sound = "crysis/us_tank/us_tank_run.wav",
		sound_int = "",
		Volume = 1,
		Pitch = 30,
		PitchMul = 100,
		SoundLevel = 85,
		SoundType = LVS.SOUNDTYPE_NONE,
		UseDoppler = true,
	},
}

function ENT:OnSetupDataTables()
	self:AddDT( "Entity", "GunnerSeat" )
	self:AddDT( "Bool", "UseHighExplosive" )
	self:AddDT( "Bool", "LightsEnabled" )
	self:AddDT( "Bool", "ProjectorActive" )
	
	self:AddDT( "Int", "Weapon" , { KeyName = "weapon",	Edit = { type = "Int",	order = 3, min = 1, max = self.Weapons, category = "Armement", title = "Sélection"} } )
	
	self:AddDT( "Bool", "IsCarried" )
	if SERVER then
		self:NetworkVarNotify( "IsCarried", self.OnIsCarried )
	end
end

function ENT:InitWeapons()
	local weapon = {}
	weapon.Icon = Material("lvs/weapons/ammo/recoilless_plasma.png")
	weapon.Clip = 1
	weapon.Ammo = 20
	weapon.Delay = 0.21
	weapon.ReloadSpeed = 6.4
	weapon.OnReload = function( ent )
		timer.Simple(4.5, function()
			ent:EmitSound("crysis/us_tank/us_tank_reload.wav" )
		end)
	end
	weapon.OnThink = function( ent )
		if ent:GetSelectedWeapon() ~= 1 then return end

		local ply = ent:GetDriver()
		if not IsValid( ply ) then return end
	end
	weapon.Attack = function( ent )
		local base = ent:GetVehicle()
		if not IsValid( base ) then return end
		
		local ID = base:LookupAttachment( "gauss_cann_muzzle" )
		local Muzzle = base:GetAttachment( ID )
		if not Muzzle then return end

		local bullet = {}
		bullet.Src 	= Muzzle.Pos
		bullet.Dir 	= Muzzle.Ang:Forward()
		bullet.Spread = Vector(0,0,0)
		bullet.EnableBallistics = false
		bullet.Force	= base.CannonArmorPenetration
		bullet.Force1km	= base.CannonArmorPenetration1km
		bullet.HullSize 	= 1
		bullet.Damage	= 3120
		bullet.Callback = function(_, tr, dmginfo)
			if IsValid(tr.Entity) and (tr.Entity:IsPlayer() or tr.Entity:IsNPC() or tr.Entity:IsNextBot()) then
				dmginfo:SetDamage(205)
			end
		end
		bullet.SplashDamage = 154
		bullet.SplashDamageRadius = 144
		bullet.SplashDamageEffect = "lvs_crysis_explosion_gauss_med"
		bullet.Velocity = 35000
		bullet.TracerName = "lvs_crysis_tracer_gauss_cannon"
		bullet.Attacker 	= ent:GetDriver()
		base:LVSFireBullet( bullet )

		local effectdata = EffectData()
		effectdata:SetOrigin( bullet.Src )
		effectdata:SetNormal( bullet.Dir )
		effectdata:SetEntity( ent )
		util.Effect( "lvs_crysis_muzzle_gauss_cannon", effectdata )

		local PhysObj = base:GetPhysicsObject()
		if IsValid( PhysObj ) then
			PhysObj:ApplyForceOffset( -bullet.Dir * 290000, bullet.Src )
		end

		base:TakeAmmo( 1 )

		base:PlayAnimation( "fire", 1 )

		if not IsValid( base.SNDTurret ) then return end

		base.SNDTurret:PlayOnce( math.random(98,102), 1 )
	end
	weapon.HudPaint = function( ent, X, Y, ply )
		local ID = ent:LookupAttachment(  "gauss_cann_muzzle" )
		local Muzzle = ent:GetAttachment( ID )

		if Muzzle then
			local traceTurret = util.TraceLine( {
				start = Muzzle.Pos,
				endpos = Muzzle.Pos + Muzzle.Ang:Forward() * 500000,
				filter = ent:GetCrosshairFilterEnts()
			} )

			local MuzzlePos2D = traceTurret.HitPos:ToScreen() 
			ent:PaintCrosshairOuter( MuzzlePos2D, COLOR_WHITE )
			ent:PaintCrosshairCenter( MuzzlePos2D, COLOR_WHITE )

			ent:LVSPaintHitMarker( MuzzlePos2D )
		end
	end
	weapon.OnSelect = function( ent )
		ent:TurretUpdateBallistics( ent.ProjectileVelocityArmorPiercing, "gauss_cann_muzzle" )
	end
	self:AddWeapon( weapon )
	
	local weapon = {}
	weapon.Icon = Material("lvs/weapons/mg.png")
	weapon.Ammo = 1150
	weapon.Delay = 0.11
	weapon.HeatRateUp = 0.15
	weapon.HeatRateDown = 0.3
	weapon.OnOverheat = function( ent ) ent:EmitSound("lvs/overheat.wav") end
	weapon.Attack = function( ent )
		local base = ent:GetVehicle()
		if not IsValid( base ) then return end

		local ID = base:LookupAttachment( "cann_mg_muzzle" )
		local Muzzle = base:GetAttachment( ID )
		if not Muzzle then return end

		local bullet = {}
		bullet.Src 	= Muzzle.Pos
		bullet.Dir 	= Muzzle.Ang:Forward()
		bullet.Spread 	= Vector(0.01,0.01,0)
		bullet.TracerName = "lvs_tracer_yellow"
		bullet.EnableBallistics = true
		bullet.Force	= 3300
		bullet.Force1km	= 1900
		bullet.HullSize 	= 1
		bullet.Damage	= 47
		bullet.Velocity = base.ProjectileVelocityCoaxial
		bullet.SplashDamage = 8
		bullet.SplashDamageRadius = 44
		bullet.Attacker 	= ent:GetDriver()
		ent:LVSFireBullet( bullet )

		local effectdata = EffectData()
		effectdata:SetOrigin( bullet.Src )
		effectdata:SetNormal( bullet.Dir )
		effectdata:SetEntity( ent )
		util.Effect( "lvs_muzzle", effectdata )

		ent:TakeAmmo( 1 )
		
		if not IsValid( base.SNDTurret_Coaxial ) then return end
		base.SNDTurret_Coaxial:Play()
	end
	weapon.FinishAttack = function( ent )
		local base = ent:GetVehicle()
		if not IsValid( base ) then return end
					
		if not IsValid( base.SNDTurret_Coaxial ) then return end
		base.SNDTurret_Coaxial:Stop()
		base.SNDTurret_CoaxialLast:PlayOnce()
	end
	weapon.HudPaint = function( ent, X, Y, ply )
		local base = ent:GetVehicle()
		if not IsValid( base ) then return end
		local ID = base:LookupAttachment(  "gauss_cann_muzzle" )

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
	weapon.OnSelect = function( ent )
		ent:TurretUpdateBallistics( ent.ProjectileVelocityCoaxial, "gauss_cann_muzzle" )
	end
	self:AddWeapon( weapon )
	
	local weapon = {}
	weapon.Icon = Material("lvs/weapons/smoke_generator.png")
	weapon.Ammo = 3
	weapon.Delay = 1
	weapon.HeatRateUp = 1
	weapon.HeatRateDown = 0.05
	weapon.UseableByAI = false
	weapon.Attack = function( ent )
		ent:TakeAmmo( 1 )

		local grenade = ents.Create( "lvs_item_smoke" )
		grenade:SetPos( ent:LocalToWorld( Vector(-164,-15,49) ) )
		grenade:SetAngles( ent:GetAngles() )
		grenade:SetParent( ent )
		grenade:Spawn()
		grenade:Activate()
		grenade:Enable()
		grenade:SetColor( Color(0,0,0,0) )
	end
	weapon.HudPaint = function( ent, X, Y, ply )
		local ID = ent:LookupAttachment(  "gauss_cann_muzzle" )

		local Muzzle = ent:GetAttachment( ID )

		if Muzzle then
			local traceTurret = util.TraceLine( {
				start = Muzzle.Pos,
				endpos = Muzzle.Pos + Muzzle.Ang:Forward() * 500000,
				filter = ent:GetCrosshairFilterEnts()
			} )

			local MuzzlePos2D = traceTurret.HitPos:ToScreen() 

			ent:PaintCrosshairCenter( MuzzlePos2D, COLOR_WHITE )
			ent:LVSPaintHitMarker( MuzzlePos2D )
		end
	end
	weapon.OnSelect = function( ent )
		ent:TurretUpdateBallistics( ent.ProjectileVelocityCoaxial, "gauss_cann_muzzle" )
	end
	self:AddWeapon( weapon )
	
	local light = {}
	light.Icon = Material("lvs/weapons/light.png")
	light.UseableByAI = false
	light.Ammo = -1
	light.Delay = 0
	light.HeatRateUp = 0
	light.HeatRateDown = 1
	light.StartAttack = function( ent )
		if not ent.SetLightsEnabled then return end

		ent:SetLightsEnabled( not ent:GetLightsEnabled() )
		ent:EmitSound( "items/flashlight1.wav", 75, 105 )
	end
	light.HudPaint = function( ent, X, Y, ply )
		local base = ent:GetVehicle()
		if not IsValid( base ) then return end
		local ID = base:LookupAttachment(  "gauss_cann_muzzle" )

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
	light.OnSelect = function( ent )
		ent:TurretUpdateBallistics( ent.ProjectileVelocityCoaxial, "gauss_cann_muzzle" )
	end
	self:AddWeapon( light )
	
	-- turret rotation disabler
	local weapon = {}
	weapon.Icon = Material("lvs/weapons/tank_noturret.png")
	weapon.UseableByAI = false
	weapon.Ammo = -1
	weapon.Delay = 0
	weapon.HeatRateUp = 0
	weapon.HeatRateDown = 0
	weapon.OnSelect = function( ent, old, new  )
		if ent.SetTurretEnabled then
			ent:SetTurretEnabled( false )
		end
	end
	weapon.OnDeselect = function( ent, old, new  )
		if ent.SetTurretEnabled then
			ent:SetTurretEnabled( true )
		end
	end
	self:AddWeapon( weapon )
	
	self:AddGunnerWeapons()
end

function ENT:AddGunnerWeapons()
	local weapon = {}
	weapon.Icon = Material("lvs/weapons/mg.png")
	weapon.Ammo = 720
	weapon.Delay = 0.12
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

		ent:UnlockAimVector()
		local Ang = base:WorldToLocalAngles( ent:GetAimVector():Angle() ) - Angle(0,base:GetTurretYaw(),0)
		Ang:Normalize()
	
		local YawMG = math.Clamp( Ang.y,-180,180)
		local PitchMG = math.Clamp( Ang.p,-50,15)
	
		self.sm_mg_yaw = self.sm_mg_yaw and math.ApproachAngle( self.sm_mg_yaw, YawMG, 160 * FrameTime() ) or 0
		self.sm_mg_pitch = self.sm_mg_pitch and math.ApproachAngle( self.sm_mg_pitch, PitchMG, 160 * FrameTime() ) or 0
	
		self:SetPoseParameter("mg_yaw", self.sm_mg_yaw)
		self:SetPoseParameter("mg_pitch", -self.sm_mg_pitch)		
	end
	weapon.HudPaint = function( ent, X, Y, ply )
		local base = ent:GetVehicle()
		if not IsValid( base ) then return end
		local ID = base:LookupAttachment(  "shiten_muzzle" )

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

ENT.ExhaustPositions = {
	{pos = Vector(-164,18,49),effect = "lvs_truck_exhaust",ang = Angle(45,180,0)},
	{pos = Vector(-164,28,49),effect = "lvs_truck_exhaust",ang = Angle(45,180,0)},
	{pos = Vector(-164,38,49),effect = "lvs_truck_exhaust",ang = Angle(45,180,0)},
}

ENT.Lights = {
	{
		Trigger = "main",
		SubMaterialID = 3,
		SubMaterialBrightness = 1,
		Sprites = {
			{ pos = Vector(-155.27,70.58,57.12), colorG = 0, colorB = 0, colorA = 150, height = 10, width = 10 },
			{ pos = Vector(-155.27,-70.58,57.12), colorG = 0, colorB = 0, colorA = 150, height = 10, width = 10 },
			
			{ pos = Vector(145.27,63.49,51.06), colorB = 200, colorA = 150, height = 15, width = 15 },
			{ pos = Vector(145.27,-63.49,51.06), colorB = 200, colorA = 150, height = 15, width = 15 },		
			{ pos = Vector(145.27,57.77,51.06), colorB = 200, colorA = 150, height = 15, width = 15 },
			{ pos = Vector(145.27,-57.77,51.06), colorB = 200, colorA = 150, height = 15, width = 15 },
		},
		ProjectedTextures = {
			{ pos = Vector(145.27,63.49,51.06), ang = Angle(0,10,0), colorB = 200, colorA = 150, shadows = true },
			{ pos = Vector(145.27,-63.49,51.06), ang = Angle(0,-10,0), colorB = 200, colorA = 150, shadows = true },
			{ pos = Vector(145.27,57.77,51.06), ang = Angle(0,-10,0), colorB = 200, colorA = 150, shadows = true },
			{ pos = Vector(145.27,-57.77,51.06), ang = Angle(0,10,0), colorB = 200, colorA = 150, shadows = true },
		},
	},
	{
		Trigger = "high",
		Sprites = {
			{ pos = Vector(145.27,63.49,51.06), colorB = 200, colorA = 150, height = 15, width = 15 },
			{ pos = Vector(145.27,-63.49,51.06), colorB = 200, colorA = 150, height = 15, width = 15 },
			{ pos = Vector(145.27,57.77,51.06), colorB = 200, colorA = 150, height = 15, width = 15 },
			{ pos = Vector(145.27,-57.77,51.06), colorB = 200, colorA = 150, height = 15, width = 15 },
		},
		ProjectedTextures = {
			{ pos = Vector(145.27,63.49,51.06), ang = Angle(0,10,0), colorB = 200, colorA = 150, shadows = true },
			{ pos = Vector(145.27,-63.49,51.06), ang = Angle(0,-10,0), colorB = 200, colorA = 150, shadows = true },
			{ pos = Vector(145.27,57.77,51.06), ang = Angle(0,-10,0), colorB = 200, colorA = 150, shadows = true },
			{ pos = Vector(145.27,-57.77,51.06), ang = Angle(0,10,0), colorB = 200, colorA = 150, shadows = true },
		},
	},
	{
		Trigger = "main+high",
	},
	{

		Trigger = "brake",
		Sprites = {
			{ pos = Vector(-155.27,70.58,57.12), colorG = 0, colorB = 0, colorA = 150, height = 10, width = 10 },
			{ pos = Vector(-155.27,-70.58,57.12), colorG = 0, colorB = 0, colorA = 150, height = 10, width = 10 },
		}
	},

}

