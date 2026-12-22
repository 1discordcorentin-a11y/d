-- oink.industries
-- lua source: addons/pp_arsenal/lua/weapons/weapon_pp_tactical_bomb.lua
if SERVER then AddCSLuaFile() end
SWEP.Base="weapon_base" SWEP.PrintName="C4 à minuteur" SWEP.Category="Projet Patate"
SWEP.Spawnable=true SWEP.AdminOnly=false SWEP.UseHands=false
SWEP.ViewModel="models/weapons/v_sb.mdl" SWEP.WorldModel="models/weapons/w_sb.mdl"
SWEP.ViewModelFOV=70
SWEP.Primary.ClipSize=-1 SWEP.Primary.DefaultClip=-1 SWEP.Primary.Automatic=false SWEP.Primary.Ammo="none"
SWEP.Secondary.ClipSize=-1 SWEP.Secondary.DefaultClip=-1 SWEP.Secondary.Automatic=false SWEP.Secondary.Ammo="none"
function SWEP:Initialize() self:SetHoldType("slam") end
function SWEP:PrimaryAttack()
    self:SetNextPrimaryFire(CurTime()+1)
    if SERVER and PPTacticalBombs.Plant(self:GetOwner(),self) then
        self:SendWeaponAnim(ACT_VM_PRIMARYATTACK)
    end
end
function SWEP:SecondaryAttack()
    self:SetNextSecondaryFire(CurTime()+1)
    if CLIENT and IsFirstTimePredicted() and (self.PPNextMenu or 0)<=CurTime() then
        self.PPNextMenu=CurTime()+1 PPTacticalBombs.Configure(self)
    end
end
function SWEP:Reload() end

