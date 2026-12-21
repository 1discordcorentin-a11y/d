-- oink.industries
-- lua source: addons/m9k_monorepo/lua/weapons/m9k_uzi.lua
AddCSLuaFile()
DEFINE_BASECLASS("m9k_gun_base")

SWEP.Base="m9k_gun_base"

do
 SWEP.WepSelectIcon=surface.GetTextureID("vgui/hud/m9k_uzi")
end


SWEP.PrintName="UZI"
SWEP.Author="TankNut"

SWEP.Category="M9K Submachine Guns"

SWEP.Spawnable=true
SWEP.AdminOnly=false

SWEP.Slot=2
SWEP.SlotPos=57


SWEP.ViewModelFlip=false
SWEP.ViewModelFOV=70

SWEP.ViewModel=Model("models/weapons/v_imi_uzi01.mdl")
SWEP.WorldModel=Model("models/weapons/w_uzi_imi.mdl")

SWEP.HoldType="ar2"


SWEP.Primary.Ammo="smg1"
SWEP.Primary.Automatic=true
SWEP.Primary.ClipSize=32
SWEP.Primary.DefaultClip=64

SWEP.Primary.RPM=600
SWEP.Primary.NumShots=1
SWEP.Primary.Damage=20


SWEP.Primary.SpreadHip=0.028
SWEP.Primary.SpreadIronSights=0.018


SWEP.Primary.KickUp=0.3
SWEP.Primary.KickDown=0.3
SWEP.Primary.KickHorizontal=0.3


SWEP.Primary.Sound="Weapon_uzi.single"


SWEP.Secondary.IronFOV=65


SWEP.SelectiveFire=true
SWEP.CanBeSilenced=false

 do

 SWEP.CustomIdlePos=Vector(0,0,-1)
SWEP.CustomIdleAng=Vector(0,0,0)

SWEP.SightsPos=Vector(-1,0,0.2)
SWEP.SightsAng=Vector(0,0,0)

SWEP.RunSightsPos=Vector(3.858,-2.945,0.057)
SWEP.RunSightsAng=Vector(-5.237,40.471,0)
end

list.Add("NPCUsableWeapons",{class="m9k_uzi",title=SWEP.PrintName,category="M9K"})
