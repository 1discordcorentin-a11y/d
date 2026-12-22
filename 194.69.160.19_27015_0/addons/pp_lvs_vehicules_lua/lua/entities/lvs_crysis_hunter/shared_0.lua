-- oink.industries
-- lua source: addons/pp_lvs_vehicules_lua/lua/entities/lvs_crysis_hunter/shared.lua
ENT.Base = "lvs_walker_atte_hoverscript"

ENT.PrintName = "Chasseur ceph"
ENT.Author = "DarkLord20172002"
ENT.Information = "Marcheur ceph sans armement"
ENT.Category = "[LVS] Légion"
ENT.VehicleCategory = "Légion"
ENT.PPLVSVehicle = true
ENT.PPServiceServos = true


ENT.Spawnable = true
ENT.AdminSpawnable = false
ENT.lvsShowInSpawner = true

ENT.MDL = "models/crysis/hunter/hunter.mdl"
ENT.GibModels = {}

ENT.AITEAM = 2

ENT.MaxHealth = 8450
ENT.DSArmorIgnoreForce = 1280
ENT.PPInfantryFacing = {front = 0.74, rear = 1.43}
if SERVER then include("pp_lvs_vehicules/sv_infantry.lua") end
ENT.DSArmorIgnoreDamageType = DMG_SONIC + DMG_ENERGYBEAM
ENT.DSArmorDamageReductionType = DMG_BULLET + DMG_BUCKSHOT + DMG_CLUB
ENT.DSArmorDamageReduction = 0.075
ENT.MaxShield = 2450
ENT.ShieldRechargeDelay = 10
ENT.ShieldRechargeRate = 3.5
ENT.Mass = 35000

ENT.AutomaticFrameAdvance = true

-- Настройки движения и ног. Скорость — единицы Source в секунду.
ENT.WalkSpeed = 180
ENT.RunSpeed = 300
ENT.ReverseSpeed = 180
ENT.TurnSpeed = 10
ENT.RunTurnSpeed = 25
ENT.Acceleration = 150
ENT.Braking = 600

ENT.CameraOffset = Vector( 0, 0, 550 )
ENT.CameraDistance = 1000

-- Опора: 0 вычисляет расстояние от центра массы до нижней границы модели.
-- Если висит над землёй — уменьшай HoverHeight; проваливается — увеличивай.
ENT.HoverHeight = 0
ENT.GroundClearance = -5

ENT.HoverTraceLength = 150
ENT.HoverHullRadius = 100

ENT.GroundCheckInterval = 0.1

ENT.ForceLinearMultiplier = 1
ENT.ForceAngleMultiplier = 1
ENT.ForceAngleDampingMultiplier = 1

ENT.MaxLandingUpVelocity = 1500
ENT.MaxLandingSideVelocity = 2500

ENT.CanMoveOn = {func_door = true, func_movelinear = true, prop_physics = true}

ENT.LegAnimation = {
	Idle = "hunter_idle_01",
	Forward = "hunter_walk_forward_01",
	Backward = "hunter_walk_backwards_01",
	Left = "hunter_rotate_left_01",
	Right = "hunter_rotate_right_01",
	-- Скорости, при которых исходная анимация играет с PlaybackRate = 1.
	ForwardSpeed = 250,
	BackwardSpeed = 250,
	TurnSpeed = 20,
	LeftTurnSpeed = 20,
	RightTurnSpeed = 19,
	MoveThreshold = 8,
	TurnThreshold = 3,
	MinRate = 0.02,
	MaxRate = 2.5,
	RateResponse = 15,
	-- true использует скорость корпуса, false — команду управления.
	UseActualSpeed = true,
	SwapTurnAnimations = false,
}


function ENT:OnSetupDataTables()
	self:AddDT( "Float", "Move" )
	self:AddDT( "Bool", "IsMoving" )
	self:AddDT( "Bool", "IsCarried" )
	self:AddDT( "Bool", "IsRagdoll" )
	self:AddDT( "Vector", "AIAimVector" )
	self:AddDT( "Bool", "ProjectorBeam" )
