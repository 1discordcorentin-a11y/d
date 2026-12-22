-- oink.industries
-- lua source: addons/pp_lvs_vehicules_lua/lua/entities/lvs_c3_vtol_mp_agl/shared.lua

ENT.Base = "lvs_dlc_vtol_base"

ENT.PrintName = "MV-24C Hunter"
ENT.Author = "DarkLord20172002"
ENT.Information = "Appareil léger d’assaut et de transport de troupes à décollage vertical"
ENT.Category = "[LVS] Humains"
ENT.VehicleCategory = "Humains"
ENT.PPLVSVehicle = true
ENT.PPLVSLiveries = true


ENT.Spawnable			= true
ENT.AdminSpawnable		= false

ENT.MDL = "models/crysis/usa/vtol/crysis3_vtol_mp.mdl"

ENT.AITEAM = 2

ENT.MaxVelocity = 2100
ENT.MaxThrust = 2100

ENT.MaxPitch = 60

ENT.ThrustVtol = 50
ENT.ThrustRateVtol = 1

ENT.ThrottleRateUp = 0.4
ENT.ThrottleRateDown = 0.4

ENT.TurnRatePitch = 0.8
ENT.TurnRateYaw = 0.8
ENT.TurnRateRoll = 0.8

ENT.ForceLinearMultiplier = 1

ENT.ForceAngleMultiplier = 1
ENT.ForceAngleDampingMultiplier = 1

ENT.DSArmorIgnoreForce = 620
if SERVER then include("pp_lvs_vehicules/sv_infantry.lua") end
ENT.DSArmorIgnoreDamageType = DMG_SONIC + DMG_ENERGYBEAM + DMG_BURN
ENT.DSArmorDamageReductionType = DMG_BULLET + DMG_BUCKSHOT + DMG_CLUB
ENT.DSArmorDamageReduction = 0.14
ENT.MaxHealth = 6200

ENT.AutomaticFrameAdvance = true

function ENT:OnSetupDataTables()
	self:AddDT( "Bool", "LightsEnabled" )
	self:AddDT( "Bool", "ProjectorActive" )
	self:AddDT( "Bool", "DoorBack" )
	self:AddDT( "Entity", "GunnerSeat" )
	self:AddDT( "Entity", "GunnerSeatL" )
	self:AddDT( "Entity", "GunnerSeatR" )
	
end

