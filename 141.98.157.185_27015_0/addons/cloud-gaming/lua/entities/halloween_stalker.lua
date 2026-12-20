-- oink.industries
-- lua source: addons/cloud-gaming/lua/entities/halloween_stalker.lua
AddCSLuaFile()

ENT.Base = "base_nextbot"
ENT.Type = "nextbot"
ENT.PrintName = "Halloween Stalker"
ENT.Category = "Cloud"
ENT.Spawnable = false
ENT.AdminSpawnable = false

ENT.StalkerModel = "models/player/hatman.mdl"
ENT.WeaponModel = "models/raidhwn/weapon_headtaker.mdl"
ENT.WeaponMaterial = "models/raidhwn/weapon_headtaker_haunted"
ENT.HeadMaterial = "models/player/headless_hatman/hhh_pumpkin_glow"
ENT.GlowColor = Color(150, 40, 255)

function ENT:SetupDataTables()
	self:NetworkVar("Entity", 0, "WeaponEnt")
end
ENT.StalkerHealth = 1000
ENT.WalkSpeed = 110
ENT.ChaseSpeed = 360
ENT.AttackDamage = 40
ENT.AttackRange = 90
ENT.AttackInterval = 1.2
ENT.AttackWindup = 0.3
ENT.LandingRecovery = 0.4
ENT.TargetRange = 3000
ENT.Lifetime = 300
ENT.RepathInterval = 0.15
ENT.LeapMinRange = 250
ENT.LeapMaxRange = 1200
ENT.LeapCooldown = 9
ENT.LeapDamage = 65
ENT.LeapRadius = 190
ENT.LeapParticle = "horsemann_glow"
ENT.JumpPower = 200
ENT.AnimSpeed = 190
ENT.LeapHeight = 420
ENT.DoorRange = 70
ENT.DoorInterval = 2
ENT.DoorReset = 25
ENT.CorpseTime = 15

game.AddParticles("particles/horsemann_glow.pcf")
PrecacheParticleSystem("horsemann_glow")

if CLIENT then
	function ENT:Draw()
		self:DrawModel()

		local wep = self:GetWeaponEnt()
		if !IsValid(wep) then return end

		local dl = DynamicLight(wep:EntIndex())
		if !dl then return end

		dl.pos = wep:GetPos() + wep:GetUp() * 25
		dl.r = self.GlowColor.r
		dl.g = self.GlowColor.g
		dl.b = self.GlowColor.b
		dl.brightness = 3
		dl.Decay = 1000
		dl.Size = 220
		dl.DieTime = CurTime() + 0.1
	end

	return
end

function ENT:Initialize()
	self:SetModel(self.StalkerModel)
	self:SetSubMaterial(0, self.HeadMaterial)
	self:SetCollisionBounds(Vector(-16, -16, 0), Vector(16, 16, 72))
	self:SetHealth(self.StalkerHealth)
	self:SetMaxHealth(self.StalkerHealth)

	self.loco:SetStepHeight(32)
	self.loco:SetJumpHeight(58)
	self.loco:SetDeathDropHeight(800)
	self.loco:SetAcceleration(600)
	self.loco:SetDeceleration(900)
	self.loco:SetDesiredSpeed(self.ChaseSpeed)

	self.Unreachable = {}
	self.NextAttack = 0
	self.NextGrowl = 0
	self.NextLeap = CurTime() + self.LeapCooldown
	self.NextDoor = 0
	self.Leaping = false
	self.DespawnTime = CurTime() + self.Lifetime

	self:GiveWeapon()
end

function ENT:GiveWeapon()
	local wep = ents.Create("prop_dynamic")
	if !IsValid(wep) then return end

	wep:SetModel(self.WeaponModel)
	wep:SetPos(self:GetPos())
	wep:Spawn()
	wep:SetSolid(SOLID_NONE)
	wep:SetMoveType(MOVETYPE_NONE)
	wep:AddEffects(EF_NOSHADOW)

	wep:SetParent(self)
	wep:AddEffects(EF_BONEMERGE)
	wep:SetMaterial(self.WeaponMaterial)

	self:DeleteOnRemove(wep)
	self:SetWeaponEnt(wep)
	self.Weapon = wep
end

