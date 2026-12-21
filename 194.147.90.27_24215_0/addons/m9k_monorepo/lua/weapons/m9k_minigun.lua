-- oink.industries
-- lua source: addons/m9k_monorepo/lua/weapons/m9k_minigun.lua
AddCSLuaFile()
DEFINE_BASECLASS("m9k_gun_base")

SWEP.Base="m9k_gun_base"

do
 SWEP.WepSelectIcon=surface.GetTextureID("vgui/hud/m9k_minigun")
end


SWEP.PrintName="M134 Minigun"
SWEP.Author="TankNut"

SWEP.Category="M9K Machine Guns"

SWEP.Spawnable=true
SWEP.AdminOnly=false

SWEP.Slot=3
SWEP.SlotPos=37


SWEP.ViewModelFlip=false
SWEP.ViewModelFOV=65

SWEP.ViewModel=Model("models/weapons/v_minigunvulcan.mdl")
SWEP.WorldModel=Model("models/weapons/w_m134_minigun.mdl")

SWEP.HoldType="shotgun"


SWEP.Primary.Ammo="ar2"
SWEP.Primary.Automatic=true
SWEP.Primary.ClipSize=300
SWEP.Primary.DefaultClip=600

SWEP.Primary.RPM=3500
SWEP.Primary.NumShots=1
SWEP.Primary.Damage=25


SWEP.Primary.SpreadHip=0.035
SWEP.Primary.SpreadIronSights=0.035


SWEP.Primary.KickUp=1.5
SWEP.Primary.KickDown=0.5
SWEP.Primary.KickHorizontal=0.5


SWEP.Primary.Sound="BlackVulcan.Single"


SWEP.SelectiveFire=false
SWEP.CanBeSilenced=false

 do

 SWEP.CustomIdlePos=Vector(0,0,0)
SWEP.CustomIdleAng=Vector(0,0,0)

SWEP.RunSightsPos=Vector(2,-5,0)
SWEP.RunSightsAng=Vector(-5,30,0)
end

function SWEP:ShouldAimState()
return false
end

function SWEP:SetWeaponAnim(act,time)
if act==ACT_VM_IDLE then return end

 return BaseClass.SetWeaponAnim(self,act,time)
end