function ENT:InitWeapons()
	local at_gun = {}
	at_gun.Icon = Material("lvs/weapons/gau_21_pod.png")
	at_gun.Ammo = 940
	at_gun.Delay = 0.112
	at_gun.HeatRateUp = 0.18
	at_gun.HeatRateDown = 0.36
	at_gun.Attack = function( ent )
		local base = ent:GetVehicle()
		if not IsValid( base ) then return end	
		
		local bullet = {}
		bullet.Src 	= ent:LocalToWorld( Vector(113.56,-33.35,12.63) )
		bullet.Dir 	= ent:LocalToWorldAngles( Angle(0,0.15,0) ):Forward()
		bullet.Spread 	= Vector(0.01,0.01,0)
		bullet.TracerName = "lvs_tracer_orange"
		bullet.Force	= 7800
		bullet.Force1km	= 5200
		bullet.HullSize 	= 1
		bullet.Damage	= 78
		bullet.Velocity = 30000
		bullet.SplashDamage = 13
		bullet.SplashDamageRadius = 60
		bullet.EnableBallistics = false
		bullet.Attacker 	= ent:GetDriver()
		ent:LVSFireBullet( bullet )

		local effectdata = EffectData()
		effectdata:SetOrigin( ent:LocalToWorld( Vector(113.56,-33.35,12.63) ) )
		effectdata:SetNormal( ent:LocalToWorldAngles( Angle(0,0,0) ):Forward() )
		effectdata:SetEntity( ent )
		util.Effect( "lvs_muzzle", effectdata )

		ent:TakeAmmo( 1 )
		
		self.SNDMAtGun:Play()
	end
	at_gun.StartAttack = function( ent ) end
	at_gun.FinishAttack = function( ent )
		self.SNDMAtGun:Stop()
	end
	at_gun.HudPaint = function( ent, X, Y, ply ) end
	at_gun.OnThink = function( ent ) end
	at_gun.OnSelect = function( ent ) end
	at_gun.OnDeselect = function( ent ) end
	at_gun.OnOverheat = function( ent ) ent:EmitSound("lvs/overheat.wav") end
	self:AddWeapon( at_gun )
	
	local missile = {}
	missile.Icon = Material("lvs/weapons/missile.png")
	missile.Ammo = 8
	missile.Delay = 2.1
	missile.HeatRateUp = 0
	missile.HeatRateDown = 0
	missile.Attack = function( ent )
		local base = ent:GetVehicle()
		if not IsValid( base ) then return end	

		base.FireLeft = not base.FireLeft

		local Driver = ent:GetDriver()
		local Target = ent:GetEyeTrace().HitPos

		local projectile = ents.Create( "lvs_dlc_atgm_missile" )
		projectile:SetPos( ent:LocalToWorld( Vector(115,42 * (self.FireLeft and 1 or -1),-8) ) )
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
		projectile:SetDamage(1190)
		projectile:SetRadius(138)
		projectile:Enable()

		ent:EmitSound( "crysis/vtol/us_vtol_missile_fire.wav" )

		ent:TakeAmmo()
	end
	self:AddWeapon( missile )
	
	local light = {}
	light.Icon = Material("lvs/weapons/light.png")
	light.UseableByAI = false
	light.Ammo = -1
	light.Delay = 0
	light.HeatRateUp = 0
	light.HeatRateDown = 1
	light.StartAttack = function( ent )
		if not ent.SetLightsEnabled then return end

		if ent:GetAI() then return end

		ent:SetLightsEnabled( not ent:GetLightsEnabled() )
		ent:EmitSound( "items/flashlight1.wav", 75, 105 )
	end
	self:AddWeapon( light )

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

	self:AddGunnerTurret()
end

