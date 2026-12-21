-- oink.industries
-- lua source: addons/m9k_monorepo/lua/weapons/m9k_vector.lua
AddCSLuaFile()
DEFINE_BASECLASS("m9k_gun_base")

SWEP.Base="m9k_gun_base"

do
 SWEP.WepSelectIcon=surface.GetTextureID("vgui/hud/m9k_vector")
end


SWEP.PrintName="KRISS Vector"
SWEP.Author="TankNut"

SWEP.Category="M9K Submachine Guns"

SWEP.Spawnable=true
SWEP.AdminOnly=false

SWEP.Slot=2
SWEP.SlotPos=58


SWEP.ViewModelFlip=true
SWEP.ViewModelFOV=70

SWEP.ViewModel=Model("models/weapons/v_kriss_svs.mdl")
SWEP.WorldModel=Model("models/weapons/w_kriss_vector.mdl")

SWEP.HoldType="smg"


SWEP.Primary.Ammo="smg1"
SWEP.Primary.Automatic=true
SWEP.Primary.ClipSize=30
SWEP.Primary.DefaultClip=60

SWEP.Primary.RPM=1000
SWEP.Primary.NumShots=1
SWEP.Primary.Damage=18


SWEP.Primary.SpreadHip=0.026
SWEP.Primary.SpreadIronSights=0.014


SWEP.Primary.KickUp=0.2
SWEP.Primary.KickDown=0.1
SWEP.Primary.KickHorizontal=0.3


SWEP.Primary.Sound="kriss_vector.Single"


SWEP.Secondary.IronFOV=50


SWEP.SelectiveFire=true
SWEP.CanBeSilenced=false

 do

 SWEP.CustomIdlePos=Vector(0,0,-1)
SWEP.CustomIdleAng=Vector(0,0,1)

SWEP.SightsPos=Vector(2,-2,0.5)
SWEP.SightsAng=Vector(0,0,1)

SWEP.RunSightsPos=Vector(-3.701,-5.064,-1)
SWEP.RunSightsAng=Vector(-4.685,-62.559,9.093)
end

list.Add("NPCUsableWeapons",{class="m9k_vector",title=SWEP.PrintName,category="M9K"})
