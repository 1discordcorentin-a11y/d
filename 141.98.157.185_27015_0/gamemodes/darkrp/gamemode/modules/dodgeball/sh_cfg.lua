-- oink.industries
-- lua source: gamemodes/darkrp/gamemode/modules/dodgeball/sh_cfg.lua
Dodgeball = Dodgeball or {}

Dodgeball.WEAPON_CLASS = "weapon_dodgeball"
Dodgeball.MISSILE_CLASS = "dodgeball_missile"
Dodgeball.TRAINER_CLASS = "dodgeball_trainer"

Dodgeball.MIN_PLAYERS = 2
Dodgeball.BASE_SPEED = 145
Dodgeball.SPEED_PER_RETURN = 48
Dodgeball.FLIGHT_SPEED_RAMP = 14
Dodgeball.MAX_SPEED = 1200
Dodgeball.SPEED_TO_MPH = 0.0568181818
Dodgeball.HOMING_CHASE_TURN_MIN_DEG = 128
Dodgeball.HOMING_CHASE_TURN_MAX_DEG = 290
Dodgeball.HOMING_CHASE_CATCHUP_MULT = 1.35
Dodgeball.HOMING_ORBIT_TURN_MIN_DEG = 46
Dodgeball.HOMING_ORBIT_TURN_MAX_DEG = 92
Dodgeball.HOMING_ORBIT_TURN_MULT_SLOW = 0.22
Dodgeball.HOMING_ORBIT_TURN_MULT_FAST = 0.5
Dodgeball.HOMING_ORBIT_STEER_CAP = 0.42
Dodgeball.HOMING_ORBIT_DIST_MIN = 45
Dodgeball.HOMING_ORBIT_DIST_MAX = 230
Dodgeball.HOMING_ORBIT_MIN_SPEED = 85
Dodgeball.HOMING_ORBIT_PERP_DOT = 0.45
Dodgeball.HOMING_ORBIT_DEGREES_SLOW = 35
Dodgeball.HOMING_ORBIT_DEGREES_FAST = 200
Dodgeball.HOMING_ORBIT_DECAY_RATE = 380
Dodgeball.HOMING_ORBIT_AIM_LAG = 0.12
Dodgeball.HOMING_ORBIT_LAG_MAX = 40
Dodgeball.HOMING_ORBIT_LAG_PULL = 0.38
Dodgeball.HOMING_RECOVER_OFFSET = 120
Dodgeball.HOMING_RECOVER_HEIGHT = 120
Dodgeball.SPAWN_MIN_DISTANCE = 750
Dodgeball.SPAWN_HEIGHT_MIN = 380
Dodgeball.SPAWN_HEIGHT_MAX = 820
Dodgeball.SPAWN_XY_JITTER = 140
Dodgeball.SPAWN_IMMUNITY = 1.35
Dodgeball.HIT_TOUCH_RADIUS_MIN = 3.25
Dodgeball.HIT_TOUCH_RADIUS_MAX = 6.5
Dodgeball.MISSILE_RADIUS = 8
Dodgeball.REFLECT_COOLDOWN = 0.35
Dodgeball.REFLECT_MISSILE_MAX_DIST = 200
Dodgeball.REFLECT_MISSILE_AIM_DOT = 0.72
Dodgeball.REFLECT_AIM_DOT = 0.78
Dodgeball.REFLECT_AIM_MAX_DIST = 2800
Dodgeball.TARGET_IMMUNITY = 0.2
Dodgeball.REFLECT_AIM_FLIGHT = 1.5
Dodgeball.TARGET_BLEEP_SOUND = "buttons/blip1.wav"
Dodgeball.MISSILE_MODEL = "models/hunter/misc/sphere025x025.mdl"
Dodgeball.MISSILE_SCALE = 1.15
Dodgeball.MISSILE_MASS = 4
Dodgeball.MISSILE_PHYS_MAT = "rubber"
Dodgeball.FLOOR_BOUNCE_DAMPING = 0.82
Dodgeball.MIN_BOUNCE_SPEED = 120
Dodgeball.BOUNCE_FREE_FLIGHT_EXTEND = 0.12
Dodgeball.GROUND_FLICK_DOT = -0.22
Dodgeball.FLOOR_NORMAL_Z = 0.55
Dodgeball.TRAINER_MODEL = "models/player/kleiner.mdl"

DarkRP.AddNotifyType("Dodgeball", Color(255, 140, 50))

nw.Register "inDodgeball"
	:Write(net.WriteBool)
	:Read(net.ReadBool)
	:SetLocalPlayer()

function PLAYER:InDodgeball()
	return self:GetNetVar("inDodgeball") == true
end

function Dodgeball.IsTrainer(ent)
	return IsValid(ent) and ent:GetClass() == Dodgeball.TRAINER_CLASS
end

function Dodgeball.SpeedForReturns(returnCount)
	return math.min(Dodgeball.BASE_SPEED + (returnCount or 0) * Dodgeball.SPEED_PER_RETURN, Dodgeball.MAX_SPEED)
end

function Dodgeball.SpeedToMPH(speed)
	return math.Round((speed or 0) * Dodgeball.SPEED_TO_MPH)
end

function Dodgeball.GetMissileSpeedRatio(speed)
	local speedRange = Dodgeball.MAX_SPEED - Dodgeball.BASE_SPEED
	if speedRange <= 0 then
		return 0
	end

	return math.Clamp(((speed or Dodgeball.BASE_SPEED) - Dodgeball.BASE_SPEED) / speedRange, 0, 1)
end

