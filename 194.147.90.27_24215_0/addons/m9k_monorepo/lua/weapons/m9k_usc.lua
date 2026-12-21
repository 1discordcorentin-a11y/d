-- oink.industries
-- lua source: addons/m9k_monorepo/lua/weapons/m9k_usc.lua
AddCSLuaFile()
DEFINE_BASECLASS("m9k_gun_base")

SWEP.Base="m9k_gun_base"

do
 SWEP.WepSelectIcon=surface.GetTextureID("vgui/hud/m9k_usc")
end


SWEP.PrintName="HK USC"
SWEP.Author="TankNut"

SWEP.Category="M9K Submachine Guns"

SWEP.Spawnable=true
SWEP.AdminOnly=false

SWEP.Slot=2
SWEP.SlotPos=56


SWEP.ViewModelFlip=true
SWEP.ViewModelFOV=70

SWEP.ViewModel=Model("models/weapons/v_hkoch_usc.mdl")
SWEP.WorldModel=Model("models/weapons/w_hk_usc.mdl")

SWEP.HoldType="ar2"


SWEP.Primary.Ammo="smg1"
SWEP.Primary.Automatic=false
SWEP.Primary.ClipSize=25
SWEP.Primary.DefaultClip=50

SWEP.Primary.RPM=600
SWEP.Primary.NumShots=1
SWEP.Primary.Damage=23


SWEP.Primary.SpreadHip=0.02
SWEP.Primary.SpreadIronSights=0.01


SWEP.Primary.KickUp=0.2
SWEP.Primary.KickDown=0.4
SWEP.Primary.KickHorizontal=0.45


SWEP.Primary.Sound="Weapon_hkusc.Single"


SWEP.Secondary.IronFOV=55


SWEP.SelectiveFire=true
SWEP.CanBeSilenced=false

 do

 SWEP.CustomIdlePos=Vector(0,0,0)
SWEP.CustomIdleAng=Vector(0,0,0)

SWEP.SightsPos=Vector(2,-3,1)
SWEP.SightsAng=Vector(0,-1,0)

SWEP.RunSightsPos=Vector(-3.814,-8.615,0)
SWEP.RunSightsAng=Vector(-9.016,-64.764,0)
end

list.Add("NPCUsableWeapons",{class="m9k_usc",title=SWEP.PrintName,category="M9K"})
