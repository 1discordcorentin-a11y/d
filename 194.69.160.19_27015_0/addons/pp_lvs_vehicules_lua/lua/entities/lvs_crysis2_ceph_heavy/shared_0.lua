-- oink.industries
-- lua source: addons/pp_lvs_vehicules_lua/lua/entities/lvs_crysis2_ceph_heavy/shared.lua
ENT.Base = "lvs_base_walker_animated"

ENT.PrintName = "Dévastateur ceph"
ENT.Author = "DarkLord20172002"
ENT.Information = "Marcheur lourd ceph"
ENT.Category = "[LVS] Légion"
ENT.VehicleCategory = "Légion"
ENT.PPLVSVehicle = true
ENT.PPServiceServos = true


ENT.Spawnable = true
ENT.AdminSpawnable = false
ENT.lvsShowInSpawner = true

ENT.MDL = "models/crysis2/ceph_heavy/ceph_heavy.mdl"

ENT.AITEAM = 2

-- Дистанции ИИ в единицах Source. Близко/средне — пулемёт, далеко — мортира.
ENT.AIMortarDistance = 4000
ENT.AIWeaponDistanceHysteresis = 300
ENT.AIMaxAttackDistance = 5000
ENT.AIWeaponSwitchDelay = 1
ENT.AIPatrolEnabled = true
ENT.AIPatrolRadius = 1500
ENT.AIPatrolSpeed = 60
ENT.AIPatrolMaxDrop = 80


ENT.MaxHealth = 6000
ENT.MaxShield = 1620
ENT.ShieldRechargeDelay = 7
ENT.ShieldRechargeRate = 3.2
ENT.Mass = 5000
ENT.DSArmorIgnoreForce = 800
ENT.PPInfantryFacing = {front = 0.85, rear = 1.24}
if SERVER then include("pp_lvs_vehicules/sv_infantry.lua") end
ENT.DSArmorIgnoreDamageType = DMG_SONIC + DMG_ENERGYBEAM
ENT.DSArmorDamageReductionType = DMG_BULLET + DMG_BUCKSHOT + DMG_CLUB
ENT.DSArmorDamageReduction = 0.105

ENT.AutomaticFrameAdvance = true

-- Настройки движения и ног. Скорость — единицы Source в секунду.
ENT.AllowTurnInPlace = true
ENT.WalkSpeed = 85
ENT.RunSpeed = 380
ENT.ReverseSpeed = 50 -- Обычный задний ход.
ENT.ReverseRunSpeed = 380 -- Задний ход при Shift + S.
ENT.TurnSpeed = 50
ENT.RunTurnSpeed = 50
ENT.Acceleration = 380
ENT.Braking = 700

ENT.MaxGroundSlope = 55 -- Предел обычной наземной опоры.
ENT.MaxBodyTilt = 15 -- Наземный наклон; при лазании задаётся нормалью стены.

-- Опора: 0 вычисляет расстояние от центра массы до нижней границы модели.
-- GroundClearance добавляется к высоте: плюс поднимает, минус опускает.
ENT.HoverHeight = 0
ENT.GroundClearance = -2

ENT.HoverTraceLength = 50
ENT.HoverHullRadius = 50

ENT.GroundCheckInterval = 0.1

ENT.ForceLinearMultiplier = 1
ENT.ForceAngleMultiplier = 1
ENT.ForceAngleDampingMultiplier = 1

ENT.MaxLandingUpVelocity = 1500
ENT.MaxLandingSideVelocity = 2500

ENT.CanMoveOn = {func_door = true, func_movelinear = true, prop_physics = true}

