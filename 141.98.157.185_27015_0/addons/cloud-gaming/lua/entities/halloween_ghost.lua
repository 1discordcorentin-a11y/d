-- oink.industries
-- lua source: addons/cloud-gaming/lua/entities/halloween_ghost.lua
AddCSLuaFile()

ENT.Base = "base_anim"
ENT.Type = "anim"
ENT.PrintName = "Halloween Ghost"
ENT.Category = "Cloud"
ENT.Spawnable = false
ENT.AdminSpawnable = false
ENT.AutomaticFrameAdvance = true

ENT.GhostModel = "models/zerochain/props_pumpkinnight/zpn_ghost.mdl"
ENT.GhostHealth = 150
ENT.SeekSpeed = 430
ENT.CarrySpeed = 190
ENT.TurnRate = 4
ENT.BobHeight = 5
ENT.GrabRange = 70
ENT.CarryTime = 16
ENT.CarryHeight = 70
ENT.GrabCooldown = 30
ENT.Lifetime = 90

local LIFT_TIME = 0.5
local LAND_TIME = 0.75
local LIFT_HEIGHT = 32
local RAMP_TIME = 0.5

function ENT:SetupDataTables()
	self:NetworkVar("Entity", 0, "CarryPlayer")
	self:NetworkVar("Vector", 0, "CarryOrigin")
	self:NetworkVar("Vector", 1, "CarryTarget")
	self:NetworkVar("Vector", 2, "CarryLanding")
	self:NetworkVar("Float", 0, "CarryStart")
	self:NetworkVar("Float", 1, "CarryDuration")
end

local function Ease(frac)
	frac = math.Clamp(frac, 0, 1)
	return frac * frac * (3 - 2 * frac)
end

function ENT:CarryPosition(time)
	local elapsed = time - self:GetCarryStart()
	local origin = self:GetCarryOrigin()
	local lifted = origin + Vector(0, 0, LIFT_HEIGHT)
	if elapsed < LIFT_TIME then
		return LerpVector(Ease(elapsed / LIFT_TIME), origin, lifted)
	end

	elapsed = elapsed - LIFT_TIME
	local duration = self:GetCarryDuration()
	local target = self:GetCarryTarget()
	if elapsed < duration then
		local ramp = math.min(RAMP_TIME, duration * 0.5)
		local distance
		if elapsed < ramp then
			distance = elapsed * elapsed / (2 * ramp)
		elseif elapsed > duration - ramp then
			distance = duration - ramp - (duration - elapsed) ^ 2 / (2 * ramp)
		else
			distance = elapsed - ramp * 0.5
		end
		return LerpVector(distance / (duration - ramp), lifted, target)
	end

	return LerpVector(Ease((elapsed - duration) / LAND_TIME), target, self:GetCarryLanding())
end

function ENT:PlayerTrace(ply, from, to)
	local mins, maxs = ply:GetHull()
	if ply:Crouching() then mins, maxs = ply:GetHullDuck() end
	return util.TraceHull({
		start = from,
		endpos = to,
		mins = mins,
		maxs = maxs,
		mask = MASK_PLAYERSOLID,
		collisiongroup = COLLISION_GROUP_PLAYER_MOVEMENT,
		filter = {self, ply},
	})
end

hook.Add("Move", "Halloween.GhostCarry", function(ply, mv)
	local ghost = ply:GetNWEntity("HalloweenGhost")
	if !IsValid(ghost) || ghost:GetClass() ~= "halloween_ghost" || ghost:GetCarryPlayer() ~= ply || !ply:Alive() then return end
	if SERVER && !ghost:HasActiveTurf() then
		ghost:Release()
		ghost:Remove()
		return
	end
	if ghost:GetCarryDuration() <= 0 then return end
	if CurTime() > ghost:GetCarryStart() + LIFT_TIME + ghost:GetCarryDuration() + LAND_TIME then return end

	local pos = mv:GetOrigin()
	local delta = ghost:CarryPosition(CurTime()) - pos
	local maxStep = ghost.CarrySpeed * 1.5 * FrameTime()
	if delta:Length() > maxStep then delta = delta:GetNormalized() * maxStep end
	local tr = ghost:PlayerTrace(ply, pos, pos + delta)
	local nextPos = pos
	if !tr.StartSolid then
		nextPos = tr.HitPos
		if tr.Hit then
			local remaining = delta * (1 - tr.Fraction)
			local slide = remaining - tr.HitNormal * remaining:Dot(tr.HitNormal)
			local along = ghost:PlayerTrace(ply, nextPos, nextPos + slide)
			if !along.StartSolid then nextPos = along.HitPos end
		end
	end

	mv:SetOrigin(nextPos)
	mv:SetVelocity(vector_origin)
	mv:SetForwardSpeed(0)
	mv:SetSideSpeed(0)
	mv:SetUpSpeed(0)
	if SERVER then
		ghost.CarryBlocked = delta:LengthSqr() > 1 && nextPos:DistToSqr(pos) < 0.01
	end
	return true
end)

