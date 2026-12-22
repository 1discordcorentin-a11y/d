-- oink.industries
-- lua source: addons/pp_lvs_vehicules_lua/lua/entities/lvs_asian_aaa_gauss/shared.lua

ENT.Base = "lvs_tank_wheeldrive"

ENT.PrintName = "Type 912 antiaérien"
ENT.Author = "DarkLord20172002"
ENT.Information = "Véhicule antiaérien automoteur"
ENT.Category = "[LVS] Humains"
ENT.VehicleCategory = "Humains"
ENT.PPLVSVehicle = true
ENT.PPLVSLiveries = true


ENT.Spawnable			= true
ENT.AdminSpawnable		= false

ENT.MDL = "models/crysis/asian_aaa/asian_aaa.mdl"
ENT.MDL_DESTROYED = "models/crysis/asian_aaa/hull_damaged.mdl"

ENT.GibModels = {
	"models/crysis/asian_aaa/turret_damaged.mdl",
}

ENT.AITEAM = 2

ENT.MaxHealth = 5800

--damage system
ENT.DSArmorIgnoreForce = 900
ENT.DSArmorIgnoreDamageType = DMG_SONIC + DMG_ENERGYBEAM
ENT.DSArmorDamageReductionType = DMG_BULLET + DMG_BUCKSHOT + DMG_CLUB
ENT.DSArmorDamageReduction = 0.116
ENT.PPInfantryFacing = {front = 0.78, rear = 1.34}
if SERVER then include("pp_lvs_vehicules/sv_infantry.lua") end
--damage turret system
ENT.FrontArmor = 52 * 100 - ENT.DSArmorIgnoreForce
ENT.SideArmor = 26 * 100 - ENT.DSArmorIgnoreForce
ENT.BackArmor = 13 * 100 - ENT.DSArmorIgnoreForce
ENT.TurretArmor = 38 * 100 - ENT.DSArmorIgnoreForce
ENT.TrackArmor = 17 * 100 - ENT.DSArmorIgnoreForce

ENT.CannonArmorPenetration = 14500
ENT.CannonArmorPenetration1km = 10900
ENT.ProjectileVelocityArmorPiercing = 65000

ENT.SteerSpeed = 1
ENT.SteerReturnSpeed = 3

ENT.PhysicsWeightScale = 2
ENT.PhysicsDampingSpeed = 1000
ENT.PhysicsInertia = Vector(6000,6000,1500)

ENT.MaxVelocity = 601
ENT.MaxVelocityReverse = 273

ENT.ThrottleRate = 0.3

ENT.EngineCurve = 0.1
ENT.EngineTorque = 180

ENT.TransMinGearHoldTime = 0.1
ENT.TransShiftSpeed = 0

ENT.TransGears = 6
ENT.TransGearsReverse = 1

ENT.MouseSteerAngle = 45

ENT.lvsShowInSpawner = true

ENT.CRYSIS_VTOL_H_PICKUPABLE = true
ENT.CRYSIS_VTOL_H_DROP_IN_AIR = false
ENT.CRYSIS_VTOL_H_PICKUP_POS = Vector(-45,0,-135)
ENT.CRYSIS_VTOL_H_PICKUP_Angle = Angle(5,0,0)

