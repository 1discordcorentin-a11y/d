-- oink.industries
-- lua source: addons/pp_lvs_vehicules_lua/lua/entities/lvs_cr_chimera/shared.lua

ENT.Base = "lvs_dlc_vtol_base"

ENT.PrintName = "MV-35 Chimera"
ENT.Author = "DarkLord20172002"
ENT.Information = "Appareil d’assaut moyen à décollage vertical"
ENT.Category = "[LVS] Humains"
ENT.VehicleCategory = "Humains"
ENT.PPLVSVehicle = true
ENT.PPLVSLiveries = true


ENT.Spawnable			= true
ENT.AdminSpawnable		= false

ENT.MDL = "models/crysis/chimera/chimera.mdl"

ENT.AITEAM = 2

ENT.MaxVelocity = 1650
ENT.MaxThrust = 1650

ENT.MaxPitch = 60

ENT.ThrustVtol = 50
ENT.ThrustRateVtol = 1

ENT.ThrottleRateUp = 0.4
ENT.ThrottleRateDown = 0.4

ENT.TurnRatePitch = 0.8
ENT.TurnRateYaw = 0.9
ENT.TurnRateRoll = 0.8

ENT.ForceLinearMultiplier = 1

ENT.ForceAngleMultiplier = 1
ENT.ForceAngleDampingMultiplier = 1

ENT.DSArmorIgnoreForce = 440
if SERVER then include("pp_lvs_vehicules/sv_infantry.lua") end
ENT.DSArmorIgnoreDamageType = DMG_SONIC + DMG_ENERGYBEAM + DMG_BURN
ENT.DSArmorDamageReductionType = DMG_BULLET + DMG_BUCKSHOT + DMG_CLUB
ENT.DSArmorDamageReduction = 0.17
ENT.MaxHealth = 4850

ENT.AutomaticFrameAdvance = true

ENT.MISSILE_POSITIONS = {
	[1] = Vector(-5,-16.5,140),
	[2] = Vector(-5,16.5,140),
}

function ENT:OnSetupDataTables()
	self:AddDT( "Bool", "LightsEnabled" )
	self:AddDT( "Entity", "GunnerSeat" )
	self:AddDT( "Bool", "EngineStarting" )
end

