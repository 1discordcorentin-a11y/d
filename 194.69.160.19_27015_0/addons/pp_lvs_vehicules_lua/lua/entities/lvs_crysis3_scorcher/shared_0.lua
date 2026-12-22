-- oink.industries
-- lua source: addons/pp_lvs_vehicules_lua/lua/entities/lvs_crysis3_scorcher/shared.lua
ENT.Base = "lvs_base_walker_animated"

ENT.PrintName = "Incinérateur ceph"
ENT.Author = "DarkLord20172002"
ENT.Information = "Incinérateur ceph"
ENT.Category = "[LVS] Légion"
ENT.VehicleCategory = "Légion"
ENT.PPLVSVehicle = true
ENT.PPServiceServos = true


ENT.Spawnable = true
ENT.AdminSpawnable = false
ENT.lvsShowInSpawner = true

ENT.MDL = "models/crysis3/scorcher/scorcher.mdl"
ENT.GibModels = {}
ENT.TurretCollisionAngles = Angle( 0, 0, 90 )
ENT.TurretCollisionOffset = Vector( -2, 0, 0 )

ENT.AITEAM = 2

ENT.MaxHealth = 5550
ENT.MaxShield = 1870
ENT.ShieldRechargeDelay = 6.5
ENT.ShieldRechargeRate = 3.8
ENT.Mass = 5000

ENT.DSArmorIgnoreForce = 680
ENT.PPInfantryFacing = {front = 0.86, rear = 1.28}
if SERVER then include("pp_lvs_vehicules/sv_infantry.lua") end
ENT.DSArmorIgnoreDamageType = DMG_SONIC + DMG_ENERGYBEAM + DMG_BURN
ENT.DSArmorDamageReductionType = DMG_BULLET + DMG_BUCKSHOT + DMG_CLUB
ENT.DSArmorDamageReduction = 0.12
ENT.HeadArmor = 78 * 100 - ENT.DSArmorIgnoreForce

ENT.AutomaticFrameAdvance = true

-- Настройки движения и ног. Скорость — единицы Source в секунду.
ENT.AllowTurnInPlace = false
ENT.WalkSpeed = 180
ENT.RunSpeed = 450
ENT.ReverseSpeed = 180
ENT.TurnSpeed = 60
ENT.RunTurnSpeed = 60
ENT.Acceleration = 180
ENT.Braking = 500

ENT.MaxGroundSlope = 55 -- Предел обычной наземной опоры.
ENT.MaxBodyTilt = 15 -- Наземный наклон; при лазании задаётся нормалью стены.

-- Опора: 0 вычисляет расстояние от центра массы до нижней границы модели.
-- GroundClearance добавляется к высоте: плюс поднимает, минус опускает.
ENT.HoverHeight = 0
ENT.GroundClearance = -10

ENT.HoverTraceLength = 100
ENT.HoverHullRadius = 100

ENT.GroundCheckInterval = 0.1

ENT.ForceLinearMultiplier = 1
ENT.ForceAngleMultiplier = 1
ENT.ForceAngleDampingMultiplier = 1

ENT.MaxLandingUpVelocity = 1500
ENT.MaxLandingSideVelocity = 2500

ENT.CanMoveOn = {func_door = true, func_movelinear = true, prop_physics = true}

