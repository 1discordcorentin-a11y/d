-- oink.industries
-- lua source: addons/m9k_monorepo/lua/weapons/m9k_mp5.lua
AddCSLuaFile()
DEFINE_BASECLASS("m9k_gun_base")

SWEP.Base="m9k_gun_base"

do
 SWEP.WepSelectIcon=surface.GetTextureID("vgui/hud/m9k_mp5")
end


SWEP.PrintName="HK MP5"
SWEP.Author="TankNut"

SWEP.Category="M9K Submachine Guns"

SWEP.Spawnable=true
SWEP.AdminOnly=false

SWEP.Slot=2
SWEP.SlotPos=46


SWEP.ViewModelFlip=true
SWEP.ViewModelFOV=70

SWEP.ViewModel=Model("models/weapons/v_navymp5.mdl")
SWEP.WorldModel=Model("models/weapons/w_hk_mp5.mdl")

SWEP.HoldType="ar2"


SWEP.Primary.Ammo="smg1"
SWEP.Primary.Automatic=true
SWEP.Primary.ClipSize=30
SWEP.Primary.DefaultClip=60

SWEP.Primary.RPM=800
SWEP.Primary.NumShots=1
SWEP.Primary.Damage=22


SWEP.Primary.SpreadHip=0.023
SWEP.Primary.SpreadIronSights=0.013


SWEP.Primary.KickUp=0.1
SWEP.Primary.KickDown=0.1
SWEP.Primary.KickHorizontal=0.2


SWEP.Primary.Sound="mp5_navy_Single"


SWEP.Secondary.IronFOV=55


SWEP.SelectiveFire=true
SWEP.CanBeSilenced=false

 do

 SWEP.CustomIdlePos=Vector(0,0,-1)
SWEP.CustomIdleAng=Vector(0,0,0)

SWEP.SightsPos=Vector(0,0,0.1)
SWEP.SightsAng=Vector(0,0,0)

SWEP.RunSightsPos=Vector(-2.0328,0,1)
SWEP.RunSightsAng=Vector(-20.2146,-36.522,10)
end

list.Add("NPCUsableWeapons",{class="m9k_mp5",title=SWEP.PrintName,category="M9K"})
