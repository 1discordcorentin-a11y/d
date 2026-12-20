-- oink.industries
-- lua source: addons/cloud-gaming/lua/entities/christmas_grinch.lua
AddCSLuaFile()

ENT.Base = "base_nextbot"
ENT.Type = "nextbot"
ENT.PrintName = "Grinch"
ENT.Category = "Cloud"
ENT.Spawnable = false
ENT.AdminSpawnable = false

if CLIENT then return end

ENT.GrinchModel = "models/polycapn/grinch.mdl"
ENT.FallbackModel = "models/player/charple.mdl"
ENT.FallbackColor = Color(110, 170, 40)
ENT.SackModel = "models/items/cs_gift.mdl"
ENT.SackScale = 0.5
ENT.LaughSounds = {
	"vo/ravenholm/madlaugh01.wav",
	"vo/ravenholm/madlaugh02.wav",
	"vo/ravenholm/madlaugh03.wav",
	"vo/ravenholm/madlaugh04.wav",
}
ENT.GrinchHealth = 800
ENT.WalkSpeed = 150
ENT.RunSpeed = 330
ENT.FleeRange = 700
ENT.AttackerMemory = 4
ENT.FleeSearch = 1600
ENT.FleeRepath = 1.5
ENT.GrabRange = 64
ENT.ShoveRange = 72
ENT.ShoveForce = 380
ENT.ShoveLift = 160
ENT.ShoveInterval = 1.5
ENT.MaxStolen = 5
ENT.Lifetime = 300
ENT.RepathInterval = 0.5
ENT.StuckCheck = 1.5
ENT.StuckAttempts = 3
ENT.SkipTime = 30
ENT.LurkRadius = 800
ENT.CorpseTime = 15

function ENT:Initialize()
	local model = util.IsValidModel(self.GrinchModel) && self.GrinchModel || self.FallbackModel
	self:SetModel(model)
	if model == self.FallbackModel then
		self:SetColor(self.FallbackColor)
	end
	self:SetCollisionBounds(Vector(-16, -16, 0), Vector(16, 16, 72))
	self:SetHealth(self.GrinchHealth)
	self:SetMaxHealth(self.GrinchHealth)

	self.loco:SetStepHeight(24)
	self.loco:SetJumpHeight(58)
	self.loco:SetDeathDropHeight(800)
	self.loco:SetAcceleration(700)
	self.loco:SetDeceleration(900)
	self.loco:SetDesiredSpeed(self.WalkSpeed)

	self.Stolen = 0
	self.NextShove = 0
	self.NextLaugh = 0
	self.AttackedAt = 0
	self.Skipped = {}
	self.EscapeTime = CurTime() + self.Lifetime
end

function ENT:BodyUpdate()
	local speed = self.loco:GetVelocity():Length2D()
	local want = ACT_HL2MP_IDLE

	if speed > 20 then
		want = speed > self.WalkSpeed + 40 && ACT_HL2MP_RUN || ACT_HL2MP_WALK
	end

	if self:GetActivity() != want then
		self:StartActivity(want)
	end

	self:BodyMoveXY()
end

function ENT:IsThreat(ply)
	return IsValid(ply) && ply:IsPlayer() && ply:Alive() && ply:GetMoveType() != MOVETYPE_NOCLIP
end

function ENT:NearestThreat(range)
	local nearest, best

	for _, ply in ipairs(ents.FindInSphere(self:GetPos(), range)) do
		if self:IsThreat(ply) then
			local dist = ply:GetPos():DistToSqr(self:GetPos())
			if !best || dist < best then
				nearest, best = ply, dist
			end
		end
	end

	return nearest
end

function ENT:CurrentThreat()
	local near = self:NearestThreat(self.FleeRange)
	if IsValid(near) then return near end
	if CurTime() - self.AttackedAt <= self.AttackerMemory && self:IsThreat(self.Attacker) then return self.Attacker end
end

