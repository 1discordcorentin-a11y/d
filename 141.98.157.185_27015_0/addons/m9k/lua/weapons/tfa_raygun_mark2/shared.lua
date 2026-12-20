-- oink.industries
-- lua source: addons/m9k/lua/weapons/tfa_raygun_mark2/shared.lua
SWEP.Gun = "tfa_raygun_mark2"
if GetConVar(SWEP.Gun .. "_allowed") != nil then
	if not GetConVar(SWEP.Gun .. "_allowed"):GetBool() then
		SWEP.Base = "bobs_blacklisted"
		SWEP.PrintName = SWEP.Gun
		return
	end
end

SWEP.Category = "TFA Wonder Weapons"
SWEP.Author = "Deika, Hidden & Raven"
SWEP.Contact = ""
SWEP.Purpose = "The successor to the Ray Gun concentrates its power into 3-round bursts that will pierce an entire line of enemies!"
SWEP.Instructions = ""
SWEP.MuzzleAttachment = "1"
SWEP.ShellEjectAttachment = "2"
SWEP.PrintName = "Ray Gun Mark II"
SWEP.Slot = 2
SWEP.SlotPos = 3
SWEP.DrawAmmo = true
SWEP.DrawWeaponInfoBox = false
SWEP.BounceWeaponIcon = false
SWEP.DrawCrosshair = true
SWEP.Weight = 30
SWEP.AutoSwitchTo = true
SWEP.AutoSwitchFrom = true
SWEP.Type = "Wonder Weapon"
SWEP.HoldType = "ar2"

SWEP.ViewModel = "models/weapons/black_ops_2/raygun2/v_raygun2.mdl"
SWEP.ViewModelFOV = 70
SWEP.ViewModelFlip = false
SWEP.UseHands = true
SWEP.WorldModel = "models/weapons/black_ops_2/raygun2/w_raygun2.mdl"
SWEP.ShowWorldModel = true
SWEP.Base = "bobs_gun_base"
SWEP.Spawnable = true
SWEP.AdminSpawnable = false
SWEP.FiresUnderwater = false

SWEP.Primary.Sound = Sound("Weapon_Raygun2.Shoot")
SWEP.Primary.RPM = 500
SWEP.Primary.ClipSize = 36
SWEP.Primary.DefaultClip = 36
SWEP.Primary.KickUp = 0.1
SWEP.Primary.KickDown = 0.1
SWEP.Primary.KickHorizontal = 0.05
SWEP.Primary.Automatic = false
SWEP.Primary.Ammo = "ar2"
SWEP.Primary.NumShots = 1
SWEP.Primary.Damage = 17
SWEP.Primary.Spread = 0.01
SWEP.Primary.IronAccuracy = 0.01

SWEP.SelectiveFire = false
SWEP.Penetration = true
SWEP.MaxPenetrationCounter = 40
SWEP.BulletTracer = "mark2_tracer"
SWEP.Tracer = 1

SWEP.Secondary.IronFOV = 70
SWEP.data = {}
SWEP.data.ironsights = 1

SWEP.IronSightsPos = Vector(0, 3.8, -0.05)
SWEP.IronSightsAng = Vector(0, 0, 0)
SWEP.SightsPos = Vector(0, 3.8, -0.05)
SWEP.SightsAng = Vector(0, 0, 0)
SWEP.RunSightsPos = Vector(1.44, 0, -3)
SWEP.RunSightsAng = Vector(-18.101, 37.299, -24.5)

SWEP.Offset = {
	Pos = { Up = 0, Right = 0, Forward = 0 },
	Ang = { Up = 0, Right = 0, Forward = 0 },
	Scale = 1
}

-- nZombies
SWEP.NZWonderWeapon = true
SWEP.NZPaPName = "Porter's Mark II Ray Gun"
SWEP.NZPreventBox = false
SWEP.NZTotalBlackList = false
SWEP.nzPaPCamo = "models/weapons/black_ops_2/camos/camo_ritual.vmt"
SWEP.Primary.MaxAmmo = 162
SWEP.Ispackapunched = false

function SWEP:NZMaxAmmo()
	local ammo_type = self:GetPrimaryAmmoType() or self.Primary.Ammo
	if SERVER then
		self.Owner:SetAmmo(self.Primary.MaxAmmo, ammo_type)
		self:SetClip1(self.Primary.ClipSize)
	end