ENT.LegAnimation = {
    Idle = "stand_idle_com",
    -- Обычная ходьба.
    Forward = "walk_fast_fwd",
    Backward = "walk_fast_bwd",
    -- Повороты на месте.
    Left = "run_steprotate_com_lft",
    Right = "run_steprotate_com_rgt",
    -- Пустая строка или отсутствующий клип сохраняют ходьбу. Необязательные анимации бега.
    RunEnabled = true,
    RunForward = "run_fast_fwd",
    RunBackward = "run_fast_bwd",
    -- 0: использовать ENT.RunSpeed / ENT.ReverseSpeed. Опорная скорость бегового клипа при PlaybackRate = 1.
    RunForwardSpeed = 0,
	RunBackwardSpeed = 0,
    -- false: бег выбирается по скорости, как у ИИ. true: водитель выбирает бег через Shift.
    RunByInput = true,
    -- 0: рассчитать автоматически. Пороги для выбора бега по скорости.
    RunThreshold = 0,
    RunExitThreshold = 0,
    -- Ходьба с поворотом корпуса.
    ForwardLeft = "",
    ForwardRight = "",
    BackwardLeft = "",
    BackwardRight = "",
    -- Если клипов нет, используется прямой бег. Бег с поворотом корпуса.
    RunForwardLeft = "",
    RunForwardRight = "",
    RunBackwardLeft = "",
    RunBackwardRight = "",
    MoveTurnEnabled = true,
    MoveTurnThreshold = 3,
    MoveTurnExitThreshold = 1.5,
    SwapMoveTurnAnimations = false,
    ForwardLeftSpeed = 0,
    ForwardRightSpeed = 0,
    BackwardLeftSpeed = 0,
    BackwardRightSpeed = 0,
    RunForwardLeftSpeed = 0,
    RunForwardRightSpeed = 0,
    RunBackwardLeftSpeed = 0,
    RunBackwardRightSpeed = 0,
    -- Опорные скорости обычных клипов.
    ForwardSpeed = 100,
    BackwardSpeed = 100,
    TurnSpeed = 70,
    LeftTurnSpeed = 70,
    RightTurnSpeed = 70,
    MoveThreshold = 8,
    TurnThreshold = 3,
    MinRate = 0.02,
    MaxRate = 3,
    RateResponse = 15,
    UseActualSpeed = true,
    SwapTurnAnimations = false,
}

-- Сохраняет автоматическое включение опоры из исходного Scorcher.
ENT.AutoStartEngine = true

-- true: разрешить подъём по стенам; false: обычная наземная ходьба.
ENT.WallClimbEnabled = false
ENT.WallClimbSpeed = 180
ENT.WallClimbReach = 80
ENT.MovementYaw = 0

ENT.DefaultMovementMode = "com"
ENT.MovementModes = {
	com = {
		Idle = "stand_idle_com",
		Transition = "com_gun_out",
		PlaybackRate = 1,
		LockMovement = false,
	},
	gun = {
		Idle = "com_gun_idle",
		Transition = "com_gun_into",
		PlaybackRate = 1,
		LockMovement = true,
	},
	gun_out = {
		Idle = "",
		Transition = "com_gun_out",
		PlaybackRate = 1,
		LockMovement = true,
	},
	mortar = {
		Idle = "mortar_idle",
		Transition = "mortar_into",
		PlaybackRate = 1,
		LockMovement = true,
	},
	mortar_out = {
		Idle = "",
		Transition = "mortar_out",
		PlaybackRate = 1,
		LockMovement = true,
	},
}

function ENT:GunInRange()
	local ID = self:LookupAttachment( "muzzle_gun" )

	local Muzzle = self:GetAttachment( ID )

	if not Muzzle then return true end

	local Dir1 = Muzzle.Ang:Forward()
	local Dir2 = self:GetAimVector() 

	return self:AngleBetweenNormal( Dir1, Dir2 ) < 10
end

function ENT:MortarInRange()
	local ID = self:LookupAttachment( "muzzle_mortar" )

	local Muzzle = self:GetAttachment( ID )

	if not Muzzle then return true end

	local Dir1 = Muzzle.Ang:Forward()
	local Dir2 = self:GetAimVector() 

	return self:AngleBetweenNormal( Dir1, Dir2 ) < 10
end

