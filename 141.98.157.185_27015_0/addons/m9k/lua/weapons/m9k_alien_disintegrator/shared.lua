-- oink.industries
-- lua source: addons/m9k/lua/weapons/m9k_alien_disintegrator/shared.lua
SWEP.Gun = "m9k_alien_disintegrator"
if GetConVar(SWEP.Gun .. "_allowed") != nil then
	if not GetConVar(SWEP.Gun .. "_allowed"):GetBool() then
		SWEP.Base = "bobs_blacklisted"
		SWEP.PrintName = SWEP.Gun
		return
	end
end

SWEP.Category = "Fallout 3"
SWEP.Author = "Deika"
SWEP.Contact = ""
SWEP.Purpose = ""
SWEP.Instructions = "Zappy"
SWEP.MuzzleAttachment = "1"
SWEP.ShellEjectAttachment = "2"
SWEP.PrintName = "Alien Disintegrator"
SWEP.Slot = 2
SWEP.SlotPos = 5
SWEP.DrawAmmo = true
SWEP.DrawWeaponInfoBox = false
SWEP.BounceWeaponIcon = false
SWEP.DrawCrosshair = true
SWEP.Weight = 30
SWEP.AutoSwitchTo = true
SWEP.AutoSwitchFrom = true
SWEP.UseHands = false
SWEP.HoldType = "ar2"
SWEP.ViewModelFOV = 70
SWEP.ViewModelFlip = false
SWEP.ViewModel = "models/weapons/v_aliendisintegrator.mdl"
SWEP.WorldModel = "models/weapons/w_aliendisintegrator.mdl"
SWEP.ShowViewModel = true
SWEP.ShowWorldModel = true
SWEP.Base = "bobs_gun_base"
SWEP.Spawnable = true
SWEP.AdminSpawnable = true
SWEP.FiresUnderwater = false
SWEP.SelectiveFire = true

SWEP.Primary.Sound = Sound("weapons/alien_disintegrator.wav")
SWEP.Primary.TickDelay = 2
SWEP.Primary.ClipSize = 30
SWEP.Primary.DefaultClip = 30
SWEP.Primary.KickUp = 0.4
SWEP.Primary.KickDown = 0.4
SWEP.Primary.KickHorizontal = 0.1
SWEP.Primary.Automatic = true
SWEP.Primary.Ammo = "ar2"
SWEP.Primary.NumShots = 1
SWEP.Primary.Damage = 35
SWEP.Primary.Spread = 0.015
SWEP.Primary.IronAccuracy = 0.015

SWEP.Secondary.IronFOV = 65
SWEP.Secondary.ClipSize = -1
SWEP.Secondary.DefaultClip = -1
SWEP.Secondary.Automatic = true
SWEP.Secondary.Ammo = "none"
SWEP.Secondary.Sound = Sound("")

SWEP.data = {}
SWEP.data.ironsights = 1

SWEP.IronSightsPos = Vector(0, 0, 0)
SWEP.IronSightsAng = Vector(0, 0, 0)

if CLIENT then
	SWEP.ViewModelBoneMods = {}
	SWEP.DrawAmmo = true
	SWEP.DrawCrosshair = true
	SWEP.CSMuzzleFlashes = true
	SWEP.IconLetter = "."
end

if GetConVar("M9KDefaultClip") != nil and GetConVar("M9KDefaultClip"):GetInt() != -1 then
	SWEP.Primary.DefaultClip = 30
end

if GetConVar("M9KUniqueSlots") != nil and not GetConVar("M9KUniqueSlots"):GetBool() then
	SWEP.SlotPos = 2
end

-- function SWEP:PrimaryAttack()
-- 	if self:CanPrimaryAttack() then
-- 		self:Firelaser()
-- 		self.Weapon:EmitSound("weapons/alien_disintegrator.wav")
-- 		self.Weapon:TakePrimaryAmmo(1)
		
-- 		self.Weapon:SendWeaponAnim( ACT_VM_PRIMARYATTACK )
-- 		self.Owner:MuzzleFlash()
-- 		self.Owner:SetAnimation( PLAYER_ATTACK1 )
		
-- 	end
-- 	self.Weapon:SetNextPrimaryFire(CurTime()+0.5)
-- end

-- function SWEP:Firelaser()
-- 	self.Weapon:SendWeaponAnim(ACT_VM_PRIMARYATTACK)
-- 	self.Owner:SetAnimation(PLAYER_ATTACK1)
-- 	self.Owner:ViewPunch(Angle(math.Rand(-0.25, -0.15), math.Rand(-0.23, 0.23), 0.1 ))
	
-- 	if ( CLIENT ) then return end
	
-- 	local ent = ents.Create("laser_bolt")
-- 	if (  !IsValid( ent ) ) then return end
-- 	ent:SetPos(self.Owner:GetShootPos() + self.Owner:EyeAngles():Right() * 10 + self.Owner:GetAimVector() * 20 - self.Owner:EyeAngles():Up() * 4)
-- 	ent:SetAngles( self.Owner:EyeAngles() )
-- 	ent:SetOwner(self.Owner)
-- 	ent:Spawn()
	
-- 	local phys = ent:GetPhysicsObject()
-- 	if (  !IsValid( phys ) ) then ent:Remove() return end
	
-- 	phys:SetMass(.0001)
-- 	phys:EnableGravity(false)
-- 	phys:ApplyForceCenter(self.Owner:GetAimVector() * 1000000000)
-- end

-- function SWEP:SecondaryAttack()
-- end

-- function SWEP:Reload()
-- 	if !( ( self.Weapon:Clip1() ) < ( self.Primary.ClipSize ) ) then return end
-- 	self.Weapon:EmitSound("weapons/alien_disintegrator_reload.wav")
-- 	self.Weapon:DefaultReload( ACT_VM_RELOAD )
-- end

-- function SWEP:Deploy()
-- 	self:SendWeaponAnim(ACT_VM_DRAW)
--       return true
-- end

