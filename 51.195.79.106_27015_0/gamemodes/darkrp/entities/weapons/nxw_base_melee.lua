-- oink.industries
-- lua source: gamemodes/darkrp/entities/weapons/nxw_base_melee.lua
AddCSLuaFile()

SWEP.Base = "nxw_base"
SWEP.PrintName = "Machete"
SWEP.Slot = 2
SWEP.Category = "Blue (Weapons)"
SWEP.Spawnable = false
SWEP.AdminOnly = false

SWEP.ViewModel = Model("models/weapons/view/misc/machete_nxw.mdl")
SWEP.WorldModel = Model("models/weapons/w_machete.mdl")
SWEP.ViewModelFOV = 55

SWEP.HipHoldType = "knife"
SWEP.IronHoldType = "knife"
SWEP.ReloadHoldType = "knife"
SWEP.PassiveHoldType = "knife"
SWEP.SupportedAttachments = {}
SWEP.RunSightsPos = Vector()
SWEP.RunSightsAng = Vector()
SWEP.ViewModelFlip = false

SWEP.Primary.ClipSize = -1
SWEP.Primary.DefaultClip = -1
SWEP.Primary.Automatic = false
SWEP.Primary.Ammo = ""

SWEP.Primary.Delay = 0.8
SWEP.Secondary.ClipSize = -1
SWEP.Secondary.DefaultClip = -1
SWEP.Secondary.Automatic = false
SWEP.Secondary.Ammo = "none"
SWEP.Secondary.Delay = 1
SWEP.MeleeRange = 53
SWEP.UseHands = false
SWEP.DrawAmmo = false
SWEP.DrawCrosshair = false

SWEP.StabDecal = "ManhackCut"

SWEP.Offset = {
	Pos = {
		Up = -0.5,
		Right = 1.4,
		Forward = 2.5
	},
	Ang = {
		Up = 180,
		Right = 0,
		Forward = 180
	},
	Scale = 2
}

local bloodParticles = {
	npc_antlionguard = "blood_impact_antlion_01",
	npc_antlionguardian = "blood_impact_green_01",
	npc_antlion = "blood_impact_antlion_01",
	npc_antlion_worker = "blood_impact_antlion_worker",
	npc_zombie = "blood_impact_zombie_01",
	npc_zombine = "blood_impact_zombie_01",
	npc_poisonzombie = "blood_impact_zombie_01",
	npc_fastzombie_torso = "blood_impact_zombie_01",
	npc_zombie_torso = "blood_impact_zombie_01",
	npc_fastzombie = "blood_impact_zombie_01",
	npc_headcrab = "blood_impact_green_01",
	npc_headcrab_black = "blood_impact_green_01",
	npc_headcrab_fast = "blood_impact_green_01",
	npc_vortigaunt = "blood_impact_zombie_01"
}

for _, particle in pairs(bloodParticles) do
	PrecacheParticleSystem(particle)
end

local hullMins, hullMaxs = Vector(-4, -4, -4), Vector(4, 4, 4)

function SWEP:Deploy()
	local pl = self:GetOwner()
	if not IsValid(pl) then return false end

	self:ApplyBGs()
	self:PlayAnimation("draw")
	self:SetNextPrimaryFire(CurTime() + 1)
	self:SetNextSecondaryFire(CurTime() + 1)
	self:SetHoldType("knife")

	if IsFirstTimePredicted() then
		pl:EmitSound("weapons/weapon_deploy" .. math.random(1, 3) .. ".wav", 50, 100)
	end

	return true
end

function SWEP:Holster()
	local pl = self:GetOwner()

	if IsValid(pl) and IsFirstTimePredicted() then
		pl:EmitSound("weapons/weapon_holster" .. math.random(1, 3) .. ".wav", 50, 100)
	end

	return true
end

