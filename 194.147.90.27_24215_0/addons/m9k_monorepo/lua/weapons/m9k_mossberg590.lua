-- oink.industries
-- lua source: addons/m9k_monorepo/lua/weapons/m9k_mossberg590.lua
AddCSLuaFile()
DEFINE_BASECLASS("m9k_shotty_base")

SWEP.Base="m9k_shotty_base"

do
 SWEP.WepSelectIcon=surface.GetTextureID("vgui/hud/m9k_mossberg590")
end


SWEP.PrintName="Mossberg 590"
SWEP.Author="TankNut"

SWEP.Category="M9K Shotguns"

SWEP.Spawnable=true
SWEP.AdminOnly=false

SWEP.Slot=3
SWEP.SlotPos=25


SWEP.ViewModelFlip=false
SWEP.ViewModelFOV=60

SWEP.ViewModel=Model("models/weapons/v_shot_mberg_590.mdl")
SWEP.WorldModel=Model("models/weapons/w_mossberg_590.mdl")

SWEP.HoldType="shotgun"


SWEP.Primary.Ammo="buckshot"
SWEP.Primary.Automatic=false
SWEP.Primary.ClipSize=8
SWEP.Primary.DefaultClip=30

SWEP.Primary.RPM=75
SWEP.Primary.NumShots=10
SWEP.Primary.Damage=9


SWEP.Primary.SpreadHip=0.03
SWEP.Primary.SpreadIronSights=0.03


SWEP.Primary.KickUp=1
SWEP.Primary.KickDown=0.8
SWEP.Primary.KickHorizontal=0.8


SWEP.Primary.Sound="Mberg_590.Single"


SWEP.Secondary.IronFOV=60


SWEP.SelectiveFire=false
SWEP.CanBeSilenced=false
SWEP.ShellTime=0.5

 do

 SWEP.CustomIdlePos=Vector(0,0,-1)
SWEP.CustomIdleAng=Vector(0,0,0)

SWEP.SightsPos=Vector(-1,5,0)
SWEP.SightsAng=Vector(0,-0.5,0)

SWEP.RunSightsPos=Vector(7,-4.429,-2)
SWEP.RunSightsAng=Vector(-10,63,-10)
end

list.Add("NPCUsableWeapons",{class="m9k_mossberg590",title=SWEP.PrintName,category="M9K"})
