-- oink.industries
-- lua source: addons/pulse_anonyme/lua/weapons/weapon_pulse_phone.lua
AddCSLuaFile()

SWEP.PrintName      = "Téléphone"
SWEP.Author         = "Pulse"
SWEP.Category       = "Pulse"
SWEP.Instructions   = "Clic gauche : ouvrir le téléphone | Clic droit : le ranger"
SWEP.Spawnable      = true
SWEP.AdminOnly      = false

SWEP.Slot           = 2
SWEP.SlotPos        = 10
SWEP.DrawAmmo       = false
SWEP.DrawCrosshair  = false
SWEP.UseHands       = false

-- Aucun objet visible : on garde juste la pose du bras (autres poses : "normal", "camera", "magic", "pistol")
SWEP.HoldType       = "slam"
SWEP.ViewModel      = "models/weapons/c_pistol.mdl"
SWEP.WorldModel     = "models/props_lab/binderblue.mdl"

SWEP.Primary.ClipSize      = -1
SWEP.Primary.DefaultClip   = -1
SWEP.Primary.Automatic     = false
SWEP.Primary.Ammo          = "none"
SWEP.Secondary.ClipSize    = -1
SWEP.Secondary.DefaultClip = -1
SWEP.Secondary.Automatic   = false
SWEP.Secondary.Ammo        = "none"

function SWEP:Initialize()
    self:SetHoldType(self.HoldType)
end

function SWEP:PrimaryAttack()
    self:SetNextPrimaryFire(CurTime() + 0.6)

    if SERVER then
        local owner = self:GetOwner()
        if IsValid(owner) and PulsePhone and PulsePhone.OpenFor then
            PulsePhone.OpenFor(owner)
        end
    end
end

-- Le clic droit est géré côté client (il range le téléphone)
function SWEP:SecondaryAttack() end
function SWEP:Reload() end
function SWEP:Deploy() self:SetHoldType(self.HoldType) return true end
function SWEP:Holster() return true end

if CLIENT then
    -- Rien en main, ni en vue à la première personne ni en vue à la troisième personne
    function SWEP:PreDrawViewModel() return true end
    function SWEP:DrawWorldModel() end
    function SWEP:DrawWorldModelTranslucent() end
end

