-- oink.industries
-- lua source: gamemodes/darkrp/entities/weapons/pickaxe/shared.lua
AddCSLuaFile()

if CLIENT then
    SWEP.PrintName = "Pickaxe"
    SWEP.Slot = 2
    SWEP.SlotPos = 1
    SWEP.DrawAmmo = false
    SWEP.DrawCrosshair = false
end

SWEP.Category = "Roast's SWEPs"
SWEP.Author = "roast"
SWEP.Instructions = "Left click to mine"
SWEP.Contact = ""
SWEP.Purpose = ""
SWEP.Spawnable			= true
SWEP.AdminSpawnable		= true

SWEP.ViewModelFOV = 60
SWEP.ViewModelFlip   = false
SWEP.ViewModel = Model("models/weapons/v_pickaxe.mdl")
SWEP.WorldModel = Model("models/weapons/w_pickaxe.mdl")
SWEP.UseHands = true

SWEP.Primary.ClipSize = -1
SWEP.Primary.DefaultClip = 0
SWEP.Primary.Automatic = true
SWEP.Primary.Ammo = ""

SWEP.Secondary.ClipSize = -1
SWEP.Secondary.DefaultClip = -1
SWEP.Secondary.Automatic = false
SWEP.Secondary.Ammo = ""
SWEP.DamageMin = 5
SWEP.DamageMax = 18
SWEP.Delay = 0.7
SWEP.CanMine = true

function SWEP:Initialize()
    self:SetWeaponHoldType( "melee" )
end

function SWEP:Hit(targ)
    local level = self.Owner.MiningLevel or 0
    local random = math.random(self.DamageMin, self.DamageMax)
    local bonus = hook.Run("Pickaxe.Damage", self)
    local damage = (level * 2) + random
    if bonus then
        damage = damage * bonus
    end
	if self.AttackAnim then
		self.Weapon:SendWeaponAnim(self.AttackAnim)
	else
		self.Weapon:SendWeaponAnim(ACT_VM_HITCENTER)
	end
	if SERVER then
		self:EmitSound("weapons/crowbar/crowbar_impact1.wav", 10, 100, 0.3)
		local paininfo = DamageInfo()
		paininfo:SetDamage(damage)
		paininfo:SetDamageType(DMG_SLASH)
		paininfo:SetAttacker(self.Owner)
		paininfo:SetInflictor(self.Weapon)
		targ:TakeDamageInfo(paininfo)
	end
end

function SWEP:PrimaryAttack()
    self:SetNextPrimaryFire(CurTime() + self.Delay)

	self.Owner:SetAnimation(PLAYER_ATTACK1)
    local trace = self.Owner:GetEyeTrace()
    if trace.Entity:GetClass() == "mining_rock" && trace.Entity:GetPos():DistToSqr(self.Owner:GetPos()) < 10000 then
        self:Hit(trace.Entity)
    else
		self.Weapon:SendWeaponAnim(ACT_VM_MISSCENTER)
    end
end
 
function SWEP:Deploy()
    if CLIENT then
        self.Weapon:SendWeaponAnim(ACT_VM_DRAW)
    end
    self:SetNextPrimaryFire(CurTime() + self.Delay)
    return true
end

function SWEP:Holster()
    return true
end
