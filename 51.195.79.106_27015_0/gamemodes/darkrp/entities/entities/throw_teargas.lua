-- oink.industries
-- lua source: gamemodes/darkrp/entities/entities/throw_teargas.lua
AddCSLuaFile()
DEFINE_BASECLASS("base_gmodentity")

ENT.Type = "anim"
ENT.Base = "base_gmodentity"
ENT.RenderGroup = RENDERGROUP_BOTH
ENT.Model = Model("models/weapons/w_eq_smokegrenade.mdl")

function ENT:SetupDataTables()
	self:NetworkVar("Bool", 0, "Active")
end

if SERVER then
	local function clearGasPath(startPos, endPos, filter)
		local trace = util.TraceLine({
			start = startPos,
			endpos = endPos,
			mask = MASK_SOLID,
			filter = filter,
		})
		return not trace.Hit and not trace.StartSolid
	end

	function ENT:CanGasReach(pl)
		local startPos = self:WorldSpaceCenter()
		local endPos = pl:EyePos()
		local filter = {self, pl}

		if clearGasPath(startPos, endPos, filter) then return true end

		local direction = endPos - startPos
		local offset = Vector(-direction.y, direction.x, 0):GetNormalized() * 64

		-- Check every segment so a side sample cannot leak through a wall or floor.
		for side = -1, 1, 2 do
			local aroundStart = startPos + offset * side
			local aroundEnd = endPos + offset * side

			if clearGasPath(startPos, aroundStart, filter)
				and clearGasPath(aroundStart, aroundEnd, filter)
				and clearGasPath(aroundEnd, endPos, filter) then
				return true
			end
		end

		return false
	end

	function ENT:Initialize()
		self:SetModel(self.Model)
		self:PhysicsInit(SOLID_VPHYSICS)
		self:SetMoveType(MOVETYPE_VPHYSICS)
		self:SetSolid(SOLID_VPHYSICS)
		self:PhysWake()
		self.activateAt = CurTime() + 2
		self:SetActive(false)
	end

	function ENT:Think()
		if not IsValid(self:GetOwner()) then
			self:Remove()
			return
		end

		local now = CurTime()

		if not self:GetActive() and now >= self.activateAt then
			self:EmitSound("weapons/smokegrenade/sg_explode.wav")
			self:SetActive(true)
			self.removeAt = now + 90
		end

		if self.removeAt and now >= self.removeAt then
			self:Remove()
			return
		end

		if self:GetActive() then
			for _, pl in ipairs(ents.FindInSphere(self:GetPos(), 300)) do
				if pl:IsPlayer() and pl:Alive() and not pl:GetNoDraw() and self:CanGasReach(pl) then
					pl:GetStat("teargas"):Expose()
				end
			end
		end

		self:NextThink(now + .1)
		return true
	end

	function ENT:PhysicsCollide()
		if (self.nextHitSound or 0) > CurTime() then return end

		self.nextHitSound = CurTime() + .1
		self:EmitSound("weapons/smokegrenade/grenade_hit1.wav")
	end

	function ENT:GravGunPickupAllowed()
		return false
	end

	return
end

function ENT:Think()
	if self:GetActive() then
		local pos = self:GetPos()
		local emitter = ParticleEmitter(pos, false)

		if emitter then
			local particle = emitter:Add("particles/smokey", pos)

			if particle then
				particle:SetVelocity(self:GetUp() * math.Rand(10, 30))
				particle:SetDieTime(2)
				particle:SetStartAlpha(10)
				particle:SetStartSize(math.Rand(16, 32))
				particle:SetEndSize(math.Rand(128, 512))
				particle:SetRoll(math.Rand(-.2, .2))
				particle:SetColor(255, 255, 255)
			end

			emitter:Finish()
		end
	end

	self:SetNextClientThink(CurTime() + .1)
	return true
end