function SWEP:MeleeAttack(secondary)
	if not IsFirstTimePredicted() then return end

	local pl = self:GetOwner()
	if not IsValid(pl) then return end

	local now = CurTime()
	local sequences = secondary and self.SecondarySequences or self.PrimarySequences
	local damage = secondary and self.SecondaryDamage or self.PrimaryDamage
	local delay = secondary and self.Secondary.Delay or self.Primary.Delay
	self:PlayAnimation(table.Random(sequences))
	self:SetNextPrimaryFire(now + delay)
	self:SetNextSecondaryFire(now + delay)
	self.DrawTime = now + (secondary and 0.7 or 0.5)
	-- Both original attacks use this window, including the overwritten secondary timing.
	self.DamageWait = now + 0.1
	self.DamageTime = now + 0.2
	self.DamageAmount = math.random(damage[1], damage[2])
	self.AttackType = secondary and "stab" or "slash"

	if secondary then
		local pitch = self.StabSound and math.Rand(-2, 0) or math.Rand(0, 4)
		pl:ViewPunch(Angle(pitch, math.Rand(-1, 0), math.Rand(-3, 3)))
	else
		pl:ViewPunch(Angle(math.Rand(-2, 0), 5, math.Rand(-2, 2)))
	end

	pl:SetAnimation(PLAYER_ATTACK1)
	self:EmitSound("weapons/melee/melee_slash" .. math.random(1, 3) .. ".wav", 60, math.random(95, 105))
end

function SWEP:PrimaryAttack()
	self:MeleeAttack(false)
end

function SWEP:SecondaryAttack()
	self:MeleeAttack(true)
end

function SWEP:Reload()
end

function SWEP:Think()
	local pl = self:GetOwner()
	if not IsValid(pl) then return end

	-- The engine hold type can survive a Lua reload while its activity table resets.
	if self:GetHoldType() ~= "knife" or not self.ActivityTranslate
		or self.ActivityTranslate[ACT_MP_STAND_IDLE] ~= ACT_HL2MP_IDLE_KNIFE then
		self:SetHoldType("knife")
		self:SetWeaponHoldType("knife")
	end

	local now = CurTime()

	if self.ReturnToDraw and self.DrawTime and now > self.DrawTime then
		self:PlayAnimation("draw")
		self.DrawTime = nil
	end

	if not self.DamageTime or now <= self.DamageWait or now >= self.DamageTime then return end
	if not IsFirstTimePredicted() then return end

	local direction = pl:EyeAngles():Forward()
	local start = pl:GetShootPos()
	local tr = util.TraceHull({
		start = start,
		endpos = start + direction * self.MeleeRange,
		filter = pl,
		mins = hullMins,
		maxs = hullMaxs
	})
	if not tr.Hit then return end

	self.DamageTime = nil
	local ent = tr.Entity
	local damageable = IsValid(ent) and ent:Health() > 0
	local living = damageable and (ent:IsPlayer() or ent:IsNPC())

	if damageable and SERVER then
		local dmg = DamageInfo()
		dmg:SetDamageType(DMG_SLASH)
		dmg:SetDamage(self.DamageAmount * (living and 1 or 0.5))
		dmg:SetAttacker(pl)
		dmg:SetInflictor(self)
		dmg:SetDamageForce(direction * (living and 20000 or 500))
		ent:TakeDamageInfo(dmg)
	end

	if living then
		local sound = self.AttackType == "stab" and self.StabSound
			or "weapons/melee/knife_hit" .. math.random(1, 3) .. ".wav"
		self:EmitSound(sound, 70, 100)

		if tr.MatType == MAT_FLESH or tr.MatType == MAT_ANTLION
			or tr.MatType == MAT_ALIENFLESH or tr.MatType == MAT_BLOODYFLESH then
			ParticleEffect(bloodParticles[ent:GetClass()] or "blood_impact_red_01", tr.HitPos, tr.HitNormal:Angle(), ent)
		end

		return
	end

	self:EmitSound(damageable and "weapons/knife/knife_hitwall1.wav" or "weapons/melee/melee_hitworld1.wav", 70, 100)
	local eyeTrace = pl:GetEyeTrace()
	local decal = self.AttackType == "stab" and self.StabDecal or "ManhackCut"
	util.Decal(decal, eyeTrace.HitPos + eyeTrace.HitNormal, eyeTrace.HitPos - eyeTrace.HitNormal)
end

function SWEP:DrawHUD()
end

SWEP.OpenCustomizationMenu = false

