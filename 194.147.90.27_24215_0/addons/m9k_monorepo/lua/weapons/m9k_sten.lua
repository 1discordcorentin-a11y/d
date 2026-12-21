-- oink.industries
-- lua source: addons/m9k_monorepo/lua/weapons/m9k_sten.lua
AddCSLuaFile()
DEFINE_BASECLASS("m9k_gun_base")

SWEP.Base="m9k_gun_base"

do
 SWEP.WepSelectIcon=surface.GetTextureID("vgui/hud/m9k_sten")
end


SWEP.PrintName="STEN"
SWEP.Author="TankNut"

SWEP.Category="M9K Submachine Guns"

SWEP.Spawnable=true
SWEP.AdminOnly=false

SWEP.Slot=2
SWEP.SlotPos=52


SWEP.ViewModelFlip=true
SWEP.ViewModelFOV=65

SWEP.ViewModel=Model("models/weapons/v_smgsten.mdl")
SWEP.WorldModel=Model("models/weapons/w_sten.mdl")

SWEP.HoldType="ar2"


SWEP.Primary.Ammo="smg1"
SWEP.Primary.Automatic=true
SWEP.Primary.ClipSize=32
SWEP.Primary.DefaultClip=64

SWEP.Primary.RPM=500
SWEP.Primary.NumShots=1
SWEP.Primary.Damage=20


SWEP.Primary.SpreadHip=0.03
SWEP.Primary.SpreadIronSights=0.016


SWEP.Primary.KickUp=0.6
SWEP.Primary.KickDown=0.4
SWEP.Primary.KickHorizontal=0.5


SWEP.Primary.Sound="Weaponsten.Single"


SWEP.Secondary.IronFOV=60


SWEP.SelectiveFire=false
SWEP.CanBeSilenced=false

 do

 SWEP.CustomIdlePos=Vector(3,-2,-1)
SWEP.CustomIdleAng=Vector(0,0,10)

SWEP.SightsPos=Vector(5,-1,2)
SWEP.SightsAng=Vector(0,-1,20)

SWEP.RunSightsPos=Vector(-2.3095,-3.0514,-10)
SWEP.RunSightsAng=Vector(15,-33.9181,10)
end

list.Add("NPCUsableWeapons",{class="m9k_sten",title=SWEP.PrintName,category="M9K"})
