-- oink.industries
-- lua source: addons/pp_lvs_vehicules_lua/lua/entities/lvs_ceph3_gunship/shared.lua

ENT.Base = "lvs_dlc_vtol_base"

ENT.PrintName = "Canonnière ceph"
ENT.Author = "DarkLord20172002"
ENT.Information = "Appareil léger d’assaut et de transport de troupes à décollage vertical"
ENT.Category = "[LVS] Légion"
ENT.VehicleCategory = "Légion"
ENT.PPLVSVehicle = true


ENT.Spawnable			= true
ENT.AdminSpawnable		= false

ENT.MDL = "models/crysis3/ceph_gunship/ceph_gunship.mdl"

ENT.AITEAM = 2

ENT.MaxVelocity = 2100
ENT.MaxThrust = 2100

ENT.MaxPitch = 60

ENT.ThrustVtol = 70
ENT.ThrustRateVtol = 1

ENT.ThrottleRateUp = 0.8
ENT.ThrottleRateDown = 0.8

ENT.TurnRatePitch = 0.8
ENT.TurnRateYaw = 0.8
ENT.TurnRateRoll = 0.8

ENT.ForceLinearMultiplier = 1

ENT.ForceAngleMultiplier = 1
ENT.ForceAngleDampingMultiplier = 1

ENT.DSArmorIgnoreForce = 650
if SERVER then include("pp_lvs_vehicules/sv_infantry.lua") end
ENT.DSArmorIgnoreDamageType = DMG_SONIC + DMG_ENERGYBEAM
ENT.DSArmorDamageReductionType = DMG_BULLET + DMG_BUCKSHOT + DMG_CLUB
ENT.DSArmorDamageReduction = 0.12
ENT.BodyArmor = 48 * 100 - ENT.DSArmorIgnoreForce

ENT.MaxHealth = 5050
ENT.MaxShield = 1700
ENT.ShieldRechargeDelay = 8
ENT.ShieldRechargeRate = 3.4

ENT.AutomaticFrameAdvance = true

ENT.FlyByAdvance = 1
ENT.FlyBySound = "LVS.CEPH_GUNSHIP_FLYBY" 

function ENT:OnSetupDataTables()
	self:AddDT( "Entity", "GunnerSeat" )
	
end

function ENT:TurretInRange()
	local ID = self:LookupAttachment( "muzzle" )

	local Muzzle = self:GetAttachment( ID )

	if not Muzzle then return true end

	local Dir1 = Muzzle.Ang:Forward()
	local Dir2 = self:GetAimVector() 

	return self:AngleBetweenNormal( Dir1, Dir2 ) < 3
end

