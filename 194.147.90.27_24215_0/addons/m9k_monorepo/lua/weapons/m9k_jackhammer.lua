-- oink.industries
-- lua source: addons/m9k_monorepo/lua/weapons/m9k_jackhammer.lua
AddCSLuaFile()
DEFINE_BASECLASS("m9k_gun_base")

SWEP.Base="m9k_gun_base"

do
 SWEP.WepSelectIcon=surface.GetTextureID("vgui/hud/m9k_jackhammer")
end


SWEP.PrintName="Pancor Jackhammer"
SWEP.Author="TankNut"

SWEP.Category="M9K Shotguns"

SWEP.Spawnable=true
SWEP.AdminOnly=false

SWEP.Slot=3
SWEP.SlotPos=23


SWEP.ViewModelFlip=true
SWEP.ViewModelFOV=60

SWEP.ViewModel=Model("models/weapons/v_jackhammer2.mdl")
SWEP.WorldModel=Model("models/weapons/w_pancor_jackhammer.mdl")

SWEP.HoldType="ar2"


SWEP.Primary.Ammo="buckshot"
SWEP.Primary.Automatic=true
SWEP.Primary.ClipSize=10
SWEP.Primary.DefaultClip=30

SWEP.Primary.RPM=240
SWEP.Primary.NumShots=6
SWEP.Primary.Damage=10


SWEP.Primary.SpreadHip=0.045
SWEP.Primary.SpreadIronSights=0.045


SWEP.Primary.KickUp=1
SWEP.Primary.KickDown=0.5
SWEP.Primary.KickHorizontal=0.4


SWEP.Primary.Sound="Weapon_Jackhammer.Single"


SWEP.Secondary.IronFOV=60


SWEP.SelectiveFire=false
SWEP.CanBeSilenced=false

 do

 SWEP.CustomIdlePos=Vector(0,0,-1)
SWEP.CustomIdleAng=Vector(1,0,0)

SWEP.SightsPos=Vector(1,5,0)
SWEP.SightsAng=Vector(0,0,0)

SWEP.RunSightsPos=Vector(-3.116,-3.935,0.492)
SWEP.RunSightsAng=Vector(-19.894,-47.624,10.902)
end

list.Add("NPCUsableWeapons",{class="m9k_jackhammer",title=SWEP.PrintName,category="M9K"})