function ENT:BodyUpdate()
	local speed = self.loco:GetVelocity():Length2D()
	local want = ACT_HL2MP_IDLE_MELEE

	if speed > 20 then
		want = speed > (self.WalkSpeed + 40) && ACT_HL2MP_RUN_MELEE || ACT_HL2MP_WALK_MELEE
	end

	if self:GetActivity() ~= want then
		self:StartActivity(want)
	end

	self:BodyMoveXY()
end

function ENT:ValidTarget(ply)
	if !IsValid(ply) || !ply:IsPlayer() || !ply:Alive() then return false end
	if ply:GetMoveType() == MOVETYPE_NOCLIP then return false end
	if zpn && zpn.IsHidden(ply) then return false end
	if Cloud.Zone.PositionInSafeAreas(ply:GetPos()) then return false end

	return true
end

function ENT:FindTarget(current)
	local nearest, lastDist, lastInReach

	for _, ply in ipairs(ents.FindInSphere(self:GetPos(), self.TargetRange)) do
		if self:ValidTarget(ply) then
			local dist = ply:GetPos():Distance(self:GetPos())
			local inReach = dist < self.AttackRange && self:Visible(ply)
			if !inReach && (self.Unreachable[ply] || 0) > CurTime() then continue end
			if !lastDist || (inReach && !lastInReach) || (inReach == lastInReach && dist < lastDist) then
				nearest = ply
				lastDist = dist
				lastInReach = inReach
			end
		end
	end

	if IsValid(nearest) && nearest ~= current && self:ValidTarget(current) && (self.Unreachable[current] || 0) <= CurTime() then
		local distance = self:GetRangeTo(current:GetPos())
		local currentInReach = distance < self.AttackRange && self:Visible(current)
		if currentInReach || (!lastInReach && distance <= self.TargetRange && lastDist > distance * 0.75) then return current end
	end
	return nearest
end

function ENT:Growl()
	if self.NextGrowl > CurTime() then return end
	self.NextGrowl = CurTime() + math.random(6, 12)

	self:EmitSound("zpn_boss_howl_slow")
end

function ENT:AttackTarget(target)
	if self.NextAttack > CurTime() || self.AttackAt || self.Leaping then return end
	if !self:ValidTarget(target) || !self:Visible(target) then return end
	self.NextAttack = CurTime() + self.AttackInterval
	self.AttackAt = CurTime() + self.AttackWindup
	self.AttackVictim = target
	self.loco:FaceTowards(target:GetPos())

	self:AddGesture(ACT_HL2MP_GESTURE_RANGE_ATTACK_MELEE)
	self:EmitSound("weapons/hwnaxe/swing.wav", 80, math.random(95, 105))
end

function ENT:FinishAttack()
	local target = self.AttackVictim
	self.AttackAt = nil
	self.AttackVictim = nil
	if !self:ValidTarget(target) || self:GetRangeTo(target:GetPos()) > self.AttackRange then return end
	local dir = target:GetPos() - self:GetPos()
	dir.z = 0
	if self:GetForward():Dot(dir:GetNormalized()) < 0.5 then return end

	local tr = util.TraceHull({
		start = self:WorldSpaceCenter(),
		endpos = target:WorldSpaceCenter(),
		mins = Vector(-6, -6, -6),
		maxs = Vector(6, 6, 6),
		mask = MASK_SHOT,
		filter = {self, self.Weapon},
	})
	if tr.Entity ~= target then return end

	local dmg = DamageInfo()
	dmg:SetDamage(self.AttackDamage)
	dmg:SetAttacker(self)
	dmg:SetInflictor(self)
	dmg:SetDamageType(DMG_SLASH)
	dmg:SetDamagePosition(tr.HitPos)
	target:TakeDamageInfo(dmg)

	self:EmitSound("weapons/hwnaxe/hit.wav", 80, math.random(95, 105))
	local push = (target:GetPos() - self:GetPos()):GetNormalized() * 160
	target:SetVelocity(Vector(push.x, push.y, 90))
end

function ENT:SmashDoor(door)
	door:Fire("open", "", 0.1)
	door:Fire("unlock", "", 0.1)

	local pos = door:GetPos()
	local ang = door:GetAngles()
	local model = door:GetModel()
	local skin = door:GetSkin()

	local wreck = ents.Create("prop_physics")
	if !IsValid(wreck) then return end

	door:SetNotSolid(true)
	door:SetNoDraw(true)

	wreck:SetPos(pos)
	wreck:SetAngles(ang)
	wreck:SetModel(model)
	wreck:SetCollisionGroup(COLLISION_GROUP_DEBRIS_TRIGGER)
	wreck:SetSkin(skin || 0)
	wreck:Spawn()

	timer.Simple(self.DoorReset, function()
		if IsValid(door) then
			door:SetNotSolid(false)
			door:SetNoDraw(false)
		end

		if IsValid(wreck) then
			wreck:Remove()
		end
	end)
