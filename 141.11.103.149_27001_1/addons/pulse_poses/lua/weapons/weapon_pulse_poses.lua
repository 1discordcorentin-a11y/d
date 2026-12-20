-- oink.industries
-- lua source: addons/pulse_poses/lua/weapons/weapon_pulse_poses.lua
AddCSLuaFile()

SWEP.PrintName     = "Poses"
SWEP.Author        = "PulseRP"
SWEP.Category      = "PulseRP"
SWEP.Instructions  = "Clic gauche : ouvrir le menu des poses | Clic droit : arrêter la pose"
SWEP.Purpose       = "Prendre des poses de roleplay"

SWEP.Spawnable     = true
SWEP.AdminOnly     = false

SWEP.ViewModel     = "models/weapons/c_arms.mdl"
SWEP.WorldModel    = ""
SWEP.UseHands      = false
SWEP.HoldType      = "normal"

SWEP.Slot          = 1
SWEP.SlotPos       = 10
SWEP.DrawAmmo      = false
SWEP.DrawCrosshair = false

SWEP.Primary.ClipSize      = -1
SWEP.Primary.DefaultClip   = -1
SWEP.Primary.Automatic     = false
SWEP.Primary.Ammo          = "none"

SWEP.Secondary.ClipSize    = -1
SWEP.Secondary.DefaultClip = -1
SWEP.Secondary.Automatic   = false
SWEP.Secondary.Ammo        = "none"

function SWEP:Initialize()
    self:SetHoldType("normal")
end

function SWEP:Deploy()
    self:SetHoldType("normal")
    return true
end

function SWEP:PrimaryAttack()
    self:SetNextPrimaryFire(CurTime() + 0.4)
    if CLIENT and IsFirstTimePredicted() then
        PulsePoses.OpenMenu()
    end
end

function SWEP:SecondaryAttack()
    self:SetNextSecondaryFire(CurTime() + 0.4)
    if SERVER then
        PulsePoses.Clear(self:GetOwner())
    end
end

function SWEP:Reload() end

-- Quand on range l'arme, la pose s'arrête
function SWEP:Holster()
    if SERVER then PulsePoses.Clear(self:GetOwner()) end
    if CLIENT then PulsePoses.CloseMenu() end
    return true
end

function SWEP:OnDrop()
    if SERVER and IsValid(self.PoseOwner) then PulsePoses.Clear(self.PoseOwner) end
end

function SWEP:Equip(owner)
    self.PoseOwner = owner
end

function SWEP:OnRemove()
    if SERVER and IsValid(self.PoseOwner) then PulsePoses.Clear(self.PoseOwner) end
    if CLIENT then PulsePoses.CloseMenu() end
end

-- Arme invisible (en main et au sol/monde)
function SWEP:PreDrawViewModel() return true end
function SWEP:DrawWorldModel() end
function SWEP:DrawWorldModelTranslucent() end

