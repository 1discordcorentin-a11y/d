-- oink.industries
-- lua source: addons/m9k_monorepo/lua/weapons/m9k_1897winchester.lua
AddCSLuaFile()
DEFINE_BASECLASS("m9k_shotty_base")

SWEP.Base="m9k_shotty_base"

do
 SWEP.WepSelectIcon=surface.GetTextureID("vgui/hud/m9k_1897winchester")
end


SWEP.PrintName="Winchester 1897"
SWEP.Author="TankNut"

SWEP.Category="M9K Shotguns"

SWEP.Spawnable=true
SWEP.AdminOnly=false

SWEP.Slot=3
SWEP.SlotPos=31


SWEP.ViewModelFlip=true
SWEP.ViewModelFOV=70

SWEP.ViewModel=Model("models/weapons/v_1897trenchshot.mdl")
SWEP.WorldModel=Model("models/weapons/w_winchester_1897_trench.mdl")

SWEP.HoldType="shotgun"


SWEP.Primary.Ammo="buckshot"
SWEP.Primary.Automatic=false
SWEP.Primary.ClipSize=4
SWEP.Primary.DefaultClip=12

SWEP.Primary.RPM=70
SWEP.Primary.NumShots=11
SWEP.Primary.Damage=10


SWEP.Primary.SpreadHip=0.04
SWEP.Primary.SpreadIronSights=0.04


SWEP.Primary.KickUp=0.9
SWEP.Primary.KickDown=0.6
SWEP.Primary.KickHorizontal=0.4


SWEP.Primary.Sound="Trench_97.Single"


SWEP.Secondary.IronFOV=60


SWEP.SelectiveFire=false
SWEP.CanBeSilenced=false
SWEP.ShellTime=0.5

 do

 SWEP.CustomIdlePos=Vector(0,0,0)
SWEP.CustomIdleAng=Vector(0,0,0)

SWEP.SightsPos=Vector(1,1,1)
SWEP.SightsAng=Vector(0,0,0)

SWEP.RunSightsPos=Vector(-3.116,-3.935,0.492)
SWEP.RunSightsAng=Vector(-19.894,-47.624,10.902)
end

list.Add("NPCUsableWeapons",{class="m9k_1897winchester",title=SWEP.PrintName,category="M9K"})