end

function ENT:CheckDoor()
	if self.NextDoor > CurTime() then return false end
	self.NextDoor = CurTime() + self.DoorInterval

	local start = self:GetPos() + Vector(0, 0, 40)
	local tr = util.TraceLine({start = start, endpos = start + self:GetForward() * self.DoorRange, filter = self})

	if !IsValid(tr.Entity) || tr.Entity:GetClass() ~= "prop_door_rotating" then return false end

	local door = tr.Entity

	if door.DoorGangOwned && door:DoorGangOwned() then
		local owner = door:DoorGetOwner()
		local gang = IsValid(owner) && owner:GetGang()

		if gang && Gangs.Cache.HasItem(gang, "anti_ithaca") then return false end
	end

	self:AddGesture(ACT_HL2MP_GESTURE_RANGE_ATTACK_MELEE)
	self:EmitSound("weapons/hwnaxe/hit.wav", 85, math.random(85, 95))
	self:SmashDoor(door)

	return true
end

function ENT:CanLeap(target)
	if self.Leaping || self.AttackAt then return false end
	if self.NextLeap > CurTime() then return false end
	if !self.loco:IsOnGround() then return false end

	local dist = self:GetRangeTo(target:GetPos())
	if dist < self.LeapMinRange || dist > self.LeapMaxRange then return false end

	return self:Visible(target)
end

function ENT:LeapVelocity(target)
	local origin = self:GetPos()
	local dir = target:GetPos() - origin
	local gravity = self.loco:GetGravity()
	if gravity <= 0 then gravity = 1000 end
	local discriminant = self.LeapHeight ^ 2 - 2 * gravity * dir.z
	if discriminant <= 0 then return end
	local airtime = (self.LeapHeight + math.sqrt(discriminant)) / gravity
	if airtime > 3 then return end
	local flat = Vector(dir.x, dir.y, 0) / airtime
	if flat:Length() > 1600 then return end
	local velocity = flat + Vector(0, 0, self.LeapHeight)
	local mins, maxs = self:GetCollisionBounds()
	mins = mins + Vector(0, 0, 2)
	local previous = origin

	for i = 1, 16 do
		local t = airtime * i / 16
		local pos = origin + velocity * t - Vector(0, 0, gravity * t * t * 0.5)
		local tr = util.TraceHull({
			start = previous,
			endpos = pos,
			mins = mins,
			maxs = maxs,
			mask = MASK_NPCSOLID,
			filter = {self, self.Weapon, target},
		})
		if tr.StartSolid || (tr.Hit && (i < 16 || tr.HitNormal.z < 0.7)) then return end
		previous = pos
	end

	return velocity, airtime
end

function ENT:Leap(target)
	local velocity, airtime = self:LeapVelocity(target)
	if !velocity then
		self.NextLeap = CurTime() + 1
		return false
	end

	self.LeapTarget = target
	self.LeapTargetPos = target:GetPos()
	self.DodgeTarget = nil
	self.Leaping = true
	self.LeapAirborne = false
	self.LeapStart = CurTime()
	self.LeapDeadline = CurTime() + airtime + 1
	self.NextLeap = CurTime() + self.LeapCooldown
	self.loco:SetDesiredSpeed(0)
	self.loco:FaceTowards(target:GetPos())
	self:AddGesture(ACT_HL2MP_GESTURE_RANGE_ATTACK_MELEE)
	self:EmitSound("npc/antlion_guard/foot_heavy1.wav")
	ParticleEffectAttach(self.LeapParticle, PATTACH_ABSORIGIN_FOLLOW, self, 0)
	self.loco:Jump()
	self.loco:SetVelocity(velocity)
	return true
end

