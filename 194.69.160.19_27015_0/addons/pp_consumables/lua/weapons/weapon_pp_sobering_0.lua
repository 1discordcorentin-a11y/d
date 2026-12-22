-- oink.industries
-- lua source: addons/pp_consumables/lua/weapons/weapon_pp_sobering.lua
if SERVER then AddCSLuaFile() end
SWEP.Base = "weapon_base"
SWEP.PrintName = "Traitement anti-intoxication"
SWEP.Category = "Projet Patate"
SWEP.Spawnable = true
SWEP.AdminOnly = false
SWEP.UseHands = false
SWEP.ViewModel = ""
SWEP.WorldModel = ""
SWEP.DrawAmmo = false
SWEP.DrawCrosshair = true
SWEP.Slot = 5
SWEP.Primary = {ClipSize=-1, DefaultClip=-1, Automatic=false, Ammo="none"}
SWEP.Secondary = {ClipSize=-1, DefaultClip=-1, Automatic=false, Ammo="none"}
function SWEP:Initialize() self:SetHoldType("normal") end
function SWEP:PrimaryAttack()
    self:SetNextPrimaryFire(CurTime()+2)
    if SERVER and PPAlcohol then PPAlcohol.Treat(self:GetOwner(), false) end
end
function SWEP:SecondaryAttack()
    self:SetNextSecondaryFire(CurTime()+2)
    if SERVER and PPAlcohol then PPAlcohol.Treat(self:GetOwner(), true) end
end
function SWEP:Reload() end

