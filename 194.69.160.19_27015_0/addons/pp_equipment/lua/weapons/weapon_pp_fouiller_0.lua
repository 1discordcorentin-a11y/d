-- oink.industries
-- lua source: addons/pp_equipment/lua/weapons/weapon_pp_fouiller.lua
if SERVER then AddCSLuaFile() end
SWEP.Base = "weapon_base"
SWEP.PrintName = "Fouiller"
SWEP.Category = "Projet Patate"
SWEP.Spawnable = true
SWEP.AdminOnly = false
SWEP.UseHands = false
SWEP.ViewModel = ""
SWEP.WorldModel = ""
SWEP.DrawAmmo = false
SWEP.DrawCrosshair = true
SWEP.Slot = 5
SWEP.Primary = {ClipSize = -1, DefaultClip = -1, Automatic = false, Ammo = "none"}
SWEP.Secondary = {ClipSize = -1, DefaultClip = -1, Automatic = false, Ammo = "none"}
function SWEP:Initialize() self:SetHoldType("normal") end
function SWEP:DrawWorldModel() end
function SWEP:PrimaryAttack()
    self:SetNextPrimaryFire(CurTime() + 1)
    if SERVER and PPFouille then PPFouille.Begin(self:GetOwner(), self) end
end
function SWEP:SecondaryAttack() end
function SWEP:Reload() end
function SWEP:Holster()
    if SERVER and PPFouille then PPFouille.Cancel(self:GetOwner(),self) end
    return true
end
function SWEP:OnRemove()
    if SERVER and PPFouille then PPFouille.Cancel(self:GetOwner(),self) end
end
if CLIENT then
    function SWEP:DrawHUD()
        local deadline = self:GetNWFloat("PPFouille.End", 0)
        if deadline <= CurTime() then return end
        if PP and PP.HUD and PP.HUD.IsGameplayHUDVisible and not PP.HUD.IsGameplayHUDVisible(LocalPlayer()) then return end
        PP.UI.HUD.Hint("frisk","Fouille en cours…",nil,"search",.6)
    end
end

