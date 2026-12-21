-- oink.industries
-- lua source: addons/m9k_monorepo/lua/weapons/m9k_gun_base/sh_modes.lua
AddCSLuaFile()

function SWEP:ToggleFiremode()
local automatic=!self:GetAutomatic()
self:SetAutomatic(automatic)





self:SetNextAction(CurTime()+0.2)
self:EmitSound("Weapon_AR2.Empty")
end

function SWEP:ToggleSilencer()
local silenced=!self:GetSilencer()
self:SetSilencer(silenced)

local nextaction=self:SetWeaponAnim(silenced&&ACT_VM_ATTACH_SILENCER||ACT_VM_DETACH_SILENCER)
self:SetNextPrimaryFire(nextaction)
self:SetNextSecondaryFire(nextaction)
self:SetNextAction(nextaction)
end

function SWEP:UpdateModes()
if self:GetNextAction()>CurTime()then return end

 local ply=self:GetOwner()

if ply:KeyDown(IN_USE)then
 if self.SelectiveFire&&ply:KeyPressed(IN_RELOAD)then
 self:ToggleFiremode()
end

 if self.CanBeSilenced&&ply:KeyPressed(IN_ATTACK2)then
 self:ToggleSilencer()
end
 end
end
