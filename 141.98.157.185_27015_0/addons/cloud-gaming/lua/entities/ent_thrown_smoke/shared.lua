-- oink.industries
-- lua source: addons/cloud-gaming/lua/entities/ent_thrown_smoke/shared.lua
ENT.Type = "anim"
ENT.Base = "base_gmodentity"
ENT.PrintName = "Smoke Grenade"
ENT.Author = "CG"
ENT.Spawnable = false

if SERVER then
	AddCSLuaFile()
end

local FUSE_TIME = 2
local SMOKE_DURATION = 15
local SMOKE_RADIUS = 300

-- Server-side smoke zone tracking for heartbeat counter-play
if SERVER then
	CG.SmokeZones = CG.SmokeZones or {}
end

function ENT:SetupDataTables()
	self:NetworkVar("Bool", 0, "Smoking")
end

function ENT:Initialize()
	if SERVER then
		self:SetModel(IsMounted("cstrike") and "models/weapons/w_eq_smokegrenade_thrown.mdl" or "models/weapons/2_eq_smokegrenade_thrown.mdl")
		self:PhysicsInit(SOLID_VPHYSICS)
		self:SetMoveType(MOVETYPE_VPHYSICS)
		self:SetSolid(SOLID_VPHYSICS)
		self:SetCollisionGroup(COLLISION_GROUP_WEAPON)

		local phys = self:GetPhysicsObject()
		if IsValid(phys) then
			phys:Wake()
			phys:SetBuoyancyRatio(0)
		end

		self.Detonated = false
		self:SetSmoking(false)

		timer.Simple(FUSE_TIME, function()
			if IsValid(self) then
				self:Detonate()
			end
		end)
	end
end

function ENT:PhysicsCollide(data)
	if data.Speed > 50 then
		self:EmitSound("physics/metal/metal_canister_impact_soft" .. math.random(1, 3) .. ".wav", 60)
	end
end

if SERVER then
	function ENT:OnRemove()
		self:StopSound("ambient/gas/steam2.wav")
	end

	function ENT:Detonate()
		if self.Detonated then return end
		self.Detonated = true

		local pos = self:GetPos()

		self:SetMoveType(MOVETYPE_NONE)
		self:SetSmoking(true)

		local zone = {pos = pos, radius = SMOKE_RADIUS, endTime = CurTime() + SMOKE_DURATION}
		table.insert(CG.SmokeZones, zone)

		self:EmitSound("ambient/gas/steam2.wav", 80)

		timer.Simple(SMOKE_DURATION, function()
			for i, z in ipairs(CG.SmokeZones) do
				if z == zone then
					table.remove(CG.SmokeZones, i)
					break
				end
			end

			if IsValid(self) then
				self:Remove()
			end
		end)
	end
end

if CLIENT then
	function ENT:Draw()
		self:DrawModel()
	end

	function ENT:Think()
		if not self:GetSmoking() then return end

		local pos = self:GetPos()

		if not self.NextSmoke or CurTime() >= self.NextSmoke then
			self.NextSmoke = CurTime() + 0.25

			local count = 2
			if not self.Emitter then
				self.Emitter = ParticleEmitter(pos, false)
				count = 20
			end

			local emitter = self.Emitter
			if emitter then
				for i = 1, count do
					local offset = VectorRand() * SMOKE_RADIUS * 0.4
					offset.z = math.abs(offset.z) * 0.5

					local p = emitter:Add("particle/smokesprites_000" .. math.random(1, 9), pos + offset)
					if p then
						p:SetVelocity(VectorRand() * 20 + Vector(0, 0, math.random(10, 30)))
						p:SetDieTime(math.Rand(5, 7))
						p:SetStartAlpha(math.random(120, 200))
						p:SetEndAlpha(0)
						p:SetStartSize(math.random(80, 140))
						p:SetEndSize(math.random(200, 300))
						p:SetRoll(math.Rand(0, 360))
						p:SetRollDelta(math.Rand(-0.5, 0.5))
						p:SetColor(210, 210, 210)
						p:SetGravity(Vector(0, 0, 5))
						p:SetAirResistance(50)
					end
				end
			end
		end
	end

	function ENT:OnRemove()
		if self.Emitter then
			self.Emitter:Finish()
			self.Emitter = nil
		end
	end
end

