-- oink.industries
-- lua source: addons/pp_lvs_vehicules_lua/lua/entities/lvs_ah50_wings_mg/shared.lua

ENT.Base = "lvs_base_helicopter"

ENT.PrintName = "AH-50 à ailettes"
ENT.Author = "DarkLord20172002"
ENT.Information = "Hélicoptère léger de transport et d’appui"
ENT.Category = "[LVS] Humains"
ENT.VehicleCategory = "Humains"
ENT.PPLVSVehicle = true
ENT.PPLVSLiveries = true


ENT.Spawnable			= true
ENT.AdminSpawnable		= false

ENT.MDL = "models/crysis/blackops_heli/ah50.mdl"
ENT.GibModels = {
	"models/crysis/blackops_heli/ah50_damaged.mdl",
	"models/crysis/blackops_heli/ah50_debris_01.mdl",
	"models/crysis/blackops_heli/ah50_debris_02.mdl",
}

ENT.AITEAM = 2

ENT.DSArmorIgnoreForce = 250
if SERVER then include("pp_lvs_vehicules/sv_infantry.lua") end
ENT.DSArmorIgnoreDamageType = DMG_SONIC + DMG_ENERGYBEAM
ENT.DSArmorDamageReductionType = DMG_BULLET + DMG_BUCKSHOT + DMG_CLUB
ENT.DSArmorDamageReduction = 0.19
ENT.MaxHealth = 4400

ENT.MaxVelocity = 2150

ENT.ThrustUp = 0.96
ENT.ThrustDown = 0.96
ENT.ThrustRate = 1

ENT.ThrottleRateUp = 0.1
ENT.ThrottleRateDown = 0.1

ENT.TurnRatePitch = 1
ENT.TurnRateYaw = 1
ENT.TurnRateRoll = 0.7

ENT.GravityTurnRateYaw = 2

ENT.ForceLinearDampingMultiplier = 1.5

ENT.ForceAngleMultiplier = 2
ENT.ForceAngleDampingMultiplier = 1

ENT.PlayerBoneManipulate = {
	[2] = {
		["ValveBiped.Bip01_Pelvis"] = Angle(0,0,0),
		["ValveBiped.Bip01_Head1"] = Angle(0,20,0),
		["ValveBiped.Bip01_Spine1"] = Angle(0,20,0),
		
		["ValveBiped.Bip01_R_Thigh"] = Angle(0,-18,0),
		["ValveBiped.Bip01_L_Thigh"] = Angle(0,-18,0),

		["ValveBiped.Bip01_R_Calf"] = Angle(0,15,0),
		["ValveBiped.Bip01_L_Calf"] = Angle(0,15,0),
		
		["ValveBiped.Bip01_R_Foot"] = Angle(0,0,0),
		["ValveBiped.Bip01_L_Foot"] = Angle(0,0,0),
	},
	[3] = {
		["ValveBiped.Bip01_Pelvis"] = Angle(0,0,0),
		["ValveBiped.Bip01_Head1"] = Angle(0,20,0),
		["ValveBiped.Bip01_Spine1"] = Angle(0,20,0),
		
		["ValveBiped.Bip01_R_Thigh"] = Angle(0,-18,0),
		["ValveBiped.Bip01_L_Thigh"] = Angle(0,-18,0),

		["ValveBiped.Bip01_R_Calf"] = Angle(0,15,0),
		["ValveBiped.Bip01_L_Calf"] = Angle(0,15,0),
		
		["ValveBiped.Bip01_R_Foot"] = Angle(0,0,0),
		["ValveBiped.Bip01_L_Foot"] = Angle(0,0,0),
	},
}

function ENT:InitWeapons()
	self:InitDriver()
	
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
	light.OnThink = function( ent, active )
		local base = ent:GetVehicle()
		if not IsValid( base ) then return end
		
		local SelectWeapon = ent:GetSelectedWeapon() ~= 2
		if SelectWeapon then return end

		base:OpticAnim( ent )
	end
	self:AddWeapon( light )
	self:AddGunnerWeapons()
end

function ENT:OpticAnim( light )
	if not IsValid( light:GetDriver() ) and not light:GetAI() then return end

	local EyeAngles = light:WorldToLocalAngles( light:GetAimVector():Angle() )
	EyeAngles:RotateAroundAxis( EyeAngles:Up(), 0 )
	EyeAngles.y = EyeAngles.y + 0
	EyeAngles:Normalize()
	
	local PitchCam = math.Clamp( EyeAngles.p,-35,35)

	self.sm_cam_pitch = self.sm_cam_pitch and math.ApproachAngle( self.sm_cam_pitch, PitchCam, 180 * FrameTime() ) or 0
	
	self:SetPoseParameter("cam_pitch", -self.sm_cam_pitch)