function ENT:InitWeapons()
	local weapon = {}
	weapon.Icon = Material("lvs/weapons/mg.png")
	weapon.Ammo = -1
	weapon.Delay = 0.106
	weapon.HeatRateUp = 0.3
	weapon.HeatRateDown = 0.4
	weapon.OnOverheat = function( ent ) ent:EmitSound("lvs/overheat.wav") end
	weapon.Attack = function( ent )
		if not ent:TurretInRange() then
			if IsValid( ent.TurretSND ) then
				ent.TurretSND:Stop()
			end

			return true
		end

		local ID = ent:LookupAttachment( "muzzle" )
		local Muzzle = ent:GetAttachment( ID )
		if not Muzzle then return end
		
		local Pos = Muzzle.Pos
		local Dir = (ent:GetEyeTrace().HitPos - Pos):GetNormalized()

		local bullet = {}
		bullet.Src 	= Pos
		bullet.Dir 	= Dir
		bullet.Spread 	= Vector(0.01,0.01,0)
		bullet.TracerName = "lvs_crysis_ceph_gunship_tracer"
		bullet.EnableBallistics = false
		bullet.Force	= 8400
		bullet.Force1km	= 5500
		bullet.HullSize 	= 1
		bullet.Damage	= 73
		bullet.Velocity = 25000
		bullet.SplashDamage = 14
		bullet.SplashDamageRadius = 62
		bullet.Attacker 	= ent:GetDriver()
		ent:LVSFireBullet( bullet )

		local effectdata = EffectData()
		effectdata:SetOrigin( bullet.Src )
		effectdata:SetNormal( bullet.Dir )
		effectdata:SetEntity( ent )
		util.Effect( "lvs_muzzle", effectdata )

		ent:TakeAmmo( 1 )
		
		if not IsValid( ent.TurretSND ) then return end
		ent.TurretSND:Play()
	end
	weapon.FinishAttack = function( ent )	
		if not ent:TurretInRange() then
			return true
		end
		ent.TurretSNDLast:PlayOnce()
					
		if not IsValid( ent.TurretSND ) then return end
		ent.TurretSND:Stop()
		
		if not IsValid( ent.TurretSND ) then return end
		if not ent.TurretSND:GetActive() then return end
	end
	weapon.OnThink = function( ent, active )
		if not ent:GetAI() and not IsValid( ent:GetDriver() ) then return end

		local Ang = ent:WorldToLocalAngles( ent:GetAimVector():Angle() ) - Angle(0,0,0)
		Ang:Normalize()
	
		local Yaw = math.Clamp( Ang.y,-60,60)
		local Pitch = math.Clamp( Ang.p,-5,45)
	
		self.sm_pp_yaw = self.sm_pp_yaw and math.ApproachAngle( self.sm_pp_yaw, Yaw, 120 * FrameTime() ) or 0
		self.sm_pp_pitch = self.sm_pp_pitch and math.ApproachAngle( self.sm_pp_pitch, Pitch, 120 * FrameTime() ) or 0
	
		self:SetPoseParameter("turret_yaw", self.sm_pp_yaw)
		self:SetPoseParameter("turret_pitch", -self.sm_pp_pitch)
	end
	weapon.HudPaint = function( ent, X, Y, ply )	
		local Pos2D = ent:GetEyeTrace().HitPos:ToScreen()

		local Col =  ent:TurretInRange() and Color(255,255,255,255) or Color(255,0,0,255)

		ent:PaintCrosshairCenter( Pos2D, Col )
		ent:LVSPaintHitMarker( Pos2D )
	end
	self:AddWeapon( weapon )

	local weapon = {}
	weapon.Icon = Material("lvs/weapons/missile.png")
	weapon.Ammo = 48
	weapon.Delay = 4.6
	weapon.HeatRateUp = 0
	weapon.HeatRateDown = 0.22
	weapon.Attack = function( ent )
		local Driver = ent:GetDriver()

		local selected = ent:GetSelectedWeapon()
		for i = 1, 6 do
			timer.Simple( (i / 5) * 0.75, function()
				if not IsValid(ent) or ent:GetSelectedWeapon() ~= selected or ent:IsDestroyed() then return end

				if ent:GetAmmo() <= 0 then ent:SetHeat( 1 ) return end
	
				ent:TakeAmmo()

				ent.MirrorPrimary = not ent.MirrorPrimary

				local projectile = ents.Create( "lvs_crysis_ceph_swarmer" )
				projectile:SetPos( ent:LocalToWorld( Vector(-60,127 * (ent.MirrorPrimary and 1 or -1),111) ) )
				projectile:SetAngles( ent:GetAngles() )
				projectile:SetParent( ent )
				projectile:Spawn()
				projectile:Activate()
				projectile.GetTarget = function( missile ) return missile end
				projectile.GetTargetPos = function( missile )
					return missile:LocalToWorld( Vector(200,0,0) + VectorRand() * math.random(-8,8) )
				end
				projectile:SetAttacker( IsValid( Driver ) and Driver or self )
				projectile:SetEntityFilter( ent:GetCrosshairFilterEnts() )
				projectile:SetDamage(278)
				projectile:SetRadius(112)
				projectile:SetForce(17500)
				projectile:Enable()
				projectile:EmitSound( "LVS.CEPH_GUNSHIP_ROCKET" )
			end)
		end

		ent:SetHeat( 1 )
		ent:SetOverheated( true )
	end
	self:AddWeapon( weapon )
		
	local weapon = {}
	weapon.Icon = Material("lvs/weapons/horn.png")
	weapon.Ammo = -1
	weapon.Delay = 1
	weapon.HeatRateUp = 0
	weapon.HeatRateDown = 0
	weapon.UseableByAI = false
	weapon.Attack = function( ent ) end
	weapon.StartAttack = function( ent )
		if not IsValid( ent.HornSND ) then return end
		ent.HornSND:PlayOnce()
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
	self:AddWeapon( weapon )
	
	self:AddGunnerTurret()
end

function ENT:AddGunnerTurret()
end

ENT.EngineSounds = {
	{
		sound = "crysis3/ceph_gunship/run_loop_close.wav",
		--sound_int = "crysis/vtol/us_amb_vtol_cockpit.wav",
		Pitch = 80,
		PitchMin = 0,
		PitchMax = 255,
		PitchMul = 40,
		FadeIn = 0,
		FadeOut = 1,
		FadeSpeed = 1.5,
		UseDoppler = true,
	},
	{
		sound = "^crysis3/ceph_gunship/run_loop_close.wav",
		--sound_int = "crysis/vtol/us_amb_vtol_back.wav",
		Pitch = 80,
		PitchMin = 0,
		PitchMax = 255,
		PitchMul = 40,
		FadeIn = 0.35,
		FadeOut = 1,
		FadeSpeed = 1.5,
		UseDoppler = true,
		VolumeMin = 0,
		VolumeMax = 1,
		SoundLevel = 150,
	},
}