hook.Add("FinishMove", "Halloween.GhostCarryGround", function(ply, mv)
	local ghost = ply:GetNWEntity("HalloweenGhost")
	if !IsValid(ghost) || ghost:GetClass() ~= "halloween_ghost" || ghost:GetCarryPlayer() ~= ply || !ply:Alive() then return end
	if SERVER && !ghost:HasActiveTurf() then
		ghost:Release()
		ghost:Remove()
		return
	end
	if ghost:GetCarryDuration() <= 0 then return end
	if CurTime() > ghost:GetCarryStart() + LIFT_TIME + ghost:GetCarryDuration() + LAND_TIME then return end
	ply:SetGroundEntity(NULL)
end)

if CLIENT then
	function ENT:Draw()
		self:DrawModel()
	end

	return
end

function ENT:HasActiveTurf()
	return self.Zone ~= nil && self.Turf ~= nil && self.TurfID ~= nil && Turfs && Turfs.Active && Turfs.Active[self.TurfID] == self.Turf && self.Turf.current_zone == self.Zone && timer.Exists("Turf." .. self.TurfID)
end

function ENT:Initialize()
	self:SetModel(self.GhostModel)
	self:SetMoveType(MOVETYPE_NONE)
	self:SetSolid(SOLID_BBOX)
	self:SetCollisionBounds(Vector(-20, -20, 0), Vector(20, 20, 70))
	self:DrawShadow(false)

	self:SetHealth(self.GhostHealth)
	self:SetMaxHealth(self.GhostHealth)

	self.DespawnTime = CurTime() + self.Lifetime
	self.Carrying = nil
	self.Speed = 0

	self:PlayAnim("spawn")
	self:EmitSound("zpn_ghost_puff")

	self:NextThink(CurTime() + 0.5)
end

function ENT:PlayAnim(name)
	if self.CurrentAnimation == name then return end
	self.CurrentAnimation = name
	local seq = self:LookupSequence(name)
	if seq < 0 then return end

	self:ResetSequence(seq)
	self:SetPlaybackRate(1)
end

function ENT:CanGrab(ply)
	if !self:HasActiveTurf() then return false end
	if !IsValid(ply) || !ply:IsPlayer() || !ply:Alive() then return false end
	if ply:InVehicle() then return false end
	if ply.IsHandcuffed && ply:IsHandcuffed() then return false end
	if zpn && zpn.IsHidden(ply) then return false end
	if Cloud.Zone.PositionInSafeAreas(ply:GetPos()) then return false end
	if ply.HalloweenGrabbed && ply.HalloweenGrabbed > CurTime() then return false end
	if IsValid(ply.HalloweenGhost) then return false end

	if self.Zone && !Cloud.Zone.InMapArea(ply, self.Zone) then return false end

	return true
end

function ENT:FindVictim()
	if CurTime() < (self.NextVictimSearch || 0) then return end
	self.NextVictimSearch = CurTime() + 0.3
	local nearest, lastDist

	for _, ply in ipairs(ents.FindInSphere(self:GetPos(), 2000)) do
		if self:CanGrab(ply) then
			local dist = ply:GetPos():Distance(self:GetPos())

			if !lastDist || dist < lastDist then
				nearest = ply
				lastDist = dist
			end
		end
	end

	return nearest
end

function ENT:DropPoint()
	local origin = self.Origin || self:GetPos()
	local away = (self:GetPos() - origin)
	away.z = 0

	if away:Length() < 1 then
		away = Vector(1, 0, 0)
	end

	local target = origin + away:GetNormalized() * (self.DropRange || 4000)
	local spot = Halloween.NavSpot && Halloween.NavSpot(target, 600, Vector(-20, -20, 0), Vector(20, 20, 72))

	return spot || target
end

function ENT:Grab(ply)
	if !self:CanGrab(ply) then return end
	local origin = ply:GetPos()
	local lifted = origin + Vector(0, 0, LIFT_HEIGHT)
	local target = self:DropPoint() + Vector(0, 0, LIFT_HEIGHT)
	local offset = target - lifted
	local maxDistance = self.CarrySpeed * (self.CarryTime - LIFT_TIME - LAND_TIME - RAMP_TIME)
	if offset:Length() > maxDistance then target = lifted + offset:GetNormalized() * maxDistance end
	local floor = self:PlayerTrace(ply, target, target - Vector(0, 0, 1000))
	local landing = target
	if floor.Hit && !floor.StartSolid && floor.HitNormal.z >= 0.7 then
		landing = floor.HitPos + Vector(0, 0, 2)
		target = landing + Vector(0, 0, LIFT_HEIGHT)
	end
	local duration = math.Clamp(lifted:Distance(target) / self.CarrySpeed + RAMP_TIME, 1, self.CarryTime - LIFT_TIME - LAND_TIME)
	self:SetCarryOrigin(origin)
	self:SetCarryTarget(target)
	self:SetCarryLanding(landing)
	self:SetCarryDuration(duration)
	self:SetCarryStart(CurTime())
	self:SetCarryPlayer(ply)
	self.Carrying = ply
	self.CarryUntil = CurTime() + LIFT_TIME + duration + LAND_TIME
	self.CarryGhostOffset = self:GetPos() - origin
	self.CarryBlocked = false
	self.BlockedSince = nil

	ply.HalloweenGhost = self
	ply:SetNWEntity("HalloweenGhost", self)
	ply:EmitSound("zpn_ghost_woow")

	self:PlayAnim("steal")
	hook.Run("Halloween.GhostGrabbed", self, ply)