end

function ENT:HandleShoot( FireInput, active )
	if not SERVER then
		return
	end

	if not FireInput or not active then
		if self._doAttack then
			self:FinishShoot()
		end

		return
	end

	self.charge = self.charge or 0

	if self.charging then
		self.charge = math.min( self.charge + FrameTime() * 22, 100 )

		if self.charge >= 100 then
			self.charging = nil

			if IsValid( self.StartSND ) then
				self.StartSND:Stop()
			end
		end
	end

	self:SetProjectorBeam( false )

	if not self.charging and self.charge > 0 and self:TurretInRange() then
		self:ShootGun()
	end

	local fire = self:GetProjectorBeam()

	if self._oldFire ~= fire then
		self._oldFire = fire

		if IsValid( self.TurretSND ) then
			if fire then
				self.TurretSND:Play()
			else
				self.TurretSND:Stop()
			end
		end
	end
end

function ENT:ChargeGun()
	if not SERVER or self._doAttack or self._HunterScreamEnd then
		return
	end

	self._doAttack = true
	self.charging = true
	self.charge = 0
	self._oldFire = false

	self:SetTargetSpeed( 0 )
	self:SetTargetSteer( 0 )
	self:SetProjectorBeam( false )

	local id = self:LookupSequence( "hunter_weaponattack_moac_01" )

	if id >= 0 then
		self:ResetSequence( id )
		self:SetCycle( 0 )
		self:SetPlaybackRate( 1 )
	end

	if IsValid( self.TurretSND ) then
		self.TurretSND:Stop()
	end

	if IsValid( self.StartSND ) then
		self.StartSND:Stop()
		self.StartSND:Play()
	end
end

function ENT:FinishShoot()
	if not SERVER then
		return
	end

	local wasActive = self._doAttack or self._oldFire

	self._doAttack = nil
	self.charging = nil
	self.charge = 0
	self._oldFire = false

	self:SetProjectorBeam( false )

	if IsValid( self.StartSND ) then
		self.StartSND:Stop()
	end

	if IsValid( self.TurretSND ) then
		self.TurretSND:Stop()
	end

	if wasActive and IsValid( self.StopSND ) then
		self.StopSND:PlayOnce()
	end
end