function ENT:AddGunnerTurret()
	local minigun = {}
	minigun.Ammo = 1400
	minigun.Delay = 0.052
	minigun.HeatRateUp = 0.15
	minigun.HeatRateDown = 0.30
	minigun.Icon = Material("lvs/weapons/gau12.png")
	minigun.Attack = function( ent )
		local base = ent:GetVehicle()
		if not IsValid( base ) then return end

		local ID = base:LookupAttachment( "muzzle" )
		local Muzzle = base:GetAttachment( ID )
		if not Muzzle then return end

		local bullet = {}
		bullet.Src 	= Muzzle.Pos
		bullet.Dir 	= Muzzle.Ang:Forward()
		bullet.Force	= 3250
		bullet.Force1km	= 2000
		bullet.HullSize 	= 1
		bullet.Damage	= 22
		bullet.Velocity = 30000
		bullet.SplashDamage = 4
		bullet.SplashDamageRadius = 40
		bullet.Spread 	= Vector(0.01,0.01,0)
		bullet.TracerName = "lvs_tracer_orange"
		bullet.EnableBallistics = false
		bullet.Attacker 	= ent:GetDriver()
		ent:LVSFireBullet( bullet )

		local effectdata = EffectData()
		effectdata:SetOrigin( bullet.Src )
		effectdata:SetNormal( bullet.Dir )
		effectdata:SetEntity( ent )
		util.Effect( "lvs_muzzle", effectdata )
					
		local PhysObj = ent:GetPhysicsObject()
		if IsValid( PhysObj ) then
			PhysObj:ApplyForceOffset( -bullet.Dir * 0, bullet.Src )
		end

		ent:TakeAmmo( 1 )
		
		base.barrelSpinAdd = 60
		
		--base:PlayAnimation( "fire_0"..ent._MuzzleID )
		
		if not IsValid( base.TurretSND ) then return end
		base.TurretSND:Play()
	end
	minigun.FinishAttack = function( ent )
		local base = ent:GetVehicle()
		if not IsValid( base ) then return end
					
		if not IsValid( base.TurretSND ) then return end
		base.TurretSND:Stop()
	end
	minigun.OnThink = function( ent, active )
		local base = ent:GetVehicle()
		if not IsValid( base ) then return end

		local pod = base:GetGunnerSeat()
		if not base:GetAI() and (not IsValid( pod ) or not IsValid( pod:GetDriver() )) then return end

		ent:UnlockAimVector()
		local Ang = base:WorldToLocalAngles( ent:GetAimVector():Angle() )
		Ang:Normalize()
	
		local Yaw = math.Clamp( Ang.y,-75,75)
		local Pitch = math.Clamp( Ang.p,-10,60)
	
		self.sm_turret_yaw = self.sm_turret_yaw and math.ApproachAngle( self.sm_turret_yaw, Yaw, 160 * FrameTime() ) or 0
		self.sm_turret_pitch = self.sm_turret_pitch and math.ApproachAngle( self.sm_turret_pitch, Pitch, 160 * FrameTime() ) or 0
	
		self:SetPoseParameter("turret_yaw", self.sm_turret_yaw)
		self:SetPoseParameter("turret_pitch", -self.sm_turret_pitch)
		
		self.barrelSpinAdd = self.barrelSpinAdd and (self.barrelSpinAdd - self.barrelSpinAdd * FrameTime() * 3) or 0
		self.barrelSpin = self.barrelSpin and (self.barrelSpin + self.barrelSpinAdd) or 0
		base:ManipulateBoneAngles( self:LookupBone( "barrel" ), Angle(0,self.barrelSpin,0) )
	end
	minigun.HudPaint = function( ent, X, Y, ply )
		local base = ent:GetVehicle()
		if not IsValid( base ) then return end
		
		local ID = base:LookupAttachment(  "muzzle" )
		local Muzzle = base:GetAttachment( ID )

		if Muzzle then
			local traceTurret = util.TraceLine( {
				start = Muzzle.Pos,
				endpos = Muzzle.Pos + Muzzle.Ang:Forward() * 5000000,
				filter = base:GetCrosshairFilterEnts()
			} )
			local MuzzlePos2D = traceTurret.HitPos:ToScreen() 

			ent:PaintCrosshairOuter( MuzzlePos2D, COLOR_WHITE )
			ent:PaintCrosshairCenter( MuzzlePos2D, COLOR_WHITE )
			ent:LVSPaintHitMarker( MuzzlePos2D )
		end
	end
	minigun.CalcView = function( ent, ply, pos, angles, fov, pod )
		local base = ent:GetVehicle()
		if not IsValid( base ) then return end
		
		local pod = base:GetGunnerSeat()
		
		local ID1 = self:LookupAttachment( "view" )
		local Attachment1 = self:GetAttachment( ID1 )
		
		local view = {}
		view.fov = fov
		view.drawviewer = true
		view.angles = angles	
		view.origin = Attachment1.Pos-(Attachment1.Ang:Forward()*5-Attachment1.Ang:Up()*0-Attachment1.Ang:Right()*-5)
		
		if pod:GetThirdPersonMode() then
			pos = pos + base:GetUp() * 100
		end

		if not pod:GetThirdPersonMode() then	
			view.drawviewer = false	
			return view
		end
	
		return LVS:CalcView( base, ply, pos, angles, fov, pod )
	end
	self:AddWeapon( minigun, 2 )
	
	local optic_off = {}
	optic_off.Icon = Material("lvs/weapons/stealth.png")
	optic_off.Ammo = -1
	optic_off.Delay = 0
	optic_off.HeatRateUp = 0
	optic_off.HeatRateDown = 0
	optic_off.OnSelect = function( ent )
	end
	optic_off.OnThink = function( ent, active )
	end
	optic_off.OnDeselect = function( ent )
	end
	self:AddWeapon( optic_off, 2 )
	
	------------------------------------------------------
	local weapon = {}
	weapon.Icon = Material("lvs/weapons/mg.png")
	weapon.Ammo = 90
	weapon.Delay = 0.68
	weapon.HeatRateUp = 0.25
	weapon.HeatRateDown = 0.3
	weapon.OnOverheat = function( ent ) ent:EmitSound("lvs/overheat.wav") end
	weapon.OnSelect = function( ent ) ent:EmitSound("crysis2/weapons/agl/agl_select.wav") end
	weapon.OnDeselect = function( ent ) ent:EmitSound("crysis2/weapons/agl/agl_deselect.wav") end
	weapon.Attack = function( ent )
		local base = ent:GetVehicle()

		if not IsValid( base ) then return end

		local ID = base:LookupAttachment( "muzzle_agl_r" )

		local Muzzle = base:GetAttachment( ID )

		if not Muzzle then return end

		local bullet = {}
		bullet.Src 	= Muzzle.Pos
		bullet.Dir 	= Muzzle.Ang:Forward()
		bullet.Spread 	= Vector(0.01,0.01,0)
		bullet.TracerName = "lvs_tracer_mk19"
		bullet.EnableBallistics = true
		bullet.Force	= 4500
		bullet.Force1km	= 3300
		bullet.HullSize 	= 1
		bullet.Damage	= 142
		bullet.Callback = function(_, tr, dmginfo)
			if IsValid(tr.Entity) and (tr.Entity:IsPlayer() or tr.Entity:IsNPC() or tr.Entity:IsNextBot()) then
				dmginfo:SetDamage(96)
			end
		end
		bullet.Velocity = 10000
		bullet.SplashDamage = 70
		bullet.SplashDamageRadius = 116
		bullet.SplashDamageEffect = "lvs_bullet_impact_explosive"
		bullet.SplashDamageType = DMG_BLAST
		bullet.Attacker 	= ent:GetDriver()
		ent:LVSFireBullet( bullet )

		local effectdata = EffectData()
		effectdata:SetOrigin( bullet.Src )
		effectdata:SetNormal( bullet.Dir )
		effectdata:SetEntity( ent )
		util.Effect( "lvs_muzzle", effectdata )

		ent:TakeAmmo( 1 )
		
		if not IsValid( base.SND_AGL_R ) then return end
		base.SND_AGL_R:Play()
	end
	weapon.FinishAttack = function( ent )
		local base = ent:GetVehicle()
		if not IsValid( base ) then return end
					
		if not IsValid( base.SND_AGL_R ) then return end
		base.SND_AGL_R:Stop()
		base.SND_AGL_RLast:PlayOnce()
	end
	weapon.OnThink = function( ent, active )
		local base = ent:GetVehicle()
		if not IsValid( base ) then return end
		
		local SelectWeapon = ent:GetSelectedWeapon() ~= 1
		if SelectWeapon then return end

		local pod = base:GetGunnerSeatR()
		if not base:GetAI() and (not IsValid( pod ) or not IsValid( pod:GetDriver() )) then return end
		
		ent:UnlockAimVector()
		local EyeAngles = base:WorldToLocalAngles( ent:GetAimVector():Angle() ) - Angle(0,0,0)
		EyeAngles:RotateAroundAxis( EyeAngles:Up(), 0 )
		EyeAngles.y = EyeAngles.y + 90
		EyeAngles:Normalize()
	
		local Yaw_MGR = math.Clamp( EyeAngles.y,-85,85)
		local Pitch_MGR = math.Clamp( EyeAngles.p,-20,50)
	
		self.sm_mgr_yaw = self.sm_mgr_yaw and math.ApproachAngle( self.sm_mgr_yaw, Yaw_MGR, 160 * FrameTime() ) or 0
		self.sm_mgr_pitch = self.sm_mgr_pitch and math.ApproachAngle( self.sm_mgr_pitch, Pitch_MGR, 160 * FrameTime() ) or 0
	
		self:SetPoseParameter("mgr_yaw", self.sm_mgr_yaw)
		self:SetPoseParameter("mgr_pitch", -self.sm_mgr_pitch)		
	end
	weapon.HudPaint = function( ent, X, Y, ply )
		local base = ent:GetVehicle()
		if not IsValid( base ) then return end
		local ID = base:LookupAttachment(  "muzzle_agl_r" )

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
	weapon.CalcView = function( ent, ply, pos, angles, fov, pod )
		local base = ent:GetVehicle()
		if not IsValid( base ) then return end
		
		local ID = self:LookupAttachment( "view_r" )
		local Attachment = self:GetAttachment( ID )
		
		local view = {}
		view.fov = fov
		view.drawviewer = true
		view.angles = angles
		view.origin = Attachment.Pos-(Attachment.Ang:Forward()*-5-Attachment.Ang:Up()*0-Attachment.Ang:Right()*-10)
		
		if pod:GetThirdPersonMode() then
			pos = pos + base:GetUp() * 100
		end

		if not pod:GetThirdPersonMode() then
	
			view.drawviewer = false
	
			return view
		end
	
		return LVS:CalcView( base, ply, pos, angles, fov, pod )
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
	
	local weapon = {}
	weapon.Icon = Material("lvs/weapons/mg.png")
	weapon.Ammo = 90
	weapon.Delay = 0.68
	weapon.HeatRateUp = 0.25
	weapon.HeatRateDown = 0.3
	weapon.OnOverheat = function( ent ) ent:EmitSound("lvs/overheat.wav") end
	weapon.OnSelect = function( ent ) ent:EmitSound("crysis2/weapons/agl/agl_select.wav") end
	weapon.OnDeselect = function( ent ) ent:EmitSound("crysis2/weapons/agl/agl_deselect.wav") end
	weapon.Attack = function( ent )
		local base = ent:GetVehicle()

		if not IsValid( base ) then return end

		local ID = base:LookupAttachment( "muzzle_agl_l" )

		local Muzzle = base:GetAttachment( ID )

		if not Muzzle then return end

		local bullet = {}
		bullet.Src 	= Muzzle.Pos
		bullet.Dir 	= Muzzle.Ang:Forward()
		bullet.Spread 	= Vector(0.01,0.01,0)
		bullet.TracerName = "lvs_tracer_mk19"
		bullet.EnableBallistics = true
		bullet.Force	= 4500
		bullet.Force1km	= 3300
		bullet.HullSize 	= 1
		bullet.Damage	= 142
		bullet.Callback = function(_, tr, dmginfo)
			if IsValid(tr.Entity) and (tr.Entity:IsPlayer() or tr.Entity:IsNPC() or tr.Entity:IsNextBot()) then
				dmginfo:SetDamage(96)
			end
		end
		bullet.Velocity = 10000
		bullet.SplashDamage = 70
		bullet.SplashDamageRadius = 116
		bullet.SplashDamageEffect = "lvs_bullet_impact_explosive"
		bullet.SplashDamageType = DMG_BLAST
		bullet.Attacker 	= ent:GetDriver()
		ent:LVSFireBullet( bullet )

		local effectdata = EffectData()
		effectdata:SetOrigin( bullet.Src )
		effectdata:SetNormal( bullet.Dir )
		effectdata:SetEntity( ent )
		util.Effect( "lvs_muzzle", effectdata )

		ent:TakeAmmo( 1 )
		
		if not IsValid( base.SND_AGL_L ) then return end
		base.SND_AGL_L:Play()
	end
	weapon.FinishAttack = function( ent )
		local base = ent:GetVehicle()
		if not IsValid( base ) then return end
					
		if not IsValid( base.SND_AGL_L ) then return end
		base.SND_AGL_L:Stop()
		base.SND_AGL_LLast:PlayOnce()
	end
	weapon.OnThink = function( ent, active )
		local base = ent:GetVehicle()
		if not IsValid( base ) then return end
		
		local SelectWeapon = ent:GetSelectedWeapon() ~= 1
		if SelectWeapon then return end

		local pod = base:GetGunnerSeatL()
		if not base:GetAI() and (not IsValid( pod ) or not IsValid( pod:GetDriver() )) then return end
		
		ent:UnlockAimVector()
		local EyeAngles = base:WorldToLocalAngles( ent:GetAimVector():Angle() ) - Angle(0,0,0)
		EyeAngles:RotateAroundAxis( EyeAngles:Up(), 0 )
		EyeAngles.y = EyeAngles.y - 90
		EyeAngles:Normalize()
	
		local Yaw_MGL = math.Clamp( EyeAngles.y,-85,85)
		local Pitch_MGL = math.Clamp( EyeAngles.p,-20,50)
	
		self.sm_mgl_yaw = self.sm_mgl_yaw and math.ApproachAngle( self.sm_mgl_yaw, Yaw_MGL, 160 * FrameTime() ) or 0
		self.sm_mgl_pitch = self.sm_mgl_pitch and math.ApproachAngle( self.sm_mgl_pitch, Pitch_MGL, 160 * FrameTime() ) or 0
	
		self:SetPoseParameter("mgl_yaw", self.sm_mgl_yaw)
		self:SetPoseParameter("mgl_pitch", self.sm_mgl_pitch)		
	end
	weapon.HudPaint = function( ent, X, Y, ply )
		local base = ent:GetVehicle()
		if not IsValid( base ) then return end
		local ID = base:LookupAttachment(  "muzzle_agl_l" )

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
	weapon.CalcView = function( ent, ply, pos, angles, fov, pod )
		local base = ent:GetVehicle()
		if not IsValid( base ) then return end
		
		local ID = self:LookupAttachment( "view_l" )
		local Attachment = self:GetAttachment( ID )
		
		local view = {}
		view.fov = fov
		view.drawviewer = true
		view.angles = angles
		view.origin = Attachment.Pos-(Attachment.Ang:Forward()*0-Attachment.Ang:Up()*0-Attachment.Ang:Right()*0)
		
		if pod:GetThirdPersonMode() then
			pos = pos + base:GetUp() * 100
		end

		if not pod:GetThirdPersonMode() then
	
			view.drawviewer = false
	
			return view
		end
	
		return LVS:CalcView( base, ply, pos, angles, fov, pod )
	end
	self:AddWeapon( weapon, 4 )
	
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
	self:AddWeapon( weapon, 4 )
