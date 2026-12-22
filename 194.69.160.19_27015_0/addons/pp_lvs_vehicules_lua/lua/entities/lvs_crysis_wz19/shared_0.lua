-- oink.industries
-- lua source: addons/pp_lvs_vehicules_lua/lua/entities/lvs_crysis_wz19/shared.lua

ENT.Base = "lvs_dlc_helicopter"

ENT.PrintName = "WZ-19"
ENT.Author = "DarkLord20172002"
ENT.Information = ""
ENT.Category = "[LVS] Humains"
ENT.VehicleCategory = "Humains"
ENT.PPLVSVehicle = true
ENT.PPLVSLiveries = true


ENT.Spawnable			= true
ENT.AdminSpawnable		= false

ENT.MDL = "models/crysis/asian_heli/asian_heli.mdl"
ENT.GibModels = {
	"models/crysis/asian_heli/dmg/asian_helicopter_destroyed.mdl",
	"models/crysis/asian_heli/debris/debris_01.mdl",
	"models/crysis/asian_heli/debris/debris_02.mdl",
	"models/crysis/asian_heli/debris/debris_03.mdl",
}

ENT.AITEAM = 2

ENT.MaxHealth = 5400
ENT.DSArmorIgnoreForce = 380
if SERVER then include("pp_lvs_vehicules/sv_infantry.lua") end
ENT.DSArmorIgnoreDamageType = DMG_SONIC + DMG_ENERGYBEAM
ENT.DSArmorDamageReductionType = DMG_BULLET + DMG_BUCKSHOT + DMG_CLUB
ENT.DSArmorDamageReduction = 0.175

ENT.MaxVelocity = 2000

ENT.ThrustUp = 0.96
ENT.ThrustDown = 0.96
ENT.ThrustRate = 1

ENT.ThrottleRateUp = 0.1
ENT.ThrottleRateDown = 0.1

ENT.TurnRatePitch = 1
ENT.TurnRateYaw = 1
ENT.TurnRateRoll = 0.7

ENT.GravityTurnRateYaw = 2

ENT.ForceLinearDampingMultiplier = 1.0

ENT.ForceAngleMultiplier = 2
ENT.ForceAngleDampingMultiplier = 1

