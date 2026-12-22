-- oink.industries
-- lua source: addons/pp_communications/lua/weapons/weapon_pp_gps_beacon.lua
if SERVER then AddCSLuaFile() end
SWEP.Base="weapon_base"
SWEP.PrintName="Balise GPS"
SWEP.Category="Projet Patate"
SWEP.Spawnable=true
SWEP.UseHands=true
SWEP.ViewModel="models/weapons/c_slam.mdl"
SWEP.WorldModel="models/weapons/w_slam.mdl"
SWEP.HoldType="slam"
SWEP.DrawAmmo=false
SWEP.Primary={ClipSize=-1,DefaultClip=-1,Automatic=false,Ammo="none"}
SWEP.Secondary={ClipSize=-1,DefaultClip=-1,Automatic=false,Ammo="none"}
function SWEP:Initialize() self:SetHoldType("slam") end
function SWEP:PrimaryAttack()
    self:SetNextPrimaryFire(CurTime()+.6) self:SetNextSecondaryFire(CurTime()+.6)
    if SERVER then self:CallOnClient("OpenBeaconMenu") end
end
function SWEP:SecondaryAttack()
    self:SetNextPrimaryFire(CurTime()+.6) self:SetNextSecondaryFire(CurTime()+.6)
    if SERVER and PPPathfinder and PPPathfinder.RemoveOwnWaypoint then
        PPPathfinder.RemoveOwnWaypoint(self:GetOwner())
    end
end
function SWEP:Reload() end
if CLIENT then
    if not PP or not PP.UI or not PP.UI.Loaded then include("pp/interface/modules/panels/bootstrap.lua") end
    function SWEP:OpenBeaconMenu()
        if self:GetOwner() ~= LocalPlayer() or LocalPlayer():GetActiveWeapon() ~= self then return end
        if PPPathfinder and PPPathfinder.OpenBeaconMenu then PPPathfinder.OpenBeaconMenu() end
    end
end

