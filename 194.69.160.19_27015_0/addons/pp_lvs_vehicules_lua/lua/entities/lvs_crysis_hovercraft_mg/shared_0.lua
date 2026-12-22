-- oink.industries
-- lua source: addons/pp_lvs_vehicules_lua/lua/entities/lvs_crysis_hovercraft_mg/shared.lua

ENT.Base = "lvs_base_fakehover"

ENT.PrintName = "Aéroglisseur LCAC"
ENT.Author = "Luna"
ENT.Information = "Aéroglisseur armé"
ENT.Category = "[LVS] Humains"
ENT.VehicleCategory = "Humains"
ENT.PPLVSVehicle = true
ENT.PPLVSLiveries = true


ENT.Spawnable			= true
ENT.AdminSpawnable		= false

ENT.MDL = "models/crysis/hovercraft/hovercraft.mdl"
ENT.MDL_DESTROYED = "models/crysis/hovercraft/hovercraft_damaged.mdl"
ENT.DeleteOnExplode = false

ENT.AITEAM = 2

ENT.MaxHealth = 6550
ENT.DSArmorIgnoreForce = 480
ENT.PPInfantryFacing = {front = 0.91, rear = 1.17}
if SERVER then include("pp_lvs_vehicules/sv_infantry.lua") end
ENT.DSArmorIgnoreDamageType = DMG_SONIC + DMG_ENERGYBEAM
ENT.DSArmorDamageReductionType = DMG_BULLET + DMG_BUCKSHOT + DMG_CLUB
ENT.DSArmorDamageReduction = 0.155

ENT.ForceAngleMultiplier = 2
ENT.ForceAngleDampingMultiplier = 1

ENT.MassCenterOverride = Vector(15.76,0,25)

ENT.ForceLinearMultiplier = 1
ENT.ForceLinearRate = 0.25

ENT.MaxVelocityX = 500
ENT.MaxVelocityY = 150

ENT.MaxTurnRate = 0.5

ENT.BoostAddVelocityX = 400
ENT.BoostAddVelocityY = 50

ENT.GroundTraceHitWater = true
ENT.GroundTraceLength = 50
ENT.GroundTraceHull = 120

ENT.Weapons = 2

ENT.CRYSIS_VTOL_L_PICKUPABLE = true
ENT.CRYSIS_VTOL_L_DROP_IN_AIR = false
ENT.CRYSIS_VTOL_L_PICKUP_POS = Vector(-65,0,-140)
ENT.CRYSIS_VTOL_L_PICKUP_Angle = Angle(0,180,0)

function ENT:OnSetupDataTables()
	self:AddDT( "Bool", "IsCarried" )
	self:AddDT( "Entity", "GunnerSeat" )
	self:AddDT( "Int", "Weapon" , { KeyName = "weapon",	Edit = { type = "Int",	order = 3, min = 1, max = self.Weapons, category = "Armement", title = "Sélection"} } )

	if SERVER then
		self:NetworkVarNotify( "IsCarried", self.OnIsCarried )
	end
end

function ENT:InitWeapons()	
	self:AddGunnerWeapons()
end

function ENT:AddGunnerWeapons()
	local weapon = {}
	weapon.Icon = Material("lvs/weapons/mg.png")
	weapon.Ammo = 850
	weapon.Delay = 0.111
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

		local EyeAngles = base:WorldToLocalAngles( ent:GetAimVector():Angle() ) - Angle(0,0,0)
		EyeAngles:RotateAroundAxis( EyeAngles:Up(), 0 )
		EyeAngles.y = EyeAngles.y
		EyeAngles:Normalize()
	
		local YawMG = math.Clamp( EyeAngles.y,-180,180)
		local PitchMG = math.Clamp( EyeAngles.p,-55,55)
	
		self.sm_mg_yaw = self.sm_mg_yaw and math.ApproachAngle( self.sm_mg_yaw, YawMG, 120 * FrameTime() ) or 0
		self.sm_mg_pitch = self.sm_mg_pitch and math.ApproachAngle( self.sm_mg_pitch, PitchMG, 120 * FrameTime() ) or 0
	
		self:SetPoseParameter("turret_yaw", self.sm_mg_yaw)
		self:SetPoseParameter("turret_pitch", -self.sm_mg_pitch)		
	end
	weapon.HudPaint = function( ent, X, Y, ply )
		local base = ent:GetVehicle()
		if not IsValid( base ) then return end
		local ID = base:LookupAttachment(  "muzzle_shiten" )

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
		sound = "crysis/hovercraft/us_hovercraft_run_idle.wav",
		Pitch = 70,
		PitchMin = 0,
		PitchMax = 255,
		PitchMul = 30,
		FadeIn = 0,
		FadeOut = 1,
		FadeSpeed = 1.5,
		UseDoppler = true,
		SoundLevel = 85,
	},
	{
		sound = "^crysis/hovercraft/us_hovercraft_run_close.wav",
		Pitch = 70,
		PitchMin = 0,
		PitchMax = 255,
		PitchMul = 30,
		FadeIn = 0,
		FadeOut = 1,
		FadeSpeed = 1.5,
		UseDoppler = true,
		SoundLevel = 85,
	},
	{
		sound = "^crysis/hovercraft/us_hovercraft_run_jet.wav",
		Pitch = 70,
		PitchMin = 0,
		PitchMax = 255,
		PitchMul = 30,
		FadeIn = 0,
		FadeOut = 1,
		FadeSpeed = 1.5,
		SoundLevel = 90,
	},
}