function ENT:InitWeapons()
	self.PosTPMinigun= {
		Vector(212,31,42), Vector(212,-31,42),
	}
	self.DirTPMinigun= { 0.2, -0.2, -0.2, 0.2, 0.2, -0.2, -0.2, 0.2 }

	local minigun = {}
	minigun.Icon = Material("lvs/weapons/gau12.png")
	minigun.Ammo = 1500
	minigun.Delay = 0.044
	minigun.HeatRateUp = 0.15
	minigun.HeatRateDown = 0.30
	minigun.Attack = function( ent )
		if not ent.PosTPMinigun or not ent.DirTPMinigun then return end

		ent._NumTPMinigun = ent._NumTPMinigun and ent._NumTPMinigun + 1 or 1

		if ent._NumTPMinigun > 2 then ent._NumTPMinigun = 1 end
			
		local Pos = ent:LocalToWorld( ent.PosTPMinigun[ ent._NumTPMinigun ] )
		local Dir = ent.DirTPMinigun[ ent._NumTPMinigun]

		local effectdata = EffectData()
		effectdata:SetOrigin( Pos )
		effectdata:SetNormal( ent:GetForward() )
		effectdata:SetEntity( ent )
		util.Effect( "lvs_muzzle", effectdata )
		
		local bullet = {}
		bullet.Src 	= Pos
		bullet.Dir 	= ent:LocalToWorldAngles( Angle(0,-Dir,0) ):Forward()
		bullet.Force	= 4850
		bullet.Force1km	= 2500
		bullet.HullSize 	= 1
		bullet.Damage	= 24
		bullet.Velocity = 30000
		bullet.SplashDamage = 4
		bullet.SplashDamageRadius = 40
		bullet.Spread 	= Vector(0.01,0.01,0)
		bullet.TracerName = "lvs_tracer_orange"
		bullet.EnableBallistics = false
		bullet.Attacker 	= ent:GetDriver()
		ent:LVSFireBullet( bullet )

		ent:TakeAmmo( 1 )
		
		self.barrelSpinAdd = 30
		
		self.SNDMAtGun:Play()
	end
	minigun.StartAttack = function( ent ) end
	minigun.FinishAttack = function( ent )
		self.SNDMAtGun:Stop()
		self.SNDMAtGunLast:PlayOnce()
	end
	minigun.HudPaint = function( ent, X, Y, ply ) end
	minigun.OnThink = function( ent )
		self.barrelSpinAdd = self.barrelSpinAdd and (self.barrelSpinAdd - self.barrelSpinAdd * FrameTime() * 3) or 0
		self.barrelSpin = self.barrelSpin and (self.barrelSpin + self.barrelSpinAdd) or 0
		self:ManipulateBoneAngles( self:LookupBone( "barrel_l" ), Angle(0,self.barrelSpin,0) )	
		self:ManipulateBoneAngles( self:LookupBone( "barrel_r" ), Angle(0,self.barrelSpin,0) )	
	end
	minigun.OnSelect = function( ent ) end
	minigun.OnDeselect = function( ent ) end
	minigun.OnOverheat = function( ent ) ent:EmitSound("lvs/overheat.wav") end
	self:AddWeapon( minigun )
	
	self.PosTPMissile= {
		Vector(152,30,99), Vector(152,-30,99),
	}
	self.DirTPMissile= { 0.2, -0.2, -0.2, 0.2, 0.2, -0.2, -0.2, 0.2 }

	local m260 = {}
	m260.Icon = Material("lvs/weapons/hydra_x7.png")
	m260.UseableByAI = true
	m260.Ammo = 26
	m260.Delay = 0.33
	m260.HeatRateUp = 0
	m260.HeatRateDown = 0
	m260.Attack = function( ent )	
		if not ent.PosTPMissile or not ent.DirTPMissile then return end

		ent._NumTPMissile = ent._NumTPMissile and ent._NumTPMissile + 1 or 1

		if ent._NumTPMissile > 2 then ent._NumTPMissile = 1 end
			
		local Pos = ent:LocalToWorld( ent.PosTPMissile[ ent._NumTPMissile ] )
		local Dir = ent.DirTPMissile[ ent._NumTPMissile]

		local effectdata = EffectData()
		effectdata:SetOrigin( Pos )
		effectdata:SetNormal( ent:GetForward() )
		effectdata:SetEntity( ent )
		util.Effect( "lvs_muzzle", effectdata )
				
		local bullet = {}
		bullet.Src 	= Pos
		bullet.Dir 	= ent:LocalToWorldAngles( Angle(0,-Dir,0) ):Forward()
		bullet.Spread 	= Vector(0,0,0)
		bullet.TracerName = "lvs_tracer_missile_white"
		bullet.Force	= 23500
		bullet.HullSize 	= 7
		bullet.Damage	= 243
		bullet.Callback = function(_, tr, dmginfo)
			if IsValid(tr.Entity) and (tr.Entity:IsPlayer() or tr.Entity:IsNPC() or tr.Entity:IsNextBot()) then
				dmginfo:SetDamage(110)
			end
		end
		bullet.SplashDamage = 62
		bullet.SplashDamageRadius = 104
		bullet.SplashDamageEffect = "lvs_bullet_impact_explosive"
		bullet.Velocity = 8000
		bullet.Attacker 	= ent:GetDriver()
		ent:LVSFireBullet( bullet )
		
		self:EmitSound("LVS.WZ19_ROCKET")

		ent:TakeAmmo()
	end
	self:AddWeapon( m260 )
	
	local missile = {}
	missile.Icon = Material("lvs/weapons/missile.png")
	missile.Ammo = 6
	missile.Delay = 1.8
	missile.HeatRateUp = 0
	missile.HeatRateDown = 0
	missile.Attack = function( ent )
		local base = ent:GetVehicle()
		if not IsValid( base ) then return end	

		base.FireLeft = not base.FireLeft

		local Driver = ent:GetDriver()
		local Target = ent:GetEyeTrace().HitPos

		local projectile = ents.Create( "lvs_dlc_atgm_missile" )
		projectile:SetPos( ent:LocalToWorld( Vector(138,26 * (self.FireLeft and 1 or -1),110) ) )
		projectile:SetAngles( ent:GetAngles() )
		projectile:SetParent( ent )
		projectile:Spawn()
		projectile:Activate()
		projectile.GetTarget = function( missile ) return missile end
		projectile.GetTargetPos = function( missile )
			if missile.HasReachedTarget then
				return missile:LocalToWorld( Vector(50,0,0) )
			end

			if (missile:GetPos() - Target):Length() < 50 then
				missile.HasReachedTarget = true
			end
			return Target
		end
		projectile:SetAttacker( IsValid( Driver ) and Driver or self )
		projectile:SetEntityFilter( ent:GetCrosshairFilterEnts() )
		projectile:SetSpeed( ent:GetVelocity():Length() + 2500 )
		projectile:SetDamage(1180)
		projectile:SetRadius(124)
		projectile:Enable()

		ent:EmitSound( "crysis/vtol/us_vtol_missile_fire.wav" )

		ent:TakeAmmo()
	end
	self:AddWeapon( missile )
	
	self.PosATGM= {
		Vector(53,16,140), Vector(53,-16,140),
	}
	
	local hellfire = {}
	hellfire.Icon = Material("lvs/weapons/hellfire_x2.png")
	hellfire.Ammo = 2
	hellfire.Delay = 0 -- this will turn weapon.Attack to a somewhat think function
	hellfire.HeatRateUp = -0.5 -- cool down when attack key is held. This system fires on key-release.
	hellfire.HeatRateDown = 0.25
	hellfire.Attack = function( ent )
	
		local T = CurTime()

		if IsValid( ent._ProtonTorpedo ) then
			if (ent._nextMissleTracking or 0) > T then return end

			ent._nextMissleTracking = T + 0.1 -- 0.1 second interval because those find functions can be expensive

			ent._ProtonTorpedo:FindTarget( ent:GetPos(), ent:GetForward(), 30, 7500 )

			return
		end

		local T = CurTime()

		if (ent._nextMissle or 0) > T then return end

		ent._nextMissle = T + 2.55
		
		if not ent.MISSILE_ENTITIES then return end
		local Missile = ent.MISSILE_ENTITIES[ ent:GetAmmo() ]
		if not IsValid( Missile ) then return end
		Missile:SetNoDraw( true )

		if not ent.PosATGM then return end

		ent._NumATGM = ent._NumATGM and ent._NumATGM + 1 or 1

		if ent._NumATGM > 2 then ent._NumATGM = 1 end
			
		local Pos = ent:LocalToWorld( ent.PosATGM[ ent._NumATGM ] )

		local Driver = self:GetDriver()

		local projectile = ents.Create( "lvs_dlc_atgm_missile" )
		projectile:SetPos( Pos )
		projectile:SetAngles( ent:GetAngles() )
		projectile:SetParent( ent )
		projectile:Spawn()
		projectile:Activate()
		--projectile:SetTurnSpeed(1)
		projectile:SetAttacker( IsValid( Driver ) and Driver or self )
		projectile:SetEntityFilter( ent:GetCrosshairFilterEnts() )
		projectile:SetModel( "models/rockets/usa/hellfire/hellfire.mdl" )
		projectile:SetDamage(1920)
		projectile:SetRadius(158)
		projectile:SetThrust( 475 )
		projectile:SetSpeed( 475 )
		projectile:SetTurnSpeed( 2 )
		projectile:SetForce(64000)

		ent._ProtonTorpedo = projectile

		ent:SetNextAttack( CurTime() + 0.1 ) -- wait 0.1 second before starting to track
	end
	hellfire.FinishAttack = function( ent )
		if not IsValid( ent._ProtonTorpedo ) then return end

		local projectile = ent._ProtonTorpedo

		projectile:Enable()
		projectile:EmitSound( "crysis2/blackops_heli/rocket_fire_medium.wav", 125 )
		ent:TakeAmmo()

		ent._ProtonTorpedo = nil

		local NewHeat = ent:GetHeat() + 0.75

		ent:SetHeat( NewHeat )
		if ent:GetHeat() >= 1 then
			ent:SetOverheated( true )
		end
	end
	hellfire.OnSelect = function( ent ) ent:EmitSound("physics/metal/weapon_impact_soft3.wav") end
	hellfire.OnOverheat = function( ent ) ent:EmitSound("lvs/overheat.wav") end
	self:AddWeapon( hellfire )

	self:AddGunnerTurret()
end

function ENT:AddGunnerTurret()
end

ENT.EngineSounds = {
	{
		sound = "crysis2/blackops_heli/blackops_helicopter_run_close.wav",
		sound_int = "crysis/vtol/us_amb_vtol_cockpit.wav",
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
		sound = "^crysis2/blackops_heli/blackops_helicopter_rotor.wav",
		sound_int = "crysis/vtol/us_amb_vtol_back.wav",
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

