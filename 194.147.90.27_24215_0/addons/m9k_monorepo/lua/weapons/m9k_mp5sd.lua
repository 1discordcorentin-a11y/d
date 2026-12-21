-- oink.industries
-- lua source: addons/m9k_monorepo/lua/weapons/m9k_mp5sd.lua
AddCSLuaFile()
DEFINE_BASECLASS("m9k_gun_base")

SWEP.Base="m9k_gun_base"

do
 SWEP.WepSelectIcon=surface.GetTextureID("vgui/hud/m9k_mp5sd")
end


SWEP.PrintName="HK MP5SD"
SWEP.Author="TankNut"

SWEP.Category="M9K Submachine Guns"

SWEP.Spawnable=true
SWEP.AdminOnly=false

SWEP.Slot=2
SWEP.SlotPos=47


SWEP.ViewModelFlip=false
SWEP.ViewModelFOV=70

SWEP.ViewModel=Model("models/weapons/v_hkmp5sd.mdl")
SWEP.WorldModel=Model("models/weapons/w_hk_mp5sd.mdl")

SWEP.HoldType="ar2"


SWEP.Primary.Ammo="smg1"
SWEP.Primary.Automatic=true
SWEP.Primary.ClipSize=30
SWEP.Primary.DefaultClip=60

SWEP.Primary.RPM=700
SWEP.Primary.NumShots=1
SWEP.Primary.Damage=30


SWEP.Primary.SpreadHip=0.025
SWEP.Primary.SpreadIronSights=0.015


SWEP.Primary.KickUp=0.2
SWEP.Primary.KickDown=0.3
SWEP.Primary.KickHorizontal=0.2


SWEP.Primary.Sound="Weapon_hkmp5sd.single"


SWEP.Secondary.IronFOV=65


SWEP.SelectiveFire=true
SWEP.CanBeSilenced=false
SWEP.AlwaysSilenced=true

 do

 SWEP.CustomIdlePos=Vector(0,0,-1)
SWEP.CustomIdleAng=Vector(0,0,0)

SWEP.SightsPos=Vector(-0.5,1,0.1)
SWEP.SightsAng=Vector(1,0,0)

SWEP.RunSightsPos=Vector(3.858,-1.655,-0.866)
SWEP.RunSightsAng=Vector(-4.634,49.493,0)
end

list.Add("NPCUsableWeapons",{class="m9k_mp5sd",title=SWEP.PrintName,category="M9K"})