end

function SWEP:PreDrawViewModel(vm)
	if self.Ispackapunched then
		vm:SetSubMaterial(0, self.nzPaPCamo)
		vm:SetSubMaterial(1, "models/weapons/black_ops_2/raygun2/mtl_t6_wpn_zmb_raygun2_glow_upg.vmt")
	else
		vm:SetSubMaterial(0, nil)
		vm:SetSubMaterial(1, nil)
	end
end

function SWEP:ShootEffects()
	if CLIENT and not IsFirstTimePredicted() then return end
	local owner = self:GetOwner()
	if not IsValid(owner) then return end

	local effect = self.Ispackapunched and "mark2muzzleflash_pap" or "mark2_muzzleflash"
	local fx = EffectData()
	fx:SetEntity(self)
	fx:SetOrigin(owner:GetShootPos())
	fx:SetNormal(owner:GetAimVector())
	fx:SetAttachment(self.MuzzleAttachment)
	util.Effect(effect, fx)
end

SWEP.Primary.Burst = true

DEFINE_BASECLASS(SWEP.Base)

local function getRaygunMark2BurstCount(weapon)
	if not weapon.Primary.Burst then
		return 1
	end

	return weapon:Clip1() >= 3 and 3 or 1
end

local function setRaygunMark2FireDelay(weapon)
	local tickInterval = engine.TickInterval()

	if not weapon.Primary.TickDelay then
		local secondsPerShot = math.Round(1 / (weapon.Primary.RPM / 60), 2)
		weapon.Primary.TickDelay = math.Round(secondsPerShot / tickInterval)
	end

	weapon:SetNextPrimaryFire(CurTime() + (weapon.Primary.TickDelay * tickInterval))
end

function SWEP:PrimaryAttack()
	if not IsValid(self) or not IsValid(self.Owner) then return end
	if not self:CanPrimaryAttack() then return end
	if self:GetReloading() then return end

	local burstCount = getRaygunMark2BurstCount(self)
	local prevNumShots = self.Primary.NumShots
	self.Primary.NumShots = burstCount

	if self.Owner:IsPlayer() then
		if self.Owner:KeyDown(IN_SPEED) or self.Owner:KeyDown(IN_RELOAD) then
			self.Primary.NumShots = prevNumShots
			return
		end
		if self.Owner:IsWorldClicking() then
			self.Primary.NumShots = prevNumShots
			return
		end

		self:ShootBulletInformation()
		self:TakePrimaryAmmo(burstCount)

		if self.Silenced then
			self:SendWeaponAnim(ACT_VM_PRIMARYATTACK_SILENCED)
			self:EmitSound(self.Primary.SilencedSound)
		else
			self:SendWeaponAnim(ACT_VM_PRIMARYATTACK)
			self:EmitSound(self.Primary.Sound)
		end

		self.Owner:SetAnimation(PLAYER_ATTACK1)
		self.Owner:MuzzleFlash()
		setRaygunMark2FireDelay(self)
		self:CheckWeaponsAndAmmo()
		self.RicochetCoin = math.random(1, 4)
		if self.BoltAction then self:BoltBack() end
	elseif self.Owner:IsNPC() then
		self:ShootBulletInformation()
		self:TakePrimaryAmmo(burstCount)
		self:SendWeaponAnim(ACT_VM_PRIMARYATTACK)
		self:EmitSound(self.Primary.Sound)
		self.Owner:SetAnimation(PLAYER_ATTACK1)
		self.Owner:MuzzleFlash()
		setRaygunMark2FireDelay(self)
		self.RicochetCoin = math.random(1, 4)
	end

	self.Primary.NumShots = prevNumShots
end

if GetConVar("M9KDefaultClip") == nil then
	print("M9KDefaultClip is missing! You may have hit the lua limit!")
else
	if GetConVar("M9KDefaultClip"):GetInt() != -1 then
		SWEP.Primary.DefaultClip = math.ceil(SWEP.Primary.DefaultClip * GetConVar("M9KDefaultClip"):GetFloat())
	end
end

if GetConVar("M9KUniqueSlots") != nil and not GetConVar("M9KUniqueSlots"):GetBool() then
	SWEP.SlotPos = 2
end