function ENT:TraceProjectorBeam()
	if not self:TurretInRange() then
		return
	end

	local id = self:LookupAttachment( "face_gun_muzzle" )
	local muzzle = self:GetAttachment( id )
	if not id or id <= 0 then
		return
	end
	if not muzzle then return end

	-- Исключаем собственный корпус и детали техники.
	local filter = { self }
	local seen = {
		[self] = true,
	}

	local function Add( ent )
		if not IsValid( ent ) or seen[ent] then
			return
		end
		seen[ent] = true
		filter[#filter + 1] = ent
	end

	Add( self:GetDriver() )
	if self.GetCrosshairFilterEnts then
		for _, ent in pairs( self:GetCrosshairFilterEnts() or {} ) do
			Add( ent )
		end
	end

	-- Дополнительно исключаем все вложенные дочерние сущности.
	local queue = { self }
	local visited = {
		[self] = true,
	}
	local index = 1

	while queue[index] do
		local parent = queue[index]
		index = index + 1
		if IsValid( parent ) then
			for _, child in ipairs( parent:GetChildren() ) do
				if IsValid( child ) and not visited[child] then
					visited[child] = true
					Add( child )
					queue[#queue + 1] = child
				end
			end
		end
	end

	local start = muzzle.Pos
	local aimTrace = self:GetEyeTrace()
	local direction = aimTrace.HitPos - start

	if direction:LengthSqr() < 1 then
		direction = self:GetAimVector()
	else
		direction:Normalize()
	end

	local trace = util.TraceLine( {
		start = start,
		endpos = start + direction * 500000,
		filter = filter,
		mask = MASK_SHOT,
	} )

	return trace, start, direction
end

function ENT:TurretInRange()
	local ID = self:LookupAttachment( "face_gun" )
	local Muzzle = self:GetAttachment( ID )
	if not Muzzle then return true end

	local Dir1 = Muzzle.Ang:Forward()
	local Dir2 = self:GetAimVector() 

	return self:AngleBetweenNormal( Dir1, Dir2 ) < 30
end

function ENT:ShootGun( ent )
	local base = self:GetVehicle()
	if not IsValid( base ) then return end
	
	if not self:TurretInRange() then
		if IsValid( self.TurretSND ) then
			self.TurretSND:Stop()
		end

		return true
	end
	
	-- Le faisceau est animé à chaque image, les impacts ont leur propre cadence.
	if CurTime() < (self.PPNextBeam or 0) then
		self:SetProjectorBeam(true)
		return
	end
	self.PPNextBeam = CurTime() + 0.1
	self.charge = math.max(0, self.charge - 1)

	local trace = base:TraceProjectorBeam()
	if not trace then
		return
	end
	self:SetProjectorBeam( true )
	
	local ID = base:LookupAttachment( "face_gun")
	local Muzzle = base:GetAttachment( ID )
	if not Muzzle then return end
		
	local Pos = Muzzle.Pos
	local Dir = (self:GetEyeTrace().HitPos - Pos):GetNormalized()

	local bullet = {}
	bullet.Src 	= Pos
	bullet.Dir 	= Dir
	bullet.Force	= 32700
	bullet.HullSize 	= 1
	bullet.Damage = 98
	bullet.Callback = function(_, tr, dmginfo)
		if IsValid(tr.Entity) and (tr.Entity:IsPlayer() or tr.Entity:IsNPC() or tr.Entity:IsNextBot()) then
			dmginfo:SetDamage(70)
		end
	end
	bullet.SplashDamage = 17
	bullet.SplashDamageRadius = 99
	bullet.SplashDamageType = DMG_BLAST
	bullet.Velocity = 100000
	bullet.Spread 	= Vector(0,0,0)
	bullet.TracerName = ""
	bullet.SplashDamageEffect = ""
	bullet.EnableBallistics = false
	bullet.Attacker 	= self:GetDriver()
	self:LVSFireBullet( bullet )
end

function ENT:InitWeapons()
	local weapon = {}
	weapon.Icon = Material( "lvs/weapons/ammo/plasma_heavy.png" )
	weapon.Ammo = -1
	weapon.Delay = 0.08
	weapon.HeatRateUp = 0.1
	weapon.HeatRateDown = 0.1
	weapon.UseableByAI = true
	weapon.OnThink = function( ent, active )
		if not SERVER then return end

		local canControl = ent:GetAI() or IsValid( ent:GetDriver() )

		local enabled = active and canControl and ent:GetEngineActive() and ent:GetHP() > 0

		ent:HandleShoot(
			ent._doAttack == true and enabled,
			enabled
		)
	end
	weapon.StartAttack = function( ent )
	
		ent:ChargeGun()
	end
	weapon.FinishAttack = function( ent )
	
		ent:FinishShoot()
		ent:SetProjectorBeam( false )
	end
	weapon.Attack = function( ent ) end
	weapon.HudPaint = function( ent, X, Y, ply )	
		local Pos2D = ent:GetEyeTrace().HitPos:ToScreen()

		local Col =  ent:TurretInRange() and Color(255,255,255,255) or Color(255,0,0,255)

		ent:PaintCrosshairCenter( Pos2D, Col )
		ent:LVSPaintHitMarker( Pos2D )
	end
	self:AddWeapon( weapon )
	
	local weapon = {}
	weapon.Icon = Material( "lvs/weapons/melee.png" )
	weapon.Ammo = -1
	weapon.Delay = 3.8
	weapon.HeatRateUp = 0
	weapon.HeatRateDown = 0
	weapon.UseableByAI = false
	weapon.Damage = 950
	weapon.Radius = 235
	weapon.Force = 50000
	weapon.AnimationRate = 0.6
	weapon.HitCycle = 0.74
	weapon.SwingSound = "LVS.CEPH_HUNTER_SCREAM_03"
	weapon.HitSound = "LVS.CEPH_HUNTER_FOOTSTEP"
	weapon.Attack = function( ent )
		if not SERVER then
			return
		end

		if ent._HunterScreamEnd or ent._doAttack
			or ent._HunterGunReverse then
			return
		end

		if ent:GetHP() <= 0 or not ent:GetEngineActive()
			or ent:GetIsCarried() or ent:GetIsRagdoll()
			or not ent:HitGround() then
			return
		end

		local id = ent:LookupSequence( "hunter_melee_01" )
		local footID = ent:LookupAttachment( "frontLegRight12" )
		if id < 0 or not footID or footID <= 0 then return end

		local rate = math.max( weapon.AnimationRate, 0.01 )
		local duration = ent:SequenceDuration( id ) / rate
		if duration <= 0 then return end

		ent:SetTargetSpeed( 0 )
		ent:SetTargetSteer( 0 )

		local finish = CurTime() + duration
		ent._HunterScreamEnd = finish
		ent._HunterScreamSound = nil

		ent:EmitSound( weapon.SwingSound )

		ent:ResetSequence( id )
		ent:SetCycle( 0 )
		ent:SetPlaybackRate( rate )
		ent:SetNextAttack(
			CurTime() + math.max( weapon.Delay, duration )
		)

		timer.Simple(
			duration * math.Clamp( weapon.HitCycle, 0, 0.99 ),
			function()
				if not IsValid( ent ) then return end

				if ent:GetHP() <= 0 or not ent:GetEngineActive()
					or ent:GetIsCarried() or ent:GetIsRagdoll()
					or not ent:HitGround() then
					return
				end

				if ent._HunterScreamEnd ~= finish
					or ent:GetSequence() ~= id then
					return
				end

				local foot = ent:GetAttachment( footID )
				if not foot then return end

				ent:EmitSound( weapon.HitSound )

				local driver = ent:GetDriver()
				local attacker = IsValid( driver ) and driver or ent

				LVS:BlastDamage(
					foot.Pos + Vector( 0, 0, 15 ),
					Vector( 0, 0, -1 ),
					attacker,
					ent,
					weapon.Damage,
					DMG_CRUSH + DMG_VEHICLE,
					weapon.Radius,
					weapon.Force
				)
			end
		)
	end
	self:AddWeapon( weapon )
	
	local weapon = {}
	weapon.Icon = Material( "lvs/weapons/repair.png" )
	weapon.Ammo = -1
	weapon.Delay = 21
	weapon.HeatRateUp = 1
	weapon.HeatRateDown = 0.1
	weapon.UseableByAI = false
	-- Сколько здоровья восстанавливать за использование.
	weapon.HealAmount = 1080
	weapon.RegenerateSequence = "hunter_regenerate_01"
	weapon.RegenerateSound = "LVS.CEPH_HUNTER_SCREAM_01"
	weapon.Attack = function( ent )
		if not SERVER then return end

		if ent._HunterScreamEnd or ent._doAttack then return end
		if ent:GetHP() <= 0 or not ent:GetEngineActive() then return end
		if ent:GetIsCarried() or ent:GetIsRagdoll() or not ent:HitGround() then return end

		local health = ent:GetHP()
		local maxHealth = ent:GetMaxHP()
		if health >= maxHealth then return end

		local id = ent:LookupSequence( weapon.RegenerateSequence )
		if id < 0 then return end
		local duration = ent:SequenceDuration( id )
		if duration <= 0 then return end

		ent:SetTargetSpeed( 0 )
		ent:SetTargetSteer( 0 )

		-- Используем существующую блокировку анимации и движения.
		ent._HunterScreamEnd = CurTime() + duration
		ent._HunterScreamSound = nil
		
		ent:ResetSequence( id )
		ent:SetCycle( 0 )
		ent:SetPlaybackRate( 1 )
		ent:SetHP(
			math.min(
				health + math.max( weapon.HealAmount, 0 ),
				maxHealth
			)
		)
		ent:SetNextAttack(
			CurTime() + math.max( weapon.Delay, duration )
		)
		if weapon.RegenerateSound ~= "" then
			ent._HunterScreamSound = weapon.RegenerateSound

			ent:EmitSound( weapon.RegenerateSound )
		end
	end
	self:AddWeapon( weapon )

	local weapon = {}
	weapon.Icon = Material( "lvs/weapons/horn.png" )
	weapon.Ammo = -1
	weapon.Delay = 8
	weapon.HeatRateUp = 0
	weapon.HeatRateDown = 0
	weapon.UseableByAI = false
	weapon.ScreamSound = "LVS.CEPH_HUNTER_SCREAM_2"
	weapon.ScreamSequences = {
		"hunter_scream_02",
	}
	weapon.Attack = function( ent )
		if not SERVER or ent._HunterScreamEnd then
			return
		end
		if ent:GetHP() <= 0 or not ent:GetEngineActive() then
			return
		end
		if ent:GetIsCarried() or ent:GetIsRagdoll() or not ent:HitGround() then
			return
		end

		local name = weapon.ScreamSequences[math.random( #weapon.ScreamSequences )]
		local id = ent:LookupSequence( name )

		if id < 0 then
			return
		end

		local duration = ent:SequenceDuration( id )
		if duration <= 0 then
			return
		end

		ent:SetTargetSpeed( 0 )
		ent:SetTargetSteer( 0 )

		ent._HunterScreamEnd = CurTime() + duration
		ent._HunterScreamSound = weapon.ScreamSound

		ent:ResetSequence( id )
		ent:SetCycle( 0 )
		ent:SetPlaybackRate( 1 )

		ent:EmitSound( weapon.ScreamSound )
	end
	self:AddWeapon( weapon )
	
	local weapon = {}
	weapon.Icon = Material( "lvs/weapons/horn.png" )
	weapon.Ammo = -1
	weapon.Delay = 8
	weapon.HeatRateUp = 0
	weapon.HeatRateDown = 0
	weapon.UseableByAI = false
	weapon.ScreamSound = "LVS.CEPH_HUNTER_SCREAM_1"
	weapon.ScreamSequences = {
		"hunter_scream_01",
	}
	weapon.Attack = function( ent )
		if not SERVER or ent._HunterScreamEnd then
			return
		end
		if ent:GetHP() <= 0 or not ent:GetEngineActive() then
			return
		end
		if ent:GetIsCarried() or ent:GetIsRagdoll() or not ent:HitGround() then
			return
		end

		local name = weapon.ScreamSequences[math.random( #weapon.ScreamSequences )]
		local id = ent:LookupSequence( name )

		if id < 0 then
			return
		end

		local duration = ent:SequenceDuration( id )
		if duration <= 0 then
			return
		end

		ent:SetTargetSpeed( 0 )
		ent:SetTargetSteer( 0 )

		ent._HunterScreamEnd = CurTime() + duration
		ent._HunterScreamSound = weapon.ScreamSound

		ent:ResetSequence( id )
		ent:SetCycle( 0 )
		ent:SetPlaybackRate( 1 )

		ent:EmitSound( weapon.ScreamSound )
	end
	self:AddWeapon( weapon )
end

function ENT:GetContraption()
	return {self}
end

function ENT:GetAimVector()
	if self:GetAI() then
		local aim = self:GetAIAimVector()

		if aim:LengthSqr() > 0.001 then
			return aim:GetNormalized()
		end

		return self:GetForward()
	end

	local driver = self:GetDriver()

	if IsValid( driver ) then
		return driver:GetAimVector()
	end

	return self:GetForward()
end

