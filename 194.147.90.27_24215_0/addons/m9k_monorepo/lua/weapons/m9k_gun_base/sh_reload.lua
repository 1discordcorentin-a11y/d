-- oink.industries
-- lua source: addons/m9k_monorepo/lua/weapons/m9k_gun_base/sh_reload.lua
AddCSLuaFile()

local cvar_WeaponStrip=GetConVar("M9KWeaponStrip")

function SWEP:IsReloading()
return self:GetFinishReload()~=0
end

function SWEP:HasReserveAmmo()
if self.Primary.Ammo==""then
 return true
 end

 return self:Ammo1()>0
end

function SWEP:CheckAmmo()
self:SetCheckAmmo(0)

if self:Clip1()>0 then return end

 if self:HasReserveAmmo()then
 self:StartReload()

return
 end





end

function SWEP:CanReload()
if self:IsReloading()then return false end
 if self:Clip1()>=self:GetMaxClip1()then return false end

 return self:HasReserveAmmo()
end

function SWEP:StartReload()
if!self:CanReload()then return end

 local silenced=self:GetSilencer()

self:GetOwner():SetAnimation(PLAYER_RELOAD)
self:SetFinishReload(self:SetWeaponAnim(silenced&&ACT_VM_RELOAD_SILENCED||ACT_VM_RELOAD,self.ReloadTime))
end

function SWEP:FinishReload()
self:SetFinishReload(0)

local clip=self:Clip1()
local amount=self:GetMaxClip1()- clip

 if self.Primary.Ammo~=""then
 amount=math.min(amount,self:Ammo1())
self:GetOwner():RemoveAmmo(amount,self:GetPrimaryAmmoType())
end

 self:SetClip1(clip+amount)
end

function SWEP:UpdateReload()
local finish=self:GetFinishReload()

if finish>0&&finish<=CurTime()then
 self:FinishReload()
end

 local check=self:GetCheckAmmo()

if check>0&&check<=CurTime()then
 self:CheckAmmo()
end
end


function SWEP:AbortReload()
self:SetFinishReload(0)
end


function SWEP:Reload()
local ply=self:GetOwner()


if ply:KeyDown(IN_USE)||!ply:KeyPressed(IN_RELOAD)then
 return
 end

 self:StartReload()
end