function Dodgeball.OrbitDegreesRequired(missileSpeed)
	local speedRatio = Dodgeball.GetMissileSpeedRatio(missileSpeed)
	return Dodgeball.HOMING_ORBIT_DEGREES_SLOW
		+ (Dodgeball.HOMING_ORBIT_DEGREES_FAST - Dodgeball.HOMING_ORBIT_DEGREES_SLOW) * speedRatio
end

function Dodgeball.GetOrbitTurnMultiplier(missileSpeed)
	local speedRatio = Dodgeball.GetMissileSpeedRatio(missileSpeed)
	return Dodgeball.HOMING_ORBIT_TURN_MULT_SLOW
		+ (Dodgeball.HOMING_ORBIT_TURN_MULT_FAST - Dodgeball.HOMING_ORBIT_TURN_MULT_SLOW) * speedRatio
end

function Dodgeball.GetChaseTurnDegrees(missileSpeed)
	local speedRatio = Dodgeball.GetMissileSpeedRatio(missileSpeed)
	return Dodgeball.HOMING_CHASE_TURN_MIN_DEG
		+ (Dodgeball.HOMING_CHASE_TURN_MAX_DEG - Dodgeball.HOMING_CHASE_TURN_MIN_DEG) * speedRatio
end

function Dodgeball.GetOrbitTurnDegrees(missileSpeed)
	local speedRatio = Dodgeball.GetMissileSpeedRatio(missileSpeed)
	local orbitTurn = Dodgeball.HOMING_ORBIT_TURN_MIN_DEG
		+ (Dodgeball.HOMING_ORBIT_TURN_MAX_DEG - Dodgeball.HOMING_ORBIT_TURN_MIN_DEG) * speedRatio

	return orbitTurn * Dodgeball.GetOrbitTurnMultiplier(missileSpeed)
end

function Dodgeball.GetTouchRadius(missile)
	if !IsValid(missile) then
		return Dodgeball.HIT_TOUCH_RADIUS_MAX
	end

	local speedRatio = Dodgeball.GetMissileSpeedRatio(missile.Speed)
	return Dodgeball.HIT_TOUCH_RADIUS_MIN
		+ (Dodgeball.HIT_TOUCH_RADIUS_MAX - Dodgeball.HIT_TOUCH_RADIUS_MIN) * speedRatio
end

function Dodgeball.GetOrbitEngageBlend(target, fromPos, missile)
	if !IsValid(missile) or !fromPos or !IsValid(target) then
		return 0
	end

	if !Dodgeball.IsInOrbitWindow(target, fromPos) or !Dodgeball.IsTargetOrbitVelocity(target, fromPos) then
		return 0
	end

	local required = Dodgeball.OrbitDegreesRequired(missile.Speed)
	if required <= 0 then
		return 0
	end

	return math.Clamp((missile.OrbitDegrees or 0) / required, 0, 1)
end

function Dodgeball.GetTargetMoveSpeed(target)
	if !IsValid(target) or !target:IsPlayer() then return 0 end
	local velocity = target:GetVelocity()
	return Vector(velocity.x, velocity.y, 0):Length()
end

function Dodgeball.IsInOrbitWindow(target, fromPos)
	if !fromPos or !IsValid(target) then
		return false
	end

	local dist = fromPos:Distance(Dodgeball.GetTargetCenter(target))
	return dist >= Dodgeball.HOMING_ORBIT_DIST_MIN and dist <= Dodgeball.HOMING_ORBIT_DIST_MAX
end

function Dodgeball.IsTargetOrbitVelocity(target, fromPos)
	if !fromPos or !IsValid(target) then
		return false
	end

	if Dodgeball.GetTargetMoveSpeed(target) < Dodgeball.HOMING_ORBIT_MIN_SPEED then
		return false
	end

	local center = Dodgeball.GetTargetCenter(target)
	local toPlayer = center - fromPos
	toPlayer.z = 0
	local flatVel = Vector(target:GetVelocity().x, target:GetVelocity().y, 0)

	if toPlayer:LengthSqr() < 64 or flatVel:LengthSqr() < 1 then
		return false
	end

	toPlayer:Normalize()
	flatVel:Normalize()

	return math.abs(toPlayer:Dot(flatVel)) < Dodgeball.HOMING_ORBIT_PERP_DOT
end

function Dodgeball.HasEarnedOrbit(missile)
	if !IsValid(missile) then
		return false
	end

	return (missile.OrbitDegrees or 0) >= Dodgeball.OrbitDegreesRequired(missile.Speed)
end

function Dodgeball.IsActivelyOrbiting(target, fromPos, missile)
	return Dodgeball.HasEarnedOrbit(missile)
		and Dodgeball.IsInOrbitWindow(target, fromPos)
		and Dodgeball.IsTargetOrbitVelocity(target, fromPos)
end

function Dodgeball.GetTargetAimPoint(target, fromPos, missile)
	local center = Dodgeball.GetTargetCenter(target)
	local engageBlend = Dodgeball.GetOrbitEngageBlend(target, fromPos, missile)

	if engageBlend <= 0 then
		return center
	end

	local velocity = target:GetVelocity()
	local flatVel = Vector(velocity.x, velocity.y, 0)
	local lagOffset = flatVel * Dodgeball.HOMING_ORBIT_AIM_LAG
	local lagLen = lagOffset:Length()
	local lagMax = Dodgeball.HOMING_ORBIT_LAG_MAX

	if IsValid(missile) then
		local slowBonus = 1 - Dodgeball.GetMissileSpeedRatio(missile.Speed)
		lagMax = lagMax + slowBonus * 18
	end

	if lagLen > lagMax then
		lagOffset = lagOffset / lagLen * lagMax
	end

	local orbitAim = center - lagOffset * Dodgeball.HOMING_ORBIT_LAG_PULL
	return LerpVector(engageBlend, center, orbitAim)
end

