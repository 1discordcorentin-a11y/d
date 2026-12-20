-- oink.industries
-- lua source: addons/handcuffs_swep_dedjo/lua/weapons/weapon_sa_cuffed.lua
AddCSLuaFile()

SWEP.PrintName = "Закован"
SWEP.Spawnable = false
SWEP.HoldType = "passive"
SWEP.UseHands = false

SWEP.ViewModel = "models/weapons/c_arms_refugee.mdl"
SWEP.WorldModel = ""

SWEP.Primary.Automatic = false
SWEP.Primary.Ammo = "none"
SWEP.Secondary.Automatic = false
SWEP.Secondary.Ammo = "none"

function SWEP:Initialize() self:SetHoldType("passive") end
function SWEP:PrimaryAttack() end
function SWEP:SecondaryAttack() end
function SWEP:Reload() end
function SWEP:CanSecondaryAttack() return false end

function SWEP:DrawHUD()
    draw.SimpleTextOutlined("ВЫ В НАРУЧНИКАХ!", "Trebuchet24", ScrW()/2, ScrH() - 100, Color(255,50,50,255), TEXT_ALIGN_CENTER, TEXT_ALIGN_BOTTOM, 2, Color(0,0,0,255))
end