function ENT:Laugh()
	if self.NextLaugh > CurTime() then return end
	self.NextLaugh = CurTime() + math.Rand(4, 8)

	self:EmitSound(self.LaughSounds[math.random(#self.LaughSounds)], 80, math.random(95, 110))
end

function ENT:Shove(ply)
	if self.NextShove > CurTime() then return end
	self.NextShove = CurTime() + self.ShoveInterval

	local dir = ply:GetPos() - self:GetPos()
	dir.z = 0
	dir:Normalize()

	self.loco:FaceTowards(ply:GetPos())
	self:AddGesture(ACT_HL2MP_GESTURE_RANGE_ATTACK_FIST)
	ply:SetVelocity(dir * self.ShoveForce + Vector(0, 0, self.ShoveLift))
	self:EmitSound("physics/body/body_medium_impact_soft" .. math.random(1, 7) .. ".wav")
	self:Laugh()
end

function ENT:ShowSack()
	if IsValid(self.Sack) then return end

	local sack = ents.Create("prop_dynamic")
	if !IsValid(sack) then return end

	sack:SetModel(self.SackModel)
	sack:SetModelScale(self.SackScale)
	sack:Spawn()
	sack:SetSolid(SOLID_NONE)
	sack:SetMoveType(MOVETYPE_NONE)

	local attachment = self:LookupAttachment("anim_attachment_RH")
	if attachment > 0 then
		sack:SetParent(self, attachment)
		sack:SetLocalPos(vector_origin)
		sack:SetLocalAngles(angle_zero)
	else
		sack:SetPos(self:GetPos() - self:GetForward() * 10 + Vector(0, 0, 40))
		sack:SetParent(self)
	end

	self:DeleteOnRemove(sack)
	self.Sack = sack
end

function ENT:FindPresent()
	if !zpn || !zpn.SpawnedPumpkins then return end
	local nearest, best

	for _, present in ipairs(zpn.SpawnedPumpkins) do
		if IsValid(present) && !present.Smashed && (self.Skipped[present] || 0) < CurTime() && !Cloud.Zone.PositionInSafeAreas(present:GetPos()) then
			local dist = present:GetPos():DistToSqr(self:GetPos())
			if !best || dist < best then
				nearest, best = present, dist
			end
		end
	end

	return nearest
end

function ENT:Grab(present)
	present.Smashed = true
	present:Remove()

	self.Stolen = self.Stolen + 1
	self:AddGesture(ACT_GMOD_GESTURE_ITEM_GIVE)
	self:ShowSack()
	self:Laugh()
	hook.Run("Christmas.GrinchStole", self, self.Stolen)
end

function ENT:GoTo(pos, speed, tolerance, stop)
	local path = Path("Follow")
	path:SetMinLookAheadDistance(100)
	path:SetGoalTolerance(tolerance)
	path:Compute(self, pos)
	if !path:IsValid() then return "failed" end

	local progress, progressAt, attempts = self:GetPos(), CurTime() + self.StuckCheck, 0
	self.loco:SetDesiredSpeed(speed)

	while path:IsValid() do
		local result = stop && stop()
		if result then return result end

		if path:GetAge() > self.RepathInterval then
			path:Compute(self, pos)
		end
		path:Update(self)

		if CurTime() >= progressAt then
			if self:GetPos():DistToSqr(progress) < 16 * 16 || self.loco:IsStuck() then
				attempts = attempts + 1
				if attempts >= self.StuckAttempts then return "stuck" end
				self.loco:ClearStuck()
			else
				attempts = 0
			end
			progress, progressAt = self:GetPos(), CurTime() + self.StuckCheck
		end

		coroutine.yield()
	end

	return "arrived"
end

function ENT:Steal(present)
	local result = self:GoTo(present:GetPos(), self.WalkSpeed, self.GrabRange * 0.5, function()
		if !IsValid(present) || present.Smashed then return "gone" end
		if IsValid(self:CurrentThreat()) then return "threat" end
	end)

	if result == "arrived" && IsValid(present) && !present.Smashed && self:GetRangeTo(present:GetPos()) <= self.GrabRange then
		self:Grab(present)
	elseif result == "stuck" || result == "failed" then
		self.Skipped[present] = CurTime() + self.SkipTime
	end
end

function ENT:FleeSpot(threat)
	local best, bestScore
	local origin, danger = self:GetPos(), threat:GetPos()

	for _, area in ipairs(navmesh.Find(origin, self.FleeSearch, self.loco:GetStepHeight(), self.loco:GetDeathDropHeight())) do
		local pos = area:GetCenter()
		if !area:IsUnderwater() && !Cloud.Zone.PositionInSafeAreas(pos) then
			local score = pos:Distance(danger) - pos:Distance(origin) * 0.3
			if !bestScore || score > bestScore then
				best, bestScore = pos, score
			end
		end
	end

	if best && best:Distance(danger) > origin:Distance(danger) then return best end
end

function ENT:Flee(threat)
	local spot = self:FleeSpot(threat)
	if !spot then
		self.loco:SetDesiredSpeed(0)
		if self:GetRangeTo(threat:GetPos()) <= self.ShoveRange then
			self:Shove(threat)
		end
		coroutine.wait(0.3)
		return
	end

	local repathAt = CurTime() + self.FleeRepath
	self:GoTo(spot, self.RunSpeed, 48, function()
		local near = self:NearestThreat(self.ShoveRange)
		if IsValid(near) then
			self:Shove(near)
		end
		if CurTime() >= repathAt then return "repath" end
	end)
end

function ENT:Lurk()
	local areas = navmesh.Find(self:GetPos(), self.LurkRadius, self.loco:GetStepHeight(), self.loco:GetDeathDropHeight())
	if #areas < 1 then
		coroutine.wait(1)
		return
	end

	local spot = areas[math.random(#areas)]:GetRandomPoint()
	if Cloud.Zone.PositionInSafeAreas(spot) then
		coroutine.wait(1)
		return
	end

	self:GoTo(spot, self.WalkSpeed, 48, function()
		if IsValid(self:CurrentThreat()) then return "threat" end
		if self.Stolen < self.MaxStolen && IsValid(self:FindPresent()) then return "present" end
	end)
	coroutine.wait(math.Rand(1, 3))
end

function ENT:RunBehaviour()
	while true do
		local threat = self:CurrentThreat()

		if IsValid(threat) then
			self:Flee(threat)
		else
			local present = self.Stolen < self.MaxStolen && self:FindPresent()
			if IsValid(present) then
				self:Steal(present)
			else
				self:Lurk()
			end
		end

		coroutine.yield()
	end
end

function ENT:Think()
	if self.Escaping then return end

	if CurTime() >= self.EscapeTime then
		self.Escaping = true
		hook.Run("Christmas.GrinchEscaped", self, self.Stolen)
		self:Remove()
	end
end

function ENT:OnInjured(dmginfo)
	local attacker = dmginfo:GetAttacker()
	if self:IsThreat(attacker) then
		self.Attacker = attacker
		self.AttackedAt = CurTime()
	end
	self:Laugh()
end

function ENT:OnKilled(dmginfo)
	self.Escaping = true
	hook.Run("Christmas.GrinchKilled", self, dmginfo:GetAttacker(), self.Stolen)

	local corpse = self:BecomeRagdoll(dmginfo)
	if IsValid(corpse) then
		SafeRemoveEntityDelayed(corpse, self.CorpseTime)
	end
end

