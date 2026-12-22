-- oink.industries
-- lua source: addons/pp_lvs_vehicules_lua/lua/entities/lvs_c1_vtol_cargo_h/shared.lua

ENT.Base = "lvs_dlc_vtol_base"

ENT.PrintName = "MV-24T King Fisher · Véhicules"
ENT.Author = "DarkLord20172002"
ENT.Information = "Transport lourd de véhicules à décollage vertical"
ENT.Category = "[LVS] Humains"
ENT.VehicleCategory = "Humains"
ENT.PPLVSVehicle = true
ENT.PPLVSLiveries = true


ENT.Spawnable			= true
ENT.AdminSpawnable		= false

ENT.MDL = "models/crysis/usa/vtol/crysis_vtol_cargo.mdl"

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

ENT.DSArmorIgnoreForce = 650
if SERVER then include("pp_lvs_vehicules/sv_infantry.lua") end
ENT.DSArmorIgnoreDamageType = DMG_SONIC + DMG_ENERGYBEAM + DMG_BURN
ENT.DSArmorDamageReductionType = DMG_BULLET + DMG_BUCKSHOT + DMG_CLUB
ENT.DSArmorDamageReduction = 0.11
ENT.MaxHealth = 7900

ENT.AutomaticFrameAdvance = true

function ENT:OnSetupDataTables()
	self:AddDT( "Bool", "LightsEnabled" )
	self:AddDT( "Bool", "ProjectorActive" )
	self:AddDT( "Bool", "UseHighExplosive" )
	self:AddDT( "Entity", "GunnerSeat" )
	self:AddDT( "Entity", "HeldEntity" )
end

function ENT:InitWeapons()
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
	
	local weapon = {}
	weapon.Icon = Material("lvs/weapons/dropship_grabber.png")
	weapon.Ammo = -1
	weapon.Delay = 1
	weapon.HeatRateUp = 10
	weapon.HeatRateDown = 1
	weapon.StartAttack = function( ent )
		ent:ToggleGrabber()
	end
	self:AddWeapon( weapon )

	self:AddGunnerTurret()
end

function ENT:AddGunnerTurret()
	local minigun = {}
	minigun.Ammo = 1650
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
		bullet.Force	= 3600
		bullet.Force1km	= 2150
		bullet.HullSize 	= 1
		bullet.Damage	= 23
		bullet.Velocity = 30000
		bullet.SplashDamage = 4
		bullet.SplashDamageRadius = 43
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

function ENT:ResetFilters()
	-- clear the filters, so they can be rebuild
	self.CrosshairFilterEnts = nil
end

function ENT:BuildFilter()
	if not istable( self.CrosshairFilterEnts ) then
		self:GetCrosshairFilterEnts()
	end

	local HeldEnt = self:GetHeldEntity()

	if not IsValid( HeldEnt ) then return end

	if HeldEnt.GetCrosshairFilterEnts then
		for _, ent in pairs( HeldEnt:GetCrosshairFilterEnts() ) do
			table.insert( self.CrosshairFilterEnts, ent )
		end
	else
		table.insert( self.CrosshairFilterEnts , HeldEnt )
	end
end

sound.Add( {
	name = "LVS.LAAT.GRABBER",
	channel = CHAN_ITEM,
	volume = 1.0,
	level = 90,
	pitch = 100,
	sound = "lvs/vehicles/laat/door_large_open.wav"
} )

sound.Add( {
	name = "LVS.LAAT.GRABBER_CANTDROP",
	channel = CHAN_ITEM,
	volume = 1.0,
	level = 90,
	pitch = 100,
	sound = "buttons/button8.wav"
} )

