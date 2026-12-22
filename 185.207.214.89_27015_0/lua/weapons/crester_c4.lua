-- oink.industries
-- lua source: lua/weapons/crester_c4.lua
AddCSLuaFile()

game.AddAmmoType({
	name = "crester_c4",
	maxcarry = 1
})

if CLIENT then
	language.Add("crester_c4_ammo", "C4")
end

SWEP.PrintName = "C4"
SWEP.Author = "crester"
SWEP.Instructions = ""

SWEP.ViewModel = "models/weapons/cstrike/c_c4.mdl"
SWEP.WorldModel = "models/weapons/w_c4.mdl"

SWEP.UseHands = true
SWEP.Spawnable = true

SWEP.Primary.Ammo = "crester_c4"
SWEP.Primary.ClipSize = -1
SWEP.Primary.DefaultClip = 1
SWEP.Primary.Automatic = false

SWEP.Secondary.Ammo = ""
SWEP.Secondary.ClipSize = -1
SWEP.Secondary.DefaultClip = 0
SWEP.Secondary.Automatic = false

SWEP.HoldTypes = {
	[ACT_MP_STAND_IDLE]	= ACT_HL2MP_IDLE_SLAM,
	[ACT_MP_WALK] = ACT_HL2MP_WALK_SLAM,
	[ACT_MP_RUN] = ACT_HL2MP_RUN_SLAM,
	[ACT_MP_CROUCH_IDLE] = ACT_HL2MP_IDLE_CROUCH_PISTOL,
	[ACT_MP_CROUCHWALK]	= ACT_HL2MP_WALK_CROUCH_PISTOL,
	[ACT_MP_ATTACK_STAND_PRIMARYFIRE] = ACT_HL2MP_GESTURE_RANGE_ATTACK_SLAM,
	[ACT_MP_ATTACK_CROUCH_PRIMARYFIRE] = ACT_HL2MP_GESTURE_RANGE_ATTACK_SLAM,
	[ACT_MP_JUMP] = ACT_HL2MP_JUMP_SLAM,
	[ACT_RANGE_ATTACK1] = ACT_HL2MP_GESTURE_RANGE_ATTACK_SLAM,
	[ACT_MP_SWIM] = ACT_HL2MP_SWIM_SLAM
}

function SWEP:PrimaryAttack()
	if not SERVER then
		return
	end

	local pOwner = self:GetOwner()
	local tTrace = util.TraceLine({
		start = pOwner:GetShootPos(),
		endpos = pOwner:GetShootPos() + (pOwner:GetAimVector() * 75),
		filter = {pOwner},
		mask = MASK_SOLID
	})

	if not tTrace.Hit then
		return
	end

	local eTarget = tTrace.Entity
	if eTarget:IsPlayer() or eTarget:IsNPC() then
		return
	end

	local aAngle = tTrace.HitNormal:Angle()
	aAngle:RotateAroundAxis(aAngle:Right(), -90)
	aAngle:RotateAroundAxis(tTrace.HitNormal, 180)

	local iDot = tTrace.HitNormal:Dot(Vector(0, 0, 1))
	if (iDot == 1) or (iDot == -1) then
		aAngle.y = pOwner:EyeAngles().y
	end

	local ePlanted = ents.Create("crester_c4_planted")
	ePlanted:SetPos(tTrace.HitPos)
	ePlanted:SetAngles(aAngle)
	ePlanted:Spawn()
	ePlanted:Activate()
	ePlanted:SetOwner(pOwner)

	if IsValid(tTrace.Entity) then
		constraint.Weld(ePlanted, tTrace.Entity, 0, tTrace.PhysicsBone, 0, true, false)
	end

	pOwner:EmitSound("weapons/c4/c4_plant.wav")

	self:TakePrimaryAmmo(1)
	if pOwner:GetAmmoCount(self.Primary.Ammo) < 1 then
		pOwner:StripWeapon(self:GetClass())
	end
end

function SWEP:SecondaryAttack()

end

function SWEP:TranslateActivity(iAct)
	return self.HoldTypes[iAct] or -1
end

if CLIENT then
	function SWEP:GetViewModelPosition(vPos, aAngle)
		return LocalToWorld(Vector(-5, -1, -1), Angle(), vPos, aAngle)
	end
end
