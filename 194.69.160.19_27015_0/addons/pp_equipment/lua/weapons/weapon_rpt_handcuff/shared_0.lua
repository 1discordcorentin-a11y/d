-- oink.industries
-- lua source: addons/pp_equipment/lua/weapons/weapon_rpt_handcuff/shared.lua
AddCSLuaFile()

SWEP.PrintName = "Menottes"
SWEP.Author = "Kobralost"
SWEP.Purpose = "Menotter, démenotter et déplacer une personne menottée."
SWEP.Instructions = "Clic gauche : menotter / démenotter\nClic droit : saisir / relâcher"
SWEP.Category = "Projet Patate"

SWEP.Slot = 0
SWEP.SlotPos = 5
SWEP.Spawnable = true
SWEP.AdminOnly = false

SWEP.ViewModel = Model("models/realistic_police/handcuffs/c_handcuffs.mdl")
SWEP.WorldModel = Model("models/realistic_police/handcuffs/w_handcuffs.mdl")
SWEP.ViewModelFOV = 80
SWEP.UseHands = true
SWEP.Base = "weapon_base"

SWEP.Primary.ClipSize = -1
SWEP.Primary.DefaultClip = -1
SWEP.Primary.Automatic = false
SWEP.Primary.Ammo = "none"

SWEP.Secondary.ClipSize = -1
SWEP.Secondary.DefaultClip = -1
SWEP.Secondary.Automatic = false
SWEP.Secondary.Ammo = "none"

SWEP.DrawAmmo = false
SWEP.DrawCrosshair = true
SWEP.HitDistance = 125

function SWEP:Initialize()
    self:SetHoldType("normal")
end

local function validTarget(owner, target, distance)
    return IsValid(owner)
        and IsValid(target)
        and target:IsPlayer()
        and target ~= owner
        and owner:GetPos():DistToSqr(target:GetPos()) <= distance * distance
end

function SWEP:PrimaryAttack()
    local owner = self:GetOwner()
    if not IsValid(owner) then return end

    self:SetNextPrimaryFire(CurTime() + 1)

    if not ProjetPatatePolice then return end
    local target, contact = ProjetPatatePolice.Subject(owner:GetEyeTrace().Entity)
    if not target or target == owner or not ProjetPatatePolice.InReach(owner, target, contact, self.HitDistance) then return end

    self:EmitSound("rpthandcuffleftclick.mp3", 65, 100, 0.65)

    if CLIENT then return end

    local cuffing = not ProjetPatatePolice.IsCuffed(target)
    self:SendWeaponAnim(cuffing and ACT_VM_PRIMARYATTACK or ACT_VM_SECONDARYATTACK)

    local duration = math.Clamp(self:SequenceDuration(), 0.5, 3)
    self:SetNextPrimaryFire(CurTime() + duration)
    self:SetNextSecondaryFire(CurTime() + duration)

    ProjetPatatePolice.BeginCuffAction(owner, target, self, duration, cuffing, contact)
end

function SWEP:Holster()
    if SERVER and ProjetPatatePolice then ProjetPatatePolice.CancelCuffAction(self) end
    return true
end

function SWEP:OnRemove()
    if SERVER and ProjetPatatePolice then ProjetPatatePolice.CancelCuffAction(self) end
end

function SWEP:SecondaryAttack()
    local owner = self:GetOwner()
    if not IsValid(owner) then return end

    self:SetNextSecondaryFire(CurTime() + 0.7)

    local target = owner:GetEyeTrace().Entity
    if not validTarget(owner, target, self.HitDistance) then return end

    if SERVER and ProjetPatatePolice and ProjetPatatePolice.ToggleDrag then
        ProjetPatatePolice.ToggleDrag(target, owner)
    end
end

function SWEP:Reload()
end

function SWEP:Deploy()
    self:SendWeaponAnim(ACT_VM_DRAW)
    self:EmitSound("rpthandcuffdeploy.mp3", 65, 100, 0.65)
    return true
end

