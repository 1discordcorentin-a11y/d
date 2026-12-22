-- oink.industries
-- lua source: addons/pp_lvs_vehicules_lua/lua/entities/lvs_cod_iw_c12_un/sh_weapons.lua
-- La trace de volume de LVS ignore le monde et peut atteindre une cible
-- derrière la première surface du même pas de simulation.
local function clearPath(start, finish, filter, target)
	local trace = util.TraceLine({start = start, endpos = finish, mask = MASK_SHOT, filter = filter})

	return not trace.StartSolid and not trace.AllSolid and (not trace.Hit or trace.Entity == target)
end

function ENT:AimTurretCannon()
	local trace = self:GetEyeTrace()

	local AimAngles = self:WorldToLocalAngles( (trace.HitPos - self:LocalToWorld( Vector(0,0,100)) ):GetNormalized():Angle() )

	local AimRate = self.TurretTurnRate * FrameTime() 

	self:SetTurretPitch( math.ApproachAngle( self:GetTurretPitch(), AimAngles.p, AimRate ) )	
	self:SetTurretYaw( math.ApproachAngle( self:GetTurretYaw(), AimAngles.y, AimRate ) )
	
	if self:GetIsCarried() then
		self:SetPoseParameter("cannon_aim_pitch", 0 )
		self:SetPoseParameter("cannon_aim_yaw",  0 )

		return
	end	
	
	self:SetPoseParameter("cannon_aim_pitch", -self:GetTurretPitch() )
	self:SetPoseParameter("cannon_aim_yaw", self:GetTurretYaw() )
end

function ENT:AimTurretMinigun()
	local trace = self:GetEyeTrace()

	local AimAngles = self:WorldToLocalAngles( (trace.HitPos - self:LocalToWorld( Vector(0,0,100)) ):GetNormalized():Angle() )

	local AimRate = self.TurretTurnRate * FrameTime() 

	self:SetTurretPitch( math.ApproachAngle( self:GetTurretPitch(), AimAngles.p, AimRate ) )

	if self:GetIsCarried() then
		self:SetPoseParameter("mg_aim_pitch", 0 )

		return
	end	
	
	self:SetPoseParameter("mg_aim_pitch", -self:GetTurretPitch() )
end

function ENT:AimBody()
end

function ENT:WeaponsInRange()
	local Forward = self:GetForward()
	local AimForward = self:GetAimVector()

	return self:AngleBetweenNormal( Forward, AimForward ) < 45
end

