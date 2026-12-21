-- oink.industries
-- lua source: gamemodes/darkrp/entities/entities/throw_molotov.lua
AddCSLuaFile()
DEFINE_BASECLASS("base_gmodentity")

ENT.Type = "anim"
ENT.Base = "base_gmodentity"
ENT.Model = Model("models/props_junk/garbage_glassbottle003a.mdl")
ENT.BreakSound = {
	Sound("physics/glass/glass_sheet_break1.wav"),
	Sound("physics/glass/glass_sheet_break2.wav"),
	Sound("physics/glass/glass_sheet_break3.wav"),
}

PrecacheParticleSystem("env_fire_tiny")
util.PrecacheSound("ambient/fire/mtov_flame2.wav")
util.PrecacheSound("ambient/fire/fire_small_loop1.wav")

function ENT:Initialize()
	if CLIENT then
		ParticleEffectAttach("env_fire_tiny", PATTACH_ABSORIGIN_FOLLOW, self, 0)
		return
	end

	self:SetModel(self.Model)
	self:PhysicsInit(SOLID_VPHYSICS)
	self:SetMoveType(MOVETYPE_VPHYSICS)
	self:SetSolid(SOLID_VPHYSICS)
	self:PrecacheGibs()
	self:PhysWake()

	if self.fireLoop then self.fireLoop:Stop() end

	self.fireLoop = CreateSound(self, "ambient/fire/fire_small_loop1.wav")

	if self.fireLoop then
		self.fireLoop:PlayEx(1, 100)
		self.fireLoop:ChangePitch(70, 1)
	end
end

function ENT:OnRemove()
	if self.fireLoop then self.fireLoop:Stop() end
	if CLIENT then self:StopParticles() end
end

if not SERVER then return end

local noFire = {
	nx_elevator_floor = true,
	nx_elevator_chamber = true,
	nx_elevator_door = true,
	nx_elevator = true,
	fire_node = true,
	entityflame = true,
}

local function ignite(ent, duration, owner)
	if not IsValid(ent) or ent:IsWorld() then return end
	if noFire[ent:GetClass()] then return end
	if ent:GetNoDraw() and (ent:GetClass() ~= "prop_csragdoll" or not darkrp.bodyEvidence.canBurn(ent)) then return end

	ent:Ignite(duration)

	for _, flame in pairs(ents.FindByClassAndParent("entityflame", ent) or {}) do
		flame.Owner = owner
	end
end

function ENT:Think()
	if not IsValid(self:GetOwner()) then self:Remove() end
end

function ENT:PhysicsCollide(col)
	if self.hasCollided then return end

	self.hasCollided = true
	local pos = self:GetPos()
	local inWater = self:WaterLevel() > 0
	local hitPos = Vector(col.HitPos)
	local hitNormal = Vector(col.HitNormal)
	local hitEntity = col.HitEntity
	local static = hitEntity == game.GetWorld() or IsValid(hitEntity)
		and hitEntity:GetMoveType() == MOVETYPE_NONE and not IsValid(hitEntity:GetParent())
	-- CollisionData describes the bottle's contact; probe from the bottle side.
	local surfaceNormal
	if static then
		local approach = hitNormal:Dot(col.OurOldVelocity)
		if approach == 0 then approach = hitNormal:Dot(hitPos - pos) end
		surfaceNormal = approach < 0 and hitNormal or hitNormal * -1
	end
	local owner = self:GetOwner()

	-- Spawning, igniting and removing entities must run outside the physics callback.
	timer.Simple(0, function()
		if not IsValid(self) then return end

		if not IsValid(owner) then
			self:Remove()
			return
		end

		sound.Play(self.BreakSound[math.random(#self.BreakSound)], pos, 75, 100, 1)
		self:GibBreakClient(hitNormal)

		if not inWater then
			timer.Simple(.1, function()
				if not IsValid(owner) then return end

				sound.Play("ambient/fire/mtov_flame2.wav", pos, 75, 100, 1)
			end)

			ignite(hitEntity, 5, owner)

			for _, ent in ipairs(ents.FindInSphere(hitPos, 128)) do
				if ent ~= self and not IsValid(ent:GetParent()) then
					ignite(ent, 3, owner)
				end
			end

			self:SetSolid(SOLID_NONE) -- Do not let the broken bottle intercept the support probe.
			DarkRP.spawnFire(hitPos, 3, 2, 60, owner, surfaceNormal)
		end

		self:Remove()
	end)
end

function ENT:GravGunPickupAllowed()
	return false
end

