-- oink.industries
-- lua source: addons/cloud-gaming/lua/weapons/weapon_cg_snowball_blaster/cl_init.lua
include("shared.lua")

SWEP.Slot = 4
SWEP.SlotPos = 3
SWEP.DrawAmmo = true
SWEP.DrawCrosshair = true

local SNOWBALL = SWEP.Snowball
local SPLAT = SWEP.Splat
local FlightPos = SWEP.FlightPos
local BALL_MODEL = "models/cg/snowball/snowball.mdl"
local BALL_SCALE = 0.55
local STREAK_MATERIAL = Material("cg/snowball/sb_streak")
local STREAK_LENGTH, STREAK_WIDTH = 26, 1.6
local STREAK_COLOR = Color(235, 242, 255, 150)
local PUFF = "cg/snowball/sb_puff"
local FLAKE = "cg/snowball/sb_flake"
local CHUNK = "cg/snowball/sb_chunk"
local STREAK = "cg/snowball/sb_streak"
local SPLAT_MATERIALS = {Material("cg/snowball_blaster/sbb_screen_splat1"), Material("cg/snowball_blaster/sbb_screen_splat2"), (Material("cg/snowball_blaster/sbb_screen_splat3"))}
local HIT_SOUND = "cg/snowball/impact.wav"
local CHUNK_SOUNDS = {"cg/snowball/chunk_a.wav", "cg/snowball/chunk_b.wav", "cg/snowball/chunk_c.wav"}
local CHUNK_GRAVITY = Vector(0, 0, -600)
local FLAKE_GRAVITY = Vector(0, 0, -35)
local WORLD_UP, WORLD_FORWARD = Vector(0, 0, 1), Vector(1, 0, 0)
local TURNING_BONES = {"sb_needle", "sb_paddle"}
local DRAW_DISTANCE = 4000
local NEAR_DISTANCE, FAR_DISTANCE = 900, 2500
local MUZZLE_AHEAD = 2
local BLEND_TIME = 0.06
local RENDER_BOUNDS = Vector(64, 64, 64)
local CHECK_INTERVAL = 0.02
local POP_TIME, POP_SCALE = 0.06, 0.82
local ballModel
local splats = {}
local lastSplatSound = 0

local function ViewModelToWorld(pos, setup)
	local origin, angles = setup.origin, setup.angles
	local factor = math.tan(math.rad(setup.fov / 2)) / math.tan(math.rad(setup.fovviewmodel / 2))
	local offset = pos - origin
	local forward, right, up = angles:Forward(), angles:Right(), angles:Up()
	return origin + right * (offset:Dot(right) * factor) + up * (offset:Dot(up) * factor) + forward * offset:Dot(forward)
end

function SWEP:PreDrawViewModel(viewModel)
	self.ViewSetup = render.GetViewSetup()
	self:UpdateHopperBodygroups(viewModel, self:ShownSlices())
	self:TurnNeedle(viewModel)
	self:TurnPaddle(viewModel)
end

function SWEP:PostDrawViewModel(viewModel)
	for _, name in ipairs(TURNING_BONES) do
		local bone = viewModel:LookupBone(name)
		if bone then
			viewModel:ManipulateBoneAngles(bone, angle_zero)
		end
	end
end

function SWEP:TurnNeedle(viewModel)
	local needle = viewModel:LookupBone("sb_needle")
	if !needle then return end
	viewModel:ManipulateBoneAngles(needle, Angle(0, 0, self.GaugeSweep * (1 - self:ShownSnowballs() / self.Primary.ClipSize)))
end

function SWEP:TurnPaddle(viewModel)
	local paddle = viewModel:LookupBone("sb_paddle")
	if !paddle then return end
	viewModel:ManipulateBoneAngles(paddle, Angle(0, (self.PaddleTurn || 0) + 360 * self:PouredFraction(), 0))
end

function SWEP:InFirstPerson()
	local owner = self:GetOwner()
	return owner == LocalPlayer() && !owner:ShouldDrawLocalPlayer()
end

function SWEP:MuzzlePos()
	if self:InFirstPerson() then
		local viewModel = self:GetOwner():GetViewModel()
		local muzzle = IsValid(viewModel) && self.ViewSetup && viewModel:GetAttachment(viewModel:LookupAttachment("muzzle"))
		return muzzle && ViewModelToWorld(muzzle.Pos, self.ViewSetup)
	end
	local muzzle = self:GetAttachment(self:LookupAttachment("muzzle"))
	return muzzle && muzzle.Pos
