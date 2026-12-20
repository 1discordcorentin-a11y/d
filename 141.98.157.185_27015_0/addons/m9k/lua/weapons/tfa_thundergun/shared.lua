-- oink.industries
-- lua source: addons/m9k/lua/weapons/tfa_thundergun/shared.lua
SWEP.Gun = "tfa_thundergun"
if GetConVar(SWEP.Gun .. "_allowed") != nil then
	if not GetConVar(SWEP.Gun .. "_allowed"):GetBool() then
		SWEP.Base = "bobs_blacklisted"
		SWEP.PrintName = SWEP.Gun
		return
	end
end

SWEP.Category = "TFA Wonder Weapons"
SWEP.Author = "Raven"
SWEP.Contact = ""
SWEP.Purpose = "Clear the horde of the undead in your way with this deadly wind cannon."
SWEP.Instructions = ""
SWEP.PrintName = "Thundergun"
SWEP.Slot = 3
SWEP.SlotPos = 11
SWEP.DrawAmmo = true
SWEP.DrawWeaponInfoBox = false
SWEP.BounceWeaponIcon = false
SWEP.DrawCrosshair = true
SWEP.Weight = 30
SWEP.AutoSwitchTo = true
SWEP.AutoSwitchFrom = true
SWEP.Type = "Wonder Weapon"
SWEP.HoldType = "shotgun"

SWEP.ViewModel = "models/weapons/black_ops_1/thundergun/v_thundergun.mdl"
SWEP.ViewModelFOV = 65
SWEP.ViewModelFlip = false
SWEP.UseHands = true
SWEP.WorldModel = "models/weapons/black_ops_1/thundergun/w_thundergun.mdl"
SWEP.ShowWorldModel = true
SWEP.Base = "bobs_gun_base"
SWEP.Spawnable = true
SWEP.AdminSpawnable = true
SWEP.FiresUnderwater = false

SWEP.MuzzleAttachment = "1"
SWEP.ShellEjectAttachment = "2"

SWEP.Primary.Sound = Sound("Weapon_Thundergun.Shoot")
SWEP.Primary.RPM = 60
SWEP.Primary.ClipSize = 2
SWEP.Primary.DefaultClip = 14
SWEP.Primary.KickUp = 0.1
SWEP.Primary.KickDown = 0.1
SWEP.Primary.KickHorizontal = 0
SWEP.Primary.Automatic = false
SWEP.Primary.Ammo = "Thumper"
SWEP.Primary.NumShots = 0
SWEP.Primary.Damage = 0
SWEP.Primary.Spread = 0.018
SWEP.Primary.IronAccuracy = 0

SWEP.SelectiveFire = false

SWEP.Secondary.IronFOV = 70
SWEP.data = {}
SWEP.data.ironsights = 0

SWEP.IronSightsPos = Vector(-4.321, 3.216, 0.92)
SWEP.IronSightsAng = Vector(0, 0.703, 0)
SWEP.RunSightsPos = Vector(0, 0, 0)
SWEP.RunSightsAng = Vector(0, 0, 0)

SWEP.NZWonderWeapon = true
SWEP.NZPaPName = "Zeus Cannon"
SWEP.NZPreventBox = false
SWEP.NZTotalBlackList = false
SWEP.nzPaPCamo = "models/weapons/black_ops_1/camos/camo_packapunch_large.vmt"
SWEP.Primary.MaxAmmo = 12
SWEP.Ispackapunched = false

function SWEP:NZMaxAmmo()
	local ammo_type = self:GetPrimaryAmmoType() or self.Primary.Ammo
	if SERVER then
		self.Owner:SetAmmo(self.Primary.MaxAmmo, ammo_type)
		self:SetClip1(self.Primary.ClipSize)
	end
end

function SWEP:OnPaP()
	self.Ispackapunched = true
	self.Primary.ClipSize = 4
	self.Primary.MaxAmmo = 24
	return true
end

local lights = {7, 8, 9, 10}

function SWEP:PreDrawViewModel(vm)
	if self.Ispackapunched then
		vm:SetSubMaterial(0, self.nzPaPCamo)
	else
		vm:SetSubMaterial(0, nil)
	end

	for i = 1, 4 - self:Clip1() do
		vm:SetSubMaterial(lights[i], "models/weapons/black_ops_1/thundergun/mtl_t5_weapon_thundergun_mesh_grey.vmt")
	end
	for i = 1, self:Clip1() do
		vm:SetSubMaterial(lights[5 - i], nil)
	end
end

if GetConVar("M9KDefaultClip") != nil and GetConVar("M9KDefaultClip"):GetInt() != -1 then
	SWEP.Primary.DefaultClip = math.ceil(SWEP.Primary.DefaultClip * GetConVar("M9KDefaultClip"):GetFloat())
end

if GetConVar("M9KUniqueSlots") != nil and not GetConVar("M9KUniqueSlots"):GetBool() then
	SWEP.SlotPos = 2
end

DEFINE_BASECLASS(SWEP.Base)

