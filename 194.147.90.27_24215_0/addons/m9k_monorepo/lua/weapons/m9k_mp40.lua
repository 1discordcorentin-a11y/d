-- oink.industries
-- lua source: addons/m9k_monorepo/lua/weapons/m9k_mp40.lua
AddCSLuaFile()
DEFINE_BASECLASS("m9k_gun_base")

SWEP.Base="m9k_gun_base"

do
 SWEP.WepSelectIcon=surface.GetTextureID("vgui/hud/m9k_mp40")
end


SWEP.PrintName="MP40"
SWEP.Author="TankNut"

SWEP.Category="M9K Submachine Guns"

SWEP.Spawnable=true
SWEP.AdminOnly=false

SWEP.Slot=2
SWEP.SlotPos=50


SWEP.ViewModelFlip=true
SWEP.ViewModelFOV=55

SWEP.ViewModel=Model("models/weapons/v_mp40smg.mdl")
SWEP.WorldModel=Model("models/weapons/w_mp40smg.mdl")

SWEP.HoldType="smg"


SWEP.Primary.Ammo="smg1"
SWEP.Primary.Automatic=true
SWEP.Primary.ClipSize=32
SWEP.Primary.DefaultClip=64

SWEP.Primary.RPM=500
SWEP.Primary.NumShots=1
SWEP.Primary.Damage=25


SWEP.Primary.SpreadHip=0.022
SWEP.Primary.SpreadIronSights=0.015


SWEP.Primary.KickUp=0.3
SWEP.Primary.KickDown=0.2
SWEP.Primary.KickHorizontal=0.4


SWEP.Primary.Sound="mp40.Single"


SWEP.Secondary.IronFOV=55


SWEP.SelectiveFire=true
SWEP.CanBeSilenced=false

 do

 SWEP.CustomIdlePos=Vector(0,0,-1)
SWEP.CustomIdleAng=Vector(0,0,0)

SWEP.SightsPos=Vector(2,0,0.2)
SWEP.SightsAng=Vector(0,0,0)

SWEP.RunSightsPos=Vector(-5.119,-4.173,0.865)
SWEP.RunSightsAng=Vector(-9.094,-56.496,0)
end

list.Add("NPCUsableWeapons",{class="m9k_mp40",title=SWEP.PrintName,category="M9K"})