end

ENT.EngineSounds = {
	{
		sound = "crysis/vtol/us_vtol_run_medium.wav",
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
		sound = "^crysis/vtol/us_vtol_run_afterburner.wav",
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
	{
		sound = "^crysis/vtol/us_vtol_run.wav",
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

ENT.PlayerBoneManipulate = {
	[3] = {
		["ValveBiped.Bip01_Pelvis"] = Angle(0,0,0),
		["ValveBiped.Bip01_Head1"] = Angle(0,0,0),
		["ValveBiped.Bip01_Spine1"] = Angle(0,0,0),
		
		["ValveBiped.Bip01_R_Thigh"] = Angle(10,45,0),
		["ValveBiped.Bip01_L_Thigh"] = Angle(-10,45,0),

		["ValveBiped.Bip01_R_Calf"] = Angle(0,15,0),
		["ValveBiped.Bip01_L_Calf"] = Angle(0,15,0),
		
		["ValveBiped.Bip01_R_Foot"] = Angle(0,0,0),
		["ValveBiped.Bip01_L_Foot"] = Angle(0,0,0),
	},
	[4] = {
		["ValveBiped.Bip01_Pelvis"] = Angle(0,0,0),
		["ValveBiped.Bip01_Head1"] = Angle(0,0,0),
		["ValveBiped.Bip01_Spine1"] = Angle(0,0,0),
		
		["ValveBiped.Bip01_R_Thigh"] = Angle(10,45,0),
		["ValveBiped.Bip01_L_Thigh"] = Angle(-10,45,0),

		["ValveBiped.Bip01_R_Calf"] = Angle(0,15,0),
		["ValveBiped.Bip01_L_Calf"] = Angle(0,15,0),
		
		["ValveBiped.Bip01_R_Foot"] = Angle(0,0,0),
		["ValveBiped.Bip01_L_Foot"] = Angle(0,0,0),
	},
	[5] = {
		["ValveBiped.Bip01_Pelvis"] = Angle(0,0,0),
		["ValveBiped.Bip01_Head1"] = Angle(0,0,0),
		["ValveBiped.Bip01_Spine1"] = Angle(0,5,0),
		
		["ValveBiped.Bip01_R_Thigh"] = Angle(10,90,0),
		["ValveBiped.Bip01_L_Thigh"] = Angle(-10,90,0),

		["ValveBiped.Bip01_R_Calf"] = Angle(0,-90,0),
		["ValveBiped.Bip01_L_Calf"] = Angle(0,-90,0),
		
		["ValveBiped.Bip01_R_Foot"] = Angle(-20,10,0),
		["ValveBiped.Bip01_L_Foot"] = Angle(20,10,0),
	},
	[6] = {
		["ValveBiped.Bip01_Pelvis"] = Angle(0,0,0),
		["ValveBiped.Bip01_Head1"] = Angle(0,0,0),
		["ValveBiped.Bip01_Spine1"] = Angle(0,5,0),
		
		["ValveBiped.Bip01_R_Thigh"] = Angle(10,90,0),
		["ValveBiped.Bip01_L_Thigh"] = Angle(-10,90,0),

		["ValveBiped.Bip01_R_Calf"] = Angle(0,-90,0),
		["ValveBiped.Bip01_L_Calf"] = Angle(0,-90,0),
		
		["ValveBiped.Bip01_R_Foot"] = Angle(-20,10,0),
		["ValveBiped.Bip01_L_Foot"] = Angle(20,10,0),
	},
	[7] = {
		["ValveBiped.Bip01_Pelvis"] = Angle(0,0,0),
		["ValveBiped.Bip01_Head1"] = Angle(0,0,0),
		["ValveBiped.Bip01_Spine1"] = Angle(0,5,0),
		
		["ValveBiped.Bip01_R_Thigh"] = Angle(10,90,0),
		["ValveBiped.Bip01_L_Thigh"] = Angle(-10,90,0),

		["ValveBiped.Bip01_R_Calf"] = Angle(0,-90,0),
		["ValveBiped.Bip01_L_Calf"] = Angle(0,-90,0),
		
		["ValveBiped.Bip01_R_Foot"] = Angle(-20,10,0),
		["ValveBiped.Bip01_L_Foot"] = Angle(20,10,0),
	},
	[8] = {
		["ValveBiped.Bip01_Pelvis"] = Angle(0,0,0),
		["ValveBiped.Bip01_Head1"] = Angle(0,0,0),
		["ValveBiped.Bip01_Spine1"] = Angle(0,5,0),
		
		["ValveBiped.Bip01_R_Thigh"] = Angle(10,90,0),
		["ValveBiped.Bip01_L_Thigh"] = Angle(-10,90,0),

		["ValveBiped.Bip01_R_Calf"] = Angle(0,-90,0),
		["ValveBiped.Bip01_L_Calf"] = Angle(0,-90,0),
		
		["ValveBiped.Bip01_R_Foot"] = Angle(-20,10,0),
		["ValveBiped.Bip01_L_Foot"] = Angle(20,10,0),
	},
	[9] = {
		["ValveBiped.Bip01_Pelvis"] = Angle(0,0,0),
		["ValveBiped.Bip01_Head1"] = Angle(0,0,0),
		["ValveBiped.Bip01_Spine1"] = Angle(0,5,0),
		
		["ValveBiped.Bip01_R_Thigh"] = Angle(10,90,0),
		["ValveBiped.Bip01_L_Thigh"] = Angle(-10,90,0),

		["ValveBiped.Bip01_R_Calf"] = Angle(0,-90,0),
		["ValveBiped.Bip01_L_Calf"] = Angle(0,-90,0),
		
		["ValveBiped.Bip01_R_Foot"] = Angle(-20,10,0),
		["ValveBiped.Bip01_L_Foot"] = Angle(20,10,0),
	},
	[10] = {
		["ValveBiped.Bip01_Pelvis"] = Angle(0,0,0),
		["ValveBiped.Bip01_Head1"] = Angle(0,0,0),
		["ValveBiped.Bip01_Spine1"] = Angle(0,5,0),
		
		["ValveBiped.Bip01_R_Thigh"] = Angle(10,90,0),
		["ValveBiped.Bip01_L_Thigh"] = Angle(-10,90,0),

		["ValveBiped.Bip01_R_Calf"] = Angle(0,-90,0),
		["ValveBiped.Bip01_L_Calf"] = Angle(0,-90,0),
		
		["ValveBiped.Bip01_R_Foot"] = Angle(-20,10,0),
		["ValveBiped.Bip01_L_Foot"] = Angle(20,10,0),
	},
	[11] = {
		["ValveBiped.Bip01_Pelvis"] = Angle(0,0,0),
		["ValveBiped.Bip01_Head1"] = Angle(0,0,0),
		["ValveBiped.Bip01_Spine1"] = Angle(0,5,0),
		
		["ValveBiped.Bip01_R_Thigh"] = Angle(10,90,0),
		["ValveBiped.Bip01_L_Thigh"] = Angle(-10,90,0),

		["ValveBiped.Bip01_R_Calf"] = Angle(0,-90,0),
		["ValveBiped.Bip01_L_Calf"] = Angle(0,-90,0),
		
		["ValveBiped.Bip01_R_Foot"] = Angle(-20,10,0),
		["ValveBiped.Bip01_L_Foot"] = Angle(20,10,0),
	},
	[12] = {
		["ValveBiped.Bip01_Pelvis"] = Angle(0,0,0),
		["ValveBiped.Bip01_Head1"] = Angle(0,0,0),
		["ValveBiped.Bip01_Spine1"] = Angle(0,5,0),
		
		["ValveBiped.Bip01_R_Thigh"] = Angle(10,90,0),
		["ValveBiped.Bip01_L_Thigh"] = Angle(-10,90,0),

		["ValveBiped.Bip01_R_Calf"] = Angle(0,-90,0),
		["ValveBiped.Bip01_L_Calf"] = Angle(0,-90,0),
		
		["ValveBiped.Bip01_R_Foot"] = Angle(-20,10,0),
		["ValveBiped.Bip01_L_Foot"] = Angle(20,10,0),
	},
	[13] = {
		["ValveBiped.Bip01_Pelvis"] = Angle(0,0,0),
		["ValveBiped.Bip01_Head1"] = Angle(0,0,0),
		["ValveBiped.Bip01_Spine1"] = Angle(0,5,0),
		
		["ValveBiped.Bip01_R_Thigh"] = Angle(10,90,0),
		["ValveBiped.Bip01_L_Thigh"] = Angle(-10,90,0),

		["ValveBiped.Bip01_R_Calf"] = Angle(0,-90,0),
		["ValveBiped.Bip01_L_Calf"] = Angle(0,-90,0),
		
		["ValveBiped.Bip01_R_Foot"] = Angle(-20,10,0),
		["ValveBiped.Bip01_L_Foot"] = Angle(20,10,0),
	},
	[14] = {
		["ValveBiped.Bip01_Pelvis"] = Angle(0,0,0),
		["ValveBiped.Bip01_Head1"] = Angle(0,0,0),
		["ValveBiped.Bip01_Spine1"] = Angle(0,5,0),
		
		["ValveBiped.Bip01_R_Thigh"] = Angle(10,90,0),
		["ValveBiped.Bip01_L_Thigh"] = Angle(-10,90,0),

		["ValveBiped.Bip01_R_Calf"] = Angle(0,-90,0),
		["ValveBiped.Bip01_L_Calf"] = Angle(0,-90,0),
		
		["ValveBiped.Bip01_R_Foot"] = Angle(-20,10,0),
		["ValveBiped.Bip01_L_Foot"] = Angle(20,10,0),
	},
}

