-- oink.industries
-- lua source: addons/pp_equipment/lua/weapons/weapon_rpt_stungun/shared.lua
AddCSLuaFile()

SWEP.PrintName = "Taser"
SWEP.Author = "Kobralost"
SWEP.Purpose = "Neutraliser temporairement une personne."
SWEP.Instructions = "Clic gauche : tirer\nR : recharger"
SWEP.Category = "Projet Patate"

SWEP.Slot = 0
SWEP.SlotPos = 4
SWEP.Spawnable = true
SWEP.AdminOnly = false

SWEP.ViewModel = Model("models/realistic_police/taser/c_taser.mdl")
SWEP.WorldModel = Model("models/realistic_police/taser/w_taser.mdl")
SWEP.ViewModelFOV = 60
SWEP.UseHands = true
SWEP.Base = "weapon_base"

SWEP.Primary.Damage = 0
SWEP.Primary.TakeAmmo = 1
SWEP.Primary.ClipSize = 1
SWEP.Primary.DefaultClip = 1
SWEP.Primary.Ammo = "Pistol"
SWEP.Primary.Automatic = false
SWEP.Primary.Delay = 0.8

SWEP.Secondary.ClipSize = -1
SWEP.Secondary.DefaultClip = -1
SWEP.Secondary.Automatic = false
SWEP.Secondary.Ammo = "none"

SWEP.DrawAmmo = true
SWEP.DrawCrosshair = true
SWEP.HitDistance = 600

function SWEP:Initialize()
    self:SetHoldType("pistol")
end

function SWEP:Deploy()
    self:SendWeaponAnim(ACT_VM_DRAW)
    return true
end

function SWEP:PrimaryAttack()
    local owner = self:GetOwner()
    if not IsValid(owner) then return end
    if PPGM.EMP.Active(owner) or not self:CanPrimaryAttack() then return end

    self:SetNextPrimaryFire(CurTime() + self.Primary.Delay)
    self:TakePrimaryAmmo(self.Primary.TakeAmmo)
    self:SendWeaponAnim(ACT_VM_PRIMARYATTACK)
    owner:SetAnimation(PLAYER_ATTACK1)
    self:EmitSound("rptstungunshot2.mp3", 70, 100, 0.75)

    if CLIENT then return end

    local tr = util.TraceHull({
        start = owner:GetShootPos(),
        endpos = owner:GetShootPos() + owner:GetAimVector() * self.HitDistance,
        mins = Vector(-6, -6, -6),
        maxs = Vector(6, 6, 6),
        filter = owner,
        mask = MASK_SHOT
    })

    local effect = EffectData()
    effect:SetOrigin(tr.HitPos)
    effect:SetStart(owner:GetShootPos())
    effect:SetAttachment(1)
    effect:SetEntity(self)
    util.Effect("ToolTracer", effect, true, true)

    local target = tr.Entity
    if not IsValid(target) or not target:IsPlayer() then return end
    if isfunction(target.HasGodMode) and target:HasGodMode() then return end
    if owner:GetPos():DistToSqr(target:GetPos()) > self.HitDistance * self.HitDistance then return end

    if ProjetPatatePolice and ProjetPatatePolice.Stun then
        ProjetPatatePolice.Stun(target, owner)
    end
end

function SWEP:Reload()
    if self:Clip1() > 0 then return end

    local owner = self:GetOwner()
    if not IsValid(owner) then return end
    if owner:GetAmmoCount(self:GetPrimaryAmmoType()) <= 0 then return end

        self:EmitSound("rptstungunreload.mp3", 65, 100, 0.65)
    self:DefaultReload(ACT_VM_RELOAD)
end

function SWEP:SecondaryAttack()
end

