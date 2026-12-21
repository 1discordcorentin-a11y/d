-- oink.industries
-- lua source: addons/m9k_monorepo/lua/weapons/m9k_m1918bar.lua
AddCSLuaFile()
DEFINE_BASECLASS("m9k_gun_base")

SWEP.Base="m9k_gun_base"

do
 SWEP.WepSelectIcon=surface.GetTextureID("vgui/hud/m9k_m1918bar")
end


SWEP.PrintName="M1918 BAR"
SWEP.Author="TankNut"

SWEP.Category="M9K Machine Guns"

SWEP.Spawnable=true
SWEP.AdminOnly=false

SWEP.Slot=3
SWEP.SlotPos=36


SWEP.ViewModelFlip=true
SWEP.ViewModelFOV=65

SWEP.ViewModel=Model("models/weapons/v_m1918bar.mdl")
SWEP.WorldModel=Model("models/weapons/w_m1918_bar.mdl")

SWEP.HoldType="ar2"


SWEP.Primary.Ammo="ar2"
SWEP.Primary.Automatic=true
SWEP.Primary.ClipSize=20
SWEP.Primary.DefaultClip=60

SWEP.Primary.RPM=450
SWEP.Primary.NumShots=1
SWEP.Primary.Damage=40


SWEP.Primary.SpreadHip=0.025
SWEP.Primary.SpreadIronSights=0.015


SWEP.Primary.KickUp=0.6
SWEP.Primary.KickDown=0.4
SWEP.Primary.KickHorizontal=0.5


SWEP.Primary.Sound="Weapon_bar1.Single"


SWEP.Secondary.IronFOV=65


SWEP.SelectiveFire=false
SWEP.CanBeSilenced=false

 do

 SWEP.CustomIdlePos=Vector(0,0,-1)
SWEP.CustomIdleAng=Vector(0,0,0)

SWEP.SightsPos=Vector(1,0,0)
SWEP.SightsAng=Vector()

SWEP.RunSightsPos=Vector(-7.049,-8.525,-2.132)
SWEP.RunSightsAng=Vector(0,-58.526,0)
end

list.Add("NPCUsableWeapons",{class="m9k_m1918bar",title=SWEP.PrintName,category="M9K"})