-- Стандартный InitWeapons LVS. Каждый слот — отдельный блок weapon.
-- Framework вызывает этот метод сам; повторно вызывать из OnSpawn не нужно.
function ENT:InitWeapons()
	local weapon = {}
	weapon.Icon = Material( "lvs/weapons/walk_ceph_heavy.png" )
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
	weapon.Icon = Material( "lvs/weapons/gun_ceph_heavy.png" )
	weapon.Ammo = -1
	weapon.Delay = 0.078
	weapon.HeatRateUp = 0.2
	weapon.HeatRateDown = 0.4
	weapon.UseableByAI = true
	--weapon.OnOverheat = function( ent ) ent:EmitSound("LVS.SCORCHER_NEED_CHARGE") end
	weapon.Attack = function( ent )
		local base = ent:GetVehicle()
		if not IsValid( base ) then return end
		
		if not ent:GunInRange() then
			if IsValid( ent.SND_Gun ) then
				ent.SND_Gun:Stop()
			end
			return true
		end

		local ID = base:LookupAttachment( "muzzle_gun" )
		local Muzzle = base:GetAttachment( ID )
		if not Muzzle then return end
		
		local Pos = Muzzle.Pos
		local Dir = (ent:GetEyeTrace().HitPos - Pos):GetNormalized()

		local bullet = {}
		bullet.Src 	= Pos
		bullet.Dir 	= Dir
		bullet.Spread 	= Vector(0.01,0.01,0)
		bullet.TracerName = "lvs_crysis2_ceph_heavy_tracer"
		bullet.EnableBallistics = false
		bullet.Force	= 7150
		bullet.Force1km	= 4670
		bullet.HullSize 	= 1
		bullet.Damage	= 47
		bullet.Velocity = 30000
		bullet.SplashDamage = 9
		bullet.SplashDamageRadius = 55
		bullet.Attacker 	= ent:GetDriver()
		ent:LVSFireBullet( bullet )

		local effectdata = EffectData()
		effectdata:SetOrigin( bullet.Src )
		effectdata:SetNormal( bullet.Dir )
		effectdata:SetEntity( ent )
		util.Effect( "lvs_crysis2_ceph_heavy_muzzle", effectdata )

		ent:TakeAmmo( 1 )
		
		if not IsValid( base.SND_Gun ) then return end
		base.SND_Gun:Play()
	end
	weapon.StartAttack = function( ent )
	end
	weapon.FinishAttack = function( ent )
		local base = ent:GetVehicle()
		if not IsValid( base ) then return end
		
		ent.SND_GunLast:PlayOnce()
					
		if not IsValid( ent.SND_Gun ) then return end
		ent.SND_Gun:Stop()
		
		if not ent.SND_Gun:GetActive() then return end
	end
	weapon.OnThink = function(ent, active)
		local base = ent:GetVehicle()
		if not IsValid( base ) then return end
		
		if not active then
			base:SetPoseParameter("turret_yaw", 0 )
			base:SetPoseParameter("turret_pitch", 0 )
			return
		end
		
		local SelectWeapon = ent:GetSelectedWeapon() ~= 2
		if SelectWeapon then return end

		if not base:GetAI() and not IsValid( base:GetDriver() ) then return end

		local EyeAngles = base:WorldToLocalAngles( ent:GetAimVector():Angle() ) - Angle(0,0,0)
		EyeAngles:RotateAroundAxis( EyeAngles:Up(), 0 )
		EyeAngles.y = EyeAngles.y
		EyeAngles:Normalize()
	
		local Yaw = math.Clamp( EyeAngles.y,-30,30)
		local Pitch = math.Clamp( EyeAngles.p,-20,20)
	
		self.sm_pp_yaw = self.sm_pp_yaw and math.ApproachAngle( self.sm_pp_yaw, Yaw, 160 * FrameTime() ) or 0
		self.sm_pp_pitch = self.sm_pp_pitch and math.ApproachAngle( self.sm_pp_pitch, Pitch, 160 * FrameTime() ) or 0
	
		self:SetPoseParameter("turret_yaw", self.sm_pp_yaw )
		self:SetPoseParameter("turret_pitch", self.sm_pp_pitch)		
	end
	weapon.HudPaint = function( ent, X, Y, ply )
		local Pos2D = ent:GetEyeTrace().HitPos:ToScreen()

		local Col =  ent:GunInRange() and Color(255,255,255,255) or Color(255,0,0,255)

		ent:PaintCrosshairCenter( Pos2D, Col )
		ent:LVSPaintHitMarker( Pos2D )
	end
	weapon.OnSelect = function( ent )
		if SERVER then
			ent:SelectWalkerMode( "gun", weapon )
		end
		ent:EmitSound("LVS.CEPH_HEAVY_SELECT_MINIGUN")
		ent:EmitSound("LVS.CEPH_HEAVY_ALERT_GUNFIRE_RESPONSE")
	end
	weapon.OnDeselect = function( ent )
		if SERVER then
			ent:SelectWalkerMode( "gun_out", weapon )
			ent:ClearWalkerMode( weapon )
		end
		ent:EmitSound("LVS.CEPH_HEAVY_DESELECT_MINIGUN")
	end
	self:AddWeapon( weapon )
	
	local weapon = {}
	weapon.Icon = Material( "lvs/weapons/mortar_ceph_heavy.png" )
	weapon.Ammo = -1
	weapon.Delay = 1.15
	weapon.HeatRateUp = 1
	weapon.HeatRateDown = 0.2
	weapon.UseableByAI = true
	weapon.OnOverheat = function( ent ) ent:EmitSound("LVS.CEPH_HEAVY_MORTAR_DOWN") end
	weapon.Attack = function( ent )
		local base = ent:GetVehicle()
		if not IsValid( base ) then return end
		
		if not ent:MortarInRange() then
			return true
		end

		local ID = base:LookupAttachment( "muzzle_mortar" )
		local Muzzle = base:GetAttachment( ID )
		if not Muzzle then return end
		
		if not base:PlayShotAnimation() then
			return true
		end
		
		local Pos = Muzzle.Pos
		local Dir = (ent:GetEyeTrace().HitPos - Pos):GetNormalized()
		
		local bullet = {}
		bullet.Src 	= Pos
		bullet.Dir 	= Dir
		bullet.Spread 	= Vector(0,0,0)
		bullet.TracerName = "lvs_crysis2_ceph_heavy_tracer_missile"
		bullet.Force	= 36200
		bullet.HullSize 	= 2
		bullet.Damage	= 1430
		bullet.Callback = function(_, tr, dmginfo)
			if IsValid(tr.Entity) and (tr.Entity:IsPlayer() or tr.Entity:IsNPC() or tr.Entity:IsNextBot()) then
				dmginfo:SetDamage(175)
			end
		end
		bullet.SplashDamage = 160
		bullet.SplashDamageRadius = 197
		bullet.SplashDamageEffect = "lvs_bullet_impact_explosive"
		bullet.Velocity = 6000
		bullet.Attacker 	= ent:GetDriver()
		ent:LVSFireBullet( bullet )

		local effectdata = EffectData()
		effectdata:SetOrigin( bullet.Src )
		effectdata:SetNormal( bullet.Dir )
		effectdata:SetEntity( ent )
		util.Effect( "lvs_crysis2_ceph_heavy_muzzle", effectdata )

		ent:TakeAmmo( 1 )
		
		if not IsValid( base.SND_Mortar ) then return end
		base.SND_Mortar:PlayOnce()
	end
	weapon.StartAttack = function( ent )
	end
	weapon.FinishAttack = function( ent )
	end
	weapon.OnThink = function(ent, active)
		local base = ent:GetVehicle()
		if not IsValid( base ) then return end
		
		if not active then
			base:SetPoseParameter("mortar_yaw", 0 )
			base:SetPoseParameter("mortar_pitch", 0 )
			return
		end
		
		local SelectWeapon = ent:GetSelectedWeapon() ~= 3
		if SelectWeapon then return end

		if not base:GetAI() and not IsValid( base:GetDriver() ) then return end

		local EyeAngles = base:WorldToLocalAngles( ent:GetAimVector():Angle() ) - Angle(0,0,0)
		EyeAngles:RotateAroundAxis( EyeAngles:Up(), 0 )
		EyeAngles.y = EyeAngles.y
		EyeAngles:Normalize()
	
		local Yaw = math.Clamp( EyeAngles.y,-20,20)
		local Pitch = math.Clamp( EyeAngles.p,-20,20)
	
		self.sm_pp_yaw = self.sm_pp_yaw and math.ApproachAngle( self.sm_pp_yaw, Yaw, 160 * FrameTime() ) or 0
		self.sm_pp_pitch = self.sm_pp_pitch and math.ApproachAngle( self.sm_pp_pitch, Pitch, 160 * FrameTime() ) or 0
	
		self:SetPoseParameter("mortar_yaw", self.sm_pp_yaw )
		self:SetPoseParameter("mortar_pitch", self.sm_pp_pitch)		
	end
	weapon.HudPaint = function( ent, X, Y, ply )
		local Pos2D = ent:GetEyeTrace().HitPos:ToScreen()

		local Col =  ent:MortarInRange() and Color(255,255,255,255) or Color(255,0,0,255)

		ent:PaintCrosshairCenter( Pos2D, Col )
		ent:LVSPaintHitMarker( Pos2D )
	end
	weapon.OnSelect = function( ent )
		if SERVER then
			ent:SelectWalkerMode( "mortar", weapon )
		end
		ent:EmitSound("LVS.CEPH_HEAVY_SELECT_MORTAR")
		ent:EmitSound("LVS.CEPH_HEAVY_ALERT_GUNFIRE")
	end
	weapon.OnDeselect = function( ent )
		if SERVER then
			ent:SelectWalkerMode( "mortar_out", weapon )
			ent:ClearWalkerMode( weapon )
		end
		ent:EmitSound("LVS.CEPH_HEAVY_SELECT_MORTAR")
	end
	self:AddWeapon( weapon )
end

-- Штатная коллизия из PHY модели; размеры боксов в Lua не вычисляются.
ENT.PhysicsFollowersEnabled = true
-- true: время подхода физической части к кости — один серверный тик.
-- false: оставить штатное время обновления движка.
ENT.PhysicsFollowersFastUpdate = true
ENT.PhysicsFollowersArrivalTime = 0
ENT.PhysicsFollowersLeadTicks = 1
ENT.PhysicsFollowerBones = {
    "Pelvis", "Spine01", "Spine02", "Spine03", "Spine04", "Neck", "Head",
    "L_Clavicle", "R_Clavicle",
    "L_Leg01", "L_Leg02", "R_Leg01", "R_Leg02",
}

if SERVER then AddCSLuaFile( "sh_physics_followers.lua" ) end
include( "sh_physics_followers.lua" )