ENT.LegAnimation = {
	Idle = "stand_com_idle_01",
	Forward = "stand_com_walk_fwd_01",
	Backward = "stand_com_walk_bwd_01",
	Left = "",
	Right = "",
	-- Если в своей MDL есть отдельные клипы поворота на ходу, укажи их здесь.
	-- В присланном Lua таких названий нет: пока используется обычная ходьба.
	ForwardLeft = "",
	ForwardRight = "",
	BackwardLeft = "",
	BackwardRight = "",
	MoveTurnEnabled = true,
	MoveTurnThreshold = 3,
	MoveTurnExitThreshold = 1.5,
	SwapMoveTurnAnimations = false,
	ForwardLeftSpeed = 0,
	ForwardRightSpeed = 0,
	BackwardLeftSpeed = 0,
	BackwardRightSpeed = 0,
	-- Скорости, при которых исходная анимация играет с PlaybackRate = 1.
	ForwardSpeed = 250,
	BackwardSpeed = 250,
	TurnSpeed = 8,
	LeftTurnSpeed = 8,
	RightTurnSpeed = 8,
	MoveThreshold = 8,
	TurnThreshold = 3,
	MinRate = 0.02,
	MaxRate = 2.5,
	RateResponse = 15,
	-- true использует скорость корпуса, false — команду управления.
	UseActualSpeed = true,
	SwapTurnAnimations = false,
}

-- Режим по умолчанию и режимы, которые могут выбирать оружия.
ENT.DefaultMovementMode = "com"

ENT.MovementModes = {
	com = {
		Idle = "stand_com_idle_01",
		Transition = "stand_tur_to_com_01",
		PlaybackRate = 1,
		LockMovement = false,
	},

	tur = {
		Idle = "stand_tur_idle_01",
		Transition = "stand_com_to_tur_01",
		PlaybackRate = 1,
		LockMovement = true,
	},
	tur_out = {
		Idle = "stand_com_idle_01",
		Transition = "stand_tur_to_com_01",
		PlaybackRate = 1,
		LockMovement = true,
	},
	
	dep = {
		Idle = "stand_dep_idle_01",
		Transition = "stand_tur_to_dep_01",
		PlaybackRate = 1,
		LockMovement = true,
	},
	dep_out = {
		Idle = "stand_tur_idle_01",
		Transition = "stand_dep_to_tur_01",
		PlaybackRate = 1,
		LockMovement = true,
	},
}

-- ИИ подходит в слоте 1, разворачивается через слот 2 и стреляет слотом 3.
ENT.AIWeaponID = 3
ENT.AIMoveWeaponID = 1
ENT.AITurretWeaponID = 2
ENT.AIThinkInterval = 0.2
ENT.AICombatDistance = 250
ENT.AIFireAngle = 28
ENT.AIDeployAngle = 12
ENT.AIFirePitch = 18
ENT.AIAttackExitDistance = 250
ENT.AITargetMemory = 2
ENT.AIObstacleDistance = 200
ENT.AIObstacleRadius = 20

-- Сохраняет автоматическое включение опоры из исходного Scorcher.
ENT.AutoStartEngine = true

-- true: разрешить подъём по стенам; false: обычная наземная ходьба.
ENT.WallClimbEnabled = true
ENT.WallClimbSpeed = 180
ENT.WallClimbReach = 80
ENT.MovementYaw = 0

