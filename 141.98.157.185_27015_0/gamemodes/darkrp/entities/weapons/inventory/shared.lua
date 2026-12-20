-- oink.industries
-- lua source: gamemodes/darkrp/entities/weapons/inventory/shared.lua
AddCSLuaFile()

if CLIENT then
    SWEP.PrintName = "Inventory"
    SWEP.Slot = 1
    SWEP.SlotPos = 5
    SWEP.DrawAmmo = false
    SWEP.DrawCrosshair = false
end

SWEP.Category = "Roast's SWEPs"
SWEP.Author = "roast"
SWEP.Instructions = "Left click to pickup item, right click for menu"
SWEP.Contact = ""
SWEP.Purpose = ""
SWEP.Spawnable			= true
SWEP.AdminSpawnable		= true
SWEP.WorldModel = ""

SWEP.ViewModelFOV = 62
SWEP.ViewModelFlip = false
SWEP.AnimPrefix = "rpg"

SWEP.Primary.ClipSize = -1
SWEP.Primary.DefaultClip = 0
SWEP.Primary.Automatic = true
SWEP.Primary.Ammo = ""

SWEP.Secondary.ClipSize = -1
SWEP.Secondary.DefaultClip = -1
SWEP.Secondary.Automatic = false
SWEP.Secondary.Ammo = ""

function SWEP:PrimaryAttack()
    if SERVER then
        self:SetNextPrimaryFire(CurTime() + 1)
        Inventory.PickUp(self.Owner)
    end
end

function SWEP:SecondaryAttack()
    if CLIENT then
        Inventory.OpenMenu()
    end
end

function SWEP:DrawHUD()
	if !GetConVar("cg_crosshair"):GetBool() then
		local scrw, scrh = ScrW() / 2, ScrH() / 2
		surface.SetDrawColor(255, 0, 0, 255)
		surface.DrawRect(scrw, scrh - 5, 2, 12)
		surface.DrawRect(scrw - 5, scrh, 12, 2)
	end
end
 
function SWEP:Deploy()
    if CLIENT or not IsValid(self:GetOwner()) then return true end
    self:GetOwner():DrawWorldModel(false)
    return true
end

function SWEP:Holster()
    return true
end

function SWEP:Initialize()
    self:SetHoldType("normal")
end

function SWEP:PreDrawViewModel()
    return true
end
