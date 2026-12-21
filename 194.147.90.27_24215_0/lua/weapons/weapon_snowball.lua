-- oink.industries
-- lua source: lua/weapons/weapon_snowball.lua
AddCSLuaFile()

SWEP.PrintName="Снежок"
SWEP.Instructions="ЛКМ: Бросить снежок"
SWEP.Category="Предметы из магазина"
SWEP.Spawnable=true

SWEP.ViewModelFOV=45
SWEP.ViewModel="models/zerochain/props_christmas/snowballswep/zck_c_snowballswep.mdl"
SWEP.WorldModel="models/zerochain/props_christmas/snowballswep/zck_w_snowballswep.mdl"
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
self:SetHoldType("grenade")
end

local ent={}
ent.Base="base_anim"

































scripted_ents.Register(ent,"sent_snowball_thrown")

function SWEP:PrimaryAttack()
self:SendWeaponAnim(ACT_VM_THROW)

local owner=self:GetOwner()
owner:SetAnimation(PLAYER_ATTACK1)



















timer.Simple(0.25,function()
if self:IsValid()&&owner:IsValid()&&owner:GetActiveWeapon()==self then
 self:SendWeaponAnim(ACT_VM_DRAW)
end
 end)

self:SetNextPrimaryFire(CurTime()+1)
end

function SWEP:SecondaryAttack()

end