ENT.PlayerBoneManipulate = {
	[3] = {
		["ValveBiped.Bip01_Pelvis"] = Angle(0,0,0),
		["ValveBiped.Bip01_Head1"] = Angle(0,0,0),
		["ValveBiped.Bip01_Spine1"] = Angle(0,0,0),
		
		["ValveBiped.Bip01_R_Thigh"] = Angle(0,-10,0),
		["ValveBiped.Bip01_L_Thigh"] = Angle(0,-10,0),

		["ValveBiped.Bip01_R_Calf"] = Angle(0,10,0),
		["ValveBiped.Bip01_L_Calf"] = Angle(0,10,0),
		
		["ValveBiped.Bip01_R_Foot"] = Angle(0,10,0),
		["ValveBiped.Bip01_L_Foot"] = Angle(0,10,0),
	},
	[4] = {
		["ValveBiped.Bip01_Pelvis"] = Angle(0,0,0),
		["ValveBiped.Bip01_Head1"] = Angle(0,0,0),
		["ValveBiped.Bip01_Spine1"] = Angle(0,0,0),
		
		["ValveBiped.Bip01_R_Thigh"] = Angle(0,-10,0),
		["ValveBiped.Bip01_L_Thigh"] = Angle(0,-10,0),

		["ValveBiped.Bip01_R_Calf"] = Angle(0,10,0),
		["ValveBiped.Bip01_L_Calf"] = Angle(0,10,0),
		
		["ValveBiped.Bip01_R_Foot"] = Angle(0,10,0),
		["ValveBiped.Bip01_L_Foot"] = Angle(0,10,0),
	},
	[5] = {
		["ValveBiped.Bip01_Pelvis"] = Angle(0,0,0),
		["ValveBiped.Bip01_Head1"] = Angle(0,0,0),
		["ValveBiped.Bip01_Spine1"] = Angle(0,0,0),
		
		["ValveBiped.Bip01_R_Thigh"] = Angle(0,-10,0),
		["ValveBiped.Bip01_L_Thigh"] = Angle(0,-10,0),

		["ValveBiped.Bip01_R_Calf"] = Angle(0,10,0),
		["ValveBiped.Bip01_L_Calf"] = Angle(0,10,0),
		
		["ValveBiped.Bip01_R_Foot"] = Angle(0,10,0),
		["ValveBiped.Bip01_L_Foot"] = Angle(0,10,0),
	},
	[6] = {
		["ValveBiped.Bip01_Pelvis"] = Angle(0,0,0),
		["ValveBiped.Bip01_Head1"] = Angle(0,0,0),
		["ValveBiped.Bip01_Spine1"] = Angle(0,0,0),
		
		["ValveBiped.Bip01_R_Thigh"] = Angle(0,-10,0),
		["ValveBiped.Bip01_L_Thigh"] = Angle(0,-10,0),

		["ValveBiped.Bip01_R_Calf"] = Angle(0,10,0),
		["ValveBiped.Bip01_L_Calf"] = Angle(0,10,0),
		
		["ValveBiped.Bip01_R_Foot"] = Angle(0,10,0),
		["ValveBiped.Bip01_L_Foot"] = Angle(0,10,0),
	},
	[7] = {
		["ValveBiped.Bip01_Pelvis"] = Angle(0,0,0),
		["ValveBiped.Bip01_Head1"] = Angle(0,0,0),
		["ValveBiped.Bip01_Spine1"] = Angle(0,0,0),
		
		["ValveBiped.Bip01_R_Thigh"] = Angle(0,-10,0),
		["ValveBiped.Bip01_L_Thigh"] = Angle(0,-10,0),

		["ValveBiped.Bip01_R_Calf"] = Angle(0,10,0),
		["ValveBiped.Bip01_L_Calf"] = Angle(0,10,0),
		
		["ValveBiped.Bip01_R_Foot"] = Angle(0,10,0),
		["ValveBiped.Bip01_L_Foot"] = Angle(0,10,0),
	},
	[8] = {
		["ValveBiped.Bip01_Pelvis"] = Angle(0,0,0),
		["ValveBiped.Bip01_Head1"] = Angle(0,0,0),
		["ValveBiped.Bip01_Spine1"] = Angle(0,0,0),
		
		["ValveBiped.Bip01_R_Thigh"] = Angle(0,-10,0),
		["ValveBiped.Bip01_L_Thigh"] = Angle(0,-10,0),

		["ValveBiped.Bip01_R_Calf"] = Angle(0,10,0),
		["ValveBiped.Bip01_L_Calf"] = Angle(0,10,0),
		
		["ValveBiped.Bip01_R_Foot"] = Angle(0,10,0),
		["ValveBiped.Bip01_L_Foot"] = Angle(0,10,0),
	},
}

function ENT:OnSetupDataTables()
	self:AddDT( "Entity", "GunnerSeat" )
	self:AddDT( "Bool", "DoorSide" )
	self:AddDT( "Bool", "LightsEnabled" )
end