end

function SWEP:CustomAmmoDisplay()
	self.AmmoDisplay = self.AmmoDisplay || {Draw = true}
	self.AmmoDisplay.PrimaryClip = self:Clip1()
	return self.AmmoDisplay
end

local function SnowShade(pos)
	local light = render.GetLightColor(pos)
	local level = math.Clamp((light.x + light.y + light.z) / 3 * 1.6 + 0.15, 0.2, 1)
	return {236 * level, 242 * level, 255 * level}
end

local function Spray(normal, spread)
	return (normal + VectorRand() * spread):GetNormalized()
end

local function AddParticle(emitter, material, pos, velocity, life, startSize, endSize, alpha, shade)
	local particle = emitter:Add(material, pos)
	if !particle then return end
	particle:SetVelocity(velocity)
	particle:SetDieTime(life)
	particle:SetStartSize(startSize)
	particle:SetEndSize(endSize)
	particle:SetStartAlpha(alpha)
	particle:SetEndAlpha(0)
	particle:SetRoll(math.Rand(0, 360))
	particle:SetColor(shade[1], shade[2], shade[3])
	return particle
end

local function EmitPuffs(emitter, pos, normal, count, shade)
	for _ = 1, count do
		local particle = AddParticle(emitter, PUFF, pos, Spray(normal, 0.9) * math.Rand(50, 160), math.Rand(0.3, 0.5), math.Rand(3, 5), math.Rand(12, 22), 170, shade)
		if particle then particle:SetAirResistance(140) end
	end
end

local function EmitStreaks(emitter, pos, normal, count, shade)
	for _ = 1, count do
		local particle = AddParticle(emitter, STREAK, pos, Spray(normal, 1.1) * math.Rand(250, 600), math.Rand(0.1, 0.22), math.Rand(1, 2), 0.5, 150, shade)
		if particle then
			particle:SetStartLength(math.Rand(10, 22))
			particle:SetEndLength(3)
			particle:SetAirResistance(200)
		end
	end
end

local function EmitChunks(emitter, pos, normal, count, shade)
	for _ = 1, count do
		local size = math.Rand(0.6, 1.4)
		local particle = AddParticle(emitter, CHUNK, pos + normal, Spray(normal, 1) * math.Rand(90, 360), math.Rand(1.2, 2), size, size * 0.6, 255, shade)
		if particle then
			particle:SetGravity(CHUNK_GRAVITY)
			particle:SetCollide(true)
			particle:SetBounce(0.2)
			particle:SetAirResistance(20)
			particle:SetRollDelta(math.Rand(-8, 8))
		end
	end
end

local function EmitFlakes(emitter, pos, normal, count, shade)
	for _ = 1, count do
		local particle = AddParticle(emitter, FLAKE, pos + normal, Spray(normal, 1.2) * math.Rand(40, 260), math.Rand(0.8, 2), math.Rand(0.5, 1.1), 0.3, 230, shade)
		if particle then
			particle:SetAirResistance(150)
			particle:SetGravity(FLAKE_GRAVITY)
			particle:SetRollDelta(math.Rand(-3, 3))
		end
	end
end

local function EmitBlastCone(emitter, pos, direction, scale, shade)
	for _ = 1, 6 do
		local particle = AddParticle(emitter, PUFF, pos, Spray(direction, 0.25) * math.Rand(90, 260), math.Rand(0.2, 0.38), 1.4 * scale, math.Rand(6, 11) * scale, 150, shade)
		if particle then particle:SetAirResistance(180) end
	end
end

local function EmitBlastRing(emitter, pos, direction, scale, shade)
	local side = direction:Cross(WORLD_UP)
	if side:LengthSqr() < 0.01 then side = direction:Cross(WORLD_FORWARD) end
	side:Normalize()
	local up = side:Cross(direction)
	for i = 1, 8 do
		local turn = i / 8 * math.pi * 2 + math.Rand(-0.2, 0.2)
		local ring = side * math.cos(turn) + up * math.sin(turn)
		local particle = AddParticle(emitter, PUFF, pos, (ring * 0.9 + direction * 0.4) * math.Rand(120, 220), math.Rand(0.16, 0.28), scale, math.Rand(3.5, 5.5) * scale, 110, shade)
		if particle then particle:SetAirResistance(260) end
	end
