-- oink.industries
-- lua source: gamemodes/darkrp/entities/weapons/scythe.lua
AddCSLuaFile()

SWEP.Author                     = "Roast"
SWEP.Category                   = "Roast's SWEPs"
SWEP.Contact                    = ""
SWEP.DrawAmmo				    = false
SWEP.Spawnable                  = true

SWEP.ViewModel = "models/weapons/tfa_cso/c_thanatos9.mdl"
SWEP.WorldModel = "models/weapons/tfa_cso/w_thanatos_9.mdl"
SWEP.ViewModelFlip = false
SWEP.ViewModelFOV = 80
SWEP.UseHands = true
SWEP.HoldType = "melee2"

SWEP.IsPickaxe = true

SWEP.Base = "bobs_gun_base"
SWEP.PrintName 		            = "Scythe Pickaxe"
SWEP.DamageMin = 10
SWEP.DamageMax = 19
SWEP.Delay = 0.6

SWEP.AttackAnim = ACT_VM_SECONDARYATTACK

SWEP.Offset = {
		Pos = {
			Up = -28,
			Right = 1,
			Forward = 5,
		},
			Ang = {
			Up = -90,
			Right = 0,
			Forward = 180
		},
		Scale = 1.2
}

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

function SWEP:HitFarming(targ)
    local bonus = hook.Run("Farming.Damage", self)
    local damage = math.random(self.DamageMin, self.DamageMax)
    if bonus then
        damage = damage * bonus
    end
	if self.AttackAnim then
		self.Weapon:SendWeaponAnim(self.AttackAnim)
	else
		self.Weapon:SendWeaponAnim(ACT_VM_HITCENTER)
	end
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

function SWEP:SecondaryAttack()
    self:SetNextSecondaryFire(CurTime() + 0.55)

	self.Owner:SetAnimation(PLAYER_ATTACK1)
    local trace = self.Owner:GetEyeTrace()
    if trace.Entity && IsValid(trace.Entity) && trace.Entity:GetClass() == "farming_plant" && trace.Entity:GetPos():DistToSqr(self.Owner:GetPos()) < 10000 then
        self:HitFarming(trace.Entity)
    else
		self.Weapon:SendWeaponAnim(ACT_VM_MISSCENTER)
    end
end