function ENT:Think()
	self:NextThink(CurTime())
	if self.Expiring || self:Health() <= 0 then return true end
	if CurTime() >= self.DespawnTime then
		self.Expiring = true
		hook.Run("Halloween.StalkerDespawned", self)
		self:Remove()
		return true
	end

	self:UpdatePursuit()

	if self.AttackAt && CurTime() >= self.AttackAt then
		self:FinishAttack()
	end
	if self.Leaping then
		if !self.loco:IsOnGround() then self.LeapAirborne = true end
		if self.LeapAirborne && self.loco:IsOnGround() then
			self:LandLeap()
		elseif CurTime() > self.LeapDeadline then
			self.Leaping = false
			self.LeapTarget = nil
			self:StopParticles()
			self.RecoverUntil = CurTime() + self.LandingRecovery
		end
	end

	return true
end

function ENT:LandLeap()
	self.Leaping = false
	self.RecoverUntil = CurTime() + self.LandingRecovery
	self.NextAttack = math.max(self.NextAttack, self.RecoverUntil)
	self.loco:SetDesiredSpeed(0)
	self:StopParticles()

	local pos = self:GetPos()

	self:EmitSound("zpn_boss_smash")
	util.ScreenShake(pos, 12, 5, 0.8, 700)

	local ed = EffectData()
	ed:SetOrigin(pos)
	ed:SetScale(3)
	util.Effect("ThumperDust", ed)

	local hitTarget = false
	for _, ply in ipairs(ents.FindInSphere(pos, self.LeapRadius)) do
		if !self:ValidTarget(ply) then continue end
		if !self:Visible(ply) then continue end

		local dmg = DamageInfo()
		dmg:SetDamage(self.LeapDamage)
		dmg:SetAttacker(self)
		dmg:SetInflictor(self)
		dmg:SetDamageType(DMG_SLASH)
		dmg:SetDamagePosition(ply:GetPos())
		if ply == self.LeapTarget then hitTarget = true end
		ply:TakeDamageInfo(dmg)
	end
	local target = self.LeapTarget
	self.LeapTarget = nil
	if !hitTarget and self:ValidTarget(target) and self.LeapTargetPos then
		local radiusSqr = self.LeapRadius * self.LeapRadius
		local distance = target:GetPos():DistToSqr(pos)
		if pos:DistToSqr(self.LeapTargetPos) <= radiusSqr and target:GetPos():DistToSqr(self.LeapTargetPos) > radiusSqr and distance > radiusSqr and distance <= radiusSqr * 9 then
			self.DodgeTarget = target
			self.DodgeDeaths = target:Deaths()
			self.DodgeUntil = CurTime() + 8
		end
	end
end

function ENT:WalkingRoute(target)
	local origin = self:GetPos()
	local goal = target:GetPos()
	local delta = goal - origin
	if delta:LengthSqr() > 600 * 600 || math.abs(delta.z) > 32 then return end
	local mins, maxs = self:GetCollisionBounds()
	local filter = {self, self.Weapon, target}
	local clearance = util.TraceHull({start = origin + Vector(0, 0, 32), endpos = goal + Vector(0, 0, 32), mins = mins, maxs = maxs, mask = MASK_NPCSOLID, filter = filter})
	if clearance.StartSolid || clearance.Hit then return end
	local steps = math.max(1, math.ceil(delta:Length2D() / 48))
	local height = origin.z
	for i = 1, steps do
		local point = origin + delta * (i / steps)
		point.z = height
		local floor = util.TraceLine({start = point + Vector(0, 0, 32), endpos = point - Vector(0, 0, 32), mask = MASK_NPCSOLID, filter = filter})
		if floor.StartSolid || !floor.Hit || floor.HitNormal.z < 0.7 then return end
		height = floor.HitPos.z
	end
	if math.abs(height - goal.z) > 32 then return end
	return Vector(goal.x, goal.y, origin.z)
end

function ENT:UpdatePursuit()
	self.DirectGoal = nil
	if self.Leaping || CurTime() < (self.RecoverUntil || 0) then return end
	local target = self.AttackVictim || self.Hunting
	if !self:ValidTarget(target) then return end
	self.DirectGoal = self:WalkingRoute(target)
	if !self.DirectGoal || !self.loco:IsOnGround() then return end
	self.loco:SetDesiredSpeed(self.ChaseSpeed)
	self.loco:FaceTowards(self.DirectGoal)
	self.loco:Approach(self.DirectGoal, 1)
end

