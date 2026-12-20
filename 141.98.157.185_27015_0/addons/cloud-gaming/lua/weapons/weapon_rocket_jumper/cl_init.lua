-- oink.industries
-- lua source: addons/cloud-gaming/lua/weapons/weapon_rocket_jumper/cl_init.lua
include("shared.lua")

SWEP.Slot = 4
SWEP.SlotPos = 2
SWEP.DrawAmmo = true
SWEP.DrawCrosshair = true

local PACK_MODEL = Model("models/cg/rocket_jumper/rocket_jumper_pack.mdl")
local PACK_LIFE = 5
local PACK_LENGTH = 34
local FLASH = "effects/muzzleflash1"
local FLASH_AHEAD = 6
local SMOKE = {}
for i = 1, 9 do
	SMOKE[i] = "particle/smokesprites_000" .. i
end

local function ViewModelToWorld(pos, setup)
	local origin, angles = setup.origin, setup.angles
	local factor = math.tan(math.rad(setup.fov / 2)) / math.tan(math.rad(setup.fovviewmodel / 2))
	local offset = pos - origin
	local forward, right, up = angles:Forward(), angles:Right(), angles:Up()
	return origin + right * (offset:Dot(right) * factor) + up * (offset:Dot(up) * factor) + forward * offset:Dot(forward)
end

function SWEP:PreDrawViewModel(viewModel)
	self.ViewSetup = render.GetViewSetup()
	self:UpdatePackBodygroups(viewModel)
end

function SWEP:InFirstPerson()
	local owner = self.Owner
	return owner == LocalPlayer() && !owner:ShouldDrawLocalPlayer()
end

function SWEP:MuzzlePos(tube)
	local name = "muzzle" .. tube
	if self:InFirstPerson() then
		local viewModel = self.Owner:GetViewModel()
		local muzzle = IsValid(viewModel) && self.ViewSetup && viewModel:GetAttachment(viewModel:LookupAttachment(name))
		if !muzzle then return end
		return ViewModelToWorld(muzzle.Pos, self.ViewSetup), muzzle.Ang:Forward()
	end
	local muzzle = self:GetAttachment(self:LookupAttachment(name))
	if !muzzle then return end
	return muzzle.Pos, self.Owner:GetAimVector()
end

function SWEP:CustomAmmoDisplay()
	self.AmmoDisplay = self.AmmoDisplay || {Draw = true}
	self.AmmoDisplay.PrimaryClip = self:Clip1()
	return self.AmmoDisplay
end

local function Puff(emitter, pos, velocity, life, startSize, endSize, alpha)
	local particle = emitter:Add(SMOKE[math.random(#SMOKE)], pos)
	if !particle then return end
	particle:SetVelocity(velocity)
	particle:SetDieTime(life)
	particle:SetStartSize(startSize)
	particle:SetEndSize(endSize)
	particle:SetStartAlpha(alpha)
	particle:SetEndAlpha(0)
	particle:SetRoll(math.Rand(0, 360))
	particle:SetRollDelta(math.Rand(-1, 1))
	particle:SetAirResistance(120)
	particle:SetColor(150, 150, 150)
	particle:SetLighting(true)
end

local function EmitFlash(emitter, pos, firstPerson)
	local flash = emitter:Add(FLASH, pos)
	if !flash then return end
	flash:SetDieTime(0.07)
	flash:SetStartSize(firstPerson && 6 || 14)
	flash:SetEndSize(firstPerson && 3 || 6)
	flash:SetStartAlpha(255)
	flash:SetEndAlpha(0)
	flash:SetRoll(math.Rand(0, 360))
end

local function EmitMuzzleSmoke(emitter, pos, direction, firstPerson)
	for _ = 1, 5 do
		Puff(emitter, pos, direction * math.Rand(40, 140) + VectorRand() * 20, math.Rand(0.6, 1.1), firstPerson && 2 || 5, math.Rand(12, 22), 110)
	end
end

local function EmitBackblast(emitter, muzzle, direction)
	local back = muzzle - direction * PACK_LENGTH
	for _ = 1, 8 do
		Puff(emitter, back, -direction * math.Rand(120, 320) + VectorRand() * 40, math.Rand(0.8, 1.6), 6, math.Rand(24, 40), 120)
	end
end

local FIRE = {}

function FIRE:Init(data)
	local weapon = data:GetEntity()
	if !IsValid(weapon) || !IsValid(weapon.Owner) || !weapon.MuzzlePos then return end
	local muzzle, direction = weapon:MuzzlePos(data:GetAttachment())
	if !muzzle then return end
	local firstPerson = weapon:InFirstPerson()
	local pos = muzzle + direction * FLASH_AHEAD
	local emitter = ParticleEmitter(pos)
	EmitFlash(emitter, pos, firstPerson)
	EmitMuzzleSmoke(emitter, pos, direction, firstPerson)
	if !firstPerson then
		EmitBackblast(emitter, muzzle, direction)
	end
	emitter:Finish()
end

function FIRE:Think()
	return false
end

function FIRE:Render()
end

effects.Register(FIRE, "rocket_jumper_fire")

local PACK = {}

function PACK:Init(data)
	local prop = ents.CreateClientProp(PACK_MODEL)
	if !IsValid(prop) then return end
	prop:SetPos(data:GetOrigin())
	prop:SetAngles(data:GetAngles())
	prop:Spawn()
	local phys = prop:GetPhysicsObject()
	if IsValid(phys) then
		phys:SetVelocity(data:GetStart())
		phys:AddAngleVelocity(Vector(math.Rand(-60, 60), math.Rand(-60, 60), math.Rand(-120, 120)))
	end
	SafeRemoveEntityDelayed(prop, PACK_LIFE)
end

function PACK:Think()
	return false
end

function PACK:Render()
end

effects.Register(PACK, "rocket_jumper_pack")

