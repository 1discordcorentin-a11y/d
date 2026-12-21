-- oink.industries
-- lua source: addons/m9k_monorepo/lua/weapons/m9k_nade_base/shared.lua
AddCSLuaFile()
DEFINE_BASECLASS("m9k_base")

SWEP.Base="m9k_base"

SWEP.BounceWeaponIcon=false
SWEP.DrawWeaponInfoBox=false

SWEP.ViewModelFlip=true
SWEP.ViewModelFOV=70
SWEP.ViewModel=Model("models/weapons/v_invisible_nade.mdl")
SWEP.WorldModel=Model("models/weapons/w_grenade.mdl")

SWEP.Primary.Ammo="Grenade"
SWEP.Primary.Automatic=false
SWEP.Primary.ClipSize=-1
SWEP.Primary.DefaultClip=1

SWEP.Secondary.Ammo=""
SWEP.Secondary.Automatic=false
SWEP.Secondary.ClipSize=-1
SWEP.Secondary.DefaultClip=0

SWEP.GrenadeClass="m9k_thrown_m61"

function SWEP:Initialize()
BaseClass.Initialize(self)

self:SetHoldType("normal")
end

function SWEP:SetupDataTables()
self:NetworkVar("Bool","Roll")

self:NetworkVar("Float","ThrowTime")
self:NetworkVar("Float","ReloadTime")
end

function SWEP:Deploy()
self:SetHoldType("normal")
self:SendWeaponAnim(ACT_VM_DRAW)
self:SetNextPrimaryFire(CurTime()+self:SequenceDuration())

return true
end

function SWEP:Holster()
self:SetThrowTime(0)
self:SetReloadTime(0)

return true
end

function SWEP:PrimeThrow(roll)
if self:GetThrowTime()~=0||self:GetReloadTime()~=0 then
 return
 end

 self:SetHoldType("grenade")
self:SendWeaponAnim(ACT_VM_PULLPIN)

self:SetRoll(roll)
self:SetThrowTime(CurTime()+self:SequenceDuration())
end

function SWEP:PrimaryAttack()
self:PrimeThrow(false)
end

function SWEP:SecondaryAttack()
self:PrimeThrow(true)
end

function SWEP:Throw()
local ply=self:GetOwner()

ply:SetAnimation(PLAYER_ATTACK1)
self:SendWeaponAnim(ACT_VM_THROW)

self:TakePrimaryAmmo(1)































self:SetThrowTime(0)
self:SetReloadTime(CurTime()+0.7)
end

function SWEP:FinishReload()
self:SetHoldType("normal")
self:SetReloadTime(0)

if self:Ammo1()==0&&self.Primary.Ammo~=""then



 else
 self:SendWeaponAnim(ACT_VM_DRAW)
self:SetNextPrimaryFire(CurTime()+self:SequenceDuration())
self:SetNextSecondaryFire(CurTime()+self:SequenceDuration())
end
end

function SWEP:Think()
if!GetPredictionPlayer():IsValid()then
 return
 end

 local ply=self:GetOwner()
local throw=self:GetThrowTime()
local reload=self:GetReloadTime()
local key=self:GetRoll()&&IN_ATTACK2||IN_ATTACK

 if throw>0&&throw<=CurTime()&&!ply:KeyDown(key)then
 self:Throw()
end

 if reload>0&&reload<=CurTime()then
 self:FinishReload()
end
end

function SWEP:OnRemove()
BaseClass.OnRemove(self)
end
