-- oink.industries
-- lua source: addons/m9k_monorepo/lua/weapons/m9k_1887winchester.lua
AddCSLuaFile()
DEFINE_BASECLASS("m9k_shotty_base")

SWEP.Base="m9k_shotty_base"

do
 SWEP.WepSelectIcon=surface.GetTextureID("vgui/hud/m9k_1887winchester")
end


SWEP.PrintName="Winchester 87"
SWEP.Author="TankNut"

SWEP.Category="M9K Shotguns"

SWEP.Spawnable=true
SWEP.AdminOnly=false

SWEP.Slot=3
SWEP.SlotPos=30


SWEP.ViewModelFlip=true
SWEP.ViewModelFOV=70

SWEP.ViewModel=Model("models/weapons/v_1887winchester.mdl")
SWEP.WorldModel=Model("models/weapons/w_winchester_1887.mdl")

SWEP.HoldType="shotgun"


SWEP.Primary.Ammo="buckshot"
SWEP.Primary.Automatic=false
SWEP.Primary.ClipSize=4
SWEP.Primary.DefaultClip=12

SWEP.Primary.RPM=70
SWEP.Primary.NumShots=10
SWEP.Primary.Damage=10


SWEP.Primary.SpreadHip=0.042
SWEP.Primary.SpreadIronSights=0.042


SWEP.Primary.KickUp=1
SWEP.Primary.KickDown=0.8
SWEP.Primary.KickHorizontal=0.6


SWEP.Primary.Sound="1887winch.Single"


SWEP.Secondary.IronFOV=60


SWEP.SelectiveFire=false
SWEP.CanBeSilenced=false
SWEP.ShellTime=0.5

 do

 SWEP.CustomIdlePos=Vector(0,0,0)
SWEP.CustomIdleAng=Vector(0,0,0)

SWEP.SightsPos=Vector(2,0,1)
SWEP.SightsAng=Vector(0,0,3)

SWEP.RunSightsPos=Vector(-2.3095,-3.0514,1.3965)
SWEP.RunSightsAng=Vector(-19.8471,-33.9181,10)
end

list.Add("NPCUsableWeapons",{class="m9k_1887winchester",title=SWEP.PrintName,category="M9K"})
