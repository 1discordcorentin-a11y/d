-- oink.industries
-- lua source: addons/m9k_monorepo/lua/weapons/m9k_striker12.lua
AddCSLuaFile()
DEFINE_BASECLASS("m9k_shotty_base")

SWEP.Base="m9k_shotty_base"

do
 SWEP.WepSelectIcon=surface.GetTextureID("vgui/hud/m9k_striker12")
end


SWEP.PrintName="Striker 12"
SWEP.Author="TankNut"

SWEP.Category="M9K Shotguns"

SWEP.Spawnable=true
SWEP.AdminOnly=false

SWEP.Slot=3
SWEP.SlotPos=28


SWEP.ViewModelFlip=true
SWEP.ViewModelFOV=70

SWEP.ViewModel=Model("models/weapons/v_striker_12g.mdl")
SWEP.WorldModel=Model("models/weapons/w_striker_12g.mdl")

SWEP.HoldType="shotgun"


SWEP.Primary.Ammo="buckshot"
SWEP.Primary.Automatic=true
SWEP.Primary.ClipSize=12
SWEP.Primary.DefaultClip=36

SWEP.Primary.RPM=365
SWEP.Primary.NumShots=6
SWEP.Primary.Damage=8


SWEP.Primary.SpreadHip=0.04
SWEP.Primary.SpreadIronSights=0.04


SWEP.Primary.KickUp=4
SWEP.Primary.KickDown=0.5
SWEP.Primary.KickHorizontal=0.6


SWEP.Primary.Sound="ShotStriker12.Single"


SWEP.Secondary.IronFOV=60


SWEP.SelectiveFire=false
SWEP.CanBeSilenced=false
SWEP.ShellTime=0.3

 do

 SWEP.CustomIdlePos=Vector(0,1,-1)
SWEP.CustomIdleAng=Vector(0,2,0)

SWEP.SightsPos=Vector(2,1,1)
SWEP.SightsAng=Vector(0,2,0)

SWEP.RunSightsPos=Vector(-3.237,-6.376,1.167)
SWEP.RunSightsAng=Vector(-8.391,-63.543,0)
end

list.Add("NPCUsableWeapons",{class="m9k_striker12",title=SWEP.PrintName,category="M9K"})
