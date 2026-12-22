-- oink.industries
-- lua source: addons/pp_equipment/lua/weapons/weapon_pp_blindfold.lua
if SERVER then AddCSLuaFile() end

SWEP.Base = "weapon_base"
SWEP.PrintName = "Bandeau"
SWEP.Author = "Projet Patate"
SWEP.Category = "Projet Patate"
SWEP.Instructions = "Clic gauche pour mettre ou retirer le bandeau. Clic droit pour mettre ou retirer le bâillon."
SWEP.Purpose = "Un autre joueur peut retirer le bandeau et le bâillon en maintenant Utiliser deux secondes."
SWEP.Spawnable = true
SWEP.AdminOnly = false
SWEP.IconOverride = "icons/weapon_pp_blindfold.png"
SWEP.ViewModel = ""
SWEP.WorldModel = ""
SWEP.DrawAmmo = false
SWEP.DrawCrosshair = true
SWEP.AutoSwitchTo = false
SWEP.Slot = 5
SWEP.Primary = {ClipSize = -1, DefaultClip = -1, Automatic = false, Ammo = "none"}
SWEP.Secondary = {ClipSize = -1, DefaultClip = -1, Automatic = false, Ammo = "none"}

function SWEP:Initialize()
	self:SetHoldType("normal")
end

function SWEP:DrawWorldModel() end

function SWEP:PrimaryAttack()
	self:SetNextPrimaryFire(CurTime() + 1)
	if SERVER then ProjetPatatePolice.ApplyBlindfold(self) end
end

function SWEP:SecondaryAttack()
	self:SetNextSecondaryFire(CurTime() + 1)
	if SERVER then ProjetPatatePolice.ApplyBlindfold(self, true) end
end

