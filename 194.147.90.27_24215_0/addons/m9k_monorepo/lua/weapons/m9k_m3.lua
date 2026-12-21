-- oink.industries
-- lua source: addons/m9k_monorepo/lua/weapons/m9k_m3.lua
AddCSLuaFile()
DEFINE_BASECLASS("m9k_shotty_base")

SWEP.Base="m9k_shotty_base"

do
 SWEP.WepSelectIcon=surface.GetTextureID("vgui/hud/m9k_m3")
end


SWEP.PrintName="Benelli M3"
SWEP.Author="TankNut"

SWEP.Category="M9K Shotguns"

SWEP.Spawnable=true
SWEP.AdminOnly=false

SWEP.Slot=3
SWEP.SlotPos=24


SWEP.ViewModelFlip=true
SWEP.ViewModelFOV=70

SWEP.ViewModel=Model("models/weapons/v_benelli_m3_s90.mdl")
SWEP.WorldModel=Model("models/weapons/w_benelli_m3.mdl")

SWEP.HoldType="shotgun"


SWEP.Primary.Ammo="buckshot"
SWEP.Primary.Automatic=false
SWEP.Primary.ClipSize=8
SWEP.Primary.DefaultClip=30

SWEP.Primary.RPM=70
SWEP.Primary.NumShots=9
SWEP.Primary.Damage=10


SWEP.Primary.SpreadHip=0.0326
SWEP.Primary.SpreadIronSights=0.0326


SWEP.Primary.KickUp=0.8
SWEP.Primary.KickDown=0.5
SWEP.Primary.KickHorizontal=0.3


SWEP.Primary.Sound="BenelliM3.Single"


SWEP.Secondary.IronFOV=60


SWEP.SelectiveFire=false
SWEP.CanBeSilenced=false
SWEP.ShellTime=0.45

 do

 SWEP.CustomIdlePos=Vector(0,0,-1)
SWEP.CustomIdleAng=Vector(0,0,0)

SWEP.SightsPos=Vector(0,2,0)
SWEP.SightsAng=Vector(0,0,0)

SWEP.RunSightsPos=Vector(-7.639,-7.796,0.865)
SWEP.RunSightsAng=Vector(-17.362,-69.724,0)
end

list.Add("NPCUsableWeapons",{class="m9k_m3",title=SWEP.PrintName,category="M9K"})
