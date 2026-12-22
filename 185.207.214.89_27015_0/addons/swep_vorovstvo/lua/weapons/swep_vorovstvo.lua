-- oink.industries
-- lua source: addons/swep_vorovstvo/lua/weapons/swep_vorovstvo.lua
AddCSLuaFile()

SWEP.PrintName = 'Воровство'
SWEP.Author = ''
SWEP.Purpose = ''
SWEP.Instructions = 'ЛКМ по игроку, чтобы начать кражу'
SWEP.Category = 'RP'

SWEP.Spawnable = false
SWEP.AdminSpawnable = false

SWEP.Slot = 3
SWEP.SlotPos = 2

SWEP.DrawAmmo = false
SWEP.DrawCrosshair = false
SWEP.DrawWeaponInfoBox = false
SWEP.BounceWeaponIcon = false

SWEP.ViewModel = ''
SWEP.WorldModel = ''
SWEP.ViewModelFOV = 60
SWEP.UseHands = false
SWEP.HoldType = 'normal'

SWEP.Primary = {
    ClipSize = -1,
    DefaultClip = -1,
    Automatic = false,
    Ammo = 'none',
    Delay = 0.5
}

SWEP.Secondary = {
    ClipSize = -1,
    DefaultClip = -1,
    Automatic = false,
    Ammo = 'none',
    Delay = 0.5
}

function SWEP:Initialize()
    self:SetHoldType(self.HoldType)
end

function SWEP:Deploy()
    self:SetHoldType(self.HoldType)
    return true
end

function SWEP:DrawWorldModel()
end

function SWEP:DrawHUD()
end

function SWEP:PrimaryAttack()
    self:SetNextPrimaryFire(CurTime() + self.Primary.Delay)

    if not SERVER then return end

    local ply = self:GetOwner()
    if not IsValid(ply) then return end

    local target = ply:GetEyeTrace().Entity
    local allowed, err = VOROVSTVO.CanStart(ply, target)

    if not allowed then
        if err then
            rp.Notify(ply, NOTIFY_ERROR, err)
        end
        return
    end

    VOROVSTVO.Start(ply, target)
end

function SWEP:SecondaryAttack()
end

function SWEP:Reload()
end