-- Стандартный InitWeapons LVS. Каждый слот — отдельный блок weapon.
-- Framework вызывает этот метод сам; повторно вызывать из OnSpawn не нужно.
function ENT:InitWeapons()
	local weapon = {}
	weapon.Icon = Material( "lvs/weapons/walk_scorcher.png" )
	weapon.Ammo = -1
	weapon.Delay = 1
	weapon.HeatRateUp = 0
	weapon.HeatRateDown = 0
	weapon.UseableByAI = false
	weapon.Attack = function( ent )
		-- Код выстрела первого оружия.
	end
	weapon.OnSelect = function( ent )
		if SERVER then
			ent:SelectWalkerMode( "com", weapon )
		end
	end
	weapon.OnDeselect = function( ent )
		if SERVER then
			ent:ClearWalkerMode( weapon )
		end
	end
	self:AddWeapon( weapon )

	local weapon = {}
	weapon.Icon = Material( "lvs/weapons/shield_scorcher.png" )
	weapon.Ammo = -1
	weapon.Delay = 1
	weapon.HeatRateUp = 0
	weapon.HeatRateDown = 0
	weapon.UseableByAI = false
	weapon.Attack = function( ent )
		-- Код выстрела второго оружия.
	end
	weapon.OnSelect = function( ent )
		if SERVER then
			ent:SelectWalkerMode( "tur", weapon )
		end
	end
	weapon.OnDeselect = function( ent )
		if SERVER then
			ent:SelectWalkerMode( "dep_out", weapon )
			ent:ClearWalkerMode( weapon )
		end
	end
	self:AddWeapon( weapon )
	
	local weapon = {}
	weapon.Icon = Material( "lvs/weapons/flamethrower.png" )
	weapon.Ammo = -1
	weapon.Delay = 0
	weapon.HeatRateUp = 0.2
	weapon.HeatRateDown = 0.3
	weapon.UseableByAI = true
	weapon.OnOverheat = function( ent ) ent:EmitSound("LVS.SCORCHER_NEED_CHARGE") end
	weapon.Attack = function( ent )
		ent:TakeAmmo( 1 )
	end
	weapon.StartAttack = function( ent )
		if not IsValid( ent.WPNFlameThrower ) then return end
		local driver = ent:GetDriver()
		ent.WPNFlameThrower:SetAttacker( IsValid( driver ) and driver or ent )
		ent.WPNFlameThrower:Enable()
	end
	weapon.FinishAttack = function( ent )
		if not IsValid( ent.WPNFlameThrower ) then return end
		ent.WPNFlameThrower:Disable()
	end
	weapon.OnThink = function(ent, active)
		local base = ent:GetVehicle()
		if not IsValid( base ) then return end
		
		if not active then
			base:SetPoseParameter("turret_yaw", 0 )
			base:SetPoseParameter("turret_pitch", 0 )
			return
		end
		
		local SelectWeapon = ent:GetSelectedWeapon() ~= 3
		if SelectWeapon then return end

		if not base:GetAI() and not IsValid( base:GetDriver() ) then return end

		local EyeAngles = base:WorldToLocalAngles( ent:GetAimVector():Angle() ) - Angle(0,0,0)
		EyeAngles:RotateAroundAxis( EyeAngles:Up(), 0 )
		EyeAngles.y = EyeAngles.y
		EyeAngles:Normalize()
	
		local Yaw = math.Clamp( EyeAngles.y,-30,30)
		local Pitch = math.Clamp( EyeAngles.p,-20,20)
	
		self.sm_pp_yaw = self.sm_pp_yaw and math.ApproachAngle( self.sm_pp_yaw, Yaw, 120 * FrameTime() ) or 0
		self.sm_pp_pitch = self.sm_pp_pitch and math.ApproachAngle( self.sm_pp_pitch, Pitch, 120 * FrameTime() ) or 0
	
		self:SetPoseParameter("turret_yaw", self.sm_pp_yaw )
		self:SetPoseParameter("turret_pitch", self.sm_pp_pitch - 8)		
	end
	weapon.HudPaint = function( ent, X, Y, ply )
		local ID = ent:LookupAttachment(  "muzzle" )

		local Muzzle = ent:GetAttachment( ID )

		if Muzzle then
			local traceTurret = util.TraceLine( {
				start = Muzzle.Pos,
				endpos = Muzzle.Pos + Muzzle.Ang:Forward() * 50000,
				filter = ent:GetCrosshairFilterEnts()
			} )

			local MuzzlePos2D = traceTurret.HitPos:ToScreen() 

			ent:PaintCrosshairOuter( MuzzlePos2D, COLOR_WHITE )

			ent:LVSPaintHitMarker( MuzzlePos2D )
		end
	end
	weapon.OnSelect = function( ent )
		if SERVER then
			ent:SelectWalkerMode( "dep", weapon )
		end
	end
	weapon.OnDeselect = function( ent )
		if SERVER then
			ent:SelectWalkerMode( "tur_out", weapon )
			ent:ClearWalkerMode( weapon )
		end
	end
	self:AddWeapon( weapon )
end

