-- oink.industries
-- lua source: lua/weapons/weapon_nerfgun.lua
AddCSLuaFile()

SWEP.PrintName="Нерф"
SWEP.Instructions="ЛКМ: Выстрелить"
SWEP.Category="Предметы из магазина"
SWEP.Spawnable=true

SWEP.ViewModelFOV=54
SWEP.ViewModel="models/weapons/c_nerf_jolt.mdl"
SWEP.WorldModel="models/weapons/w_nerf_jolt.mdl"
SWEP.UseHands=true

SWEP.Primary.ClipSize=-1
SWEP.Primary.DefaultClip=-1
SWEP.Primary.Automatic=false
SWEP.Primary.Ammo="none"

SWEP.Secondary.ClipSize=-1
SWEP.Secondary.DefaultClip=-1
SWEP.Secondary.Automatic=false
SWEP.Secondary.Ammo="none"

function SWEP:Initialize()
self:SetHoldType("pistol")
end

function SWEP:PrimaryAttack()
self:SetNextPrimaryFire(CurTime()+0.5)
self:EmitSound("goldbrick/jolt.wav")

local owner=self:GetOwner()
self:SendWeaponAnim(ACT_VM_PRIMARYATTACK)
owner:SetAnimation(PLAYER_ATTACK1)
























































end

function SWEP:SecondaryAttack()

end
