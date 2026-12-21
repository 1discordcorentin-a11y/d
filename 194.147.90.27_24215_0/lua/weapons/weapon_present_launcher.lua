-- oink.industries
-- lua source: lua/weapons/weapon_present_launcher.lua
AddCSLuaFile()

SWEP.PrintName="Подаркопульта"
SWEP.Instructions="ЛКМ: Выстрелить плохим подарком\nПКМ: Выстрелить хорошим подарком"
SWEP.Category="Предметы из магазина"
SWEP.Spawnable=true

SWEP.ViewModel="models/weapons/v_presentlauncher.mdl"
SWEP.WorldModel="models/weapons/w_presentlauncher.mdl"
SWEP.ViewModelFOV=50
SWEP.UseHands=true

SWEP.Slot=4
SWEP.SlotPos=0
SWEP.DrawAmmo=false

SWEP.Primary.Ammo="none"
SWEP.Primary.Automatic=true
SWEP.Primary.ClipSize=-1
SWEP.Primary.DefaultClip=-1

SWEP.Secondary.Ammo="none"
SWEP.Secondary.Automatic=false
SWEP.Secondary.ClipSize=-1
SWEP.Secondary.DefaultClip=-1

function SWEP:Initialize()
self:SetHoldType("rpg")
end

function SWEP:FirePresent(bad_present)
local owner=self:GetOwner()






















self:EmitSound("NPC_Combine.GrenadeLaunch")
self:SendWeaponAnim(ACT_VM_PRIMARYATTACK)
owner:SetAnimation(PLAYER_ATTACK1)

local next_fire=CurTime()+1
 self:SetNextPrimaryFire(next_fire)
self:SetNextSecondaryFire(next_fire)
end

function SWEP:PrimaryAttack()
self:FirePresent(true)
end

function SWEP:SecondaryAttack()
self:FirePresent(false)
end