local THUNDERGUN_BLAST_RADIUS = 340
local THUNDERGUN_BLAST_RADIUS_SQR = THUNDERGUN_BLAST_RADIUS * THUNDERGUN_BLAST_RADIUS
local THUNDERGUN_CLOSE_RANGE_SQR = 180 * 180
local THUNDERGUN_FORWARD_DOT_MIN = 0.65
local THUNDERGUN_PUSH_FORWARD = 1100
local THUNDERGUN_PUSH_UP = 350
local THUNDERGUN_FORCE_FORWARD = 14000
local THUNDERGUN_FORCE_UP = 5000

local function ignorePlayers(ent)
	return not ent:IsPlayer()
end

local function hasThundergunLineOfSight(blastOrigin, ply)
	local tr = util.TraceLine({
		start = blastOrigin,
		endpos = ply:WorldSpaceCenter(),
		filter = ignorePlayers,
		mask = MASK_SHOT
	})

	return not tr.Hit
end

local function getThundergunLiftScale(aimForward)
	local aimUp = math.Clamp(aimForward.z, 0, 0.8)
	return 0.5 + aimUp * 0.75
end

local function pushThundergunPlayer(ply, attacker, weapon, blastOrigin, aimForward, pushScale)
	local awayFromShooter = ply:WorldSpaceCenter() - blastOrigin
	local pushDir = Vector(awayFromShooter.x, awayFromShooter.y, 0)

	if pushDir:LengthSqr() < 1 then
		pushDir = Vector(aimForward.x, aimForward.y, 0)
	end

	pushDir:Normalize()

	local liftScale = getThundergunLiftScale(aimForward)
	local pushUp = THUNDERGUN_PUSH_UP * liftScale
	local pushForceUp = THUNDERGUN_FORCE_UP * liftScale

	local pushVel = (pushDir * THUNDERGUN_PUSH_FORWARD + Vector(0, 0, pushUp)) * pushScale
	local pushForce = (pushDir * THUNDERGUN_FORCE_FORWARD + Vector(0, 0, pushForceUp)) * pushScale

	local dmg = DamageInfo()
	dmg:SetDamage(0)
	dmg:SetDamageType(DMG_SONIC)
	dmg:SetAttacker(attacker)
	dmg:SetInflictor(weapon)
	dmg:SetDamageForce(pushForce)
	ply:TakeDamageInfo(dmg)

	local velocity = ply:GetVelocity() + pushVel
	ply:SetVelocity(velocity)

	timer.Simple(0, function()
		if not IsValid(ply) then return end
		ply:SetVelocity(ply:GetVelocity() + pushVel * 0.5)
	end)
end

function SWEP:PrimaryAttack()
	if not self:CanPrimaryAttack() or not self.Owner:IsPlayer() or self:GetReloading() then return end
	if self.Owner:KeyDown(IN_SPEED) then return end
	if self.Owner:IsWorldClicking() then return end

	local clipAfterShot = self:Clip1() - 1
	if clipAfterShot > 0 then
		self.Weapon:SendWeaponAnim(ACT_VM_PRIMARYATTACK)
		self.Weapon:EmitSound("weapons/thundergun/fly_thundergun_shoot.ogg")
	else
		self.Weapon:SendWeaponAnim(ACT_VM_PRIMARYATTACK_EMPTY)
		self.Weapon:EmitSound("weapons/thundergun/fly_thundergun_last_shoot.ogg")
	end

	ParticleEffect("thundergun_shot", self.Owner:GetShootPos() + self.Owner:GetAimVector() * 32, self.Owner:EyeAngles())
	ParticleEffect("thundergun_cloudsflr", self.Owner:GetPos() + Vector(0, 0, 32), Angle(0, self.Owner:GetAngles().y, 0))
	-- self.Owner:ViewPunch(Angle(-8, -2, 0))
	self.Owner:SetAnimation(PLAYER_ATTACK1)
	self.Weapon:TakePrimaryAmmo(1)
	self.Weapon:SetNextPrimaryFire(CurTime() + 1 / (self.Primary.RPM / 60))

	if CLIENT then return end

	local owner = self.Owner
	local aimForward = owner:GetAimVector()
	local blastOrigin = owner:GetShootPos()

	for _, ply in ipairs(Cloud.FindNearbyPlayers(owner:GetPos(), THUNDERGUN_BLAST_RADIUS_SQR)) do
		if ply == owner then continue end
		if ply:IsGangPackageCarrier() then continue end

		local toTarget = ply:WorldSpaceCenter() - blastOrigin
		if toTarget:LengthSqr() < 1 then continue end
		if toTarget:GetNormalized():Dot(aimForward) < THUNDERGUN_FORWARD_DOT_MIN then continue end
		if not hasThundergunLineOfSight(blastOrigin, ply) then continue end

		pushThundergunPlayer(ply, owner, self, blastOrigin, aimForward, 2)
	end
end

function SWEP:Reload(test)
	if self:Ammo1() <= 0 or self:Clip1() > 0 then
		return
	end

	BaseClass.Reload(self, test)
end