end

local function EmitBlastFlakes(emitter, pos, direction, scale, shade)
	for _ = 1, 6 do
		local particle = AddParticle(emitter, FLAKE, pos, Spray(direction, 0.45) * math.Rand(150, 380), math.Rand(0.25, 0.6), math.Rand(0.35, 0.7) * scale, 0.15, 240, shade)
		if particle then
			particle:SetAirResistance(120)
			particle:SetGravity(FLAKE_GRAVITY)
		end
	end
end

local function EmitMuzzleSnow(pos, direction, firstPerson)
	local scale = firstPerson && 0.5 || 1
	local shade = SnowShade(pos)
	local emitter = ParticleEmitter(pos)
	EmitBlastCone(emitter, pos, direction, scale, shade)
	EmitBlastRing(emitter, pos, direction, scale, shade)
	EmitBlastFlakes(emitter, pos, direction, scale, shade)
	emitter:Finish()
end

local function Burst(pos, normal)
	local distance = EyePos():Distance(pos)
	if distance > FAR_DISTANCE then return end
	local amount = distance > NEAR_DISTANCE && 0.5 || 1
	local shade = SnowShade(pos)
	local emitter = ParticleEmitter(pos)
	EmitPuffs(emitter, pos, normal, math.ceil(12 * amount), shade)
	EmitStreaks(emitter, pos, normal, math.ceil(8 * amount), shade)
	EmitChunks(emitter, pos, normal, math.ceil(12 * amount), shade)
	EmitFlakes(emitter, pos, normal, math.ceil(16 * amount), shade)
	emitter:Finish()
end