function ENT:InitWeapons()
	local weapon = {}
	weapon.Icon = Material("lvs/weapons/hmg.png")
	weapon.Ammo = 80
	weapon.Delay = 0.84
	weapon.HeatRateUp = 0.1
	weapon.HeatRateDown = 0.1
	weapon.OnOverheat = function( ent )
	end
	weapon.Attack = function( ent )
		if not ent:WeaponsInRange() then return true end
		local base = ent:GetVehicle()
		if base:GetIsCarried() then return true end
		if not IsValid( base ) then return end
		

		local ID1 = base:LookupAttachment( "tag_eye" )
		local Muzzle1 = base:GetAttachment( ID1 )

		if not Muzzle1 then return end

		local bullet = {}
		bullet.Src 	= Muzzle1.Pos
		bullet.Dir 	= ent:WeaponsInRange() and (ent:GetEyeTrace().HitPos - Muzzle1.Pos):GetNormalized() or Muzzle1.Pos
		bullet.Spread 	= Vector(0.02,0.02,0.02)
		bullet.TracerName = "lvs_tracer_yellow"
		bullet.Force	= 18300
		bullet.HullSize 	= 0
		bullet.Damage	= 485
		bullet.Callback = function(_, tr, dmginfo)
			if IsValid(tr.Entity) and (tr.Entity:IsPlayer() or tr.Entity:IsNPC() or tr.Entity:IsNextBot()) then
				dmginfo:SetDamage(126)
			end
		end
		bullet.Velocity = 13000
		bullet.SplashDamage = 77
		bullet.SplashDamageRadius = 104
		bullet.SplashDamageEffect = "lvs_cod_iw_impact_explosive_sm"
		bullet.SplashDamageType = DMG_BLAST
		bullet.Attacker 	= ent:GetDriver()
		ent:LVSFireBullet( bullet )

		local effectdata = EffectData()
		effectdata:SetOrigin( Muzzle1.Pos )
		effectdata:SetNormal( Muzzle1.Ang:Forward() )
		effectdata:SetEntity( ent )
		util.Effect( "lvs_muzzle", effectdata )

		ent:TakeAmmo()

		ent.SNDCannon:PlayOnce()
	end
	weapon.OnThink = function( ent, active )
		ent:AimTurretCannon()
	end
	self:AddWeapon( weapon )
	
	local weapon = {}
	weapon.Icon = Material("lvs/weapons/hmg.png")
	weapon.Ammo = 480
	weapon.Delay = 0.091
	weapon.HeatRateUp = 0.1
	weapon.HeatRateDown = 0.1
	weapon.OnOverheat = function( ent )
	end
	weapon.Attack = function( ent )
		local base = ent:GetVehicle()
		if not IsValid(base) or base:GetIsCarried() then return true end

		local ID1 = base:LookupAttachment( "minigun_muzzle" )
		local Muzzle = base:GetAttachment( ID1 )

		if not Muzzle then return end
		local origin, filter = Muzzle.Pos, base:GetCrosshairFilterEnts()
		if not clearPath(base:WorldSpaceCenter(), origin, filter) then return true end
		
		self.barrelSpinAddl = 30

		local bullet = {}
		bullet.Src 	= Muzzle.Pos
		bullet.Dir 	= Muzzle.Ang:Forward()
		bullet.Spread 	= Vector(0.015,0.015,0.015)
		bullet.TracerName = "lvs_tracer_yellow_small"
		bullet.Force	= 3150
		bullet.HullSize 	= 0
		bullet.Damage	= 43
		bullet.Velocity = 15000
		bullet.Callback = function(_, hit, damage)
			if not clearPath(origin, hit.HitPos, filter, hit.Entity) then
				-- LVS appelle encore DispatchTraceAttack après le rappel.
				-- Ne jamais le distribuer à la cible derrière la paroi, même à zéro.
				hit.Entity = game.GetWorld()
				damage:SetDamageType(DMG_PREVENT_PHYSICS_FORCE)
				damage:SetDamage(0)
				damage:SetDamageForce(vector_origin)
			end
		end
		bullet.Attacker 	= ent:GetDriver()
		ent:LVSFireBullet( bullet )

		local effectdata = EffectData()
		effectdata:SetOrigin( Muzzle.Pos )
		effectdata:SetNormal( Muzzle.Ang:Forward() )
		effectdata:SetEntity( ent )
		util.Effect( "lvs_muzzle", effectdata )

		ent:TakeAmmo()
		
		base:RefreshMinigunLoop()
	end
	weapon.FinishAttack = function( ent )
		local base = ent:GetVehicle()
		if IsValid( base ) then base:StopMinigunLoop() end
	end
	weapon.HudPaint = function( ent, X, Y, ply )
		local base = self:GetVehicle()
		if not IsValid( base ) then return end

		local Pos2D = base:TraceTurretMGF().HitPos:ToScreen()
		base:PaintCrosshairCenter( Pos2D, Col)
		base:LVSPaintHitMarker( Pos2D )	
	end
	weapon.OnThink = function( ent, active )
		ent:AimTurretMinigun()
		self.barrelSpinAddl = self.barrelSpinAddl and (self.barrelSpinAddl - self.barrelSpinAddl * FrameTime() * 5) or 0
		self.barrelSpinl = self.barrelSpinl and (self.barrelSpinl + self.barrelSpinAddl) or 0
		self:ManipulateBoneAngles( self:LookupBone( "j_weapon_rotate_le" ), Angle(0,0,self.barrelSpinl) ) 
	end
	self:AddWeapon( weapon )
	
	local weapon = {}
	weapon.Icon = Material("lvs/weapons/hmg.png")
	weapon.Ammo = 36
	weapon.Delay = 4.2
	weapon.HeatRateUp = 0
	weapon.HeatRateDown = 0.2
	weapon.OnOverheat = function( ent )
	end
	weapon.Attack = function( ent )
		local Driver = ent:GetDriver()
		local selected = ent:GetSelectedWeapon()
		for i = 1, 6 do
			timer.Simple( (i / 5) * 0.75, function()
				if not IsValid(ent) or ent:GetSelectedWeapon() ~= selected or ent:IsDestroyed() then return end
				if ent:GetIsCarried() then return true end

				if ent:GetAmmo() <= 0 then ent:SetHeat( 1 ) return end
	
				ent:TakeAmmo()

				local ID = ent:LookupAttachment( "rocket_muzzle" )
				local Muzzle = ent:GetAttachment( ID )

				if not Muzzle then return end

				local Pos = Muzzle.Pos
				local Dir = Muzzle.Ang:Forward()

				local projectile = ents.Create( "lvs_cod_iw_missile_c12" )
				projectile:SetPos( Pos )
				projectile:SetAngles( Dir:Angle() )
				projectile:SetParent( ent )
				projectile:Spawn()
				projectile:Activate()
				projectile.GetTarget = function( missile ) return missile end
				projectile.GetTargetPos = function( missile )
					return missile:LocalToWorld( Vector(100,0,0) + VectorRand() * math.random(-10,10) )
				end
				projectile:SetAttacker( IsValid( Driver ) and Driver or self )
				projectile:SetEntityFilter( ent:GetCrosshairFilterEnts() )
				projectile:SetDamage(245)
				projectile:SetRadius(99)
				projectile:SetModel( "models/cod_iw/c12_missile/projectile_c12rocket.mdl" )
				projectile:Enable()
				projectile:EmitSound( "LVS.C12_MISSILE_FIRE" )
				
			end)
		end

		ent:SetHeat( 1 )
		ent:SetOverheated( true )
	end
	weapon.HudPaint = function( ent, X, Y, ply )
		local base = self:GetVehicle()
		if not IsValid( base ) then return end

		local Pos2D = base:TraceTurretMGF().HitPos:ToScreen()
		base:PaintCrosshairCenter( Pos2D, Col)
		base:LVSPaintHitMarker( Pos2D )	
	end
	weapon.OnThink = function( ent, active )
		ent:AimTurretMinigun()
		self.barrelSpinAddl = self.barrelSpinAddl and (self.barrelSpinAddl - self.barrelSpinAddl * FrameTime() * 5) or 0
		self.barrelSpinl = self.barrelSpinl and (self.barrelSpinl + self.barrelSpinAddl) or 0
		self:ManipulateBoneAngles( self:LookupBone( "j_weapon_rotate_le" ), Angle(0,0,self.barrelSpinl) ) 
	end
	self:AddWeapon( weapon )
end

function ENT:TraceTurretMGF()
	local ID = self:LookupAttachment( "minigun_muzzle" )
	local MuzzleMG = self:GetAttachment( ID )

	if not MuzzleMG then return end

	local dir = MuzzleMG.Ang:Forward()
	local pos = MuzzleMG.Pos

	local trace = util.TraceLine( {
		start = pos,
		endpos = (pos + dir * 50000),
		filter = self:GetCrosshairFilterEnts(),
		mask = MASK_SHOT,
	} )

	return trace
end

function ENT:TraceTurretCAN()
	local ID = self:LookupAttachment( "tag_eye" )
	local MuzzleMG = self:GetAttachment( ID )

	if not MuzzleMG then return end

	local dir = MuzzleMG.Ang:Forward()
	local pos = MuzzleMG.Pos

	local trace = util.TraceLine( {
		start = pos,
		endpos = (pos + dir * 50000),
		filter = self:GetCrosshairFilterEnts(),
		mask = MASK_SHOT,
	} )

	return trace
end

