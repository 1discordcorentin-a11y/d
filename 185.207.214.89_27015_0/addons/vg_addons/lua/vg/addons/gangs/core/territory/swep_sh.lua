-- oink.industries
-- lua source: addons/vg_addons/lua/vg/addons/gangs/core/territory/swep_sh.lua
local SWEP = {}

SWEP.Base = 'weapon_base'
SWEP.PrintName = 'Территории банд'
SWEP.Author = 'vorngames'
SWEP.Instructions = 'ЛКМ - точка, ПКМ - убрать последнюю, R - далее / перенос точки захвата'

SWEP.Spawnable = true
SWEP.AdminOnly = true
SWEP.Category = 'vorngames'

SWEP.Slot = 5
SWEP.SlotPos = 0
SWEP.DrawAmmo = false
SWEP.DrawCrosshair = true

SWEP.UseHands = true
SWEP.ViewModel = 'models/weapons/c_toolgun.mdl'
SWEP.WorldModel = 'models/weapons/w_toolgun.mdl'

SWEP.Primary = { ClipSize = -1, DefaultClip = -1, Automatic = false, Ammo = 'none' }
SWEP.Secondary = { ClipSize = -1, DefaultClip = -1, Automatic = false, Ammo = 'none' }

function SWEP:Initialize()
    self:SetHoldType('pistol')
end

function SWEP:PrimaryAttack()
    self:SetNextPrimaryFire(CurTime() + 0.15)

    if CLIENT and IsFirstTimePredicted() then
        vg.addons.gangs.territory.addPoint()
    end
end

function SWEP:SecondaryAttack()
    self:SetNextSecondaryFire(CurTime() + 0.15)

    if CLIENT and IsFirstTimePredicted() then
        vg.addons.gangs.territory.removePoint()
    end
end

function SWEP:Reload()
    local owner = self:GetOwner()
    if not IsValid(owner) or not owner:KeyPressed(IN_RELOAD) then return end

    if CLIENT and IsFirstTimePredicted() then
        vg.addons.gangs.territory.finish()
    end
end

function SWEP:Deploy()
    if CLIENT then
        vg.addons.gangs.territory.clearPoints()
    end

    return true
end

function SWEP:Holster()
    if CLIENT then
        vg.addons.gangs.territory.clearPoints()
    end

    return true
end

function SWEP:OnRemove()
    if CLIENT then
        vg.addons.gangs.territory.clearPoints()
    end
end

weapons.Register(SWEP, 'vg_gangs_territory')