ENT.EngineSounds = {
	{
		sound = "crysis/asian_aaa/asian_aaa_run_idle.wav",
		Volume = 1,
		Pitch = 70,
		PitchMul = 30,
		SoundLevel = 100,
		SoundType = LVS.SOUNDTYPE_IDLE_ONLY,
	},
	{
		sound = "crysis/asian_aaa/asian_aaa_run.wav",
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
	self:AddDT( "Entity", "PassSeat" )
	self:AddDT( "Bool", "UseHighExplosive" )
	
	self:AddDT( "Bool", "IsCarried" )
	if SERVER then
		self:NetworkVarNotify( "IsCarried", self.OnIsCarried )
	end
end

function ENT:InitWeapons()
	local weapon = {}
	weapon.Icon = Material("lvs/weapons/azp23.png")
	weapon.Clip = 16
	weapon.Ammo = 128
	weapon.Delay = 0.55
	weapon.ReloadSpeed = 5.2
	weapon.OnReload = function( ent )
		timer.Simple(3.5, function()
			ent:EmitSound("crysis/us_tank/us_tank_reload.wav" )
		end)
	end
	weapon.Attack = function( ent )
		local base = ent:GetVehicle()
		if not IsValid( base ) then return end

		ent._MuzzleID = ent._MuzzleID and ent._MuzzleID + 1 or 1
		if ent._MuzzleID > 4 then
			ent._MuzzleID = 1
		end

		local ID = base:LookupAttachment( "gauss_muzzle_0"..ent._MuzzleID )
		local Muzzle = base:GetAttachment( ID )
		if not Muzzle then return end

		local bullet = {}
		bullet.Src 	= Muzzle.Pos
		bullet.Dir 	= Muzzle.Ang:Forward()
		bullet.Force	= ent.CannonArmorPenetration
		bullet.Force1km	= ent.CannonArmorPenetration1km
		bullet.HullSize 	= 1
		bullet.Damage	= 405
		bullet.SplashDamage = 56
		bullet.SplashDamageRadius = 81
		bullet.Velocity = 45000
		bullet.Spread 	= Vector(0,0,0)
		bullet.TracerName = "lvs_crysis_tracer_gauss_med"
		bullet.EnableBallistics = false
		bullet.Attacker 	= ent:GetDriver()
		bullet.Callback = function(att, tr, dmginfo)
			if IsValid(tr.Entity) and (tr.Entity:IsPlayer() or tr.Entity:IsNPC() or tr.Entity:IsNextBot()) then
				dmginfo:SetDamage(117)
			end
			local effectdata = EffectData()
				effectdata:SetOrigin( tr.HitPos )
			util.Effect( "lvs_crysis_explosion_gauss_med", effectdata )
		end
		ent:LVSFireBullet( bullet )

		local effectdata = EffectData()
		effectdata:SetOrigin( bullet.Src )
		effectdata:SetNormal( bullet.Dir )
		effectdata:SetEntity( ent )
		util.Effect( "lvs_muzzle_gauss_small", effectdata )
					
		local PhysObj = ent:GetPhysicsObject()
		if IsValid( PhysObj ) then
			PhysObj:ApplyForceOffset( -bullet.Dir * 25000, bullet.Src )
		end

		ent:TakeAmmo( 1 )
		
		ent:PlayAnimation( "fire_0"..ent._MuzzleID )
		
		if not IsValid( base.SNDTurret_Gauss ) then return end
		base.SNDTurret_Gauss:PlayOnce()
	end
	weapon.OnThink = function( ent )
		local base = ent:GetVehicle()
		if not IsValid( base ) then return end
	end
	weapon.FinishAttack = function( ent )
		local base = ent:GetVehicle()
		if not IsValid( base ) then return end
	end
	weapon.HudPaint = function( ent, X, Y, ply )
		local base = ent:GetVehicle()
		if not IsValid( base ) then return end
		local ID = base:LookupAttachment(  "sight" )

		local Muzzle = base:GetAttachment( ID )

		if Muzzle then
			local traceTurret = util.TraceLine( {
				start = Muzzle.Pos,
				endpos = Muzzle.Pos + Muzzle.Ang:Forward() * 50000,
				filter = base:GetCrosshairFilterEnts()

			} )

			local MuzzlePos2D = traceTurret.HitPos:ToScreen() 
			
			base:PaintCrosshairSquare( MuzzlePos2D, COLOR_WHITE )
			base:PaintCrosshairCenter( MuzzlePos2D, COLOR_WHITE )
			base:LVSPaintHitMarker( MuzzlePos2D )
		end
	end
	weapon.OnSelect = function( ent )
		ent:TurretUpdateBallistics( 999999999999999999999999, "sight" )
	end
	self:AddWeapon( weapon )
	
	local weapon = {}
	weapon.Icon = Material("lvs/weapons/igla_2x.png")
	weapon.Ammo = 8
	weapon.Delay = 0
	weapon.HeatRateUp = 0.3
	weapon.HeatRateDown = 0.45
	weapon.Attack = function( ent )
		local base = ent:GetVehicle()
		if not IsValid( base ) then return end
				
		local T = CurTime()

		if IsValid( ent._ProtonTorpedo ) then
			if (ent._nextMissleTracking or 0) > T then return end

			ent._nextMissleTracking = T + 0.1 -- 0.1 second interval because those find functions can be expensive
						
			local base = ent:GetVehicle()
			if not IsValid( base ) then return end
			
			local ID = base:LookupAttachment( "sight")
			local Muzzle =  base:GetAttachment( ID )
			if not Muzzle then return end

			ent._ProtonTorpedo:FindTarget( Muzzle.Pos, Muzzle.Ang:Forward(), 30, 27500 )
		return
		end
		
		local T = CurTime()

		if (ent._nextMissle or 0) > T then return end
		ent._nextMissle = T + 2.25
					
		ent._MuzzleID = ent._MuzzleID and ent._MuzzleID + 1 or 1
		if ent._MuzzleID > 2 then
			ent._MuzzleID = 1
		end

		local ID = base:LookupAttachment( "miss_muzzle_0"..ent._MuzzleID )
		local SeaMuzzle = base:GetAttachment( ID )
		if not SeaMuzzle then return end
			
		local Pos = SeaMuzzle.Pos

		local Driver = self:GetDriver()
		
		local projectile = ents.Create( "lvs_dlc_aa_missile" )
		projectile:SetPos( Pos )
		projectile:SetAngles( SeaMuzzle.Ang )
		projectile:SetParent( ent )
		projectile:Spawn()
		projectile:Activate()
		projectile:SetAttacker( IsValid( Driver ) and Driver or self )
		projectile:SetEntityFilter( ent:GetCrosshairFilterEnts() )
		projectile:SetModel( "models/rockets/usa/aim92/aim92.mdl" )
		projectile:SetSpeed(ent:GetVelocity():Length() + 2200)
		projectile:SetDamage(1340)
		projectile:SetRadius(129)

		ent._ProtonTorpedo = projectile

		ent:SetNextAttack( CurTime() + 0.1 ) -- wait 0.1 second before starting to track
	end
	weapon.FinishAttack = function( ent )
		if not IsValid( ent._ProtonTorpedo ) then return end

		local projectile = ent._ProtonTorpedo

		projectile:Enable()
		projectile:EmitSound( "crysis/vtol/us_vtol_missile_fire.wav")
		ent:TakeAmmo()

		ent._ProtonTorpedo = nil

		local NewHeat = ent:GetHeat() + 0.75

		ent:SetHeat( NewHeat )
		if ent:GetHeat() >= 1 then
			ent:SetOverheated( true )
		end
		
		ent:EmitSound( "crysis/vtol/us_vtol_missile_fire.wav" )
	end
	weapon.HudPaint = function( ent, X, Y, ply )
		local base = ent:GetVehicle()
		if not IsValid( base ) then return end
		local ID = base:LookupAttachment(  "sight" )

		local Muzzle = base:GetAttachment( ID )

		if Muzzle then
			local traceTurret = util.TraceLine( {
				start = Muzzle.Pos,
				endpos = Muzzle.Pos + Muzzle.Ang:Forward() * 50000,
				filter = base:GetCrosshairFilterEnts()

			} )

			local MuzzlePos2D = traceTurret.HitPos:ToScreen() 
			
			base:PaintCrosshairCenter( MuzzlePos2D, COLOR_WHITE )
			base:LVSPaintHitMarker( MuzzlePos2D )
		end
	end
	weapon.OnSelect = function( ent )
		ent:TurretUpdateBallistics( 999999999999999999999999, "sight" )
	end
	self:AddWeapon( weapon )
	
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
end

ENT.ExhaustPositions = {
	{pos = Vector(-129,-33,47),effect = "lvs_truck_exhaust",ang = Angle(70,180,0)},
	{pos = Vector(-129,-39,47),effect = "lvs_truck_exhaust",ang = Angle(70,180,0)},
}

ENT.Lights = {
	{
		Trigger = "main",
		SubMaterialID = 3,
		Sprites = {
			{ pos = Vector(-126.53,44.91,59.86), colorG = 0, colorB = 0, colorA = 150, height = 10, width = 10 },
			{ pos = Vector(-126.53,-44.91,59.86), colorG = 0, colorB = 0, colorA = 150, height = 10, width = 10 },
			
			{ pos = Vector(108.52,50.59,52.46), colorB = 200, colorA = 150, height = 25, width = 25 },
			{ pos = Vector(108.52,-50.59,52.46), colorB = 200, colorA = 150, height = 25, width = 25 },		
			{ pos = Vector(108.52,43.99,52.46), colorB = 200, colorA = 150, height = 25, width = 25 },
			{ pos = Vector(108.52,-43.99,52.46), colorB = 200, colorA = 150, height = 25, width = 25 },
		},
		ProjectedTextures = {
			{ pos = Vector(108.52,50.59,52.46), ang = Angle(0,10,0), colorB = 200, colorA = 150, shadows = true },
			{ pos = Vector(108.52,-50.59,52.46), ang = Angle(0,-10,0), colorB = 200, colorA = 150, shadows = true },
			{ pos = Vector(108.52,43.99,52.46), ang = Angle(0,-10,0), colorB = 200, colorA = 150, shadows = true },
			{ pos = Vector(108.52,-43.99,52.46), ang = Angle(0,10,0), colorB = 200, colorA = 150, shadows = true },
		},
	},
	{
		Trigger = "high",
		Sprites = {
			{ pos = Vector(108.52,50.59,52.46), colorB = 200, colorA = 150, height = 25, width = 25 },
			{ pos = Vector(108.52,-50.59,52.46), colorB = 200, colorA = 150, height = 25, width = 25 },
			{ pos = Vector(108.52,43.99,52.46), colorB = 200, colorA = 150, height = 25, width = 25 },
			{ pos = Vector(108.52,-43.99,52.46), colorB = 200, colorA = 150, height = 25, width = 25 },
		},
		ProjectedTextures = {
			{ pos = Vector(108.52,50.59,52.46), ang = Angle(0,10,0), colorB = 200, colorA = 150, shadows = true },
			{ pos = Vector(108.52,-50.59,52.46), ang = Angle(0,-10,0), colorB = 200, colorA = 150, shadows = true },
			{ pos = Vector(108.52,43.99,52.46), ang = Angle(0,-10,0), colorB = 200, colorA = 150, shadows = true },
			{ pos = Vector(108.52,-43.99,52.46), ang = Angle(0,10,0), colorB = 200, colorA = 150, shadows = true },
		},
	},
	{
		Trigger = "main+high",
	},
	{

		Trigger = "brake",
		Sprites = {
			{ pos = Vector(-126.53,44.91,59.86), colorG = 0, colorB = 0, colorA = 150, height = 20, width = 20 },
			{ pos = Vector(-126.53,-44.91,59.86), colorG = 0, colorB = 0, colorA = 150, height = 20, width = 20 },
		}
	},

}

