-- oink.industries
-- lua source: addons/pp_equipment/lua/weapons/weapon_rpt_cuffed/shared.lua
AddCSLuaFile()

SWEP.PrintName = "Menotté"
SWEP.Author = "Kobralost"
SWEP.Purpose = "Vous êtes menotté."
SWEP.Instructions = ""
SWEP.Category = "Projet Patate"

SWEP.Slot = 2
SWEP.SlotPos = 1
SWEP.Spawnable = false
SWEP.AdminOnly = false

SWEP.ViewModel = ""
SWEP.WorldModel = Model("models/realistic_police/handcuffs/w_deploy_handcuffs.mdl")
SWEP.ViewModelFOV = 75
SWEP.UseHands = false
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
SWEP.DrawCrosshair = false
SWEP.DarkRPCanLockpick = true

function SWEP:Initialize()
    self:SetHoldType("passive")
end

function SWEP:Deploy()
    local owner = self:GetOwner()
    local police = ProjetPatatePolice
    local actor = police and police.CaptureActor(owner)
    timer.Simple(0, function()
        if actor and IsValid(self) and self:GetOwner() == owner and IsValid(owner) and owner:GetActiveWeapon() == self
            and police.IsCuffed(owner) and police.SameActor(owner, actor) then
            police.ApplyCuffedBones(owner)
        end
    end)
    self:SetHoldType("passive")
    return true
end

function SWEP:CanPrimaryAttack()
    return false
end

function SWEP:CanSecondaryAttack()
    return false
end

if CLIENT then
    local worldModel

    function SWEP:DrawWorldModel()
        local owner = self:GetOwner()
        if not IsValid(owner) then
            self:DrawModel()
            return
        end

        if not IsValid(worldModel) then
            worldModel = ClientsideModel(self.WorldModel, RENDERGROUP_OPAQUE)
            if not IsValid(worldModel) then return end
            worldModel:SetNoDraw(true)
            worldModel:SetSkin(1)
            worldModel:SetModelScale(1.3, 0)
        end

        local boneId = owner:LookupBone("ValveBiped.Bip01_R_Hand")
        if not boneId then return end

        local matrix = owner:GetBoneMatrix(boneId)
        if not matrix then return end

        local pos, ang = LocalToWorld(
            Vector(5, 1, -9),
            Angle(190, 140, -20),
            matrix:GetTranslation(),
            matrix:GetAngles()
        )

        worldModel:SetPos(pos)
        worldModel:SetAngles(ang)
        worldModel:SetupBones()
        worldModel:DrawModel()
    end

    function SWEP:OnRemove()
        if IsValid(worldModel) then
            worldModel:Remove()
            worldModel = nil
        end
    end

    function SWEP:DrawHUD()
        PP.UI.HUD.Cuffed()
    end
end