end

function ENT:Release(skipPosition, completed)
	local ply = self.Carrying
	self.Carrying = nil
	self:SetCarryPlayer(NULL)

	if !IsValid(ply) then return end

	ply.HalloweenGhost = nil
	ply:SetNWEntity("HalloweenGhost", NULL)
	ply.HalloweenGrabbed = CurTime() + self.GrabCooldown
	if !ply:Alive() || skipPosition then return end
	ply:SetVelocity(-ply:GetVelocity())
	hook.Run("Halloween.GhostDropped", self, ply, completed == true)
end

function ENT:MoveTo(goal, speed)
	local ft = FrameTime()

	goal = goal + Vector(0, 0, math.sin(CurTime() * 2 + self:EntIndex()) * self.BobHeight)

	local dir = goal - self:GetPos()
	local dist = dir:Length()

	self.Speed = Lerp(math.Clamp(ft * 2, 0, 1), self.Speed || 0, speed)

	if dist > 1 then
		local step = math.min(dist, self.Speed * ft)
		local nextPos = self:GetPos() + dir:GetNormalized() * step

		self:SetPos(nextPos)
	end

	local face = Vector(dir.x, dir.y, 0)

	if face:Length() > 1 then
		self:SetAngles(LerpAngle(math.Clamp(ft * self.TurnRate, 0, 1), self:GetAngles(), face:Angle()))
	end

	return dist
end

function ENT:Think()
	self:NextThink(CurTime())

	if !self:HasActiveTurf() then
		self:Release()
		self:Remove()
		return true
	end

	if self.Vanishing then return true end

	if CurTime() > self.DespawnTime && !IsValid(self.Carrying) then
		self:Vanish()

		return true
	end

	if IsValid(self.Carrying) then
		if !self.Carrying:Alive() || CurTime() > self.CarryUntil then
			self:Release(false, self.Carrying:Alive() && CurTime() > self.CarryUntil)
			self:Vanish()

			return true
		end

		local frac = Ease((CurTime() - self:GetCarryStart()) / LIFT_TIME)
		local offset = LerpVector(frac, self.CarryGhostOffset, Vector(0, 0, self.CarryHeight))
		self:SetPos(self.Carrying:GetPos() + offset)
		local dir = self:GetCarryTarget() - self:GetCarryOrigin()
		dir.z = 0
		if dir:LengthSqr() > 1 then
			self:SetAngles(LerpAngle(math.Clamp(FrameTime() * self.TurnRate, 0, 1), self:GetAngles(), dir:Angle()))
		end
		if self.CarryBlocked then
			self.BlockedSince = self.BlockedSince || CurTime()
		else
			self.BlockedSince = nil
		end
		if self.BlockedSince && CurTime() - self.BlockedSince > 0.5 then
			self:Release()
			self:Vanish()
		end

		return true
	end

	local victim = self.Victim

	if !self:CanGrab(victim) then
		if IsValid(victim) then
			self:PlayAnim("chase_end")
		end

		victim = self:FindVictim()
		self.Victim = victim

		if IsValid(victim) then
			self:PlayAnim("chase_start")
			self.ChaseLoopAt = CurTime() + 0.8
		end
	end

	if !IsValid(victim) then
		self:PlayAnim("idle")

		return true
	end

	if self.ChaseLoopAt && CurTime() > self.ChaseLoopAt then
		self.ChaseLoopAt = nil
		self:PlayAnim("chase_loop")
	end

	local dist = self:MoveTo(victim:GetPos() + Vector(0, 0, self.CarryHeight), self.SeekSpeed)

	if dist < self.GrabRange && self:Visible(victim) then
		self:Grab(victim)
	end

	return true
end

function ENT:Vanish(animation)
	if self.Vanishing then return end
	self.Vanishing = true

	self:PlayAnim(animation || "hide")
	self:EmitSound("zpn_ghost_hide")
	SafeRemoveEntityDelayed(self, 0.6)
end

function ENT:OnTakeDamage(dmginfo)
	if self.Vanishing then return end

	self:SetHealth(self:Health() - dmginfo:GetDamage())

	if self:Health() > 0 then
		self:EmitSound("zpn_ghost_warn")

		return
	end

	local killer = dmginfo:GetAttacker()

	local carried = self.Carrying
	self:Release()
	hook.Run("Halloween.GhostKilled", self, killer, carried)
	self:Vanish("death")
end

function ENT:OnRemove()
	if IsValid(self.Carrying) then
		self:Release()
	end
end

