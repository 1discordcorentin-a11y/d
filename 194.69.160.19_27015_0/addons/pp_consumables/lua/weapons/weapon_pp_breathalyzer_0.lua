-- oink.industries
-- lua source: addons/pp_consumables/lua/weapons/weapon_pp_breathalyzer.lua
if SERVER then AddCSLuaFile() end
SWEP.Base = "weapon_base"
SWEP.PrintName = "Test de dépistage"
SWEP.Instructions = "Clic gauche pour dépister le cannabis et l'alcool chez la personne visée."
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
    if PPGM.EMP.Active(self:GetOwner()) then return end
    self:SetNextPrimaryFire(CurTime()+3)
    if SERVER and PPAlcohol then PPAlcohol.Test(self:GetOwner()) end
end
function SWEP:SecondaryAttack() end
function SWEP:Reload() end