function ENT:ChaseTarget(target)
	local path = Path("Follow")
	path:SetMinLookAheadDistance(200)
	path:SetGoalTolerance(self.AttackRange * 0.5)
	local following = false
	local progress = self:GetPos()
	local progressAt = CurTime() + 1
	local attempts = 0
	local nextTargetCheck = CurTime() + 0.5
	local lastDistance = self:GetRangeTo(target:GetPos())
	local closerBy = CurTime() + 5
	local targetProgress = target:GetPos()

	if self.Hunting ~= target then
		self.Hunting = target
		self:EmitSound("zpn_boss_howl_fast")
	end

	while self:ValidTarget(target) && CurTime() < self.DespawnTime do
		if self.Leaping || CurTime() < (self.RecoverUntil || 0) then
			self.loco:SetDesiredSpeed(0)
			progress = self:GetPos()
			progressAt = CurTime() + 1
			lastDistance = self:GetRangeTo(target:GetPos())
			closerBy = CurTime() + 5
			coroutine.yield()
			continue
		end
		if !self.AttackAt && CurTime() >= nextTargetCheck then
			nextTargetCheck = CurTime() + 0.5
			local nearest = self:FindTarget(target)
			if IsValid(nearest) && nearest ~= target then return end
		end
		local distance = self:GetRangeTo(target:GetPos())
		self.loco:SetDesiredSpeed(self.ChaseSpeed)
		if distance < self.AttackRange && self:Visible(target) then
			self.loco:FaceTowards(target:GetPos())
			self:AttackTarget(target)
		end
		if self.DirectGoal && self.loco:IsOnGround() then
			following = false
		else
			if !following || path:GetAge() > self.RepathInterval then
				path:Compute(self, target:GetPos())
				following = true
			end
			if path:IsValid() then
				path:Update(self)
			else
				self.loco:FaceTowards(target:GetPos())
			end
		end
		self:Growl()

		if !self.AttackAt && self:CheckDoor() then
			self.NextAttack = CurTime() + 0.5
		elseif self:GetRangeTo(target:GetPos()) < self.AttackRange then
			self:AttackTarget(target)
		elseif self:CanLeap(target) then
			self:Leap(target)
		end

		if !self.Leaping && !self.AttackAt && CurTime() >= progressAt then
			local moved = self:GetPos():DistToSqr(progress)
			local distance = self:GetRangeTo(target:GetPos())
			if distance < lastDistance - 32 || target:GetPos():DistToSqr(targetProgress) > 64 * 64 then
				closerBy = CurTime() + 5
				targetProgress = target:GetPos()
			end
			lastDistance = distance
			local inReach = distance < self.AttackRange && self:Visible(target)
			local stalled = !inReach && (moved < 16 * 16 || (!self.DirectGoal && CurTime() >= closerBy))
			if self.loco:IsStuck() || stalled then
				attempts = attempts + 1
				if attempts > 3 then
					self.Unreachable[target] = CurTime() + 10
					return
				end
				self.loco:ClearStuck()
				following = false
			else
				attempts = 0
			end
			progress = self:GetPos()
			progressAt = CurTime() + 1
		end

		coroutine.yield()
	end
end

function ENT:Wander()
	self.Hunting = nil
	self.DirectGoal = nil
	self.loco:SetDesiredSpeed(0)
	coroutine.wait(0.3)
end

function ENT:RunBehaviour()
	while true do
		if self.Expiring then return end

		if self.Leaping || CurTime() < (self.RecoverUntil || 0) then
			coroutine.yield()
			continue
		end

		local target = self:FindTarget()

		if IsValid(target) then
			self:ChaseTarget(target)
		else
			self:Wander()
		end

		coroutine.yield()
	end
end

function ENT:OnInjured(dmginfo)
	self:EmitSound("weapons/hwnaxe/miss.wav", 70, math.random(80, 95))
end

function ENT:OnKilled(dmginfo)
	self:EmitSound("zpn_boss_death")

	local killer = dmginfo:GetAttacker()
	local dodged = IsValid(killer) and killer == self.DodgeTarget and killer:Alive() and killer:Deaths() == self.DodgeDeaths and CurTime() <= self.DodgeUntil
	hook.Run("Halloween.StalkerKilled", self, killer, dmginfo:GetInflictor(), dodged)

	local corpse = self:BecomeRagdoll(dmginfo)

	if IsValid(corpse) then
		SafeRemoveEntityDelayed(corpse, self.CorpseTime)
	end
end

