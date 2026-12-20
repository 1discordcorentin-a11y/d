-- oink.industries
-- lua source: gamemodes/darkrp/entities/weapons/hoe/shared.lua
AddCSLuaFile()

if CLIENT then
    SWEP.PrintName = "Farming Hoe"
    SWEP.Slot = 2
    SWEP.SlotPos = 1
    SWEP.DrawAmmo = false
    SWEP.DrawCrosshair = false
end

SWEP.Category = "Roast's SWEPs"
SWEP.Author = "roast"
SWEP.Instructions = "Left click to farm"
SWEP.Contact = ""
SWEP.Purpose = ""
SWEP.Spawnable			= true
SWEP.AdminSpawnable		= true

SWEP.ViewModelFOV = 60
SWEP.ViewModelFlip   = false
SWEP.ViewModel = Model("models/cg/shovel/v_shovel.mdl")
SWEP.WorldModel = Model("models/cg/shovel/w_shovel.mdl")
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
    local bonus = hook.Run("Farming.Damage", self)
    local damage = math.random(self.DamageMin, self.DamageMax)
    if bonus then
        damage = damage * bonus
    end
	self.Weapon:SendWeaponAnim(ACT_VM_PRIMARYATTACK)
	if SERVER then
		self.Owner:EmitSound("physics/wood/wood_crate_impact_hard1.wav", 30, 300, 0.5)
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
    if trace.Entity && IsValid(trace.Entity) && trace.Entity:GetClass() == "farming_plant" && trace.Entity:GetPos():DistToSqr(self.Owner:GetPos()) < 10000 then
        self:Hit(trace.Entity)
    else
		self.Weapon:SendWeaponAnim(ACT_VM_PRIMARYATTACK)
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