local function PlayHitSound(pos)
	sound.Play(HIT_SOUND, pos, 70, math.random(100, 115), 0.5)
	if math.random() < 0.4 then
		sound.Play(CHUNK_SOUNDS[math.random(#CHUNK_SOUNDS)], pos, 65, math.random(125, 150), 0.25)
	end
end

local function PruneSplats(now)
	for index = #splats, 1, -1 do
		if now - splats[index].born >= SPLAT.Life then
			table.remove(splats, index)
		end
	end
end

local function SplatSpot(size)
	local width, height = ScrW(), ScrH()
	local clear = height / 8 + size / 2 + SPLAT.Slide * height
	local x, y
	for _ = 1, 20 do
		local turn = math.Rand(0, math.pi * 2)
		local distance = math.Rand(clear, math.max(clear + 1, width * 0.62))
		x, y = width / 2 + math.cos(turn) * distance, height / 2 + math.sin(turn) * distance
		if x > size * 0.3 && x < width - size * 0.3 && y > size * 0.3 && y < height - size * 0.5 then break end
	end
	return x, y
end

local function PlaySplatSound(now)
	if now - lastSplatSound < SPLAT.SoundGap then return end
	lastSplatSound = now
	LocalPlayer():EmitSound(HIT_SOUND, 60, math.random(110, 125), 0.45)
end

local function MakeRoomForSplat()
	if #splats >= SPLAT.Max then
		table.remove(splats, 1)
	end
end

local function AddSplat()
	local now = RealTime()
	PruneSplats(now)
	MakeRoomForSplat()
	local size = ScrH() * math.Rand(SPLAT.MinSize, SPLAT.MaxSize)
	local x, y = SplatSpot(size)
	table.insert(splats, {born = now, x = x, y = y, size = size, rotation = math.Rand(-18, 18), material = SPLAT_MATERIALS[math.random(#SPLAT_MATERIALS)]})
	PlaySplatSound(now)
end

local function DrawSplat(splat, now, slide)
	local age = now - splat.born
	local fade = age / SPLAT.Life
	local size = splat.size * (POP_SCALE + (1 - POP_SCALE) * math.min(age / POP_TIME, 1))
	surface.SetMaterial(splat.material)
	surface.SetDrawColor(255, 255, 255, 242 * (1 - fade) ^ 1.4)
	surface.DrawTexturedRectRotated(splat.x, splat.y + slide * fade, size, size, splat.rotation)
end

local function DrawSplats()
	if #splats == 0 then return end
	if !LocalPlayer():Alive() then
		table.Empty(splats)
		return
	end
	local now = RealTime()
	PruneSplats(now)
	local slide = SPLAT.Slide * ScrH()
	for _, splat in ipairs(splats) do
		DrawSplat(splat, now, slide)
	end
end

hook.Add("HUDPaintBackground", "CGSnowballBlaster.Splats", DrawSplats)

local function BallModel()
	if IsValid(ballModel) then return ballModel end
	ballModel = ClientsideModel(BALL_MODEL, RENDERGROUP_OPAQUE)
	if !IsValid(ballModel) then return end
	ballModel:SetNoDraw(true)
	ballModel:SetModelScale(BALL_SCALE)
	return ballModel
end

local SHOT = {}

function SHOT:StartFlight(data)
	self.Origin = data:GetOrigin()
	self.Velocity = data:GetStart()
	self.Direction = self.Velocity:GetNormalized()
	self.Fired = CurTime()
	self.CheckedAge = 0
	self.NextCheck = 0
	self.MuzzleOffset = vector_origin
	self.Visible = EyePos():DistToSqr(self.Origin) <= DRAW_DISTANCE * DRAW_DISTANCE
end

function SHOT:StartAtMuzzle(weapon)
	local muzzle = IsValid(weapon) && weapon.MuzzlePos && weapon:MuzzlePos()
	if !muzzle then return end
	self.MuzzleOffset = muzzle - self.Origin
	EmitMuzzleSnow(muzzle + self.Direction * MUZZLE_AHEAD, self.Direction, weapon:InFirstPerson())
end

function SHOT:Init(data)
	local weapon = data:GetEntity()
	self.Shooter = IsValid(weapon) && weapon:GetOwner() || nil
	self:StartFlight(data)
	if !self.Visible then return end
	self:SetRenderBounds(-RENDER_BOUNDS, RENDER_BOUNDS)
	self:StartAtMuzzle(weapon)
end

function SHOT:FlightAge()
	return math.max(CurTime() - self.Fired, 0)
end

function SHOT:EndAge()
	return math.min(self.HitAge || SNOWBALL.Life, SNOWBALL.Life)
end

function SHOT:CheckAhead(age)
	local ahead = math.min(age + CHECK_INTERVAL, SNOWBALL.Life)
	local from = FlightPos(self.Origin, self.Velocity, SNOWBALL.Gravity, self.CheckedAge)
	local trace = util.TraceLine({start = from, endpos = FlightPos(self.Origin, self.Velocity, SNOWBALL.Gravity, ahead), filter = self.Shooter, mask = MASK_SHOT})
	if trace.Hit then
		self.HitAge = self.CheckedAge + (ahead - self.CheckedAge) * trace.Fraction
	end
	self.CheckedAge = ahead
	self.NextCheck = CurTime() + CHECK_INTERVAL
	self:SetPos(from)
end

function SHOT:Think()
	if !self.Visible then return false end
	local age = self:FlightAge()
	if !self.HitAge && CurTime() >= self.NextCheck then
		self:CheckAhead(age)
	end
	return age < self:EndAge()
end

function SHOT:Render()
	local age = self:FlightAge()
	if age >= self:EndAge() then return end
	local pos = FlightPos(self.Origin, self.Velocity, SNOWBALL.Gravity, age) + self.MuzzleOffset * (1 - math.min(age / BLEND_TIME, 1))
	local length = math.min(STREAK_LENGTH, SNOWBALL.Speed * age)
	if length > 0 then
		render.SetMaterial(STREAK_MATERIAL)
		render.DrawBeam(pos, pos - self.Direction * length, STREAK_WIDTH, 0, 1, STREAK_COLOR)
	end
	local ball = BallModel()
	if !ball then return end
	ball:SetPos(pos)
	ball:SetupBones()
	ball:DrawModel()
end

effects.Register(SHOT, "cg_snowball_blaster_shot")

local HIT = {}

function HIT:Init(data)
	local pos, normal, victim = data:GetOrigin(), data:GetNormal(), data:GetEntity()
	local localPlayer = LocalPlayer()
	if IsValid(victim) && victim == localPlayer then
		AddSplat()
		if !localPlayer:ShouldDrawLocalPlayer() then return end
	else
		PlayHitSound(pos)
	end
	Burst(pos, normal)
end

function HIT:Think()
	return false
end

function HIT:Render()
end

effects.Register(HIT, "cg_snowball_blaster_hit")