function ENT:InitWeapons()
	self.PosTPMissile= {
		Vector(-23,56,18), Vector(-23,-56,18),
		Vector(-23,79,13), Vector(-23,-79,13),
	}
	self.DirTPMissile= { 0.2, -0.2, -0.2, 0.2, 0.2, -0.2, -0.2, 0.2 }

	local m260 = {}
	m260.Icon = Material("lvs/weapons/hydra_x7.png")
	m260.UseableByAI = false
	m260.Ammo = 20
	m260.Delay = 0.43
	m260.HeatRateUp = 0
	m260.HeatRateDown = 0
	m260.Attack = function( ent )	
		if not ent.PosTPMissile or not ent.DirTPMissile then return end

		ent._NumTPMissile = ent._NumTPMissile and ent._NumTPMissile + 1 or 1

		if ent._NumTPMissile > 4 then ent._NumTPMissile = 1 end
			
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
		bullet.Force	= 29000
		bullet.HullSize 	= 7
		bullet.Damage	= 315
		bullet.Callback = function(_, tr, dmginfo)
			if IsValid(tr.Entity) and (tr.Entity:IsPlayer() or tr.Entity:IsNPC() or tr.Entity:IsNextBot()) then
				dmginfo:SetDamage(115)
			end
		end
		bullet.SplashDamage = 84
		bullet.SplashDamageRadius = 122
		bullet.SplashDamageEffect = "lvs_bullet_impact_explosive"
		bullet.Velocity = 8000
		bullet.Attacker 	= ent:GetDriver()
		ent:LVSFireBullet( bullet )
		
		self:EmitSound("LVS.WZ19_ROCKET")

		ent:TakeAmmo()
	end
	self:AddWeapon( m260 )
	
	local at_gun = {}
	at_gun.Icon = Material("lvs/weapons/gau_21_pod.png")
	at_gun.Ammo = 1050
	at_gun.Delay = 0.096
	at_gun.HeatRateUp = 0.18
	at_gun.HeatRateDown = 0.36
	at_gun.Attack = function( ent )
		local base = ent:GetVehicle()
		if not IsValid( base ) then return end	
		
		local bullet = {}
		bullet.Src 	= ent:LocalToWorld( Vector(101,-34,7) )
		bullet.Dir 	= ent:LocalToWorldAngles( Angle(0,0,0) ):Forward()
		bullet.Spread 	= Vector(0.01,0.01,0)
		bullet.TracerName = "lvs_tracer_orange"
		bullet.Force	= 6650
		bullet.Force1km	= 3900
		bullet.HullSize 	= 1
		bullet.Damage	= 60
		bullet.Velocity = 30000
		bullet.SplashDamage = 9
		bullet.SplashDamageRadius = 47
		bullet.EnableBallistics = false
		bullet.Attacker 	= ent:GetDriver()
		ent:LVSFireBullet( bullet )

		local effectdata = EffectData()
		effectdata:SetOrigin( ent:LocalToWorld( Vector(113.56,-33.35,12.63) ) )
		effectdata:SetNormal( ent:LocalToWorldAngles( Angle(0,0,0) ):Forward() )
		effectdata:SetEntity( ent )
		util.Effect( "lvs_muzzle", effectdata )

		ent:TakeAmmo( 1 )
		
		self.SNDMAtGun:PlayOnce()
	end
	at_gun.StartAttack = function( ent ) end
	at_gun.FinishAttack = function( ent ) end
	at_gun.HudPaint = function( ent, X, Y, ply ) end
	at_gun.OnThink = function( ent ) end
	at_gun.OnSelect = function( ent ) end
	at_gun.OnDeselect = function( ent ) end
	at_gun.OnOverheat = function( ent ) ent:EmitSound("lvs/overheat.wav") end
	self:AddWeapon( at_gun )
	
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

	local Door = {}
	Door.Icon = Material("lvs/weapons/gunship_reardoor.png")
	Door.Ammo = -1
	Door.Delay = 0
	Door.HeatRateUp = 0
	Door.HeatRateDown = 0
	Door.StartAttack = function( ent )
		local T = CurTime()

		if (ent.NextDoor or 0) > T then return end

		ent.NextDoor = T + 1

		local ToggleDoor = not ent:GetDoorSide()

		ent:SetDoorSide( ToggleDoor )
		
		if ToggleDoor then
			ent:EmitSound( "crysis/asian_heli/asian_helicopter_door_cl.wav" )
		else
			ent:EmitSound( "crysis/asian_heli/asian_helicopter_door_op.wav" )
		end

		ent:OnDoorsChanged()
	end
	self:AddWeapon( Door )

	self:AddGunnerTurret()
end

function ENT:AddGunnerTurret()
	local minigun = {}
	minigun.Ammo = 1550
	minigun.Delay = 0.05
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
		bullet.Force	= 3400
		bullet.Force1km	= 2000
		bullet.HullSize 	= 1
		bullet.Damage	= 21
		bullet.Velocity = 30000
		bullet.SplashDamage = 5
		bullet.SplashDamageRadius = 42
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
	
		local Yaw = math.Clamp( Ang.y,-180,180)
		local Pitch = math.Clamp( Ang.p,-10,75)
	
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
		view.origin = Attachment1.Pos-(Attachment1.Ang:Forward()*0-Attachment1.Ang:Up()*0-Attachment1.Ang:Right()*-5)
		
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
		sound = "^crysis/asian_heli/asian_helicopter_rotor.wav",
		sound_int = "^crysis/asian_heli/asian_helicopter_amb.wav",
		Pitch = 0,
		PitchMin = 0,
		PitchMax = 255,
		PitchMul = 100,
		Volume = 1,
		VolumeMin = 0,
		VolumeMax = 1,
		SoundLevel = 125,
		UseDoppler = true,
	},
	{
		sound = "^crysis/asian_heli/asian_helicopter_run_close.wav",
		sound_int = "^crysis/asian_heli/asian_helicopter_amb_blades.wav",
		Pitch = 0,
		PitchMin = 0,
		PitchMax = 255,
		PitchMul = 100,
		Volume = 1,
		VolumeMin = 0,
		VolumeMax = 1,
		SoundLevel = 125,
		UseDoppler = true,
	},
}

