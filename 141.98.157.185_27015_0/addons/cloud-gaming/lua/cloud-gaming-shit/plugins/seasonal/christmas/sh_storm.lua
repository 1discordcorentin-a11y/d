-- oink.industries
-- lua source: addons/cloud-gaming/lua/cloud-gaming-shit/plugins/seasonal/christmas/sh_storm.lua
Christmas = Christmas || {}

local STORM_RAMP = 40
local INTO_WIND_SPEED = 0.6
local JUMP_SCALE = 0.71
local AIR_PUSH = 300
local AIR_DRIFT = 120
local SKY_CHECK_HEIGHT = 16384
local BODY_HEIGHT = 40
local MAGIC_KEYS = {
	sw_lightsaber = IN_ATTACK2,
	m9k_sledge_hammer = IN_RELOAD,
	plank = IN_RELOAD,
	weapon_fed = bit.bor(IN_ATTACK2, IN_RELOAD),
}
local STAFF_AREA = {
	[Cloud.MapName] = {Vector(-8574, -8314, 5300), Vector(1224, -480, 7515)},
}

local storm = {start = 0, finish = 0, yaw = 0}
local wind = Vector(1, 0, 0)
local jumper, jumpScale
local staffArea = STAFF_AREA[game.GetMap()]

function Christmas.SetStorm(start, finish, yaw)
	storm.start, storm.finish, storm.yaw = start, finish, yaw
	wind = Angle(0, yaw, 0):Forward()
end

function Christmas.GetStorm()
	return storm.start, storm.finish, storm.yaw
end

function Christmas.StormStrength(time)
	time = time || CurTime()
	return math.Clamp(math.min(time - storm.start, storm.finish - time) / STORM_RAMP, 0, 1)
end

function Christmas.StormFadeEnd(time)
	return time + STORM_RAMP * Christmas.StormStrength(time)
end

function Christmas.StormWind()
	return wind
end

function Christmas.Sheltered(pos)
	local tr = util.TraceLine({start = pos, endpos = pos + Vector(0, 0, SKY_CHECK_HEIGHT), mask = MASK_SOLID_BRUSHONLY})
	return tr.StartSolid || (tr.Hit && !tr.HitSky)
end

function Christmas.StormImmune(ply)
	return ply:IsCloaked() || (staffArea != nil && ply:GetPos():WithinAABox(staffArea[1], staffArea[2]))
end

local function WindSpeedScale(mv, strength)
	local angles = Angle(0, mv:GetMoveAngles().y, 0)
	local wish = angles:Forward() * mv:GetForwardSpeed() + angles:Right() * mv:GetSideSpeed()
	wish:Normalize()

	local into = (1 - wish:Dot(wind)) / 2
	return 1 - (1 - INTO_WIND_SPEED) * strength * into
end

local function PushInAir(mv, strength)
	local velocity = mv:GetVelocity()
	if velocity:Dot(wind) >= AIR_DRIFT then return end

	local limit = math.max(velocity:Length2D(), AIR_DRIFT)
	velocity = velocity + wind * (AIR_PUSH * strength * FrameTime())

	local speed = velocity:Length2D()
	if speed > limit then
		velocity.x = velocity.x * limit / speed
		velocity.y = velocity.y * limit / speed
	end
	mv:SetVelocity(velocity)
end

hook.Add("SetupMove", "Christmas.Storm", function(ply, mv)
	jumper = nil
	local strength = Christmas.StormStrength()
	if strength <= 0 || ply:GetMoveType() != MOVETYPE_WALK || ply:InVehicle() || Christmas.StormImmune(ply) then return end

	local onGround = ply:OnGround()
	local jumping = onGround && mv:KeyPressed(IN_JUMP)
	local moving = mv:GetForwardSpeed() != 0 || mv:GetSideSpeed() != 0
	if onGround && !jumping && !moving then return end
	if Christmas.Sheltered(mv:GetOrigin() + Vector(0, 0, BODY_HEIGHT)) then return end

	if !onGround then
		PushInAir(mv, strength)
		return
	end

	if jumping then
		jumper, jumpScale = ply, Lerp(strength, 1, JUMP_SCALE)
	end

	if moving then
		mv:SetMaxClientSpeed(mv:GetMaxClientSpeed() * WindSpeedScale(mv, strength))
	end
end)

hook.Add("FinishMove", "Christmas.Storm", function(ply, mv)
	if jumper != ply then return end
	jumper = nil

	local velocity = mv:GetVelocity()
	if velocity.z <= 0 then return end

	velocity.z = velocity.z * jumpScale
	mv:SetVelocity(velocity)
end)

local function MagicKeys(wep)
	return MAGIC_KEYS[wep:GetClass()] || (wep.IsMagicMelee && bit.bor(IN_ATTACK2, IN_RELOAD))
end

hook.Add("StartCommand", "Christmas.Storm", function(ply, cmd)
	if !cmd:KeyDown(IN_ATTACK2) && !cmd:KeyDown(IN_RELOAD) then return end
	if Christmas.StormStrength() <= 0 || Christmas.StormImmune(ply) then return end

	local wep = ply:GetActiveWeapon()
	local keys = IsValid(wep) && MagicKeys(wep)
	if !keys || bit.band(cmd:GetButtons(), keys) == 0 then return end
	if Christmas.Sheltered(ply:GetPos() + Vector(0, 0, BODY_HEIGHT)) then return end

	cmd:RemoveKey(keys)
	hook.Run("Christmas.MagicBlocked", ply)
end)