end

function ENT:AddGunnerWeapons()
	local weapon = {}
	weapon.Icon = Material("lvs/weapons/mg.png")
	weapon.Ammo = 720
	weapon.Delay = 0.115
	weapon.HeatRateUp = 0.15
	weapon.HeatRateDown = 0.3
	weapon.OnOverheat = function( ent ) ent:EmitSound("lvs/overheat.wav") end
	weapon.OnSelect = function( ent ) ent:EmitSound("crysis2/weapons/hmg/hmg_select.wav") end
	weapon.OnDeselect = function( ent ) ent:EmitSound("crysis2/weapons/hmg/hmg_deselect.wav") end
	weapon.Attack = function( ent )
		local base = ent:GetVehicle()

		if not IsValid( base ) then return end

		local ID = base:LookupAttachment( "hmg_muzzle_l" )

		local Muzzle = base:GetAttachment( ID )

		if not Muzzle then return end

		local bullet = {}
		bullet.Src 	= Muzzle.Pos
		bullet.Dir 	= Muzzle.Ang:Forward()
		bullet.Spread 	= Vector(0.01,0.01,0)
		bullet.TracerName = "lvs_tracer_yellow"
		bullet.EnableBallistics = false
		bullet.Force	= 3200
		bullet.Force1km	= 1750
		bullet.HullSize 	= 1
		bullet.Damage	= 54
		bullet.Velocity = 30000
		bullet.SplashDamage = 10
		bullet.SplashDamageRadius = 52
		bullet.Attacker 	= ent:GetDriver()
		ent:LVSFireBullet( bullet )

		local effectdata = EffectData()
		effectdata:SetOrigin( bullet.Src )
		effectdata:SetNormal( bullet.Dir )
		effectdata:SetEntity( ent )
		util.Effect( "lvs_muzzle", effectdata )

		ent:TakeAmmo( 1 )
		
		if not IsValid( base.SND_HMG_L ) then return end
		base.SND_HMG_L:Play()
	end
	weapon.FinishAttack = function( ent )
		local base = ent:GetVehicle()
		if not IsValid( base ) then return end
					
		if not IsValid( base.SND_HMG_L ) then return end
		base.SND_HMG_L:Stop()
		base.SND_HMG_LLast:PlayOnce()
	end
	weapon.OnThink = function( ent, active )
		local base = ent:GetVehicle()
		if not IsValid( base ) then return end
		
		local SelectWeapon = ent:GetSelectedWeapon() ~= 1
		if SelectWeapon then return end

		local pod = base:GetGunnerSeatL()
		if not base:GetAI() and (not IsValid( pod ) or not IsValid( pod:GetDriver() )) then return end
		
		local EyeAngles = base:WorldToLocalAngles( ent:GetAimVector():Angle() ) - Angle(0,0,0)
		EyeAngles:RotateAroundAxis( EyeAngles:Up(), 0 )
		EyeAngles.y = EyeAngles.y - 90
		EyeAngles:Normalize()
	
		local Yaw_MGL = math.Clamp( EyeAngles.y,-85,85)
		local Pitch_MGL = math.Clamp( EyeAngles.p,-20,50)
	
		self.sm_mgl_yaw = self.sm_mgl_yaw and math.ApproachAngle( self.sm_mgl_yaw, Yaw_MGL, 120 * FrameTime() ) or 0
		self.sm_mgl_pitch = self.sm_mgl_pitch and math.ApproachAngle( self.sm_mgl_pitch, Pitch_MGL, 120 * FrameTime() ) or 0
	
		self:SetPoseParameter("mgl_yaw", self.sm_mgl_yaw)
		self:SetPoseParameter("mgl_pitch", self.sm_mgl_pitch)		
	end
	weapon.HudPaint = function( ent, X, Y, ply )
		local base = ent:GetVehicle()
		if not IsValid( base ) then return end
		local ID = base:LookupAttachment(  "hmg_muzzle_l" )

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
		
		local ID = self:LookupAttachment( "hmg_muzzle_l" )
		local Attachment = self:GetAttachment( ID )
		
		local view = {}
		view.fov = fov
		view.drawviewer = true
		view.angles = angles
		view.origin = Attachment.Pos-(Attachment.Ang:Forward()*60-Attachment.Ang:Up()*0-Attachment.Ang:Right()*10)
		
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
	------------------------------------------------------
	local weapon = {}
	weapon.Icon = Material("lvs/weapons/mg.png")
	weapon.Ammo = 720
	weapon.Delay = 0.115
	weapon.HeatRateUp = 0.15
	weapon.HeatRateDown = 0.3
	weapon.OnOverheat = function( ent ) ent:EmitSound("lvs/overheat.wav") end
	weapon.OnSelect = function( ent ) ent:EmitSound("crysis2/weapons/hmg/hmg_select.wav") end
	weapon.OnDeselect = function( ent ) ent:EmitSound("crysis2/weapons/hmg/hmg_deselect.wav") end
	weapon.Attack = function( ent )
		local base = ent:GetVehicle()

		if not IsValid( base ) then return end

		local ID = base:LookupAttachment( "hmg_muzzle_r" )

		local Muzzle = base:GetAttachment( ID )

		if not Muzzle then return end

		local bullet = {}
		bullet.Src 	= Muzzle.Pos
		bullet.Dir 	= Muzzle.Ang:Forward()
		bullet.Spread 	= Vector(0.01,0.01,0)
		bullet.TracerName = "lvs_tracer_yellow"
		bullet.EnableBallistics = false
		bullet.Force	= 3200
		bullet.Force1km	= 1750
		bullet.HullSize 	= 1
		bullet.Damage	= 54
		bullet.Velocity = 30000
		bullet.SplashDamage = 10
		bullet.SplashDamageRadius = 52
		bullet.Attacker 	= ent:GetDriver()
		ent:LVSFireBullet( bullet )

		local effectdata = EffectData()
		effectdata:SetOrigin( bullet.Src )
		effectdata:SetNormal( bullet.Dir )
		effectdata:SetEntity( ent )
		util.Effect( "lvs_muzzle", effectdata )

		ent:TakeAmmo( 1 )
		
		if not IsValid( base.SND_HMG_R ) then return end
		base.SND_HMG_R:Play()
	end
	weapon.FinishAttack = function( ent )
		local base = ent:GetVehicle()
		if not IsValid( base ) then return end
					
		if not IsValid( base.SND_HMG_R ) then return end
		base.SND_HMG_R:Stop()
		base.SND_HMG_RLast:PlayOnce()
	end
	weapon.OnThink = function( ent, active )
		local base = ent:GetVehicle()
		if not IsValid( base ) then return end
		
		local SelectWeapon = ent:GetSelectedWeapon() ~= 1
		if SelectWeapon then return end

		local pod = base:GetGunnerSeatR()
		if not base:GetAI() and (not IsValid( pod ) or not IsValid( pod:GetDriver() )) then return end
		
		local EyeAngles = base:WorldToLocalAngles( ent:GetAimVector():Angle() ) - Angle(0,0,0)
		EyeAngles:RotateAroundAxis( EyeAngles:Up(), 0 )
		EyeAngles.y = EyeAngles.y + 90
		EyeAngles:Normalize()
	
		local Yaw_MGR = math.Clamp( EyeAngles.y,-85,85)
		local Pitch_MGR = math.Clamp( EyeAngles.p,-20,50)
	
		self.sm_mgr_yaw = self.sm_mgr_yaw and math.ApproachAngle( self.sm_mgr_yaw, Yaw_MGR, 120 * FrameTime() ) or 0
		self.sm_mgr_pitch = self.sm_mgr_pitch and math.ApproachAngle( self.sm_mgr_pitch, Pitch_MGR, 120 * FrameTime() ) or 0
	
		self:SetPoseParameter("mgr_yaw", self.sm_mgr_yaw)
		self:SetPoseParameter("mgr_pitch", -self.sm_mgr_pitch)		
	end
	weapon.HudPaint = function( ent, X, Y, ply )
		local base = ent:GetVehicle()
		if not IsValid( base ) then return end
		local ID = base:LookupAttachment(  "hmg_muzzle_r" )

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
		
		local ID = self:LookupAttachment( "hmg_muzzle_r" )
		local Attachment = self:GetAttachment( ID )
		
		local view = {}
		view.fov = fov
		view.drawviewer = true
		view.angles = angles
		view.origin = Attachment.Pos-(Attachment.Ang:Forward()*60-Attachment.Ang:Up()*0-Attachment.Ang:Right()*-10)
		
		if pod:GetThirdPersonMode() then
			pos = pos + base:GetUp() * 100
		end

		if not pod:GetThirdPersonMode() then
	
			view.drawviewer = false
	
			return view
		end
	
		return LVS:CalcView( base, ply, pos, angles, fov, pod )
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

ENT.EngineSounds = {
	{
		sound = "^crysis2/blackops_heli/blackops_helicopter_run_close.wav",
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
		sound = "^crysis2/blackops_heli/blackops_helicopter_rotor.wav",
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

function ENT:OnSetupDataTables()
	self:AddDT( "Entity", "GunnerSeatL" )
	self:AddDT( "Entity", "GunnerSeatR" )
	self:AddDT( "Bool", "LightsEnabled" )
end

