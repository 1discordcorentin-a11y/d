-- oink.industries
-- lua source: addons/pp_lvs_vehicules_lua/lua/entities/lvs_ceph3_aaa_turret/shared.lua

ENT.Base = "lvs_base_wheeldrive_trailer"

ENT.PrintName = "Tourelle antiaérienne ceph"
ENT.Author = "Luna"
ENT.Information = "Tourelle antiaérienne ceph"
ENT.Category = "[LVS] Légion"
ENT.VehicleCategory = "Légion"
ENT.PPLVSVehicle = true


ENT.Spawnable			= true
ENT.AdminSpawnable		= false

ENT.MDL = "models/crysis3/ceph_aa_cannon/aaa_cannon.mdl"
ENT.MDL_DESTROYED = "models/crysis3/ceph_aa_cannon/aaa_cannon_dmg.mdl"

ENT.lvsShowInSpawner = false

ENT.DeleteOnExplode = false

ENT.PhysicsWeightScale = 23
ENT.PhysicsMass = 1500

ENT.AITEAM = 1

--ENT.CannonArmorPenetration = 79 * 100
--ENT.CannonArmorPenetration1km = 58 * 100

ENT.ProjectileVelocityHighExplosive = 20000
ENT.ProjectileVelocityArmorPiercing = 9999999999

ENT.MaxHealth = 3900
ENT.MaxShield = 1350
ENT.ShieldRechargeDelay = 7
ENT.ShieldRechargeRate = 3

ENT.DSArmorIgnoreForce = 950
ENT.DSArmorIgnoreDamageType = DMG_SONIC + DMG_ENERGYBEAM
ENT.DSArmorDamageReductionType = DMG_BULLET + DMG_BUCKSHOT + DMG_CLUB
ENT.DSArmorDamageReduction = 0.128
if SERVER then include("pp_lvs_vehicules/sv_infantry.lua") end
ENT.BaseArmor = 88 * 100 - ENT.DSArmorIgnoreForce

function ENT:OnSetupDataTables()
	self:AddDT( "Bool", "UseHighExplosive" )
end

function ENT:InitWeapons()
	local weapon = {}
	weapon.Icon = true
	weapon.Ammo = -1
	weapon.Delay = 1.26
	weapon.HeatRateUp = 0.2
	weapon.HeatRateDown = 0.2
	weapon.OnOverheat = function( ent ) ent:EmitSound("lvs/overheat.wav") end
	weapon.Attack = function( ent )
		local base = ent:GetVehicle()
		if not IsValid( base ) then return end
		
		if not base:TurretInRange() then
			return true
		end

		local ID = base:LookupAttachment( "muzzle")
		local Muzzle = base:GetAttachment( ID )
		if not Muzzle then return end
		
		local Pos = Muzzle.Pos
		local Dir = (ent:GetEyeTrace().HitPos - Pos):GetNormalized()

		local bullet = {}
		bullet.Src 	= Pos
		bullet.Dir 	= Dir
		bullet.Force	= 12800
		bullet.HullSize 	= 2
		bullet.Damage	= 910
		bullet.Callback = function(_, tr, dmginfo)
			if IsValid(tr.Entity) and (tr.Entity:IsPlayer() or tr.Entity:IsNPC() or tr.Entity:IsNextBot()) then
				dmginfo:SetDamage(125)
			end
		end
		bullet.SplashDamage = 89
		bullet.SplashDamageRadius = 108
		bullet.SplashDamageType = DMG_BLAST
		bullet.Velocity = ent.ProjectileVelocityHighExplosive
		bullet.Spread 	= Vector(0,0,0)
		bullet.TracerName = "lvs_crysis3_ceph_aaa_tracer"
		bullet.EnableBallistics = false
		bullet.Attacker 	= ent:GetDriver()
		ent:LVSFireBullet( bullet )

		local effectdata = EffectData()
		effectdata:SetOrigin( bullet.Src )
		effectdata:SetNormal( bullet.Dir )
		effectdata:SetEntity( ent )
		util.Effect( "lvs_muzzle", effectdata )

		ent:TakeAmmo( 1 )
		
		base.barrelSpinAddM = 30
		
		--base:PlayAnimation( "fire_0"..ent._MuzzleID )
		
		if not IsValid( base.SND_Ceph_AA ) then return end
		base.SND_Ceph_AA:PlayOnce()
	end
	weapon.OnThink = function( ent )
		local base = ent:GetVehicle()
		if not IsValid( base ) then return end
				
		--if base:GetSelectedWeapon() ~= 1 then return end
		
		self.barrelSpinAddM = self.barrelSpinAddM and (self.barrelSpinAddM - self.barrelSpinAddM * FrameTime() * 1) or 0
		self.barrelSpinM = self.barrelSpinM and (self.barrelSpinM + self.barrelSpinAddM) or 0
		base:ManipulateBoneAngles( self:LookupBone( "Def_top_jnt" ), Angle(0,self.barrelSpinM,0) )
	end
	weapon.FinishAttack = function( ent )
		local base = ent:GetVehicle()
		if not IsValid( base ) then return end
		
		if not base:TurretInRange() then
			return true
		end
	end
	weapon.HudPaint = function( ent, X, Y, ply )
		local base = ent:GetVehicle()
		if not IsValid( base ) then return end
	
		local Pos2D = ent:GetEyeTrace().HitPos:ToScreen()

		local Col =  base:TurretInRange() and Color(255,255,255,255) or Color(255,0,0,255)

		base:PaintCrosshairCenter( Pos2D, Col )
		base:PaintCrosshairSquare( Pos2D, Col )
		base:LVSPaintHitMarker( Pos2D )
	end
	weapon.OnSelect = function( ent )
		local base = ent:GetVehicle()

		if not IsValid( base ) or not base.GetUseHighExplosive then return end
		base:TurretUpdateBallistics( base.ProjectileVelocityArmorPiercing, "muzzle" )
	end
	self:AddWeapon( weapon )
end

