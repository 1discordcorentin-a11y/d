-- oink.industries
-- lua source: addons/m9k_monorepo/lua/weapons/m9k_deagle.lua
AddCSLuaFile()
DEFINE_BASECLASS("m9k_gun_base")

SWEP.Base="m9k_gun_base"

do
 SWEP.WepSelectIcon=surface.GetTextureID("vgui/hud/m9k_deagle")
end


SWEP.PrintName="Desert Eagle"
SWEP.Author="TankNut"

SWEP.Category="M9K Pistols"

SWEP.Spawnable=true
SWEP.AdminOnly=false

SWEP.Slot=1
SWEP.SlotPos=21


SWEP.ViewModelFlip=false
SWEP.ViewModelFOV=70

SWEP.ViewModel=Model("models/weapons/v_tcom_deagle.mdl")
SWEP.WorldModel=Model("models/weapons/w_tcom_deagle.mdl")

SWEP.HoldType="pistol"


SWEP.Primary.Ammo="pistol"
SWEP.Primary.Automatic=false
SWEP.Primary.ClipSize=7
SWEP.Primary.DefaultClip=30

SWEP.Primary.RPM=600
SWEP.Primary.NumShots=1
SWEP.Primary.Damage=30


SWEP.Primary.SpreadHip=0.025
SWEP.Primary.SpreadIronSights=0.015


SWEP.Primary.KickUp=1
SWEP.Primary.KickDown=0.5
SWEP.Primary.KickHorizontal=0.5


SWEP.Primary.Sound="Weapon_TDegle.Single"


SWEP.Secondary.IronFOV=55


SWEP.SelectiveFire=true
SWEP.CanBeSilenced=false

 do

 SWEP.CustomIdlePos=Vector(0.5,0,-1)
SWEP.CustomIdleAng=Vector(-1,0,0)

SWEP.SightsPos=Vector(-0.5,0,0)
SWEP.SightsAng=Vector(0,0,0)

SWEP.RunSightsPos=Vector(3.444,-7.823,-6.27)
SWEP.RunSightsAng=Vector(60.695,0,0)
end

list.Add("NPCUsableWeapons",{class="m9k_deagle",title=SWEP.PrintName,category="M9K"})
