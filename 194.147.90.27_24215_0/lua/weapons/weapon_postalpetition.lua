-- oink.industries
-- lua source: lua/weapons/weapon_postalpetition.lua
AddCSLuaFile()

SWEP.PrintName="Петиция"
SWEP.Instructions="ЛКМ: Попросить подписать\nПКМ: Дать подписать"
SWEP.Category="Предметы из магазина"
SWEP.Spawnable=true

SWEP.ViewModel="models/postal/c_petition.mdl"
SWEP.WorldModel="models/postal/clipboard.mdl"
SWEP.UseHands=true

SWEP.Primary.Ammo="none"
SWEP.Primary.Automatic=false
SWEP.Primary.ClipSize=-1
SWEP.Primary.DefaultClip=-1

SWEP.Secondary.Ammo="none"
SWEP.Secondary.Automatic=false
SWEP.Secondary.ClipSize=-1
SWEP.Secondary.DefaultClip=-1

function SWEP:Initialize()
self:SetHoldType("slam")
end

function SWEP:Deploy()
self:SendWeaponAnim(ACT_VM_IDLE)
return true
end

function SWEP:TraceTarget(owner)
owner:LagCompensation(true)

local shootpos=owner:GetShootPos()

local ent=util.TraceLine({
start=shootpos,
endpos=shootpos+owner:GetAimVector()*128,
filter=owner
}).Entity

 owner:LagCompensation(false)

return ent
end

function SWEP:PrimaryAttack()
self:SendWeaponAnim(ACT_VM_PRIMARYATTACK)





























end





function SWEP:SecondaryAttack()
local owner=self:GetOwner()
local ent=self:TraceTarget(owner)
if!ent:IsValid()||!ent:IsPlayer()&&!ent:IsNPC()then return end

 self:SendWeaponAnim(ACT_VM_SECONDARYATTACK)
owner:SetAnimation(PLAYER_ATTACK1)

local nextfiretime=CurTime()+SoundDuration("petition/petition_sign.wav")
self:SetNextPrimaryFire(nextfiretime)
self:SetNextSecondaryFire(nextfiretime)















end
