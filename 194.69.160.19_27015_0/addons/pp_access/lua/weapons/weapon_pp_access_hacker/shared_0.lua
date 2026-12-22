-- oink.industries
-- lua source: addons/pp_access/lua/weapons/weapon_pp_access_hacker/shared.lua
if SERVER then AddCSLuaFile() end

SWEP.PrintName = "FIMNet Breacher"
SWEP.Author = "Projet Patate"
SWEP.Instructions = "Clic gauche sur une porte FIMNet ou sur le bouton d'une porte à bouton. Clic droit pendant le mini-jeu : annuler, avec contre-attaque IA forcée."
SWEP.Category = "Projet Patate"

SWEP.Spawnable = true
SWEP.AdminOnly = false

SWEP.ViewModel = "models/weapons/c_slam.mdl"
SWEP.WorldModel = "models/weapons/w_slam.mdl"
SWEP.UseHands = true
SWEP.HoldType = "slam"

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

function SWEP:Initialize()
    self:SetHoldType(self.HoldType)
    if SERVER then
        self:SetHealth(10)
    end
end

function SWEP:Deploy()
    self:SetHoldType(self.HoldType)
    if SERVER and PPAccess and PPAccess.Hacking and PPAccess.Hacking.OnWeaponEquipped then
        local owner = self:GetOwner()
        if IsValid(owner) and owner:IsPlayer() then PPAccess.Hacking.OnWeaponEquipped(owner, self) end
    end
    return true
end

function SWEP:Equip(owner)
    if SERVER and PPAccess and PPAccess.Hacking and PPAccess.Hacking.OnWeaponEquipped then
        PPAccess.Hacking.OnWeaponEquipped(owner, self)
    end
end

function SWEP:OwnerChanged()
    if SERVER then
        timer.Simple(0, function()
            if not IsValid(self) then return end
            local owner = self:GetOwner()
            if IsValid(owner) and owner:IsPlayer() and PPAccess and PPAccess.Hacking and PPAccess.Hacking.OnWeaponEquipped then
                PPAccess.Hacking.OnWeaponEquipped(owner, self)
            end
        end)
    end
end

local function useHacker(self)
    local owner = self:GetOwner()
    if SERVER and PPAccess and PPAccess.Hacking and PPAccess.Hacking.UseTool then
        PPAccess.Hacking.UseTool(owner, self)
    end
end

function SWEP:PrimaryAttack()
    self:SetNextPrimaryFire(CurTime() + 1.0)
    self:SetNextSecondaryFire(CurTime() + 1.0)
    useHacker(self)
end

function SWEP:SecondaryAttack()

    self:SetNextPrimaryFire(CurTime() + 0.25)
    self:SetNextSecondaryFire(CurTime() + 0.25)

    if SERVER and PPAccess and PPAccess.Hacking and PPAccess.Hacking.CancelActiveHackForWeapon then
        local owner = self:GetOwner()
        if IsValid(owner) and owner:IsPlayer() and PPAccess.Hacking.CancelActiveHackForWeapon(self, owner) then
            return
        end
    end
end

function SWEP:Think()
    if CLIENT then
        local owner = self:GetOwner()
        if owner ~= LocalPlayer() then
            self.__PPAccessClientDropStart = nil
            return
        end
        if PPAccess and PPAccess.HackClient and PPAccess.HackClient.active then
            self.__PPAccessClientDropStart = nil
            return
        end

        local down = false
        if input and input.IsMouseDown then
            local ok, result = pcall(input.IsMouseDown, MOUSE_RIGHT)
            if ok then down = result == true end
        end
        if not down and owner.KeyDown then down = owner:KeyDown(IN_ATTACK2) end

        if down then
            self.__PPAccessClientDropStart = self.__PPAccessClientDropStart or CurTime()
        else
            self.__PPAccessClientDropStart = nil
        end
        return
    end

    local owner = self:GetOwner()
    if not IsValid(owner) or not owner:IsPlayer() then
        self.__PPAccessRightHoldStart = nil
        self.__PPAccessDropNotified = nil
        return
    end

    if PPAccess and PPAccess.Hacking then
        if PPAccess.Hacking.WeaponHasActiveSession and PPAccess.Hacking.WeaponHasActiveSession(self) then
            self.__PPAccessRightHoldStart = nil
            self.__PPAccessDropNotified = nil
            return
        end
        if PPAccess.Hacking.WeaponHasPendingCounter and PPAccess.Hacking.WeaponHasPendingCounter(self) then
            self.__PPAccessRightHoldStart = nil
            self.__PPAccessDropNotified = nil
            return
        end
    end

    if owner:KeyDown(IN_ATTACK2) then
        self.__PPAccessRightHoldStart = self.__PPAccessRightHoldStart or CurTime()
        local holdTime = 2.0
        if PPAccess and PPAccess.Config and PPAccess.Config.Hacking then
            holdTime = tonumber(PPAccess.Config.Hacking.RightClickDropHold or holdTime) or holdTime
        end
        if CurTime() - self.__PPAccessRightHoldStart >= holdTime then
            self.__PPAccessRightHoldStart = nil
            if PPAccess and PPAccess.Hacking and PPAccess.Hacking.SpawnCustomDropFromWeapon then
                PPAccess.Hacking.SpawnCustomDropFromWeapon(owner, self)
            end
        end
    else
        self.__PPAccessRightHoldStart = nil
        self.__PPAccessDropNotified = nil
    end
end

if CLIENT then
    if not PP.UI or not PP.UI.Loaded then include("pp/interface/modules/panels/bootstrap.lua") end
    function SWEP:DrawHUD()
        if self:GetOwner()~=LocalPlayer() then return end
        if PPAccess and PPAccess.HackClient and PPAccess.HackClient.active then return end
        if not self.__PPAccessClientDropStart then return end
        local cfg=PPAccess and PPAccess.Config and PPAccess.Config.Hacking or {}
        local holdTime=tonumber(cfg.RightClickDropHold) or 2
        local elapsed=CurTime()-self.__PPAccessClientDropStart
        PP.UI.HUD.Hint("breacher_drop","Déposer le Breacher · "..math.ceil(math.max(0,holdTime-elapsed)).." s",
            math.Clamp(elapsed/math.max(.1,holdTime),0,1),"equipment",.74)
    end
end

function SWEP:Reload()
    if self.__nextReloadHack and self.__nextReloadHack > CurTime() then return end
    self.__nextReloadHack = CurTime() + 1.0
    useHacker(self)
end

