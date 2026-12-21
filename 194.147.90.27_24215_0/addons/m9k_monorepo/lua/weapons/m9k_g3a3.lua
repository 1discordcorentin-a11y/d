-- oink.industries
-- lua source: addons/m9k_monorepo/lua/weapons/m9k_g3a3.lua
AddCSLuaFile()
DEFINE_BASECLASS("m9k_gun_base")

SWEP.Base="m9k_gun_base"

do
 SWEP.WepSelectIcon=surface.GetTextureID("vgui/hud/m9k_g3a3")
end


SWEP.PrintName="HK G3A3"
SWEP.Author="TankNut"

SWEP.Category="M9K Assault Rifles"

SWEP.Spawnable=true
SWEP.AdminOnly=false

SWEP.Slot=2
SWEP.SlotPos=30


SWEP.ViewModelFlip=false
SWEP.ViewModelFOV=70

SWEP.ViewModel=Model("models/weapons/v_hk_g3_rif.mdl")
SWEP.WorldModel=Model("models/weapons/w_hk_g3.mdl")

SWEP.HoldType="ar2"


SWEP.Primary.Ammo="ar2"
SWEP.Primary.Automatic=true
SWEP.Primary.ClipSize=20
SWEP.Primary.DefaultClip=60

SWEP.Primary.RPM=550
SWEP.Primary.NumShots=1
SWEP.Primary.Damage=33


SWEP.Primary.SpreadHip=0.026
SWEP.Primary.SpreadIronSights=0.016


SWEP.Primary.KickUp=0.4
SWEP.Primary.KickDown=0.3
SWEP.Primary.KickHorizontal=0.5


SWEP.Primary.Sound="hk_g3_weapon.Single"


SWEP.Secondary.IronFOV=55


SWEP.SelectiveFire=true
SWEP.CanBeSilenced=false

 do

 SWEP.CustomIdlePos=Vector(1,0,-1)
SWEP.CustomIdleAng=Vector(0,-1,0)

SWEP.SightsPos=Vector(0,-1,0.2)
SWEP.SightsAng=Vector()

SWEP.RunSightsPos=Vector(3.384,-3.044,-0.264)
SWEP.RunSightsAng=Vector(-7.402,43.334,0)
end

list.Add("NPCUsableWeapons",{class="m9k_g3a3",title=SWEP.PrintName,category="M9K"})
