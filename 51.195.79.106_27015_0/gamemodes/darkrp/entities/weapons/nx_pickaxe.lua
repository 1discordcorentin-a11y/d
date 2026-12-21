-- oink.industries
-- lua source: gamemodes/darkrp/entities/weapons/nx_pickaxe.lua
AddCSLuaFile()

SWEP.Base = "weapon_base"
SWEP.PrintName = CLIENT and DarkRP.getPhrase("nx_pickaxe") or "Pickaxe"
SWEP.Category = "NxRP"
SWEP.Spawnable = true
SWEP.AdminOnly = true
SWEP.Slot = 3
SWEP.DrawAmmo = false
SWEP.DrawCrosshair = true
SWEP.UseHands = true
SWEP.Range = 100

SWEP.ViewModel = Model("models/grinchfox/weapons/c_pickaxe.mdl")
SWEP.WorldModel = Model("models/grinchfox/weapons/w_pickaxe.mdl")
SWEP.ViewModelFOV = 80
SWEP.HoldType = "melee2"

SWEP.Primary.ClipSize = -1
SWEP.Primary.DefaultClip = -1
SWEP.Primary.Automatic = true
SWEP.Primary.Ammo = ""
SWEP.Primary.Delay = 0.4
SWEP.Primary.Damage = 10
SWEP.Secondary.ClipSize = -1
SWEP.Secondary.DefaultClip = -1
SWEP.Secondary.Automatic = false
SWEP.Secondary.Ammo = ""

SWEP.PushForce = 300

local hullMins = Vector(-16, -16, -16)
local hullMaxs = Vector(16, 16, 16)
local hullRadius = math.sqrt(3) * 16

function SWEP:SetupDataTables()
	self:NetworkVar("Float", 0, "IdleTime")
end

function SWEP:Initialize()
	self:SetHoldType(self.HoldType)
end

function SWEP:Deploy()
	self:SendWeaponAnim(ACT_VM_DRAW)
	local drawEnd = CurTime() + self:SequenceDuration()
	self:SetNextPrimaryFire(drawEnd)
	self:SetNextSecondaryFire(drawEnd)
	self:SetIdleTime(drawEnd)
	return true
end

function SWEP:TraceSwing(pl, startPos, direction)
	local traceData = {
		start = startPos,
		endpos = startPos + direction * self.Range,
		filter = pl,
		mask = MASK_SHOT_HULL
	}
	local trace = util.TraceLine(traceData)
	if trace.Hit then return trace end

	traceData.endpos = startPos + direction * (self.Range - hullRadius)
	traceData.mins = hullMins
	traceData.maxs = hullMaxs
	trace = util.TraceHull(traceData)
	if not trace.Hit then return trace end

	-- World impacts must lie on the aim ray, not on the edge of the melee hull.
	if trace.HitWorld then
		trace.Hit = false
		return trace
	end

	if IsValid(trace.Entity) and not trace.HitWorld then
		local toTarget = (trace.Entity:GetPos() - startPos):GetNormalized()

		if toTarget:Dot(direction) < 0.70721 then
			trace.Hit = false
			return trace
		end
	end

	-- Refine the hull contact with a ray, as HL2 does for melee impacts.
	local hullEnd = startPos + (trace.HitPos - startPos) * 2
	local target = trace.Entity
	local rangeSqr = self.Range * self.Range
	traceData.endpos = hullEnd
	local lineTrace = util.TraceLine(traceData)

	if lineTrace.Hit and lineTrace.Entity == target
		and startPos:DistToSqr(lineTrace.HitPos) <= rangeSqr then
		return lineTrace
	end

	local closestDistance = math.huge

	for _, offsetX in ipairs({hullMins.x, hullMaxs.x}) do
		for _, offsetY in ipairs({hullMins.y, hullMaxs.y}) do
			for _, offsetZ in ipairs({hullMins.z, hullMaxs.z}) do
				traceData.endpos = hullEnd + Vector(offsetX, offsetY, offsetZ)
				lineTrace = util.TraceLine(traceData)

				if lineTrace.Hit and lineTrace.Entity == target then
					local distance = startPos:DistToSqr(lineTrace.HitPos)

					if distance <= rangeSqr and distance < closestDistance then
						trace = lineTrace
						closestDistance = distance
					end
				end
			end
		end
	end

	return trace
end

function SWEP:PrimaryAttack()
	local pl = self:GetOwner()
	if not IsValid(pl) or not pl:IsPlayer() or not pl:Alive() then return end
	if self:GetNextPrimaryFire() > CurTime() then return end

	self:SetNextPrimaryFire(CurTime() + self.Primary.Delay)
	self:SetNextSecondaryFire(CurTime() + self.Primary.Delay)

	local startPos = pl:GetShootPos()
	local direction = pl:GetAimVector()

	if SERVER then pl:LagCompensation(true) end
	local trace = self:TraceSwing(pl, startPos, direction)
	if SERVER then pl:LagCompensation(false) end

	self:SendWeaponAnim(trace.Hit and ACT_VM_PRIMARYATTACK or ACT_VM_SECONDARYATTACK)
	self:SetIdleTime(CurTime() + self:SequenceDuration())
	pl:SetAnimation(PLAYER_ATTACK1)
	if not IsFirstTimePredicted() then return end

	self:EmitSound("Zombie.AttackMiss")
	if CLIENT or not trace.Hit then return end

	pl:ViewPunch(Angle(math.Rand(1, 2), math.Rand(-2, -1), 0))

	local ent = trace.Entity
	local hitFlesh = IsValid(ent) and (ent:IsPlayer() or ent:IsNPC() or ent:IsRagdoll())
	self:EmitSound(hitFlesh and "Weapon_Crowbar.MeleeHit" or "Weapon_Crowbar.MeleeHitWorld")

	if IsValid(ent) and not ent:IsWorld() then
		if ent:IsPlayer() then
			local pushDirection = Vector(direction.x, direction.y, 0)

			if pushDirection:Normalize() == 0 then
				pushDirection = Angle(0, pl:EyeAngles().y, 0):Forward()
			end

			ent:SetVelocity(pushDirection * self.PushForce)
		else
			local damage = DamageInfo()
			damage:SetAttacker(pl)
			damage:SetInflictor(self)
			damage:SetDamage(self.Primary.Damage)
			damage:SetDamageType(DMG_CLUB)
			damage:SetDamagePosition(trace.HitPos)
			damage:SetDamageForce(direction * self.Primary.Damage * 300)
			ent:DispatchTraceAttack(damage, trace, direction)
		end
	end

	-- Player hits only push; do not produce blood through a damage impact effect.
	if IsValid(ent) and ent:IsPlayer() then return end

	local effect = EffectData()
	effect:SetOrigin(trace.HitPos)
	effect:SetStart(startPos)
	effect:SetNormal(trace.HitNormal)
	effect:SetSurfaceProp(trace.SurfaceProps)
	effect:SetHitBox(trace.HitBox)
	effect:SetDamageType(DMG_CLUB)
	-- Worldspawn fails IsValid(), but Impact needs its entity reference too.
	if trace.HitWorld or IsValid(ent) then effect:SetEntity(ent) end
	util.Effect("Impact", effect, true, true)
end

function SWEP:Think()
	if self:GetIdleTime() <= 0 or self:GetIdleTime() > CurTime() then return end

	self:SendWeaponAnim(ACT_VM_IDLE)
	self:SetIdleTime(CurTime() + self:SequenceDuration())
end

function SWEP:SecondaryAttack()
end

function SWEP:Reload()
end

